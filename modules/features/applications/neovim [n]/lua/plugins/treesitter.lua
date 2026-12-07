---@type zpack.Spec
return {
    "nvim-treesitter/nvim-treesitter",
    lazy = false,
    branch = "main",
    build = ":TSUpdate",
    config = function()
        -- Custom registrations
        vim.filetype.add({
            extension = {
                csproj = "xml",
                daw = "yaml",
                esproj = "xml",
                keymap = "c",
                mdx = "markdown",
                uproject = "json",
                wsdl = "xml",
                xdf = "xml",
                daw = "yml",
                dawchain = "yml",
            },
        })

        -- Treesitter directory
        local treesitter_dir = vim.fn.stdpath("data") .. "/site/pack/core/opt/nvim-treesitter/"

        -- Collect all available parsers
        local parsers = {}
        for name, type in vim.fs.dir(treesitter_dir .. "runtime/queries") do
            if type == "directory" then
                table.insert(parsers, name)
            end
        end

        -- Tarballs contain symlinks that Windows tar cannot extract
        if require("platform").os == "Windows" then
            local unsupported = { bp = true, foam = true, rescript = true, rnoweb = true }
            parsers = vim.tbl_filter(function(parser)
                return not unsupported[parser]
            end, parsers)
        end

        -- Install file type parsers
        require("nvim-treesitter").install(parsers)

        -- Register known file types
        dofile(treesitter_dir .. "plugin/filetypes.lua")

        -- Get file types
        local file_types = vim.iter(parsers)
            :map(function(parser)
                return vim.treesitter.language.get_filetypes(parser)
            end)
            :flatten()
            :totable()

        -- Auto-run
        vim.api.nvim_create_autocmd("FileType", {
            pattern = file_types,
            callback = function(args)
                -- Highlights
                vim.treesitter.start()

                -- Folds
                vim.wo[0][0].foldexpr = "v:lua.vim.treesitter.foldexpr()"
                vim.wo[0][0].foldmethod = "expr"

                -- Indentation
                vim.bo[args.buf].indentexpr = "v:lua.require\"nvim-treesitter\".indentexpr()"
            end,
        })
    end,
}
