local M = {}

M.folders = {}
M.exclude_dirs = { ".git", "node_modules" }

local symlink_dir = "/tmp/nvim-workspace-" .. vim.fn.getpid()

function M.get_root()
    local cwd = vim.fn.getcwd()
    if #M.folders == 0 then
        return cwd
    end

    vim.fn.delete(symlink_dir, "rf")
    vim.fn.mkdir(symlink_dir, "p")

    local all_paths = { cwd }
    for _, p in ipairs(M.folders) do
        if p ~= cwd then
            table.insert(all_paths, p)
        end
    end

    local used_names = {}
    for _, path in ipairs(all_paths) do
        local name = vim.fn.fnamemodify(path, ":t")
        while used_names[name] do
            name = vim.fn.fnamemodify(path, ":h:t") .. "-" .. name
        end
        used_names[name] = true
        vim.uv.fs_symlink(path, symlink_dir .. "/" .. name)
    end

    return symlink_dir
end

vim.api.nvim_create_autocmd("BufReadCmd", {
    pattern = "/tmp/nvim-workspace-*",
    callback = function(args)
        local real = vim.fn.resolve(args.file)
        local lines = vim.fn.readfile(real)
        vim.api.nvim_buf_set_lines(args.buf, 0, -1, false, lines)
        vim.api.nvim_buf_set_name(args.buf, real)
        vim.bo[args.buf].modified = false
        vim.cmd("filetype detect")
    end,
})

vim.api.nvim_create_autocmd("VimLeavePre", {
    callback = function()
        vim.fn.delete(symlink_dir, "rf")
    end,
})

return M
