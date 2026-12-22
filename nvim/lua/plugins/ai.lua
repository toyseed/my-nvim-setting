return {
  -- Ephemeral, read-only AI Q&A side panel
  {
    "toyseed/instant-mate.nvim",
    cmd = { "InstantMate", "InstantMateSelect", "InstantMateModel", "InstantMatePreview", "InstantMateToggleNumber", "InstantMateClose" },
    keys = {
      { "<leader>im", mode = { "n", "x" }, desc = "InstantMate: Open / Focus / Attach" },
      { "<leader>iM", mode = { "n", "x" }, desc = "InstantMate: Select Agent" },
      { "<leader>iq", mode = "n", desc = "InstantMate: Close Session" },
    },
    opts = {},
  },
}
