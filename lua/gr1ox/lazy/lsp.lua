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
        "mfussenegger/nvim-jdtls",   -- required for full Java features
    },
    config = function()
        -- Conform setup (unchanged)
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
                "pyright",
                "jdtls",      -- Mason installs the Java LSP
                "omnisharp",
                "sqlls",
                "vtsls",
            },
            handlers = {
                -- Default handler (skip jdtls)
                function(server_name)
                    if server_name == "jdtls" then return end
                    require("lspconfig")[server_name].setup({
                        capabilities = capabilities,
                    })
                end,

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

                ["jdtls"] = function() end,   -- do nothing (handled manually below)

                ["omnisharp"] = function()
                    require("lspconfig").omnisharp.setup({
                        capabilities = capabilities,
                        settings = {
                            FormattingOptions = { OrganizeImports = true },
                            RoslynExtensionsOptions = {
                                EnableAnalyzersSupport = true,
                                EnableImportCompletion = true,
                            },
                            MsBuild = { LoadProjectsOnDemand = false },
                        },
                    })
                end,

                ["sqlls"] = function()
                    require("lspconfig").sqlls.setup({
                        capabilities = capabilities,
                    })
                end,
            },
        })

        -- ====================== JAVA (JDTLS) SETUP ======================
        local jdtls = require('jdtls')

        local root_markers = {
            'gradlew', 'mvnw', '.git',
            'pom.xml', 'build.gradle', 'build.gradle.kts',
            'settings.gradle', 'settings.gradle.kts'
        }

        -- Simple & reliable cmd using Mason's wrapper
        local cmd = { "jdtls" }   -- Mason makes this available via PATH

        local config = {
            cmd = cmd,
            root_dir = jdtls.setup.find_root(root_markers),
            capabilities = capabilities,
            single_file_support = true,   -- helps with basic projects

            settings = {
                java = {
                    eclipse = { downloadSources = true },
                    configuration = { updateBuildConfiguration = 'interactive' },
                    maven = { downloadSources = true },
                    implementationsCodeLens = { enabled = true },
                    referencesCodeLens = { enabled = true },
                    references = { includeDecompiledSources = true },
                    format = { enabled = true },
                }
            },

            on_attach = function(client, bufnr)
                -- Optional: add Java-specific keymaps here later
                vim.notify("JDTLS attached", vim.log.levels.INFO)
            end,
        }

        -- Start JDTLS automatically on Java files
        vim.api.nvim_create_autocmd('FileType', {
            pattern = 'java',
            callback = function()
                jdtls.start_or_attach(config)
            end,
        })

        -- ====================== CMP SETUP (unchanged) ======================
        local cmp_select = { behavior = cmp.SelectBehavior.Select }
        cmp.setup({
            snippet = {
                expand = function(args)
                    require("luasnip").lsp_expand(args.body)
                end,
            },
            mapping = cmp.mapping.preset.insert({
                ["<C-p>"] = cmp.mapping.select_prev_item(cmp_select),
                ["<C-n>"] = cmp.mapping.select_next_item(cmp_select),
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
            update_in_insert = true,  -- uncomment if you want live diagnostics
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
