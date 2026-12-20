return {
  {
    "neovim/nvim-lspconfig",
    dependencies = { "saghen/blink.cmp" },
    config = function()
      local highlight_augroup = vim.api.nvim_create_augroup("UserLspHighlight", { clear = false })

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
      -- Derive root folder and define standalone LuaLS tree fallback
      local lsp_root = lsp_bin:gsub("/bin$", "")

      local function lua_ls_cmd()
        local tree_bin = lsp_root .. "/lua-language-server/bin/lua-language-server"
        if vim.fn.executable(tree_bin) == 1 then
          return { tree_bin }
        end
        return lsp_cmd("lua-language-server")
      end

      -- Apply blink capabilities globally to all LSP configs
      local capabilities = require("blink.cmp").get_lsp_capabilities()
      vim.lsp.config("*", {
        capabilities = capabilities,
      })

      -- Configure lua_ls
      vim.lsp.config("lua_ls", {
        cmd = lua_ls_cmd(),
        settings = {
          Lua = {
            runtime = { version = "LuaJIT" },
            -- line needed only with vim.api.nvim_get_runtime_file below which is now commented out
            -- diagnostics = { globals = { "vim" } },
            workspace = {
              -- changed due to to much memory loaded - clean up after a while
              -- library = vim.api.nvim_get_runtime_file("", true),
              library = { vim.env.VIMRUNTIME },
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
        capabilities = {
          general = {
            positionEncodings = { "utf-16" },
          },
        },
      })

      -- Configure pyright
      vim.lsp.config("pyright", {
        cmd = lsp_cmd("pyright-langserver", "--stdio"),
        filetypes = { "python" },
        root_markers = {
          "pyproject.toml",
          "setup.py",
          "setup.cfg",
          "requirements.txt",
          "Pipfile",
          "pyrightconfig.json",
          ".git",
        },
        settings = {
          python = {
            analysis = {
              autoSearch = true,
              useLibraryCodeForTypes = true,
              diagnosticMode = "openFilesOnly",
            },
          },
        },
      })

      -- Configure bash
      vim.lsp.config("bashls", {
        cmd = lsp_cmd("bash-language-server", "start"),
        filetypes = { "sh", "bash" },
        root_markers = { ".git" },
      })

      -- Enable the server
      vim.lsp.enable({ "lua_ls", "gopls", "clangd", "ruff", "pyright", "bashls" })

      ---@param client vim.lsp.Client
      ---@param bufnr integer
      local function on_attach(client, bufnr)
        local function map(mode, lhs, rhs, desc)
          vim.keymap.set(mode, lhs, rhs, { buffer = bufnr, silent = true, desc = desc })
        end

        -- Prevent Ruff from hijacking hover (K) so Pyright always shows type docs
        if client.name == "ruff" then
          client.server_capabilities.hoverProvider = false
        end

        -- Prefer LSP folding when supported (overrides Treesitter)
        if client:supports_method("textDocument/foldingRange", bufnr) then
          local win = vim.api.nvim_get_current_win()
          vim.wo[win][0].foldmethod = "expr"
          vim.wo[win][0].foldexpr = "v:lua.vim.lsp.foldexpr()"
        end

        -- Custom goto definition (routes multiple matches to Quickfix & jumps to first)
        map("n", "gd", function()
          vim.lsp.buf.definition({
            on_list = function(what)
              if #what.items == 0 then
                return
              end
              vim.fn.setqflist({}, " ", what)
              vim.cmd("cfirst")
            end,
          })
        end, "LSP: goto definition (first match)")

        -- Navigation
        map("n", "grd", vim.lsp.buf.declaration, "LSP: goto declaration")
        map("n", "<leader>lw", vim.lsp.buf.workspace_symbol, "LSP: workspace symbols")

        -- Call hierarchy (see who calls this function, or what it calls)
        map("n", "<leader>lci", vim.lsp.buf.incoming_calls, "LSP: incoming calls")
        map("n", "<leader>lco", vim.lsp.buf.outgoing_calls, "LSP: outgoing calls")

        -- Toggle inline type & parameter hints (<leader>lh)
        if client:supports_method("textDocument/inlayHint", bufnr) then
          map("n", "<leader>lh", function()
            vim.lsp.inlay_hint.enable(
              not vim.lsp.inlay_hint.is_enabled({ bufnr = bufnr }),
              { bufnr = bufnr }
            )
          end, "LSP: toggle inlay hints")
        end

        -- Highlight all occurrences of the symbol under cursor when pausing
        if client:supports_method("textDocument/documentHighlight", bufnr) then
          vim.api.nvim_clear_autocmds({ group = highlight_augroup, buffer = bufnr })
          vim.api.nvim_create_autocmd({ "CursorHold", "CursorHoldI" }, {
            group = highlight_augroup,
            buffer = bufnr,
            callback = vim.lsp.buf.document_highlight,
          })
          vim.api.nvim_create_autocmd({ "CursorMoved", "CursorMovedI" }, {
            group = highlight_augroup,
            buffer = bufnr,
            callback = vim.lsp.buf.clear_references,
          })
        end

        -- Format buffer or visual selection on keybind
        if client:supports_method("textDocument/formatting", bufnr)
            or client:supports_method("textDocument/rangeFormatting", bufnr)
        then
          map({ "n", "x" }, "<leader>lf", function()
            vim.lsp.buf.format({ bufnr = bufnr, async = true })
          end, "LSP: format")
        end
      end

      -- Run on_attach setup when an LSP attaches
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
