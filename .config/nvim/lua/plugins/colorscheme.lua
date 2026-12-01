return {
    {
        "projekt0n/github-nvim-theme",
        name = "github-theme",
        lazy = false,
        priority = 1000,
        config = function()
            local spec = require("github-theme.spec").load("github_dark_default")
            local Color = require("github-theme.lib.color")

            -- fade a color 35% of the way toward the editor background
            local function mute(hex)
                return Color.from_hex(hex):blend(Color.from_hex(spec.bg1), 0.35):to_css()
            end

            local colors = {
                text = spec.fg1,
                text_muted = spec.fg2,
                accent = spec.palette.accent.fg,
                cursor = spec.palette.accent.fg,
                cursor_line = spec.bg2,

                bg_float = spec.bg0,
                bg_editor = spec.bg1,
                bg_transparent = "NONE",
                border = spec.palette.border.default,
                border_muted = spec.palette.border.muted,

                neutral = spec.palette.neutral.muted,
                blue = spec.palette.blue.base,
                blue_bright = spec.palette.blue.bright,
                green = spec.palette.green.base,
                green_bright = spec.palette.green.bright,
                yellow = spec.palette.yellow.base,
                yellow_bright = spec.palette.yellow.bright,
                red = spec.palette.red.base,
                red_bright = spec.palette.red.bright,
                purple = spec.palette.magenta.base,
                purple_bright = spec.palette.magenta.bright,
                pink = spec.palette.pink.base,
                pink_bright = spec.palette.pink.bright,
                cyan = spec.palette.cyan.base,
                cyan_bright = spec.palette.cyan.bright,
                orange = spec.palette.orange,

                success = spec.palette.green.base,
                attention = spec.palette.yellow.base,
                severe = spec.palette.severe.fg,
                danger = spec.palette.danger.fg,

                diff_add = spec.diff.add,
                diff_delete = spec.diff.delete,

                git_add = mute(spec.palette.success.emphasis),
                git_change = mute(spec.palette.attention.emphasis),
                git_delete = mute(spec.palette.danger.emphasis),
            }

            vim.g.github_dark_default_colors = colors

            local function github_dark_default_groups()
                local function neovim_groups()
                    local spell_underline = { sp = colors.text_muted, style = "underdotted" }

                    return {
                        CursorLine = { bg = colors.cursor_line },
                        TabLineFill = { bg = colors.bg_transparent },
                        NormalFloat = { bg = colors.bg_float },
                        FloatBorder = { fg = colors.border, bg = colors.bg_float },
                        BlinkCmpSignatureHelpBorder = { link = "FloatBorder" },
                        DiagnosticUnderlineInfo = spell_underline,
                        SpellBad = spell_underline,
                        SpellCap = spell_underline,
                        SpellLocal = spell_underline,
                        SpellRare = spell_underline,
                    }
                end

                local function barbar_groups()
                    local statuses = {
                        Current = { bg = colors.bg_float, fg = colors.text },
                        Inactive = { bg = colors.bg_float, fg = colors.text_muted },
                        Visible = { bg = colors.bg_float, fg = colors.text_muted },
                    }

                    local groups = {
                        BufferTabpageFill = { bg = colors.bg_transparent },
                    }

                    for status, highlight in pairs(statuses) do
                        local prefix = "Buffer" .. status

                        groups[prefix] = highlight
                        groups[prefix .. "Mod"] = { bg = highlight.bg, fg = colors.attention }
                        groups[prefix .. "Target"] = { bg = highlight.bg, fg = colors.danger }
                    end

                    return groups
                end

                local function minifiles_groups()
                    return {
                        MiniFilesTitle = { bg = colors.bg_float, fg = colors.blue },
                        MiniFilesTitleFocused = { bg = colors.bg_float, fg = colors.blue },
                    }
                end

                local function gitsigns_groups()
                    return {
                        -- muted signs; the scrollbar's git marks take their color from these too
                        GitSignsAdd = { fg = colors.git_add },
                        GitSignsChange = { fg = colors.git_change },
                        GitSignsDelete = { fg = colors.git_delete },
                        GitSignsAddPreview = { bg = colors.diff_add },
                        GitSignsDeletePreview = { bg = colors.diff_delete },
                        GitSignsDeleteVirtLn = { bg = colors.diff_delete },
                        -- changed words as delta (and so lazygit) shows them: a deeper red or green, no
                        -- foreground so the syntax colors show through. see minus/plus-emph-style in git/config
                        GitSignsDeleteInline = { bg = "#5f2022" },
                        GitSignsDeleteVirtLnInline = { bg = "#5f2022" },
                        GitSignsAddInline = { bg = "#164023" },
                        GitSignsChangeInline = { bg = "#164023" },
                    }
                end

                local function neogit_groups()
                    return {
                        -- unchanged diff lines keep the editor background; the cursor line stays as usual
                        -- (linked rather than bg = NONE, which Neogit treats as unset and overrides)
                        NeogitDiffContext = { link = "Normal" },
                        NeogitDiffContextHighlight = { link = "Normal" },
                        NeogitDiffContextCursor = { bg = colors.cursor_line },
                        -- hunk headers styled like GitHub's: muted text on a faint blue bar
                        NeogitHunkHeader = { fg = colors.text_muted, bg = "#111d2e" },
                        NeogitHunkHeaderHighlight = { fg = colors.text_muted, bg = "#111d2e" },
                        NeogitHunkHeaderCursor = { fg = colors.text, bg = "#17335a" },
                    }
                end

                local function snacks_groups()
                    local groups = {
                        SnacksNotifierHistory = { bg = colors.bg_float, fg = colors.text },
                        SnacksNotifierMinimal = { bg = colors.bg_float, fg = colors.text },
                        SnacksTitle = { bg = colors.bg_editor, fg = colors.blue },
                        SnacksPicker = { bg = colors.bg_editor },
                        SnacksPickerBorder = { bg = colors.bg_editor, fg = colors.border_muted },
                        SnacksPickerPreviewTitle = { bg = colors.bg_editor, fg = colors.blue },
                        SnacksIndent = { fg = colors.border_muted },
                        SnacksIndentScope = { fg = colors.neutral },
                    }

                    local levels = {
                        Trace = colors.text_muted,
                        Debug = colors.text_muted,
                        Info = colors.accent,
                        Warn = colors.attention,
                        Error = colors.danger,
                    }

                    for level, level_fg in pairs(levels) do
                        groups["SnacksNotifier" .. level] = { bg = colors.bg_float, fg = colors.text }
                        groups["SnacksNotifierIcon" .. level] = { bg = colors.bg_float, fg = level_fg }
                        groups["SnacksNotifierBorder" .. level] = { bg = colors.bg_float, fg = level_fg }
                        groups["SnacksNotifierTitle" .. level] = { bg = colors.bg_float, fg = level_fg }
                        groups["SnacksNotifierFooter" .. level] = { bg = colors.bg_float, fg = level_fg }
                    end

                    return groups
                end

                local function noice_groups()
                    return {
                        NoiceCmdlinePopup = { bg = colors.bg_float, fg = colors.text },
                        NoiceCmdlinePopupBorder = { bg = colors.bg_float, fg = colors.blue },
                        NoiceCmdlinePopupBorderCmdline = { bg = colors.bg_float, fg = colors.border },
                        NoiceCmdlinePopupTitle = { bg = colors.bg_float, fg = colors.blue },
                        NoiceCmdlinePopupTitleCmdline = { bg = colors.bg_float, fg = colors.blue },
                    }
                end

                local function treesitter_context_groups()
                    return {
                        TreesitterContext = { fg = colors.text, bg = colors.bg_transparent },
                        TreesitterContextBottom = { sp = colors.neutral, style = "underline" },
                        TreesitterContextLineNumberBottom = { sp = colors.neutral, style = "underline" },
                    }
                end

                local function render_markdown_groups()
                    return {
                        -- a terminal can't size headings: h1 is blue, h2 light blue and the rest white. h1 and
                        -- h2 get a rule under them and h3 is underlined
                        ["@markup.heading.1.markdown"] = { fg = colors.blue, style = "bold" },
                        ["@markup.heading.2.markdown"] = { fg = colors.blue_bright, style = "bold" },
                        ["@markup.heading.3.markdown"] = { fg = colors.text, style = "bold,underline" },
                        ["@markup.heading.4.markdown"] = { fg = colors.text, style = "bold" },
                        ["@markup.heading.5.markdown"] = { fg = colors.text, style = "bold" },
                        ["@markup.heading.6.markdown"] = { fg = colors.text, style = "bold" },
                        -- table header cells, bold body text as on GitHub instead of the heading blue
                        ["@markup.heading.markdown"] = { fg = colors.text, style = "bold" },
                        -- quoted text reads as body text; the bar is what marks it
                        ["@markup.quote.markdown"] = { fg = colors.text },
                        -- upright code, with inline code in light blue
                        ["@markup.raw.markdown_inline"] = { fg = colors.blue_bright, style = "NONE" },
                        ["@markup.raw.block.markdown"] = { fg = colors.text },
                        ["@markup.link.label.markdown_inline"] = { fg = colors.accent, style = "underline" },
                        ["@markup.strong.markdown_inline"] = { fg = colors.purple, style = "bold" },
                        -- bare URLs and autolinks, matching the label of a [text](url) link
                        ["@markup.link.url.markdown_inline"] = { fg = colors.accent, style = "underline" },
                        -- the raw list marker on the cursor line, matching the rendered bullet
                        ["@markup.list.markdown"] = { fg = colors.orange },

                        RenderMarkdownHeadingRule = { fg = colors.border_muted },
                        -- explicit code backgrounds, since the editor background is transparent. darker
                        -- than the editor, the same shade as floating windows
                        RenderMarkdownCode = { bg = colors.bg_float },
                        RenderMarkdownCodeInfo = { fg = colors.text_muted, bg = colors.bg_float },
                        RenderMarkdownCodeInline = { bg = colors.bg_float },
                        RenderMarkdownBullet = { fg = colors.orange },
                        RenderMarkdownDash = { fg = colors.neutral },
                        RenderMarkdownQuote = { fg = colors.blue_bright },
                        RenderMarkdownTableHead = { fg = colors.neutral },
                        RenderMarkdownTableRow = { fg = colors.neutral },
                        RenderMarkdownUnchecked = { fg = colors.text_muted },
                        RenderMarkdownChecked = { fg = colors.accent },
                        RenderMarkdownTodo = { fg = colors.attention },
                        -- callouts in GitHub's colors
                        RenderMarkdownInfo = { fg = colors.accent },
                        RenderMarkdownSuccess = { fg = colors.success },
                        RenderMarkdownHint = { fg = colors.purple },
                        RenderMarkdownWarn = { fg = colors.attention },
                        RenderMarkdownError = { fg = colors.danger },
                    }
                end

                local function rainbow_delimiters_groups()
                    return {
                        RainbowDelimiterRed = { fg = colors.red_bright },
                        RainbowDelimiterYellow = { fg = colors.yellow_bright },
                        RainbowDelimiterBlue = { fg = colors.blue_bright },
                        RainbowDelimiterGreen = { fg = colors.green_bright },
                        RainbowDelimiterPink = { fg = colors.pink_bright },
                        RainbowDelimiterPurple = { fg = colors.purple_bright },
                    }
                end

                return vim.tbl_extend(
                    "force",
                    neovim_groups(),
                    barbar_groups(),
                    minifiles_groups(),
                    gitsigns_groups(),
                    neogit_groups(),
                    snacks_groups(),
                    noice_groups(),
                    treesitter_context_groups(),
                    render_markdown_groups(),
                    rainbow_delimiters_groups()
                )
            end

            require("github-theme").setup({
                options = { transparent = true },
                groups = { github_dark_default = github_dark_default_groups() },
            })
            vim.cmd.colorscheme("github_dark_default")
        end,
    },
}
