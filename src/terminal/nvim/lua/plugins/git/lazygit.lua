return {
  "folke/snacks.nvim",
  opts = {
    lazygit = {
      enabled = true,
      config = {
        os = {
          -- makes edit not open in new tab
          edit = [[sh -c 'if [ -z "$NVIM" ]; then nvim -- "$1"; else nvim --server "$NVIM" --remote-send q && nvim --server "$NVIM" --remote "$1"; fi' sh {{filename}}]],
          editAtLine = [[sh -c 'if [ -z "$NVIM" ]; then nvim +"$2" -- "$1"; else nvim --server "$NVIM" --remote-send q && nvim --server "$NVIM" --remote "$1" && nvim --server "$NVIM" --remote-send ":$2<CR>"; fi' sh {{filename}} {{line}}]],
        },
      },
    },
  },
}
