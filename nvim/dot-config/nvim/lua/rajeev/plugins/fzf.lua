return {
    "ibhagwan/fzf-lua",
    config = function()
        local fzf = require("fzf-lua")
        local ws = require("rajeev.core.workspace")
        local map = vim.keymap.set

        local function fd_excludes()
            return table.concat(vim.tbl_map(function(d) return "--exclude " .. d end, ws.exclude_dirs), " ")
        end

        local function rg_excludes()
            return table.concat(vim.tbl_map(function(d) return "--glob '!" .. d .. "'" end, ws.exclude_dirs), " ")
        end

        local function workspace_formatter_source()
            local roots = ws.get_roots()
            table.sort(roots, function(a, b)
                return #a.path > #b.path
            end)

            local source = {
                "return function(path)",
                "    local roots = {",
            }
            for _, root in ipairs(roots) do
                table.insert(source, string.format(
                    "        { path = %q, name = %q },",
                    root.path,
                    root.name
                ))
            end
            vim.list_extend(source, {
                "    }",
                "    for _, root in ipairs(roots) do",
                "        local prefix = root.path == '/' and '/' or root.path .. '/'",
                "        if path == root.path then",
                "            return root.name",
                "        elseif path:sub(1, #prefix) == prefix then",
                "            local relative = path:sub(#prefix + 1):gsub('^%./', '')",
                "            return root.name .. '/' .. relative",
                "        end",
                "    end",
                "    return path",
                "end",
            })
            return table.concat(source, "\n")
        end

        local function restore_workspace_path(entry)
            local utils = require("fzf-lua.utils")
            local parts = utils.strsplit(entry, utils.nbsp)
            local path = parts[#parts]

            for _, root in ipairs(ws.get_roots()) do
                local prefix = root.name .. "/"
                if path == root.name then
                    parts[#parts] = root.path
                    break
                elseif path:sub(1, #prefix) == prefix then
                    local relative = path:sub(#prefix + 1)
                    parts[#parts] = root.path == "/" and "/" .. relative or root.path .. "/" .. relative
                    break
                end
            end

            return table.concat(parts, utils.nbsp)
        end

        fzf.setup({
            formatters = {
                path = {
                    workspace = {
                        _to = workspace_formatter_source,
                        from = restore_workspace_path,
                    },
                },
            },
        })

        map("n", "<leader>fw", function()
            local search_root = "/"
            local command = "fd --type d --absolute-path --hidden " .. fd_excludes()
                .. " . " .. vim.fn.shellescape(search_root)
            fzf.fzf_exec(command, {
                prompt = "Add folder to workspace> ",
                actions = {
                    ["default"] = function(selected)
                        local added, result = ws.add(selected[1])
                        if not added then
                            local message = result == "duplicate"
                                and "Already in workspace: " .. selected[1]
                                or "Not a directory: " .. selected[1]
                            vim.notify(message, vim.log.levels.INFO)
                            return
                        end
                        vim.notify("Added folder to workspace: " .. result)
                    end,
                },
            })
        end, { desc = "Add folder to workspace" })

        map("n", "<leader>fwx", function()
            if #ws.folders == 0 then
                vim.notify("No additional folders in workspace (using cwd)", vim.log.levels.INFO)
                return
            end
            fzf.fzf_exec(ws.folders, {
                prompt = "Remove folder from workspace> ",
                actions = {
                    ["default"] = function(selected)
                        local removed, path = ws.remove(selected[1])
                        if removed then
                            vim.notify("Removed from workspace: " .. path)
                        end
                    end,
                },
            })
        end, { desc = "Remove folder from workspace" })

        map("n", "<leader>ff", function()
            local paths = ws.get_paths()
            local has_extra = #paths > 1
            fzf.files({
                search_paths = paths,
                formatter = "path.workspace",
                absolute_path = true,
                cwd_prompt = not has_extra,
                cwd_header = not has_extra,
                prompt = has_extra and "Files> " or nil,
                fd_opts = "--color=never --hidden --follow --type f --type l " .. fd_excludes(),
            })
        end, { desc = "Fzf Files" })

        map("n", "<leader>fs", function()
            local paths = ws.get_paths()
            local has_extra = #paths > 1
            fzf.live_grep({
                search_paths = paths,
                formatter = "path.workspace",
                absolute_path = true,
                cwd_header = not has_extra,
                resume = true,
                rg_opts = "--column --line-number --no-heading --color=always --smart-case --hidden --follow " .. rg_excludes(),
            })
        end, { desc = "Fzf live grep" })

        map("n", "<leader>fg", fzf.git_status, { desc = "Fzf git modified files" })
        map("n", "<leader>fr", fzf.oldfiles, { desc = "Fzf Recent files" })
        map("n", "<leader>fc", fzf.grep_curbuf, { desc = "Fzf find in file" })
        map("n", "<leader>fb", fzf.buffers, { desc = "Fzf buffers" })
        map("n", "<leader>fk", fzf.keymaps, { desc = "Fzf keymaps" })
    end,
}
