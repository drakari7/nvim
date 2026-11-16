return {
  "mrcjkb/rustaceanvim",
  version = "^9",
  lazy = false,
  init = function()
    vim.g.rustaceanvim = {
      server = {
        cmd = function()
          return { vim.fn.trim(vim.fn.system({ "rustup", "which", "--toolchain", "stable", "rust-analyzer" })) }
        end,
        default_settings = {
          ['rust-analyzer'] = {
            cargo = { features = 'all' },
          },
        },
      },
    }
  end,
}
