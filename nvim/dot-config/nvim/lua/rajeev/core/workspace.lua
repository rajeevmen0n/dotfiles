local M = {}

M.folders = {}
M.exclude_dirs = { ".git", "node_modules" }

local function normalize(path)
    if type(path) ~= "string" or path == "" then
        return nil
    end

    return vim.fs.normalize(vim.fn.fnamemodify(path, ":p"))
end

function M.get_paths()
    local paths = {}
    local seen = {}

    local function add(path)
        path = normalize(path)
        if path and not seen[path] and vim.fn.isdirectory(path) == 1 then
            seen[path] = true
            table.insert(paths, path)
        end
    end

    add(vim.fn.getcwd())
    for _, path in ipairs(M.folders) do
        add(path)
    end

    return paths
end

function M.get_roots()
    local roots = {}
    local used_names = {}

    for _, path in ipairs(M.get_paths()) do
        local base = vim.fs.basename(path)
        if base == nil or base == "" then
            base = "root"
        end

        local name = base
        local suffix = 2
        while used_names[name] do
            name = base .. "-" .. suffix
            suffix = suffix + 1
        end

        used_names[name] = true
        table.insert(roots, { name = name, path = path })
    end

    return roots
end

function M.add(path)
    path = normalize(path)
    if not path or vim.fn.isdirectory(path) ~= 1 then
        return false, "not_directory"
    end

    if vim.tbl_contains(M.get_paths(), path) then
        return false, "duplicate"
    end

    table.insert(M.folders, path)
    return true, path
end

function M.remove(path)
    path = normalize(path)
    for i, folder in ipairs(M.folders) do
        if normalize(folder) == path then
            table.remove(M.folders, i)
            return true, path
        end
    end

    return false
end

return M
