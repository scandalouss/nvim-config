---- round 8 billion
-- 7/8/26
local home = vim.env.HOME
local myautocommands = vim.api.nvim_create_augroup("MyAutoCommands", {clear = true})

require("dlk.plugins.lsp")
require("dlk.plugins.utils")
--require("dlk.plugins.overseer")
require("dlk.plugins.dap")
require("dlk.remaps")

------------------
--|||settings|||--
------------------

--- basic shit
vim.opt.nu = true				                  --line numbers
vim.opt.cursorline = true			              --highlight current line
vim.opt.wrap = false			                  --no line wrapping
vim.opt.scrolloff = 10			                  --keep 10 lines above/below cursor
vim.opt.sidescrolloff = 8			              --keep 8 columns left/right of cursor

--- indentation
vim.opt.tabstop = 4                               --tab width
vim.opt.softtabstop = 4                           --soft tab stop
vim.opt.shiftwidth = 4                            --indent width
vim.opt.expandtab = true                          --use spaces instead of tabs
vim.opt.smartindent = true                        --smart auto-indenting
vim.opt.autoindent = true                         --copy indent from current line

--- visual stuff
vim.opt.signcolumn = "yes"                        --always show the sign column
vim.opt.showmatch = true                          --highlight matching brackets
vim.opt.guicursor = ""                            --get the block cursor
vim.opt.completeopt = "menuone,noinsert,noselect" --completion options
vim.opt.lazyredraw = true                         --don't redraw during macros
vim.opt.synmaxcol = 300                           --syntax highlighting limit
vim.opt.conceallevel = 2                          --make concealled text hidden so folds work

--- file shit
vim.opt.backup = true                             --backups = on
vim.opt.swapfile = false                          --swap/recovery file = on
vim.opt.undofile = true                           --persistent undo = on
vim.opt.backupdir = home.."/documents/nvim/backup"--backup directory
vim.opt.directory = home.."/documents/nvim/swap"  --swap directory
vim.opt.undodir = home.."/documents/nvim/undo"    --undo directory
vim.opt.updatetime = 300                          --faster completion
vim.opt.timeoutlen = 500                          --key timeout duration
vim.opt.ttimeoutlen = 0                           --key code timeout
vim.opt.autoread = true                           --auto reload files changed outside vim
vim.opt.autowrite = false                         --don't auto save

--- behaviorial shit
vim.opt.hidden = true                             --allow hidden buffers
vim.opt.backspace = "indent,eol,start"            --better backspace behavior
vim.opt.autochdir = false                         --dont autochange directory
vim.opt.iskeyword:append("-")                     --treat dash as part of word
vim.opt.modifiable = true                         --allow buffer modifications
vim.opt.encoding = "UTF-8"                        --set encoding
vim.opt.clipboard:append("unnamedplus")           --get the clipboard going
vim.opt.mouse = "a"                               --we can turn the mouse on now
vim.opt.splitbelow = true                         --open horizontal splits below current window
vim.opt.splitright = true                         --open vertical splits to right of current window

--- fold options
vim.opt.foldcolumn = "1"                          --turn on fold column always
vim.opt.foldlevel = 99                            --open all folds
vim.opt.foldlevelstart = 99                       --open all folds on startup
vim.opt.foldenable = true                         --turn on folds
vim.opt.foldmethod = "expr"                       --use custom fold method expression
vim.opt.foldexpr = "v:lua.vim.treesitter.foldexpr()" --use treesitter for folds
vim.opt.fillchars = [[eob: ,fold: ,foldopen:-,foldclose:+,foldinner: ,foldsep: ,]] -- all the characters used for folding

--- disable netrw, i tried :/
--- moved on to oil cause its smaller and clean
vim.g.loaded_netrw = 1
vim.g.loaded_netrwPlugin = 1

--- autocomplete shit
vim.o.autocomplete = true
vim.o.complete = "o,.,w,b,u"
vim.o.completeopt = "fuzzy,menuone,noselect,popup"
vim.o.pumheight = 7
vim.o.pummaxwidth = 80

--- theme shit
if os.getenv("DISPLAY") == nil then 	     --check if were in TTY (if DISPLAY is empty, we're prolly in tty)
    vim.cmd("syntax on")
    vim.opt.termguicolors = false
else
    vim.cmd("syntax on")
    vim.opt.termguicolors = true
    require("dlk.theme").setup() 	         --my theme

    --- transparent background
    --- uses whatever background your terminal is set to by default
    vim.cmd("highlight Normal guibg=none")
    vim.cmd("highlight Normal ctermbg=none")
    vim.cmd("highlight NonText guibg=none")
    vim.cmd("highlight NonText ctermbg=none")
end

----------------------
--|||autocommands|||--
----------------------

--- enable autocomplete once the lsp starts and attaches
vim.api.nvim_create_autocmd("LspAttach", {
    group = myautocommands,
    callback = function(ev)
        vim.lsp.completion.enable(true, ev.data.client_id, ev.buf)
    end
})

--- turn on spellcheck and linewrapping for markdown files
vim.api.nvim_create_autocmd("FileType", {
    group = myautocommands,
    pattern = {"markdown"},
    callback = function()
        vim.opt_local.spell = true
        vim.opt_local.wrap = true
    end
})

--- indent 2 spaces instead of 4 for alotta files
vim.api.nvim_create_autocmd("Filetype", {
    group = myautocommands,
    pattern = {
        "html",
        "xml",
        "xhtml",
        "css",
        "scss",
        "javascript",
        "typescript",
        "yaml",
        "jsx",
        "tsx",
        "typescriptreact",
        "javascriptreact"
    },
    callback = function()
        vim.opt_local.tabstop = 2
        vim.opt_local.softtabstop = 2
        vim.opt_local.shiftwidth = 2
    end
})

--folds dont start right away cause treesitter sux
--so start folds when we enter a buffer
vim.api.nvim_create_autocmd("BufEnter", {
    callback = function()
        vim.schedule( function()
            vim.cmd("normal! zx")
        end
        )
    end,
    group = myautocommands
})
