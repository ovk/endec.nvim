local capture_notifications = function(fn)
    local notifications = {}
    local notify = vim.notify

    vim.notify = function(msg, level)
        table.insert(notifications, { msg = msg, level = level })
    end

    local ok, err = pcall(fn)
    vim.notify = notify

    if not ok then
        error(err)
    end

    return notifications
end

local function is_popup_buf(buf)
    return vim.api.nvim_buf_is_valid(buf) and vim.api.nvim_buf_get_name(buf):match("endec$") ~= nil
end

local function find_popup_buf()
    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if is_popup_buf(buf) then
            return buf
        end
    end
end

local function cleanup_popups()
    for _, win in ipairs(vim.api.nvim_list_wins()) do
        if vim.api.nvim_win_is_valid(win) and is_popup_buf(vim.api.nvim_win_get_buf(win)) then
            pcall(vim.api.nvim_win_close, win, true)
        end
    end

    for _, buf in ipairs(vim.api.nvim_list_bufs()) do
        if is_popup_buf(buf) then
            pcall(vim.api.nvim_buf_delete, buf, { force = true })
        end
    end
end

local function open_decode_popup(lines, selection)
    local original = vim.api.nvim_get_current_buf()
    vim.api.nvim_buf_set_lines(original, 0, -1, false, lines)
    vim.api.nvim_win_set_cursor(0, { 1, 0 })
    vim.cmd("normal! " .. selection)

    require("endec").vdecode("base64", true)

    return original, find_popup_buf()
end

local function write_popup(popup_buf)
    vim.api.nvim_exec_autocmds("BufWriteCmd", { buffer = popup_buf })
end

local function get_lines(buf)
    return vim.api.nvim_buf_get_lines(buf, 0, -1, false)
end

describe("Popup", function()
    local config
    local prev_enter

    before_each(function()
        config = require("endec.config")
        prev_enter = config.popup.enter
        config.popup.enter = false
        vim.api.nvim_win_set_buf(0, vim.api.nvim_create_buf(true, true))
    end)

    after_each(function()
        cleanup_popups()
        config.popup.enter = prev_enter
    end)

    it("writes back and clears modified on successful popup write", function()
        local original, popup_buf = open_decode_popup({ "Zm9v" }, "viw")
        assert.is_not_nil(popup_buf)

        vim.api.nvim_buf_set_lines(popup_buf, 0, -1, false, { "bar" })
        assert.is_true(vim.bo[popup_buf].modified)

        write_popup(popup_buf)

        assert.is_false(vim.bo[popup_buf].modified)
        assert.are.same({ "YmFy" }, get_lines(original))
    end)

    it("notifies and keeps popup modified when original buffer is not modifiable", function()
        local original, popup_buf = open_decode_popup({ "Zm9v" }, "viw")
        assert.is_not_nil(popup_buf)

        vim.api.nvim_buf_set_lines(popup_buf, 0, -1, false, { "bar" })
        vim.bo[original].modifiable = false

        local notifications = capture_notifications(function()
            write_popup(popup_buf)
        end)

        assert.are.equal(1, #notifications)
        assert.are.equal(vim.log.levels.ERROR, notifications[1].level)
        assert.is_truthy(notifications[1].msg:find("not 'modifiable'", 1, true))
        assert.is_true(vim.bo[popup_buf].modified)
        assert.are.same({ "Zm9v" }, get_lines(original))
    end)

    it("notifies and keeps popup modified when original buffer is deleted", function()
        local original, popup_buf = open_decode_popup({ "Zm9v" }, "viw")
        assert.is_not_nil(popup_buf)

        vim.api.nvim_buf_set_lines(popup_buf, 0, -1, false, { "bar" })
        vim.api.nvim_buf_delete(original, { force = true })

        local notifications = capture_notifications(function()
            write_popup(popup_buf)
        end)

        assert.are.equal(1, #notifications)
        assert.are.equal(vim.log.levels.ERROR, notifications[1].level)
        assert.is_truthy(notifications[1].msg:find("Invalid buffer id", 1, true))
        assert.is_true(vim.bo[popup_buf].modified)
    end)

    it("notifies and keeps popup modified when original range is out of bounds", function()
        local original, popup_buf = open_decode_popup({ "Zm9v", "YmFy" }, "Vj")
        assert.is_not_nil(popup_buf)

        vim.api.nvim_buf_set_lines(popup_buf, 0, -1, false, { "bar" })
        vim.api.nvim_buf_set_lines(original, 1, -1, false, {})

        local notifications = capture_notifications(function()
            write_popup(popup_buf)
        end)

        assert.are.equal(1, #notifications)
        assert.are.equal(vim.log.levels.ERROR, notifications[1].level)
        assert.is_truthy(notifications[1].msg:find("out of range", 1, true))
        assert.is_true(vim.bo[popup_buf].modified)
        assert.are.same({ "Zm9v" }, get_lines(original))
    end)
end)
