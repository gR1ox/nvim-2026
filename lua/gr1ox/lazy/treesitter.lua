return {
    {
        "nvim-treesitter/nvim-treesitter",
        dependencies = {
            "nvim-treesitter/nvim-treesitter-textobjects",
        },
        branch = "master",
        config = function()
            require("nvim-treesitter.configs").setup({
                -- Only ensure parsers for the languages you actually use
                ensure_installed = {
                    "vimdoc",       -- essential for :help
                    "query",        -- essential for treesitter playground / query editing
                    "python",       -- Python syntax, highlighting, textobjects, etc.
                    "java",         -- Java syntax, highlighting, etc.
                    "c_sharp",      -- C# (official parser name)
                    "lua",
                    "comment",
                },

                -- Install parsers synchronously (only applied to `ensure_installed`)
                sync_install = false,

                -- Automatically install missing parsers when entering buffer
                -- (very convenient; requires tree-sitter CLI installed via system package manager or Mason)
                auto_install = true,

                indent = {
                    enable = true,
                },

                highlight = {
                    -- `false` will disable the whole extension
                    enable = true,

                    -- Disable on very large files for performance
                    disable = function(lang, buf)
                        if lang == "html" then
                            print("disabled")
                            return true
                        end

                        local max_filesize = 100 * 1024 -- 100 KB
                        local ok, stats = pcall(vim.loop.fs_stat, vim.api.nvim_buf_get_name(buf))
                        if ok and stats and stats.size > max_filesize then
                            vim.notify(
                                "File larger than 100KB → treesitter disabled for performance",
                                vim.log.levels.WARN,
                                { title = "Treesitter" }
                            )
                            return true
                        end
                    end,

                    -- Run both :h syntax and treesitter highlighting (useful for markdown, etc.)
                    -- Can also be a list of languages
                    additional_vim_regex_highlighting = { "markdown" },
                },
            })

            -- Optional: custom parser for templ (keep if needed, remove otherwise)
            local treesitter_parser_config = require("nvim-treesitter.parsers").get_parser_configs()
            treesitter_parser_config.templ = {
                install_info = {
                    url = "https://github.com/vrischmann/tree-sitter-templ.git",
                    files = { "src/parser.c", "src/scanner.c" },
                    branch = "master",
                },
            }
            vim.treesitter.language.register("templ", "templ")
        end,
    },

    {
        "nvim-treesitter/nvim-treesitter-context",
        after = "nvim-treesitter",  -- ensure treesitter loads first
        config = function()
            require("treesitter-context").setup({
                enable = true,              -- Enable this plugin (Can be toggled later via commands)
                multiwindow = false,        -- Enable multiwindow support (usually false is fine)
                max_lines = 0,              -- How many lines the context window should span (0 = no limit)
                min_window_height = 0,      -- Minimum editor window height to enable context (0 = no limit)
                line_numbers = true,        -- Show line numbers in context window
                multiline_threshold = 20,   -- Max lines to show for a single context
                trim_scope = "outer",       -- Which context lines to discard if max_lines exceeded ('inner' or 'outer')
                mode = "cursor",            -- Line used to calculate context ('cursor' or 'topline')
                -- Separator between context and content (single char, e.g. '-')
                -- If set, context only shows when ≥2 lines above cursorline
                separator = nil,
                zindex = 20,                -- Z-index of the context window
                on_attach = nil,            -- (fun(buf: integer): boolean) return false to disable attaching
            })
        end,
    },
}
