---@type vim.lsp.Config
return {
  cmd = { "vtsls", "--stdio" },
  init_options = {
    hostInfo = "neovim",
  },
  filetypes = {
    "javascript",
    "javascriptreact",
    "typescript",
    "typescriptreact",
  },
  settings = {
    vtsls = {
      autoUseWorkspaceTsdk = true,
    },
    typescript = {
      preferences = { importModuleSpecifier = "non-relative" },
    },
    javascript = {
      preferences = { importModuleSpecifier = "non-relative" },
    },
  },

  on_attach = function(client)
    local keep = { "textDocumentSync", "codeActionProvider", "executeCommandProvider" }
    for capability in pairs(client.server_capabilities) do
      if not vim.tbl_contains(keep, capability) then client.server_capabilities[capability] = nil end
    end

    vim.diagnostic.config({
      virtual_text = false,
      virtual_lines = false,
      signs = false,
      underline = false,
    }, vim.lsp.diagnostic.get_namespace(client.id))
  end,

  root_dir = function(bufnr, on_dir)
    local root_markers = { "package-lock.json", "yarn.lock", "pnpm-lock.yaml", "bun.lockb", "bun.lock" }
    root_markers = vim.fn.has("nvim-0.11.3") == 1 and { root_markers, { ".git" } } or vim.list_extend(root_markers, { ".git" })

    local deno_root = vim.fs.root(bufnr, { "deno.json", "deno.jsonc" })
    local deno_lock_root = vim.fs.root(bufnr, { "deno.lock" })
    local project_root = vim.fs.root(bufnr, root_markers)

    if deno_lock_root and (not project_root or #deno_lock_root > #project_root) then return end
    if deno_root and (not project_root or #deno_root >= #project_root) then return end

    on_dir(project_root or vim.fn.getcwd())
  end,
}
