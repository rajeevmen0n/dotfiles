return {
    "ibhagwan/fzf-lua",
    config = function()
        local fzf = require("fzf-lua")
        local plenary_path = require("plenary.path")
        fzf.setup({})

        local workspace_folders = {}
        local exclude_dirs = { ".git", "node_modules" }

        local function get_workspace_paths()
            local cwd = vim.fn.getcwd()
            local search_paths = { cwd }
            for _, p in ipairs(workspace_folders) do
                if p ~= cwd then
                    table.insert(search_paths, p)
                end
            end

            if #search_paths == 1 then
                return search_paths, cwd
            end

            local common = search_paths[1]
            for i = 2, #search_paths do
                while search_paths[i]:sub(1, #common) ~= common do
                    common = common:match("(.*/)")  or "/"
                    common = common:gsub("/$", "")
                end
            end

            return search_paths, common == "" and "/" or common
        end

        vim.keymap.set("n", "<leader>fw", function()
            local excludes = table.concat(vim.tbl_map(function(d) return "--exclude " .. d end, exclude_dirs), " ")
            fzf.fzf_exec("fd --type d --absolute-path --hidden " .. excludes .. " . /", {
                prompt = "Add folder to workspace> ",
                actions = {
                    ["default"] = function(selected)
                        local path = selected[1]:gsub("/$", "")
                        for _, existing in ipairs(workspace_folders) do
                            if existing == path then
                                vim.notify("Already in workspace: " .. path, vim.log.levels.INFO)
                                return
                            end
                        end
                        table.insert(workspace_folders, path)
                        vim.notify("Added folder to workspace: " .. path)
                    end,
                },
            })
        end, { desc = "Add folder to workspace" })

        vim.keymap.set("n", "<leader>fwx", function()
            if #workspace_folders == 0 then
                vim.notify("No additional folders in workspace (using cwd)", vim.log.levels.INFO)
                return
            end
            fzf.fzf_exec(workspace_folders, {
                prompt = "Remove folder from workspace> ",
                actions = {
                    ["default"] = function(selected)
                        for i, p in ipairs(workspace_folders) do
                            if p == selected[1] then
                                table.remove(workspace_folders, i)
                                vim.notify("Removed from workspace: " .. p)
                                break
                            end
                        end
                    end,
                },
            })
        end, { desc = "Remove folder from workspace" })

        vim.keymap.set("n", "<leader>ff", function()
            local search_paths, base_dir = get_workspace_paths()

            local fd_opts_parts = {}
            local excludes = table.concat(vim.tbl_map(function(d) return "--exclude " .. d end, exclude_dirs), " ")
            table.insert(fd_opts_parts, "--color=never --hidden --type f --type l " .. excludes)
            table.insert(fd_opts_parts, "--base-directory " .. base_dir)
            for _, path in ipairs(search_paths) do
                local relpath = plenary_path:new(path):make_relative(base_dir)
                table.insert(fd_opts_parts, "--search-path " .. vim.fn.shellescape(relpath))
            end

            fzf.files({ cwd = base_dir, cwd_prompt = false, fd_opts = table.concat(fd_opts_parts, " ") })
        end, { desc = "Fzf Files" })

        vim.keymap.set("n", "<leader>fs", function()
            local search_paths, base_dir = get_workspace_paths()

            local escaped_paths = {}
            for _, path in ipairs(search_paths) do
                local relpath = plenary_path:new(path):make_relative(base_dir)
                table.insert(escaped_paths, vim.fn.shellescape(relpath))
            end

            local cmd = string.format(
                "cd %s && echo %s | xargs rg --vimgrep --column --line-number --no-heading --color=always --smart-case --max-columns=4096 -e",
                base_dir,
                table.concat(escaped_paths, " ")
            )
            fzf.live_grep({ cmd = cmd, cwd = base_dir })
        end, { desc = "Fzf live grep" })

        -- Other keymaps
        vim.keymap.set("n", "<leader>fr", fzf.oldfiles, { desc = "Fzf Recent files" })
        vim.keymap.set("n", "<leader>fc", fzf.grep_curbuf, { desc = "Fzf find in file" })
        vim.keymap.set("n", "<leader>fb", fzf.buffers, { desc = "Fzf buffers" })
        vim.keymap.set("n", "<leader>fk", fzf.keymaps, { desc = "Fzf keymaps" })
    end,
}
