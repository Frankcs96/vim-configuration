return {
  -- Main LSP Configuration
  --
  -- nvim-lspconfig no longer needs `require("lspconfig")[name].setup{}` (that
  -- entrypoint is deprecated). It ships one config per server in its `lsp/`
  -- directory and `vim.lsp.config` picks those up automatically; we only
  -- register our own overrides and let mason enable what it has installed.
  "neovim/nvim-lspconfig",
  event = { "BufReadPre", "BufNewFile" },
  dependencies = {
    -- Automatically install LSPs and related tools to stdpath for Neovim
    {
      "williamboman/mason.nvim",
      config = true, -- runs mason.setup(); calling it again in `config` is redundant
      event = { "BufReadPre", "BufNewFile" },
    },
    "williamboman/mason-lspconfig.nvim",
    "WhoIsSethDaniel/mason-tool-installer.nvim",
    { "j-hui/fidget.nvim", opts = {} },
    "hrsh7th/cmp-nvim-lsp",
  },
  init = function()
    vim.diagnostic.config({
      signs = true,
      underline = true,
      virtual_text = false,
      virtual_lines = false,
      update_in_insert = true,
      float = {
        -- UI.
        border = "rounded",
        focusable = true,
      },
    })
  end,
  config = function()
    vim.api.nvim_create_autocmd("LspAttach", {
      group = vim.api.nvim_create_augroup("lsp-attach", { clear = true }),
      callback = function(event)
        local map = function(keys, func, desc, mode)
          mode = mode or "n"
          vim.keymap.set(mode, keys, func, { buffer = event.buf, desc = "LSP: " .. desc })
        end

        map("gd", require("telescope.builtin").lsp_definitions, "[G]oto [D]efinition")
        map("gr", require("telescope.builtin").lsp_references, "[G]oto [R]eferences")
        map("gi", require("telescope.builtin").lsp_implementations, "[G]oto [I]mplementation")
        map("<leader>D", require("telescope.builtin").lsp_type_definitions, "Type [D]efinition")
        map("<leader>rn", vim.lsp.buf.rename, "[R]e[n]ame")
        map("<leader>la", vim.lsp.buf.code_action, "[C]ode [A]ction", { "n", "x" })
        map("gD", vim.lsp.buf.declaration, "[G]oto [D]eclaration")
        map("K", function()
          vim.lsp.buf.hover({ border = "rounded" })
        end, "Hover Documentation")
      end,
    })

    -- Completion capabilities for every server. `vim.lsp.config` deep-merges
    -- these over `vim.lsp.protocol.make_client_capabilities()`, so the manual
    -- merge the old `setup()` path required is no longer needed.
    vim.lsp.config("*", {
      capabilities = require("cmp_nvim_lsp").default_capabilities(),
    })

    local servers = {
      ts_ls = {},
      lua_ls = {
        -- cmd = {...},
        -- filetypes = { ...},
        settings = {
          Lua = {
            completion = {
              callSnippet = "Replace",
            },
            diagnostics = { disable = { "missing-fields" } },
          },
        },
      },
    }

    -- mason-lspconfig 2.x removed the `handlers` callback that used to carry
    -- per-server setup (and was where capabilities got attached). Register the
    -- configs directly instead.
    for name, server in pairs(servers) do
      vim.lsp.config(name, server)
    end

    local ensure_installed = vim.tbl_keys(servers)
    vim.list_extend(ensure_installed, {
      "stylua", -- Used to format Lua code
      "prettierd",
      "eslint_d",
    })
    require("mason-tool-installer").setup({ ensure_installed = ensure_installed })

    -- Server names (not tools) go to mason-lspconfig: `automatic_enable`
    -- defaults to true and calls `vim.lsp.enable()` for installed servers.
    require("mason-lspconfig").setup({ ensure_installed = vim.tbl_keys(servers) })
  end,
}
