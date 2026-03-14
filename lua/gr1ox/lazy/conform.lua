return {
    "stevearc/conform.nvim",
    opts = {},
    config = function()
        require("conform").setup({
            format_on_save = {
                timeout_ms = 5000,
                lsp_format = "fallback",
            },

            formatters_by_ft = {
                python    = { "isort", "black" },     -- most popular & recommended combo
                java      = { "google-java-format" }, -- very common / Google style
                cs        = { "csharpier" },          -- modern, fast, opinionated C# formatter
                -- cs     = { "csharpier", "semgrep" },  -- alternative if you also want extra rules
            },

            formatters = {
                -- Optional: you can customize any of them here if needed
                ["google-java-format"] = {
                    prepend_args = { "--aosp" },  -- or remove for Google style, add --aosp for Android style
                },
                csharpier = {
                    -- prepend_args = { "--fast" },   -- optional: faster but skips some checks
                },
            },
        })

        vim.keymap.set("n", "<leader>f", function()
            require("conform").format({ bufnr = 0 })
        end, { desc = "Format current buffer (conform)" })
    end,
}
