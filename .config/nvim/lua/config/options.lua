local o = vim.opt

-- LINES --
o.number = true              -- line numbers
o.relativenumber = true      -- relative line numbers
o.numberwidth = 5            -- reserve space for four-digit line numbers
o.statuscolumn = "%=%l%s%C " -- show signs, folds, and line numbers
o.cursorline = true          -- highlight current line
o.wrap = false               -- disable word wrap
o.scrolloff = 10             -- keep 10 lines above/below cursor
o.sidescrolloff = 10         -- keep 10 lines to left/right of cursor

-- TABS & INDENTATION --
o.tabstop = 4        -- tab width
o.shiftwidth = 4     -- indent width
o.softtabstop = 4    -- soft tab stop not tabs on tab/backspace
o.expandtab = true   -- uses spaces instead of tabs
o.smartindent = true -- smart auto-indent

-- SEARCH --
o.ignorecase = true -- case insensitive search
o.smartcase = true  -- case sensitive if uppercase in string

-- EDITOR --
o.signcolumn = "yes"        -- always show a sign column
-- o.colorcolumn = "100"       -- show a column at position in chars
o.showmatch = true          -- highlights matching brackets
o.showmode = false          -- do not show to mode, instead have it in statusline
o.cmdheight = 0             -- hide the native command line
-- o.winbar = " "              -- add transparent space between the tabline and text
o.splitright = true         -- vertical splits go right
o.splitbelow = true         -- horizontal splits go below
o.foldmethod = "expr"       -- use expression for folding
o.foldexpr =                -- use treesitter for folding
    "v:lua.vim.treesitter.foldexpr()"
o.foldtext = ""             -- show folded lines with their own highlighting
o.foldlevel = 99            -- start with folds open
o.foldlevelstart = 99   -- start with folds open when opening files
o.foldcolumn = "1"      -- add a fold column to the gutter
o.fillchars =           -- hide "~" on empty lines and fold signs
    'eob: ,fold: ,foldopen: ,foldsep: ,foldinner: ,foldclose:'
o.viewoptions = { "cursor" }

-- HISTORY --
o.writebackup = false -- do not write to a backup file
o.swapfile = false    -- do not create a swapfile
o.undofile = true     -- do create an undo file

-- OTHER --
o.updatetime = 200            -- faster completion
o.timeoutlen = 300            -- ms to wait for the next key of a mapping (e.g. jk)
o.mouse = "a"                 -- enable mouse support
o.mousescroll = "ver:1,hor:1" -- scroll one line or column per mouse-wheel step
o.clipboard = "unnamedplus"   -- use system clipboard
o.termguicolors = true        -- enable 24-bit RGB colors
o.iskeyword:append("-")       -- include - in words
o.spellfile = vim.fn.stdpath("config") .. "/spell/en.utf-8.add"

-- Over SSH, use the local terminal's clipboard through OSC 52 (via tmux when inside it). Forced so a
-- clipboard tool on the server, like win32yank on WSL, doesn't send copies to the server's clipboard.
if vim.env.SSH_TTY then
    vim.g.clipboard = vim.env.TMUX and "tmux" or "osc52"
elseif vim.env.TERM_PROGRAM == "rex" and vim.fn.has("mac") == 1 then
    -- In Rex, a pane may be shown by a client on another machine (a Rex host), so also send copies
    -- through OSC 52: Rex puts them on the clipboard of the machine you are looking from. pbcopy keeps
    -- this Mac's clipboard in step, so `p` right after a yank pastes it either way.
    local osc52 = require("vim.ui.clipboard.osc52")
    local function copy(reg)
        local send = osc52.copy(reg)
        return function(lines, regtype)
            send(lines, regtype)
            vim.fn.system("pbcopy", table.concat(lines, "\n"))
        end
    end
    vim.g.clipboard = {
        name = "rex",
        copy = { ["+"] = copy("+"), ["*"] = copy("*") },
        paste = { ["+"] = "pbpaste", ["*"] = "pbpaste" },
    }
end
