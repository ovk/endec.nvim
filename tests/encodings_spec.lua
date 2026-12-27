-- Base64 tests
describe("Base64", function()
    -- Encoding
    it("properly encodes data", function()
        -- Test vectors from RFC 4648 section 10
        local b64 = require("endec.base64")

        local encoded, err = b64.encode("")
        assert.is_nil(err)
        assert.are.equal("", encoded)

        assert.are.equal("Zg==", b64.encode("f"))
        assert.are.equal("Zm8=", b64.encode("fo"))
        assert.are.equal("Zm9v", b64.encode("foo"))
        assert.are.equal("Zm9vYg==", b64.encode("foob"))
        assert.are.equal("Zm9vYmE=", b64.encode("fooba"))
        assert.are.equal("Zm9vYmFy", b64.encode("foobar"))
    end)

    -- Decoding
    it("properly decodes data", function()
        -- Test vectors from RFC 4648 section 10
        local b64 = require("endec.base64")

        local plain, err = b64.decode("")
        assert.is_nil(err)
        assert.are.equal("", plain)

        assert.are.equal("f", b64.decode("Zg=="))
        assert.are.equal("fo", b64.decode("Zm8="))
        assert.are.equal("foo", b64.decode("Zm9v"))
        assert.are.equal("foob", b64.decode("Zm9vYg=="))
        assert.are.equal("fooba", b64.decode("Zm9vYmE="))
        assert.are.equal("foobar", b64.decode("Zm9vYmFy"))
    end)

    -- Errors
    it("handles errors", function()
        local b64 = require("endec.base64")

        local plain, err = b64.decode("@")
        assert.are.equal("Invalid input", err)
        assert.are.equal("", plain)

        plain, err = b64.decode("Zm8")
        assert.are.equal("Invalid input", err)
        assert.are.equal("", plain)
    end)
end)

-- Base64URL tests
describe("Base64URL", function()
    -- Encoding
    it("properly encodes data", function()
        local b64 = require("endec.base64")

        local encoded, err = b64.encode_url_safe("<????>fo")
        assert.is_nil(err)
        assert.are.equal("PD8_Pz8-Zm8", encoded)

        assert.are.equal("PD8_Pz8-Zm9vYg", b64.encode_url_safe("<????>foob"))
    end)

    -- Decoding
    it("properly decodes data", function()
        local b64 = require("endec.base64")

        local plain, err = b64.decode_url_safe("PD8_Pz8-Zm8")
        assert.is_nil(err)
        assert.are.equal("<????>fo", plain)

        assert.are.equal("<????>foob", b64.decode_url_safe("PD8_Pz8-Zm9vYg"))
    end)

    -- Errors
    it("handles errors", function()
        local b64 = require("endec.base64")

        local plain, err = b64.decode_url_safe("@")
        assert.are.equal("Invalid input", err)
        assert.are.equal("", plain)

        plain, err = b64.decode_url_safe("Zm8==")
        assert.are.equal("Invalid input", err)
        assert.are.equal("", plain)
    end)
end)

-- URL encoding tests
describe("URL", function()
    -- Encoding
    it("properly encodes data", function()
        local url = require("endec.url")

        local encoded, err = url.encode("")
        assert.is_nil(err)
        assert.are.equal("", encoded)

        assert.are.equal("foobar-._~", url.encode("foobar-._~"))
        assert.are.equal("foo%3Dbar%2F%20%40%25", url.encode("foo=bar/ @%"))
    end)

    -- Decoding
    it("properly decodes data", function()
        local url = require("endec.url")

        local plain, err = url.decode("")
        assert.is_nil(err)
        assert.are.equal("", plain)

        assert.are.equal("foobar-._~", url.decode("foobar-._~"))
        assert.are.equal("foo=bar/ @%", url.decode("foo%3Dbar%2F%20%40%25"))
        assert.are.equal("technically_invalid%X_%_C21", url.decode("technically_invalid%X_%_%4321"))
    end)
end)
