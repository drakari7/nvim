return {
  {
    'WhoIsSethDaniel/mason-tool-installer.nvim',
    dependencies = { 'mason-org/mason.nvim' },
    lazy = false,
    opts = {
      -- Auto-installs the formatters conform.nvim invokes below.
      -- rustfmt is intentionally omitted — it ships with rustup, not mason.
      ensure_installed = {
        -- 'stylua',    -- lua
        'shfmt',        -- sh / bash
        'ruff',         -- python, used when the project's pyproject has [tool.ruff]
        -- 'black',     -- python formatter
        -- 'isort',     -- python imports sorting
        -- 'autoflake', -- python
      },
      run_on_start = true,
      auto_update  = false, -- bumps via :MasonToolsUpdate only
      start_delay  = 2000,  -- don't fight the initial UI render
      integrations = {
        ['mason-lspconfig'] = true,
        ['mason-null-ls'] = false,
        ['mason-nvim-dap'] = false,
      }
    },
  },

  {
    'stevearc/conform.nvim',
    event = { 'BufWritePre' },
    cmd   = { 'ConformInfo' },
    opts  = function()
      local pyproject_root = require('conform.util').root_file({ 'pyproject.toml' })

      -- true when the nearest pyproject.toml has the given section, e.g. "[tool.ruff]"
      local function pyproject_has(section)
        return function(self, ctx)
          local root = pyproject_root(self, ctx)
          if not root then return false end
          local f = io.open(root .. '/pyproject.toml')
          if not f then return false end
          local text = f:read('*a'); f:close()
          return text:find(section, 1, true) ~= nil
        end
      end

      return {
        formatters_by_ft = {
          -- remove autoflake as it keeps removing unused vars in the middle of the code
          -- ruff when the project configures it, otherwise isort + black; each gated by condition below
          python = { 'ruff_organize_imports', 'ruff_format', 'isort', 'black' },
          -- lua    = { 'stylua' }, -- stylua is too aggressive; gf falls back to lua_ls's built-in formatter
          sh     = { 'shfmt' },
          bash   = { 'shfmt' },
          rust   = { 'rustfmt' },
        },
        formatters = {
          ruff_organize_imports = { condition = pyproject_has('[tool.ruff]') },
          ruff_format           = { condition = pyproject_has('[tool.ruff]') },
          isort                 = { cwd = pyproject_root, condition = pyproject_has('[tool.black]') },
          black                 = { cwd = pyproject_root, condition = pyproject_has('[tool.black]') },
        },
        format_on_save = function(bufnr)
          local enable_fts = {
            rust = true,
            python = true,
          }
          if not enable_fts[vim.bo[bufnr].filetype] then
            return
          else
            return {
              timeout_ms = 1000,
              -- lsp_format = 'fallback'
            }
          end
        end,
      }
    end,
    keys = {
      {
        'gf',
        mode = { 'n', 'x' },
        function() require('conform').format({ async = true, lsp_format = 'fallback' }) end,
        desc = 'Format'
      },
    },
  },
}
