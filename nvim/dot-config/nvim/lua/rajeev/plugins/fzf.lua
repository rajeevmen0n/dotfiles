return {
    "ibhagwan/fzf-lua",
    config = function()
        local fzf = require("fzf-lua")
        local map = vim.keymap.set

        fzf.setup()

        map("n", "<leader>ff", fzf.files, { desc = "Fzf Files" })
        map("n", "<leader>fs", fzf.live_grep, { desc = "Fzf live grep" })
        map("n", "<leader>fg", fzf.git_status, { desc = "Fzf git modified files" })
        map("n", "<leader>fr", fzf.oldfiles, { desc = "Fzf Recent files" })
        map("n", "<leader>fc", fzf.grep_curbuf, { desc = "Fzf find in file" })
        map("n", "<leader>fb", fzf.buffers, { desc = "Fzf buffers" })
        map("n", "<leader>fk", fzf.keymaps, { desc = "Fzf keymaps" })
    end,
}
