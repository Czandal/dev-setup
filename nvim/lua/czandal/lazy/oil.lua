return {
    'stevearc/oil.nvim',
    ---@module 'oil'
    ---@type oil.SetupOpts
    opts = {
        lsp_file_methods = {
            enabled = false,
        },
        watch_for_changes = true,
        delete_to_trash = true,
        -- Set to false to disable all of the default keymaps
        use_default_keymaps = false,
        keymaps = {
            ["g?"] = "actions.show_help",
            ["<CR>"] = "actions.select",
            ["<C-s>"] = "actions.select_vsplit",
            ["<C-h>"] = "actions.select_split",
            ["<C-t>"] = "actions.select_tab",
            ["<C-p>"] = "actions.preview",
            ["<C-c>"] = "actions.close",
            ["<C-l>"] = "actions.refresh",
            ["-"] = "actions.parent",
            ["_"] = "actions.open_cwd",
            ["`"] = "actions.cd",
            ["~"] = "actions.tcd",
            ["gs"] = "actions.change_sort",
            ["gx"] = "actions.open_external",
            ["g."] = "actions.toggle_hidden",
            ["g\\"] = "actions.toggle_trash",
        },
    },
    config = function(_, opts)
        require('oil').setup(opts)
        -- Workaround: open_preview's async callback can run after the preview
        -- buffer (bufhidden=wipe) was wiped -> "Invalid buffer id" in is_oil_bufnr.
        local util = require('oil.util')
        local is_oil_bufnr = util.is_oil_bufnr
        util.is_oil_bufnr = function(bufnr)
            if not vim.api.nvim_buf_is_valid(bufnr) then
                return false
            end
            return is_oil_bufnr(bufnr)
        end
    end,
    --- Comment out if you need to download new spellfile
    --- cmd = "Oil",
    -- Optional dependencies
    dependencies = { { "nvim-mini/mini.icons", opts = {} } },
}
