-- Set <Space> as leader before loading any plugins or mappings
vim.g.mapleader = " "
vim.g.maplocalleader = "\\"

-- Disable unused built-in file explorer (using neo-tree instead)
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- Load core editor configuration
require("config.options")
require("config.keymaps")
require("config.autocmds")

-- Bootstrap and load plugins via lazy.nvim
require("config.lazy")
