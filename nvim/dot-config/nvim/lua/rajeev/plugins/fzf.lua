return {
    "ibhagwan/fzf-lua",
    config = function()
        local fzf = require("fzf-lua")
        local ws = require("rajeev.core.workspace")
        local map = vim.keymap.set
        fzf.setup({})

        local function fd_excludes()
            return table.concat(vim.tbl_map(function(d) return "--exclude " .. d end, ws.exclude_dirs), " ")
        end

        local function rg_excludes()
            return table.concat(vim.tbl_map(function(d) return "--glob '!" .. d .. "'" end, ws.exclude_dirs), " ")
        end

        map("n", "<leader>fw", function()
            fzf.fzf_exec("fd --type d --absolute-path --hidden . /", {
                prompt = "Add folder to workspace> ",
                actions = {
                    ["default"] = function(selected)
                        local path = selected[1]:gsub("/$", "")
                        if vim.tbl_contains(ws.folders, path) then
                            vim.notify("Already in workspace: " .. path, vim.log.levels.INFO)
                            return
                        end
                        table.insert(ws.folders, path)
                        vim.notify("Added folder to workspace: " .. path)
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
                        for i, p in ipairs(ws.folders) do
                            if p == selected[1] then
                                table.remove(ws.folders, i)
                                vim.notify("Removed from workspace: " .. p)
                                break
                            end
                        end
                    end,
                },
            })
        end, { desc = "Remove folder from workspace" })

        map("n", "<leader>ff", function()
            local has_extra = #ws.folders > 0
            fzf.files({
                cwd = ws.get_root(),
                cwd_prompt = not has_extra,
                cwd_header = not has_extra,
                prompt = has_extra and "Files> " or nil,
                fd_opts = "--color=never --hidden --follow --type f --type l " .. fd_excludes(),
            })
        end, { desc = "Fzf Files" })

        map("n", "<leader>fs", function()
            local has_extra = #ws.folders > 0
            fzf.live_grep({
                cwd = ws.get_root(),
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
