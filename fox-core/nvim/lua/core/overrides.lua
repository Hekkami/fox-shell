return {
  {
    "nvim-treesitter/nvim-treesitter",
    opts = {
      ensure_installed = {
        "astro",
        "vue",
        "svelte",
        "html",
        "css",
        "scss",
        "javascript",
        "typescript",
        "tsx",
        "json",
        "jsonc",
        "yaml",
        "toml",

        "go",
        "gomod",
        "gosum",
        "rust",
        "python",
        "sql",
        "prisma",
        "dockerfile",
        "dart",
        "graphql",

        "lua",
        "luadoc",
        "luap",
        "bash",
        "markdown",
        "markdown_inline",
        "query",
        "regex",
        "vim",
        "vimdoc",
        "diff",
        "gitignore",
        "http",
        "make",
        "qmljs",
      },
    },
    {

      "folke/snacks.nvim",

      opts = {

        explorer = { enabled = false },
      },
      keys = {
        { "<leader>fe", false },
        { "<leader>fE", false },
        { "<leader>E", false },
        { "<leader>e", false },
      },
    },
  },

  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        qmlls = {
          cmd = { "qmlls6" },
          filetypes = { "qml", "qmljs" },
        },
      },
    },
  },
}
