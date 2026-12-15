-- plugins/telescope.lua:
return {
  "nvim-telescope/telescope.nvim",
  dependencies = {
    "nvim-lua/plenary.nvim",
    -- C port of fzf's matching algorithm: faster sorting, plus fzf query syntax
    -- (`^src !test .lua$`) in the pickers that use a sorter. `live_grep` is
    -- unaffected -- it filters with ripgrep and uses no sorter.
    { "nvim-telescope/telescope-fzf-native.nvim", build = "make" },
  },
  opts = {
    defaults = { file_ignore_patterns = { ".git/.*", "target", ".mvn", ".env/.*", "yarn.lock" } },
    extensions = {
      fzf = {
        fuzzy = true,
        override_generic_sorter = true,
        override_file_sorter = true,
        case_mode = "smart_case",
      },
    },
  },
  config = function(_, opts)
    require("telescope").setup(opts)
    -- pcall: without the compiled lib, fall back to the lua sorter instead of erroring
    pcall(require("telescope").load_extension, "fzf")
    -- the grep preview marks the matched line with this; the theme's color is almost invisible
    vim.api.nvim_set_hl(0, "TelescopePreviewLine", { link = "Visual" })
  end,
  keys = {
    { "<leader>f", "<cmd>lua require('telescope.builtin').find_files({hidden = true})<cr>", desc = "Find files" },
    { "<leader>F", "<cmd>Telescope live_grep<cr>", desc = "Find text" },
    {
      "<leader>b",
      "<cmd>Telescope buffers sort_mru=true sort_lastused=true initial_mode=normal<cr>",
      desc = "Find buffers",
    },
  },
}
