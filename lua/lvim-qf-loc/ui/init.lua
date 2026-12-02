-- lua/lvim-qf-loc/ui/init.lua
-- Lazily-built, shared lvim-ui instance for the management popup. `get()` constructs it once from
-- `config.popup_global` and caches it; `reset()` drops the cache so the next `get()` rebuilds against the
-- current config (setup() calls it after merging user overrides).
--
---@module "lvim-qf-loc.ui"

local config = require("lvim-qf-loc.config")

local M = {}

---@type table?  the cached UI instance (nil until built / after reset)
local instance = nil

--- The shared lvim-ui instance, built on first use from `config.popup_global`.
---@return table  the UI instance
function M.get()
    if instance then
        return instance
    end
    instance = require("lvim-ui").new(config.popup_global)
    return instance
end

--- Drop the cached instance so the next get() rebuilds it (after a config merge).
---@return nil
function M.reset()
    instance = nil
end

return M
