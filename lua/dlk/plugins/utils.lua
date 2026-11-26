-----------
--UTILITY-- 
-----------
vim.pack.add({
    -- "https://github.com/nvim-lua/plenary.nvim",
    "https://github.com/smart-splits-nvim/smart-splits.nvim",
    "https://github.com/smart-splits-nvim/backend-wezterm",
    "https://github.com/folke/trouble.nvim",
    "https://github.com/neogitorg/neogit",
    "https://github.com/stevearc/oil.nvim",
    "https://github.com/j-hui/fidget.nvim",
    "https://github.com/chentoast/marks.nvim",
    "https://github.com/gentoo/gentoo-syntax",
    "https://github.com/saghen/blink.indent",
    "https://github.com/stevearc/overseer.nvim"
})

require("trouble").setup() --- diagnostics
require("neogit").setup() --- magit but for neovim
require("marks").setup() --- better marks support
require("overseer").setup({ --- task-runner/build the code
    dap=false,
    output = {
        use_terminal = true,
    },
    task_list={
        direction="bottom"
    },
    component_aliases={
        default={
            -- "on_result_notify",
            {"open_output", direction = "float", focus = true},
            {"on_complete_notify", statuses = {"SUCCESS", "FAILURE"}},
            "on_result_diagnostics_trouble",
            "on_exit_set_status",
            -- {"on_complete_dispose",require_view={"SUCCESS", "FAILURE"}, timeout = 20},
        },
    },
}) 
require("smart-splits").setup{ -- makes splits better with my terminal
    mux = {
        backend = function()
            return {require("smart-splits-backend-wezterm")} -- the bit for wezterm
        end
    }
}
require("blink.indent").setup({ -- indent lines
    static = {
        enabled = true,
        char = "│",
        highlights = {"Comment"}
    },
    scope = {
        enabled = false
    }
})
require("oil").setup({ --- file explorer
    columns = {
        "icon",
        "permission",
        "size",
        "mtime",
    },
    delete_to_trash = true -- i don't trust myself
})
require("fidget").setup{ ---notifications
    progress = {
        suppress = true
    },
    notification = {
        override_vim_notify = true,
        view = {
            stack_upwards = false,
        },
        window = {
            winblend = 0,
            align = "top",
            normal_hl = "Normal",
        },
    },
}
require("fidget").progress.suppress(true)
vim.cmd("packadd nvim.undotree") --- apparently this adds builtin undotree?

------------------
--MINI.NVIM SHIT--
------------------
vim.pack.add({
    "https://github.com/echasnovski/mini.pick",
    "https://github.com/echasnovski/mini.extra",
    "https://github.com/echasnovski/mini.pairs",
    "https://github.com/echasnovski/mini.comment",
    "https://github.com/echasnovski/mini.surround",
    "https://github.com/echasnovski/mini.sessions",
    "https://github.com/echasnovski/mini.misc",
    "https://github.com/echasnovski/mini.hipatterns",
})

require("mini.pairs").setup() --autopairs plugin
require("mini.comment").setup() --comments plugin
require("mini.surround").setup() -- surround actions plugin
require("mini.sessions").setup() -- automate Session.vim saving
require("mini.misc").setup() -- literally just to get the zoom() function
require("mini.hipatterns").setup({ --make #ffffff colors pretty
    highlighters = {
      hex_color = require("mini.hipatterns").gen_highlighter.hex_color(),
    }
})

--fuzzy finder
local ui_select_orig = vim.ui.select -- dont let mini.pick override all default vim pickers
require("mini.pick").setup()
require("mini.extra").setup()
vim.ui.select = ui_select_orig -- dont let mini.pick override all default vim pickers

--project picker for mini.pick
--put projects or link them to ~/code
--stolen from https://github.com/nvim-mini/mini.nvim/discussions/1141#discussioncomment-15658481
MiniPick.registry.projects = function()
    local cwd = vim.fn.expand("~/code")
    local choose = function(item)
        vim.schedule(function() vim.fn.chdir(item.path) end)
        vim.schedule(function ()vim.cmd("edit " .. item.path) end)
        -- vim.schedule(function() MiniPick.builtin.files(nil, { source = { cwd = item.path } }) end)
    end
    return MiniExtra.pickers.explorer({ cwd = cwd }, { source = { choose = choose } })
end
