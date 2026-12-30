-- Windows that overlap enough form a group in one spot on screen.
-- Ctrl+h/j/k/l move between groups; Ctrl+I cycles through the current one.
local overlapThreshold = 0.60

local function samePosition(a, b)
    local width = math.max(0, math.min(a.x + a.w, b.x + b.w) - math.max(a.x, b.x))
    local height = math.max(0, math.min(a.y + a.h, b.y + b.h) - math.max(a.y, b.y))
    -- The intersection must cover at least 60% of each window's area.
    local largerArea = math.max(a.w * a.h, b.w * b.h)
    return largerArea > 0 and width * height / largerArea >= overlapThreshold
end

-- Like hs.window.orderedWindows(), front to back, but only asks apps that own
-- an on-screen window. The stock version checks the kind of every running
-- process (~100, mostly menu bar and background agents), which is most of its cost.
local function orderedWindows()
    local onscreen = hs.window.list() -- front to back
    local byID, checkedPIDs = {}, {}
    for _, info in ipairs(onscreen) do
        local pid = info.kCGWindowOwnerPID
        if info.kCGWindowLayer == 0 and not checkedPIDs[pid] then
            checkedPIDs[pid] = true
            local app = hs.application.applicationForPID(pid)
            if app and app:kind() > 0 then
                for _, win in ipairs(app:visibleWindows()) do
                    local id = win:id()
                    if id then byID[id] = win end
                end
            end
        end
    end

    local ordered = {}
    for _, info in ipairs(onscreen) do
        local win = byID[info.kCGWindowNumber]
        if win then table.insert(ordered, win) end
    end
    return ordered
end

local function windowGroups()
    local windows = {}
    for stackIndex, win in ipairs(orderedWindows()) do
        if win:isStandard() and not win:isMinimized() then
            local id = win:id()
            if id then
                table.insert(windows, {
                    window = win, id = id, frame = win:frame(), stackIndex = stackIndex,
                })
            end
        end
    end

    -- Stable position ordering, independent of which window is in front.
    table.sort(windows, function(a, b)
        if a.frame.x ~= b.frame.x then return a.frame.x < b.frame.x end
        if a.frame.y ~= b.frame.y then return a.frame.y < b.frame.y end
        return a.id < b.id
    end)

    local groups = {}
    local assigned = {}
    for i, entry in ipairs(windows) do
        if not assigned[i] then
            local group = { entry }
            assigned[i] = true
            local memberIndex = 1
            -- Follow qualifying overlaps, including chains: if A overlaps B
            -- by at least 60% and B overlaps C by at least 60%, group all three.
            while memberIndex <= #group do
                local member = group[memberIndex]
                for j, candidate in ipairs(windows) do
                    if not assigned[j] and samePosition(member.frame, candidate.frame) then
                        assigned[j] = true
                        table.insert(group, candidate)
                    end
                end
                memberIndex = memberIndex + 1
            end
            table.insert(groups, group)
        end
    end

    -- Keep cycling order stable even if focusing changes the stacking order.
    for _, group in ipairs(groups) do
        table.sort(group, function(a, b) return a.id < b.id end)
    end
    return groups
end

-- The group member highest in the current stacking order.
local function frontmostEntry(group)
    local frontmost = group[1]
    for _, entry in ipairs(group) do
        if entry.stackIndex < frontmost.stackIndex then
            frontmost = entry
        end
    end
    return frontmost
end

-- Focus the next window in the group if it holds the focused window.
-- Keep the stable ID order so groups of three or more don't bounce between
-- just two windows. Returns false when focus is outside the group.
local function cycleGroup(group)
    local focused = hs.window.focusedWindow()
    local focusedID = focused and focused:id()
    for i, entry in ipairs(group) do
        if entry.id == focusedID then
            group[i % #group + 1].window:focus()
            return true
        end
    end
    return false
end

-- Ctrl + I cycles the overlapping windows in the focused window's group.
-- Bound everywhere, Ghostty included.
hs.hotkey.bind({"ctrl"}, "i", function()
    -- Rebuild each time so moving, opening, or closing windows is reflected.
    for _, group in ipairs(windowGroups()) do
        if cycleGroup(group) then return end
    end
end)

-- Ctrl+h/j/k/l focus the nearest window group in that direction.
-- Ghostty and Rex keep these keys so Neovim splits and tmux or Rex panes move
-- first; at their edge they hand off via `hs -c "navigateWindow('left')"`.
local terminalBundleIDs = { ["com.mitchellh.ghostty"] = true, ["com.superlogical.rex"] = true }
local directionKeys = { h = "left", j = "down", k = "up", l = "right" }

local function focusFrontmostWindow()
    for _, win in ipairs(orderedWindows()) do
        if win:isStandard() and not win:isMinimized() then
            win:focus()
            return
        end
    end
end

local function focusWindowInDirection(direction)
    local focused = hs.window.focusedWindow()
    -- Nothing to move from (e.g. the app's last window closed), so start at the top.
    if not focused then
        focusFrontmostWindow()
        return
    end
    local focusedID = focused:id()

    -- Only the frontmost window of each other group is a candidate, so
    -- windows stacked under the focused one are skipped (Ctrl+I cycles those).
    local candidates = {}
    for _, group in ipairs(windowGroups()) do
        local inGroup = false
        for _, entry in ipairs(group) do
            if entry.id == focusedID then inGroup = true end
        end
        if not inGroup then
            table.insert(candidates, frontmostEntry(group).window)
        end
    end

    local focusMethods = {
        left = focused.focusWindowWest, down = focused.focusWindowSouth,
        up = focused.focusWindowNorth, right = focused.focusWindowEast,
    }
    local focusMethod = focusMethods[direction]
    if focusMethod then focusMethod(focused, candidates) end
end

local directionHotkeys = {}
for key, direction in pairs(directionKeys) do
    table.insert(directionHotkeys, hs.hotkey.new({"ctrl"}, key, function()
        focusWindowInDirection(direction)
    end))
end

local function updateDirectionHotkeys(app)
    local inTerminal = app ~= nil and terminalBundleIDs[app:bundleID()] == true
    for _, hotkey in ipairs(directionHotkeys) do
        if inTerminal then hotkey:disable() else hotkey:enable() end
    end
end

-- Global so the watcher isn't garbage collected.
directionAppWatcher = hs.application.watcher.new(function(_, event, app)
    if event == hs.application.watcher.activated then
        updateDirectionHotkeys(app)
    end
end):start()
updateDirectionHotkeys(hs.application.frontmostApplication())

-- Alt+h/j/k/l snap the focused window to that edge; Alt+i centers it at full
-- height. Repeating a key cycles the size; another key or window starts over.
-- Alt+m maximizes without entering macOS full screen.
-- Alt+u swaps the window between its current and previous frames (undo/redo).
local snapSizes = { 1/2, 2/3, 1/3 }
local snapRects = {
    left = function(size) return { x = 0, y = 0, w = size, h = 1 } end,
    down = function(size) return { x = 0, y = 1 - size, w = 1, h = size } end,
    up = function(size) return { x = 0, y = 0, w = 1, h = size } end,
    right = function(size) return { x = 1 - size, y = 0, w = size, h = 1 } end,
    center = function(size) return { x = (1 - size) / 2, y = 0, w = size, h = 1 } end,
    maximized = function() return { x = 0, y = 0, w = 1, h = 1 } end,
}
local lastSnap = {}
local previousFrames = {} -- window ID -> frame before its last change here

local function snapWindow(position)
    local win = hs.window.focusedWindow()
    if not win or not win:isStandard() then return end

    local id, step = win:id(), 1
    if lastSnap.id == id and lastSnap.position == position then
        step = lastSnap.step % #snapSizes + 1
    end
    lastSnap = { id = id, position = position, step = step }
    local before = win:frame()
    -- true keeps the window on screen if its app enforces a minimum size;
    -- 0 skips the animation.
    win:move(snapRects[position](snapSizes[step]), nil, true, 0)
    -- A snap that changed nothing shouldn't replace the frame to go back to.
    if win:frame() ~= before then previousFrames[id] = before end
end

local function togglePreviousFrame()
    local win = hs.window.focusedWindow()
    local previous = win and previousFrames[win:id()]
    if not previous then return end
    previousFrames[win:id()] = win:frame()
    lastSnap = {}
    win:setFrame(previous, 0)
end

for key, direction in pairs(directionKeys) do
    hs.hotkey.bind({"alt"}, key, function() snapWindow(direction) end)
end
hs.hotkey.bind({"alt"}, "i", function() snapWindow("center") end)
hs.hotkey.bind({"alt"}, "m", function() snapWindow("maximized") end)
hs.hotkey.bind({"alt"}, "u", togglePreviousFrame)

-- Global entry point for the `hs` CLI, which talks to Hammerspoon over IPC
-- (faster than routing a hammerspoon:// URL through `open`).
require("hs.ipc")
navigateWindow = focusWindowInDirection
