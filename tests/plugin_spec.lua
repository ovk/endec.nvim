local default_keymaps = {
    "gyb",
    "gb",
    "gB",
    "gys",
    "gs",
    "gS",
    "gyl",
    "gl",
    "gL",
}

local function clear_keymaps()
    for _, mode in ipairs({ "n", "x" }) do
        for _, lhs in ipairs(default_keymaps) do
            pcall(vim.keymap.del, mode, lhs)
        end
        pcall(vim.keymap.del, mode, "gX")
    end
end

local function reload_plugin()
    package.loaded["endec"] = nil
    package.loaded["endec.config"] = nil
    package.loaded["endec.keymap"] = nil
end

local function map_desc(lhs, mode)
    return vim.fn.maparg(lhs, mode, false, true).desc
end

describe("Plugin setup", function()
    before_each(function()
        clear_keymaps()
        reload_plugin()
    end)

    after_each(function()
        clear_keymaps()
        reload_plugin()
        require("endec").setup()
    end)

    it("accepts no parameters", function()
        assert.has_no.errors(function()
            require("endec").setup()
        end)
    end)

    it("rejects non-table parameters", function()
        local ok, err = pcall(require("endec").setup, "invalid")

        assert.is_false(ok)
        assert.is_truthy(tostring(err):find("setup%(%) expects a table"))
    end)

    it("uses default configuration", function()
        require("endec").setup()

        local config = require("endec.config")

        assert.are.equal("rounded", config.popup.border)
        assert.are.equal(10, config.popup.transparency)
        assert.are.same({ min = 10, max = 80 }, config.popup.width)
        assert.are.equal("gyb", config.keymaps.decode_base64_inplace)
        assert.are.equal("Decode Base64", map_desc("gyb", "n"))
        assert.are.equal("Decode Base64", map_desc("gyb", "x"))
    end)

    it("merges overrides with defaults", function()
        require("endec").setup({
            popup = { transparency = 3, width = { max = 120 } },
            keymaps = { encode_base64_inplace = "gX" },
        })

        local config = require("endec.config")

        assert.are.equal(3, config.popup.transparency)
        assert.are.equal(120, config.popup.width.max)
        assert.are.equal(10, config.popup.width.min)
        assert.are.equal("rounded", config.popup.border)
        assert.are.equal("gX", config.keymaps.encode_base64_inplace)
        assert.are.equal("gyb", config.keymaps.decode_base64_inplace)
        assert.are.equal("Encode Base64", map_desc("gX", "n"))
        assert.is_nil(map_desc("gX", "x"))
        assert.is_nil(map_desc("gB", "n"))
        assert.are.equal("Encode Base64", map_desc("gB", "x"))
    end)

    it("supports independent visual mapping configuration", function()
        require("endec").setup({
            keymaps = { vdecode_base64_inplace = "gX" },
        })

        assert.are.equal("gX", require("endec.config").keymaps.vdecode_base64_inplace)
        assert.are.equal("Decode Base64", map_desc("gyb", "n"))
        assert.is_nil(map_desc("gyb", "x"))
        assert.are.equal("Decode Base64", map_desc("gX", "x"))
        assert.is_nil(map_desc("gX", "n"))
    end)

    it("disables normal mapping when set to empty string", function()
        require("endec").setup({
            keymaps = { decode_base64_inplace = "" },
        })

        assert.are.equal("", require("endec.config").keymaps.decode_base64_inplace)
        assert.is_nil(map_desc("gyb", "n"))
        assert.are.equal("Decode Base64", map_desc("gyb", "x"))
        assert.are.equal("Decode Base64 (popup)", map_desc("gb", "n"))
        assert.are.equal("Decode Base64 (popup)", map_desc("gb", "x"))
    end)

    it("disables visual mapping when set to empty string", function()
        require("endec").setup({
            keymaps = { vdecode_base64_inplace = "" },
        })

        assert.are.equal("", require("endec.config").keymaps.vdecode_base64_inplace)
        assert.are.equal("Decode Base64", map_desc("gyb", "n"))
        assert.is_nil(map_desc("gyb", "x"))
        assert.are.equal("Decode Base64 (popup)", map_desc("gb", "n"))
        assert.are.equal("Decode Base64 (popup)", map_desc("gb", "x"))
    end)

    it("disables all default mappings when defaults is false", function()
        require("endec").setup({
            keymaps = { defaults = false, encode_base64_inplace = "gX" },
        })

        local keymaps = require("endec.config").keymaps

        assert.are.equal(false, keymaps.defaults)
        assert.are.equal("gX", keymaps.encode_base64_inplace)
        assert.is_nil(keymaps.decode_base64_inplace)
        assert.is_nil(map_desc("gyb", "n"))
        assert.is_nil(map_desc("gb", "x"))
        assert.are.equal("Encode Base64", map_desc("gX", "n"))
        assert.is_nil(map_desc("gX", "x"))
    end)
end)
