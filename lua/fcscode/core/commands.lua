local function format_list(items)
  return #items > 0 and table.concat(items, ", ") or "-"
end

vim.api.nvim_create_user_command("BufferInfo", function()
  local buf = vim.api.nvim_get_current_buf()
  local ft = vim.bo[buf].filetype

  local clients = vim.tbl_map(function(client)
    return client.name
  end, vim.lsp.get_clients({ bufnr = buf }))

  local formatters = {}
  local conform_ok, conform = pcall(require, "conform")
  if conform_ok then
    local to_run, uses_lsp = conform.list_formatters_to_run(buf)
    formatters = vim.tbl_map(function(formatter)
      return formatter.name .. (formatter.available and "" or " (missing)")
    end, to_run)
    if uses_lsp then
      formatters[#formatters + 1] = "LSP"
    end
  end

  local linters = {}
  local running = {}
  local lint_ok, lint = pcall(require, "lint")
  if lint_ok then
    linters = lint.linters_by_ft[ft] or {}
    running = lint.get_running(buf)
  end

  local sources = {}
  local seen_sources = {}
  for _, diagnostic in ipairs(vim.diagnostic.get(buf)) do
    if diagnostic.source and not seen_sources[diagnostic.source] then
      seen_sources[diagnostic.source] = true
      sources[#sources + 1] = diagnostic.source
    end
  end
  table.sort(sources)

  local severity_names = { "ERROR", "WARN", "INFO", "HINT" }
  local severity_counts = vim.diagnostic.count(buf)
  local counts = {}
  for severity = 1, 4 do
    if severity_counts[severity] then
      counts[#counts + 1] = ("%s=%d"):format(severity_names[severity], severity_counts[severity])
    end
  end

  local lines = {
    ("filetype:           %s"):format(ft ~= "" and ft or "-"),
    "lsp:                " .. format_list(clients),
    "formatters to run:  " .. format_list(formatters),
    "linters:            " .. format_list(linters),
    "linters running:    " .. format_list(running),
    "diagnostic sources: " .. format_list(sources),
    "diagnostics:        " .. format_list(counts),
  }

  vim.notify(table.concat(lines, "\n"), vim.log.levels.INFO, { title = "BufferInfo" })
end, { desc = "Show LSP, formatter, linter and diagnostic info for this buffer" })
