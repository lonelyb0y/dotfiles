-- Minimal wal-themed neovim config
-- Lazily loads plugins, shows hidden files, matches wallpaper

-- Bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
  vim.fn.system({
    "git", "clone", "--filter=blob:none",
    "https://github.com/folke/lazy.nvim.git",
    "--branch=stable", lazypath,
  })
end
vim.opt.rtp:prepend(lazypath)

-- Options
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.tabstop = 2
vim.opt.shiftwidth = 2
vim.opt.expandtab = true
vim.opt.mouse = "a"
vim.opt.termguicolors = true
vim.opt.hidden = true                   -- keep buffers open
vim.opt.ignorecase = true
vim.opt.smartcase = true
vim.opt.splitright = true
vim.opt.splitbelow = true

-- Leader key
vim.g.mapleader = " "

-- Keymaps
local map = vim.keymap.set
map("n", "<leader>ff", function()
  require("telescope.builtin").find_files({ hidden = true, no_ignore = false })
end, { desc = "Find files (incl hidden)" })
map("n", "<leader>fg", function() require("telescope.builtin").live_grep() end, { desc = "Live grep" })
map("n", "<leader>fb", function() require("telescope.builtin").buffers() end, { desc = "Buffers" })
map("n", "<leader>e", "<cmd>Oil<CR>", { desc = "File explorer" })
map("n", "<C-s>", "<cmd>w<CR>", { desc = "Save" })
map("n", "<C-q>", "<cmd>qa!<CR>", { desc = "Force quit all" })
map("n", "<Space>h", "<cmd>nohlsearch<CR>", { desc = "No highlight" })
map("n", "<Space>n", "<cmd>enew<CR>", { desc = "New buffer" })
map("n", "<Tab>", "<cmd>bnext<CR>", { desc = "Next buffer" })
map("n", "<S-Tab>", "<cmd>bprev<CR>", { desc = "Prev buffer" })
map("n", "<leader>bd", "<cmd>bdelete!<CR>", { desc = "Close buffer" })
map("n", "<C-z>", "u", { desc = "Undo" })
map("n", "<C-y>", "<C-r>", { desc = "Redo" })

-- Plugins
require("lazy").setup({
  { "nvim-treesitter/nvim-treesitter",
    lazy = false,
    build = ":TSUpdate",
    config = function()
      require("nvim-treesitter.config").setup({
        ensure_installed = { "lua", "vim", "vimdoc", "query",
          "python", "rust", "go", "c", "cpp",
          "javascript", "typescript", "tsx", "jsx",
          "html", "css", "scss", "json", "toml", "yaml",
          "markdown", "markdown_inline",
          "bash", "fish",
          "sql", "dockerfile", "make", "cmake",
          "gitignore", "gitcommit", "diff",
          "regex", "comment",
          "java", "kotlin", "ruby", "php",
          "svelte", "vue",
          "proto", "graphql", "http",
          "prisma", "nix", "hcl" },
        auto_install = true,
        highlight = { enable = true, additional_vim_regex_highlighting = true },
        semantic = { enable = true },
      })
    end,
  },
  { "nvim-treesitter/nvim-treesitter-context",
    opts = { enable = true, max_lines = 5 },
  },
  { "hiphish/rainbow-delimiters.nvim" },
  { "uZer/pywal16.nvim",
    config = function()
      vim.cmd.colorscheme("pywal16")
      -- Opaque background from pywal colors
      local f = io.open(vim.fn.expand("~/.cache/wal/colors"), "r")
      if f then
        local bg = f:read():gsub("%s+", "")
        f:close()
        vim.api.nvim_set_hl(0, "Normal", { bg = bg })
        vim.api.nvim_set_hl(0, "NormalNC", { bg = bg })
      end
    end,
  },
  { "neovim/nvim-lspconfig",
    config = function()
      -- Auto-attach LSP to filetypes
      local on_attach = function(client, bufnr)
        vim.keymap.set("n", "gd", vim.lsp.buf.definition, { buffer = bufnr, desc = "Go to definition" })
        vim.keymap.set("n", "K", vim.lsp.buf.hover, { buffer = bufnr, desc = "Hover docs" })
        vim.keymap.set("n", "<leader>ca", vim.lsp.buf.code_action, { buffer = bufnr, desc = "Code action" })
        vim.keymap.set("n", "<leader>rn", vim.lsp.buf.rename, { buffer = bufnr, desc = "Rename" })
      end
      local servers = { "rust_analyzer", "pyright", "ts_ls", "lua_ls", "jsonls", "yamlls", "taplo", "bashls", "dockerls", "htmx", "cssls", "lemminx", "sqlls" }
      for _, server in ipairs(servers) do
        vim.lsp.config[server] = { on_attach = on_attach }
      end
      vim.lsp.enable(servers)
    end,
  },
  { "saghen/blink.cmp",
    version = "*",
    opts = {
      keymap = { preset = "default" },
      appearance = { use_nvim_cmp_as_default = true },
    },
  },
  { "nvim-telescope/telescope.nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      require("telescope").setup({ defaults = { file_ignore_patterns = { "node_modules", ".git/" } } })
    end,
  },
  { "stevearc/oil.nvim",
    opts = {
      default_file_explorer = true,
      view_options = { show_hidden_files = true },
      keymaps = {
        ["<BS>"] = "actions.parent",
        ["q"] = "actions.close",
      },
    },
  },
  { "nvim-lualine/lualine.nvim",
    opts = { theme = "pywal16-nvim" },
  },
  { "akinsho/bufferline.nvim",
    version = "*",
    opts = {
      options = {
        mode = "buffers",
        show_buffer_icons = false,
        show_buffer_close_icons = false,
        show_close_icon = false,
      },
    },
  },
  { "goolord/alpha-nvim",
    dependencies = { "nvim-lua/plenary.nvim" },
    config = function()
      local alpha = require("alpha")
      local dashboard = require("alpha.themes.dashboard")

      -- Read pywal colors
      local f = io.open(vim.fn.expand("~/.cache/wal/colors"), "r")
      local c = {}
      if f then
        for l in f:lines() do table.insert(c, l) end
        f:close()
      end

      -- Multi-color pywal theming
      vim.api.nvim_set_hl(0, "AlphaHeader",   { fg = c[4] or "#A29D8F", bold = true })
      vim.api.nvim_set_hl(0, "AlphaBorder",   { fg = c[6] or "#B7B1A1" })
      vim.api.nvim_set_hl(0, "AlphaShortcut", { fg = c[2] or "#88857B", bold = true })
      vim.api.nvim_set_hl(0, "AlphaButtons",  { fg = c[8] or "#c6c7c8" })
      vim.api.nvim_set_hl(0, "AlphaFooter",   { fg = c[5] or "#B0AA9B" })

      -- Decorative line
      local deco = {
        type = "text",
        val = "============================================================",
        opts = { hl = "AlphaBorder", position = "center" },
      }

      -- ASCII art header (S1mpll3)
      local header = {
        type = "text",
        val = {
          " ____  _                 _ _ _____ ",
          "/ ___|/ |_ __ ___  _ __ | | |___ / ",
          "\\___ \\| | '_ ` _ \\| '_ \\| | | |_ \\ ",
          " ___) | | | | | | | |_) | | |___) |",
          "|____/|_|_| |_| |_| .__/|_|_|____/ ",
          "                  |_|              ",
        },
        opts = { hl = "AlphaHeader", position = "center" },
      }

      local subtitle = {
        type = "text",
        val = { "  nvim  •  pywal  •  s1mpll3" },
        opts = { hl = "AlphaFooter", position = "center" },
      }

      local buttons = {
        type = "group",
        val = {
          dashboard.button("e", "  open file tree    ", "<cmd>Oil<CR>"),
          dashboard.button("f", "  find files        ", "<cmd>Telescope find_files hidden=true<CR>"),
          dashboard.button("g", "  live grep         ", "<cmd>Telescope live_grep<CR>"),
          dashboard.button("r", "  recent files      ", "<cmd>Telescope oldfiles<CR>"),
          dashboard.button("q", "  quit              ", "<cmd>qa!<CR>"),
        },
        opts = { spacing = 1 },
      }

      alpha.setup({
        layout = {
          { type = "padding", val = function() return math.floor(math.max(0, vim.fn.winheight(0) - 22) / 2) end },
          deco,
          { type = "padding", val = 1 },
          header,
          { type = "padding", val = 1 },
          subtitle,
          { type = "padding", val = 2 },
          buttons,
          { type = "padding", val = 1 },
          deco,
        },
        opts = { margin = 3 },
      })
    end,
  },
  { "lewis6991/gitsigns.nvim",
    opts = {},
  },
  { "stevearc/conform.nvim",
    opts = {
      format_on_save = {
        timeout_ms = 500,
        lsp_fallback = true,
      },
    },
  },
})
