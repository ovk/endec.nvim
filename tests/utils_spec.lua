describe("Utils", function()
    local utils = require("endec.utils")

    before_each(function()
        vim.api.nvim_win_set_buf(0, vim.api.nvim_create_buf(true, true))
    end)

    it("clamps mark column to the end of the line", function()
        local bufnr = vim.api.nvim_get_current_buf()
        vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, { "Foo" })
        vim.fn.setpos("']", { bufnr, 1, vim.v.maxcol, 0 })

        assert.are.same({ 1, 3 }, utils.get_mark("]"))
    end)

    it("returns zero column for a mark on an empty line", function()
        local bufnr = vim.api.nvim_get_current_buf()
        vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, { "" })
        vim.fn.setpos("']", { bufnr, 1, vim.v.maxcol, 0 })

        assert.are.same({ 1, 0 }, utils.get_mark("]"))
    end)
end)
