return {
    "neovim/nvim-lspconfig",
    dependencies = {
        "stevearc/conform.nvim",
        "williamboman/mason.nvim",
        "williamboman/mason-lspconfig.nvim",
        "hrsh7th/cmp-nvim-lsp",
        "hrsh7th/cmp-buffer",
        "hrsh7th/cmp-path",
        "hrsh7th/cmp-cmdline",
        "hrsh7th/nvim-cmp",
        "L3MON4D3/LuaSnip",
        "saadparwaiz1/cmp_luasnip",
        "j-hui/fidget.nvim",
    },
    config = function()
        -- Conform setup (empty for now — add formatters later if needed)
        require("conform").setup({
            formatters_by_ft = {},
        })

        local cmp = require("cmp")
        local cmp_lsp = require("cmp_nvim_lsp")

        local capabilities = vim.tbl_deep_extend(
            "force",
            {},
            vim.lsp.protocol.make_client_capabilities(),
            cmp_lsp.default_capabilities()
        )

        require("fidget").setup({})
        require("mason").setup()

        require("mason-lspconfig").setup({
            ensure_installed = {
                "pyright",       -- Python
                "jdtls",         -- Java
                "omnisharp",     -- C# (very reliable; alternative: "csharp_ls")
                "sqlls",         -- SQL
            },

            handlers = {
                -- Default handler for all servers
                function(server_name)
                    require("lspconfig")[server_name].setup({
                        capabilities = capabilities,
                    })
                end,

                -- Optional: minimal customizations per server (add more if you want)
                ["pyright"] = function()
                    require("lspconfig").pyright.setup({
                        capabilities = capabilities,
                        settings = {
                            python = {
                                analysis = {
                                    autoSearchPaths = true,
                                    useLibraryCodeForTypes = true,
                                    diagnosticMode = "workspace",
                                },
                            },
                        },
                    })
                end,

                ["jdtls"] = function()
                    -- jdtls often needs extra setup (nvim-jdtls plugin is recommended for full power)
                    -- Here we do basic lspconfig setup; consider adding mfussenegger/nvim-jdtls later
                    require("lspconfig").jdtls.setup({
                        capabilities = capabilities,
                    })
                end,
                ["omnisharp"] = function()
                    require("lspconfig").omnisharp.setup({
                        capabilities = capabilities,
                        settings = {
                            FormattingOptions = {
                                OrganizeImports = true,
                            },
                            RoslynExtensionsOptions = {
                                EnableAnalyzersSupport = true,
                                EnableImportCompletion = true,
                            },
                            MsBuild = {
                                LoadProjectsOnDemand = false,  -- this is the real setting name in many docs
                            },
                        },
                    })
                end,

                -- SQL usually needs no extra config
                ["sqlls"] = function()
                    require("lspconfig").sqlls.setup({
                        capabilities = capabilities,
                        -- filetypes = { "sql", "mysql", "plsql" }, -- optional
                    })
                end,
            },
        })

        -- Your cmp setup (unchanged)
        local cmp_select = { behavior = cmp.SelectBehavior.Select }
        cmp.setup({
            snippet = {
                expand = function(args)
                    require("luasnip").lsp_expand(args.body)
                end,
            },
            -- Keybinds for LSP (autocomplete Keybinds)
            mapping = cmp.mapping.preset.insert({
                ["<C-n>"] = cmp.mapping.select_prev_item(cmp_select),
                ["<C-p>"] = cmp.mapping.select_next_item(cmp_select),
                ["<C-y>"] = cmp.mapping.confirm({ select = true }),
                ["<Enter>"] = cmp.mapping.confirm({ select = true }),
                ["<C-Space>"] = cmp.mapping.complete(),
            }),
            sources = cmp.config.sources({
                { name = "copilot", group_index = 2 },
                { name = "nvim_lsp" },
                { name = "luasnip" },
            }, {
                { name = "buffer" },
            }),
        })

        vim.diagnostic.config({
            -- update_in_insert = true,  -- uncomment if you want live diagnostics
            float = {
                focusable = false,
                style = "minimal",
                border = "rounded",
                source = "always",
                header = "",
                prefix = "",
            },
        })
    end,
}
