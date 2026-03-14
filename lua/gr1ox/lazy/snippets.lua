return {
  {
    "L3MON4D3/LuaSnip",
    version = "v2.*", -- follow latest release
    build = "make install_jsregexp", -- optional, enables better regex in snippets
    dependencies = { "rafamadriz/friendly-snippets" },
    config = function()
      local ls = require("luasnip")

      -- Load friendly-snippets (VS Code style) – this is usually automatic via lazy.nvim dependency
      -- but to be explicit/safe, you can lazy-load them:
      require("luasnip.loaders.from_vscode").lazy_load()

      -- Extend main filetypes with their documentation variants (very useful!)
      -- These add things like /** */ style comments, docstrings, etc.
      ls.filetype_extend("python", { "pythondoc" })   -- docstrings
      ls.filetype_extend("java",   { "javadoc" })     -- JavaDoc comments
      ls.filetype_extend("cs",     { "csharpdoc" })   -- XML doc comments for C#
      -- SQL usually doesn't have a separate doc extension in friendly-snippets,
      -- so no extend needed (but SQL snippets still load for filetype "sql")

      -- Your original keymaps (unchanged, but added descriptions)
      vim.keymap.set({ "i" }, "<C-s>e", function() ls.expand() end, { silent = true, desc = "LuaSnip: Expand snippet" })
      vim.keymap.set({ "i", "s" }, "<C-s>;", function() ls.jump(1) end, { silent = true, desc = "LuaSnip: Jump forward" })
      vim.keymap.set({ "i", "s" }, "<C-s>,", function() ls.jump(-1) end, { silent = true, desc = "LuaSnip: Jump backward" })
      vim.keymap.set({ "i", "s" }, "<C-E>", function()
        if ls.choice_active() then
          ls.change_choice(1)
        end
      end, { silent = true, desc = "LuaSnip: Next choice node" })
    end,
  }
}
