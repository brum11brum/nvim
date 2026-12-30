return {
  {
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    build = ":TSUpdate",
    config = function()
      vim.g.python_indent = {
        open_paren = "shiftwidth()",
        closed_paren_align_last_line = false,
      }
      require("nvim-treesitter").install({
        "bash",
        "c",
        "cpp",
        "go",
        "gomod",
        "gosum",
        "json",
        "lua",
        "luadoc",
        "markdown",
        "markdown_inline",
        "python",
        "query",
        "toml",
        "vim",
        "vimdoc",
        "yaml"
      })

      ---@param buf integer
      local function treesitter_attach(buf)
        local max_filesize = 100 * 1024
        local ok, stats = pcall(vim.uv.fs_stat, vim.api.nvim_buf_get_name(buf))
        if ok and stats and stats.size > max_filesize then
          return
        end

        local ft = vim.bo[buf].filetype
        local lang = vim.treesitter.language.get_lang(ft)
        if not lang or not vim.treesitter.language.add(lang) then
          return
        end

        pcall(vim.treesitter.start, buf, lang)

        local winid = vim.fn.bufwinid(buf)
        if winid ~= -1 then
          vim.wo[winid].foldexpr = "v:lua.vim.treesitter.foldexpr()"
          vim.wo[winid].foldmethod = "expr"
          vim.wo[winid].foldcolumn = "0"
          vim.wo[winid].foldtext = ""
          vim.wo[winid].foldlevel = 99
          vim.wo[winid].foldnestmax = 4
        end

        -- Python: treesitter indent breaks on unfinished code, keep Neovim's own
        if lang ~= "python" and vim.treesitter.query.get(lang, "indents") ~= nil then
          vim.bo[buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
        end
      end

      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user-treesitter", { clear = true }),
        callback = function(args)
          treesitter_attach(args.buf)
        end,
      })
    end,
  },
}
