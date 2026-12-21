-- Mason owns the server binaries. mise supplies each workspace's build tools.
local function with_project_tools(server, args, runtime)
  local bin = vim.fs.joinpath(vim.fn.stdpath("data"), "mason", "bin", server)
  local command = { "mise", "exec" }
  if runtime then
    table.insert(command, runtime)
  end
  vim.list_extend(command, { "--", bin })
  vim.list_extend(command, args or {})
  return function(dispatchers, config)
    return vim.lsp.rpc.start(command, dispatchers, {
      cwd = config.root_dir or vim.uv.cwd(),
      env = vim.tbl_extend("force", config.cmd_env or {}, {
        MISE_ACTIVATE_AGGRESSIVE = "1",
        MISE_EXEC_AUTO_INSTALL = "0",
      }),
    })
  end
end

local mason_versions = {
  bashls = "5.8.1",
  gopls = "v0.25.0",
  lua_ls = "3.19.2",
  pyright = "1.1.414",
  rust_analyzer = "2026-12-07",
  terraformls = "v0.39.1",
  vtsls = "0.3.0",
  yamlls = "2.0.0",
}

return {
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        ["*"] = {
          keys = {
            { "gr", vim.lsp.buf.references, desc = "References", has = "references" },
            { "<F12>", vim.lsp.buf.definition, desc = "Go to Definition", has = "definition" },
            {
              "<S-F12>",
              function()
                Snacks.picker.lsp_references()
              end,
              desc = "Go to References",
              has = "references",
            },
            { "<F2>", vim.lsp.buf.rename, desc = "Rename Symbol", has = "rename" },
          },
        },
        bashls = { cmd = with_project_tools("bash-language-server", { "start" }, "node@24") },
        gopls = {
          cmd = with_project_tools("gopls"),
          root_dir = function(bufnr, on_dir)
            -- Find the workspace before running gopls in its mise environment.
            -- nvim-lspconfig's Go probes run in the editor's own PATH.
            local root = vim.fs.root(bufnr, "go.work") or vim.fs.root(bufnr, "go.mod") or vim.fs.root(bufnr, ".git")
            if root then
              on_dir(root)
            end
          end,
        },
        pyright = { cmd = with_project_tools("pyright-langserver", { "--stdio" }, "node@24") },
        rust_analyzer = { cmd = with_project_tools("rust-analyzer") },
        terraformls = { cmd = with_project_tools("terraform-ls", { "serve" }) },
        vtsls = {
          cmd = with_project_tools("vtsls", { "--stdio" }, "node@24"),
          settings = { vtsls = { autoUseWorkspaceTsdk = true } },
        },
        yamlls = { cmd = with_project_tools("yaml-language-server", { "--stdio" }, "node@24") },
      },
    },
  },
  {
    "neovim/nvim-lspconfig",
    opts = function(_, opts)
      -- Prevent LazyVim from adding unversioned installs for these servers.
      for server in pairs(mason_versions) do
        opts.servers[server].mason = false
      end
    end,
  },
  {
    "mason-org/mason-lspconfig.nvim",
    opts = function(_, opts)
      opts.ensure_installed = opts.ensure_installed or {}
      for _, server in ipairs(vim.fn.sort(vim.tbl_keys(mason_versions))) do
        table.insert(opts.ensure_installed, server .. "@" .. mason_versions[server])
      end
    end,
  },
}
