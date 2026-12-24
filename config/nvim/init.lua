-- --- Leader ---
vim.g.mapleader = " "

-- --- Built-in plugins ---
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

-- --- Indent ---
vim.opt.expandtab = true
vim.opt.tabstop = 4
vim.opt.shiftwidth = 0
vim.opt.softtabstop = -1
vim.opt.smartindent = true

-- --- Search ---
vim.opt.ignorecase = true
vim.opt.smartcase = true

-- --- Clipboard ---
vim.opt.clipboard = "unnamedplus"

-- --- Appearance ---
vim.opt.number = true
vim.opt.relativenumber = true
vim.opt.cursorline = true
vim.opt.list = true

-- --- Colorscheme ---
vim.pack.add({
    "https://github.com/folke/tokyonight.nvim",
})

require("tokyonight").setup({ transparent = true })
vim.cmd.colorscheme("tokyonight-moon")

-- --- Fullwidth space ---
vim.api.nvim_set_hl(0, "FullwidthSpace", { link = "Error" })

vim.api.nvim_create_autocmd({ "VimEnter", "WinEnter" }, {
    callback = function()
        if vim.w.fullwidth_space_match then
            return
        end
        vim.w.fullwidth_space_match = vim.fn.matchadd("FullwidthSpace", "\\%u3000")
    end,
})

-- --- IME ---
vim.api.nvim_create_autocmd("InsertLeave", {
    callback = function()
        vim.system({ "ime-off" })
    end,
})

-- --- Plugins: nvim-tree ---
vim.pack.add({
    "https://github.com/nvim-tree/nvim-tree.lua",
})

require("nvim-tree").setup({
    update_focused_file = { enable = true },
})

vim.keymap.set("n", "<leader>e", "<cmd>NvimTreeToggle<CR>")

-- --- Plugins: lazygit ---
vim.pack.add({
    "https://github.com/kdheepak/lazygit.nvim",
})

vim.keymap.set("n", "<leader>g", "<cmd>LazyGit<CR>")

-- --- Plugins: gitsigns ---
vim.pack.add({
    "https://github.com/lewis6991/gitsigns.nvim",
})

require("gitsigns").setup()

vim.keymap.set("n", "]c", function() require("gitsigns").nav_hunk("next") end)
vim.keymap.set("n", "[c", function() require("gitsigns").nav_hunk("prev") end)

vim.keymap.set("n", "<leader>d", function()
    local gitsigns = require("gitsigns")
    local enabled = gitsigns.toggle_linehl()
    gitsigns.toggle_word_diff(enabled)
end)

-- --- Plugins: indent-blankline ---
vim.pack.add({
    "https://github.com/lukas-reineke/indent-blankline.nvim",
})

require("ibl").setup()

-- --- Plugins: claudecode ---
vim.pack.add({
    "https://github.com/coder/claudecode.nvim",
})

require("claudecode").setup({
    terminal = { provider = "none" },
})

-- --- Plugins: render-markdown ---
vim.pack.add({
    "https://github.com/MeanderingProgrammer/render-markdown.nvim",
})

require("render-markdown").setup()

-- --- LSP ---
vim.pack.add({
    "https://github.com/neovim/nvim-lspconfig",
})

vim.lsp.enable("intelephense")
