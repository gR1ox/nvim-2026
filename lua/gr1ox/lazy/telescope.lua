return {
    "nvim-telescope/telescope.nvim",
    branch = "master",  -- ← add this (or just remove tag= entirely)
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
        require('telescope').setup({})
    end,

    config = function()
        -- Setup Telescope with default options
        -- You can customize pickers, layout, mappings, etc. here later
        require('telescope').setup({
            -- defaults = { ... }  -- example place for global settings
            -- pickers = { ... }   -- per-picker overrides
        })

        -- Shorthand for Telescope's built-in pickers (makes code cleaner)
        local builtin = require('telescope.builtin')

        -- ──────────────────────────────────────────────────────────────
        -- File / Project Navigation
        -- ──────────────────────────────────────────────────────────────

        -- Find files anywhere in the current working directory (respects .gitignore)
        vim.keymap.set('n', '<leader>ff', builtin.find_files, {
            desc = "Telescope: Find files (project-wide)",
        })

        -- Find files that are tracked in Git (faster + ignores untracked files)
        -- Very common "fuzzy finder for current repo" mapping
        vim.keymap.set('n', '<C-p>', builtin.git_files, {
            desc = "Telescope: Find git-tracked files",
        })

        -- ──────────────────────────────────────────────────────────────
        -- Live Grep / Search
        -- ──────────────────────────────────────────────────────────────

        -- Grep for the word under the cursor (normal word boundaries)
        vim.keymap.set('n', '<leader>fc', function()
            local word = vim.fn.expand("<cword>")
            builtin.grep_string({ search = word })
        end, {
                desc = "Telescope: Grep string under cursor (word)",
            })

        -- Prompt for a search term, then grep across project
        -- Classic "search everywhere" keybind
        vim.keymap.set('n', '<leader>fw', function()
            builtin.grep_string({ search = vim.fn.input("Grep > ") })
        end, {
                desc = "Telescope: Live grep (prompt for search term)",
            })

        -- ──────────────────────────────────────────────────────────────
        -- Help & Documentation
        -- ──────────────────────────────────────────────────────────────

        -- Browse Neovim help tags (very powerful for learning vim/neovim)
        vim.keymap.set('n', '<leader>vh', builtin.help_tags, {
            desc = "Telescope: Search Neovim help tags",
        })

        -- Tip: You can add more builtin pickers later, examples:
        -- builtin.buffers        → list open buffers
        -- builtin.oldfiles       → recent files
        -- builtin.keymaps        → search your own keymaps
        -- builtin.colorscheme    → preview & switch themes
        -- builtin.lsp_references → jump to references (if LSP attached)
    end,
}
