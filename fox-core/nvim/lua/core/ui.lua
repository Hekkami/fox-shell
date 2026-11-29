return {
  {
    "folke/snacks.nvim",
    keys = {
      {
        "<leader>fb",
        function()
          Snacks.picker.buffers()
        end,
        desc = "Find Buffers",
      },
    },
    opts = {
      notifier = {},
      explorer = { enable = false },
      image = {},
      picker = {
        exclude = {
          ".git",
          "node_modules",
        },
        matcher = {
          fuzzy = true,
          smartcase = true,
          ignorecase = true,
          filename_bonus = true,
        },
        sources = {
          -- explorer = {
          --   matcher = {
          --     fuzzy = true, -- Enables fuzzy matching, so you can be a bit imprecise with your search terms
          --     smartcase = true, -- If your search term has uppercase letters, the search becomes case-sensitive
          --     ignorecase = true, -- Ignores case when searching, unless smartcase is triggered
          --     filename_bonus = true, -- Gives a higher priority to matches in filenames
          --     sort_empty = false, -- If no matches are found, it won't sort the results
          --   },
          -- },
        },
      },
      dashboard = {
        preset = {
          header = [[
 ███████████                                   ███                 
░░███░░░░░░█                                  ░░░                  
 ░███   █ ░   ██████  █████ █████ █████ █████ ████  █████████████  
 ░███████    ███░░███░░███ ░░███ ░░███ ░░███ ░░███ ░░███░░███░░███ 
 ░███░░░█   ░███ ░███ ░░░█████░   ░███  ░███  ░███  ░███ ░███ ░███ 
 ░███  ░    ░███ ░███  ███░░░███  ░░███ ███   ░███  ░███ ░███ ░███ 
 █████      ░░██████  █████ █████  ░░█████    █████ █████░███ █████
░░░░░        ░░░░░░  ░░░░░ ░░░░░    ░░░░░    ░░░░░ ░░░░░ ░░░ ░░░░░ 
                                                                   
]],
        },
      },
    },
  },
}
