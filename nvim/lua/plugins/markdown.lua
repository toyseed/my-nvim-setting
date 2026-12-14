return {
  -- In-buffer Markdown rendering (headings, code blocks, tables, checkboxes, callouts)
  {
    "MeanderingProgrammer/render-markdown.nvim",
    ft = { "markdown" },
    cmd = { "RenderMarkdown" },
    dependencies = {
      "nvim-treesitter/nvim-treesitter",
      "echasnovski/mini.icons",
    },
    keys = {
      {
        "<leader>um",
        "<cmd>RenderMarkdown toggle<CR>",
        desc = "Toggle markdown rendering",
      },
    },
    opts = {
      completions = {
        blink = { enabled = true },
      },
    },
  },

  -- Live browser preview for Markdown files
  {
    "iamcco/markdown-preview.nvim",
    cmd = { "MarkdownPreviewToggle", "MarkdownPreview", "MarkdownPreviewStop" },
    ft = { "markdown" },
    build = "cd app && ./install.sh",
    keys = {
      {
        "<leader>cp",
        "<cmd>MarkdownPreviewToggle<CR>",
        ft = "markdown",
        desc = "Markdown Preview (browser)",
      },
    },
    config = function()
      vim.cmd([[do FileType]])
    end,
  },
}
