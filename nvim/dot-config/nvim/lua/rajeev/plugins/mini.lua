return {
    'echasnovski/mini.nvim',
    version = '*',
    config = function ()

        -- mini.bufremove
        local bufremove = require('mini.bufremove')
        vim.keymap.set('n', '<leader>bx', bufremove.delete, { desc = 'Close buffer' })

        -- mini.files
        local files = require('mini.files')
        local ws = require('rajeev.core.workspace')
        files.setup()

        local bookmark_ids = '123456789abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ'
        vim.api.nvim_create_autocmd('User', {
            group = vim.api.nvim_create_augroup('WorkspaceMiniFiles', { clear = true }),
            pattern = 'MiniFilesExplorerOpen',
            callback = function()
                for i, path in ipairs(ws.get_paths()) do
                    local id = bookmark_ids:sub(i, i)
                    if id == '' then
                        break
                    end

                    local suffix = i == 1 and ' (cwd)' or ''
                    files.set_bookmark(id, path, {
                        desc = 'Workspace' .. suffix .. ': ' .. path,
                    })
                end
            end,
        })

        local minifiles_toggle = function()
            if not MiniFiles.close() then
                local path = vim.api.nvim_buf_get_name(0)
                if path == '' or vim.uv.fs_stat(path) == nil then
                    path = vim.fn.getcwd()
                end
                MiniFiles.open(path)
            end
        end
        vim.keymap.set('n', '<leader>e', minifiles_toggle, {
            desc = 'Open file explorer (workspace roots: \'1, \'2, ...)',
        })

        -- mini.hipatterns
        local hipatterns = require('mini.hipatterns')
        hipatterns.setup({
            highlighters = {
                -- Highlight standalone 'FIXME', 'HACK', 'TODO', 'NOTE'
                fixme = { pattern = '%f[%w]()FIXME()%f[%W]', group = 'MiniHipatternsFixme' },
                hack  = { pattern = '%f[%w]()HACK()%f[%W]',  group = 'MiniHipatternsHack'  },
                todo  = { pattern = '%f[%w]()TODO()%f[%W]',  group = 'MiniHipatternsTodo'  },
                note  = { pattern = '%f[%w]()NOTE()%f[%W]',  group = 'MiniHipatternsNote'  },

                -- Highlight hex color strings (`#rrggbb`) using that color
                hex_color = hipatterns.gen_highlighter.hex_color(),
            },
        })

        -- mini.misc
        local misc = require('mini.misc')
        misc.setup()
        vim.keymap.set('n', '<leader>sm', misc.zoom, { desc = 'Maximize/minimize a split' })

        -- plugins without any setup
        require('mini.ai').setup()
        require('mini.comment').setup()
        require('mini.icons').setup()
        require('mini.indentscope').setup()
        require('mini.operators').setup()
        require('mini.pairs').setup()
        -- require('mini.starter').setup()
        require('mini.statusline').setup()
        require('mini.surround').setup()
        require('mini.tabline').setup()
        require('mini.bracketed').setup()

    end
}
