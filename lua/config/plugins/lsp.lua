return {
  {
    "neovim/nvim-lspconfig",
    config = function()
      local format_augroup = vim.api.nvim_create_augroup("UserLspFormatBuffer", { clear = false })

      -- Fleet offline bundle installs linux binaries to /opt/nvim-lsp/bin
      local lsp_bin = vim.env.NVIM_LSP_BIN or "/opt/nvim-lsp/bin"

      ---@param name string executable name
      ---@return string[]
      local function lsp_cmd(name, ...)
        local bundled = lsp_bin .. "/" .. name
        local exe = bundled
        if vim.fn.executable(bundled) ~= 1 and vim.fn.executable(name) == 1 then
          exe = name
        end
        return vim.list_extend({ exe }, { ... })
      end

      -- Configure lua_ls
      vim.lsp.config("lua_ls", {
        cmd = lsp_cmd("lua-language-server"),
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            diagnostics = { globals = { "vim" } },
            workspace = {
              library = vim.api.nvim_get_runtime_file("", true),
              checkThirdParty = false,
            },
          },
        },
      })

      -- Configure gopls
      vim.lsp.config("gopls", {
        cmd = lsp_cmd("gopls"),
        root_markers = { "go.work", "go.mod", ".git" },
      })

      -- Configure clangd
      vim.lsp.config("clangd", {
        cmd = lsp_cmd("clangd"),
        root_markers = { ".clangd", "compile_commands.json", "compile_flags.txt", ".git" },
      })

      -- Configure ruff
      vim.lsp.config("ruff", {
        cmd = lsp_cmd("ruff", "server"),
        filetypes = { "python" },
        root_markers = { "pyproject.toml", "ruff.toml", ".git" },
      })

      -- Configure bash
      vim.lsp.config("bashls", {
        cmd = lsp_cmd("bash-language-server", "start"),
        filetypes = { "sh", "bash" },
        root_markers = { ".git" },
      })

      -- Enable the server
      vim.lsp.enable({ "lua_ls", "gopls", "clangd", "ruff", "bashls" })

      -- Code suggested from somewhere else
      ---@param client vim.lsp.Client
      ---@param bufnr integer
      local function on_attach(client, bufnr)
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
        end

        -- Navigation (vim-style; core may use grd / grr - these stay familiar)
        map("n", "gd", vim.lsp.buf.definition, "LSP: goto definition")
        map("n", "gD", vim.lsp.buf.declaration, "LSP: goto declaration")
        map("n", "gr", vim.lsp.buf.references, "LSP: references")
        map("n", "gI", vim.lsp.buf.implementation, "LSP: implementation")
        map("n", "K", vim.lsp.buf.hover, "LSP: hover")

        -- Edits (skip any line that already mathces your :map for this buffer)
        map("n", "grn", vim.lsp.buf.rename, "LSP: rename")
        map({ "n", "x" }, "gra", vim.lsp.buf.code_action, "LSP: code action")

        -- Diagnostics (no extra plugin)
        map("n", "]d", function()
          vim.diagnostic.jump({ count = 1, float = false })
        end, "LSP: next diagnostic")
        map("n", "[d", function()
          vim.diagnostic.jump({ count = -1, float = false })
        end, "LSP: previous diagnostic")

        -- This line is original, but was at the bottom after if not client then return
        if client:supports_method("textDocument/formatting", bufnr) then
          vim.api.nvim_create_autocmd("BufWritePre", {
            group = format_augroup,
            buffer = bufnr,
            callback = function()
              vim.lsp.buf.format({ bufnr = bufnr, id = client.id, async = false })
            end,
          })
        end
      end

      -- Format on write when an LSP attaches
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("UserLsp", { clear = true }),
        callback = function(args)
          local client = vim.lsp.get_client_by_id(args.data.client_id)
          if not client then
            return
          end
          -- added
          on_attach(client, args.buf)
        end,
      })
    end,
  },
}
