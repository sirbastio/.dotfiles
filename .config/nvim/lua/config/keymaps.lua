local set = vim.keymap.set

-- === LEADER KEY ===  --
vim.g.mapleader = " "
vim.g.maplocalleader = " "

-- === UTIL === --
set("i", "jk", "<ESC>", { desc = "Exit insert mode" })
set("i", "kj", "<ESC>", { desc = "Exit insert mode" })
set("n", "<leader>w", "<cmd>w<CR>", { desc = "[w]rite file" })
set("n", "<leader>bd", function()
    vim.cmd("confirm BufferClose")
    if vim.api.nvim_buf_get_name(0) == "" and vim.bo.buftype == "" then
        Snacks.dashboard({ buf = 0, win = 0 })
    end
end, { desc = "[b]uffer [d]elete" })
set("n", "<leader>q", "<cmd>confirm quit<CR>", { desc = "[q]uit window" })
set("n", "<leader>K", "<cmd>Man<CR>", {desc = "Open manual page under cursor"})

-- === KEEP CURSOR CENTERED === --
set("n", "J", "mzJ`z", { desc = "[J]oin lines (keep cursor position)" })
set("n", "<C-d>", "<C-d>zz", { desc = "Scroll [d]own (centered)" })
set("n", "<C-u>", "<C-u>zz", { desc = "Scroll [u]p (centered)" })
set("n", "n", "nzzzv", { desc = "[n]ext search result (centered)" })
set("n", "N", "Nzzzv", { desc = "Previous search result (centered)" })

-- === MOVE LINES === --
set("x", "J", "<Esc><cmd>silent! '<,'>m '>+1 | silent! normal! gv=gv<CR>", { desc = "Move selected lines down" })
set("x", "K", "<Esc><cmd>silent! '<,'>m '<-2 | silent! normal! gv=gv<CR>", { desc = "Move selected lines up" })
set("n", "<S-Tab>", "<<", { desc = "Outdent current line" })
set("i", "<S-Tab>", "<C-d>", { desc = "Outdent current line" })
set("n", "<Tab>", ">>", { desc = "Indent current line" })
set("x", "<S-Tab>", "<gv", { desc = "Outdent selected lines" })
set("x", "<Tab>", ">gv", { desc = "Indent selected lines" })

-- === SEARCH === --
set("n", "<Esc>", function()
    vim.cmd.nohlsearch()
    -- Neovim clears multiple cursors with Ctrl+L, which is used for navigation below
    vim.api.nvim_buf_clear_namespace(0, vim.api.nvim_create_namespace("nvim.multicursor"), 0, -1)
end, { desc = "[c]lear search highlights and extra cursors" })

-- === SPELLING === --
set("n", "zg", function()
    vim.cmd("normal! zg")
    require("lint").try_lint("cspell")
end, { desc = "Add word to the spellfile and recheck spelling" })

-- === COPY & PASTE === --
set("x", "<leader>p", '"_dP', { desc = "[p]aste without yanking" })
set({ "n", "v" }, "<leader>d", '"_d', { desc = "[d]elete without yanking" })
set("n", "x", '"_x', { desc = "delete char without yanking"})

-- === SPLITS === --
set("n", "<leader>s", "<cmd>vsplit<CR>", { desc = "Split window vertically" })
set("n", "<leader>S", "<cmd>split<CR>", { desc = "Split window horizontally" })

-- === NAVIGATION === --
-- Ctrl+h/j/k/l: Neovim split -> tmux or Rex pane -> macOS window (via Hammerspoon).
for key, direction in pairs({ h = "left", j = "down", k = "up", l = "right" }) do
    set("n", "<C-" .. key .. ">", function()
        local win = vim.api.nvim_get_current_win()
        vim.cmd.wincmd(key)
        if vim.api.nvim_get_current_win() ~= win then
            return
        end
        if vim.env.TMUX then
            vim.system({ vim.fn.expand("~/.config/tmux/navigate.sh"), direction })
        -- Rex sets REX_BLOCK in every pane; REX_SESSION is only set by hand.
        elseif vim.env.REX_BLOCK or vim.env.REX_SESSION then
            vim.system({ "rex", "do", "navigate", "direction=" .. direction })
        else
            vim.system({ "hs", "-q", "-c", "navigateWindow('" .. direction .. "')" })
        end
    end, { desc = "Move to " .. direction .. " split, pane, or window" })
end
