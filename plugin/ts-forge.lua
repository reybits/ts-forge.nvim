-------------------------------------------------------------------------------
-- Minimal tree-sitter parser manager for Neovim 0.12+.
--
-- Author: Andrey Ugolnik
-- License: MIT
-- GitHub: https://github.com/reybits/
--

vim.api.nvim_create_user_command("TSInstall", function(args)
    require("ts-forge").install(#args.fargs > 0 and args.fargs or nil)
end, {
    nargs = "*",
    complete = function()
        return vim.tbl_keys(require("ts-forge").parsers)
    end,
    desc = "Install tree-sitter parsers",
})

vim.api.nvim_create_user_command("TSUpdate", function()
    require("ts-forge").update()
end, {
    nargs = 0,
    desc = "Update tree-sitter parsers to pinned revisions",
})

-- Grammar repos write their queries for the tree-sitter CLI, and some use its
-- "#is? local" and "#is-not? local" predicates, which Neovim lacks: a query
-- that reaches one fails with "No handler for is-not?". Neovim tracks no
-- scopes for them, so no capture counts as local.
for name, result in pairs({ ["is?"] = false, ["is-not?"] = true }) do
    if not vim.tbl_contains(vim.treesitter.query.list_predicates(), name) then
        vim.treesitter.query.add_predicate(name, function()
            return result
        end)
    end
end
