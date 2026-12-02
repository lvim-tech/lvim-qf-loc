-- lua/lvim-qf-loc/health.lua
-- `:checkhealth lvim-qf-loc` — verifies the runtime the qf module needs and warns about the two things that
-- actually break it: a too-old Neovim, and ANOTHER plugin owning `quickfixtextfunc`
-- or the quickfix window at the same time. Reports the effective `view` and whether its dependencies are met.
--
---@module "lvim-qf-loc.health"

local M = {}

local health = vim.health
local start = health.start
local ok = health.ok
local warn = health.warn
local info = health.info

--- Run the health checks.
function M.check()
    start("lvim-qf-loc")

    -- Neovim version: the editable extmarks + inline virtual text the qf module relies on need 0.10; the floor
    -- checked is the set's, 0.12 — a REQUIREMENT now, not the old 0.10 recommendation.
    if vim.fn.has("nvim-0.12") == 1 then
        ok("Neovim " .. tostring(vim.version()))
    else
        health.error("Neovim >= 0.12 is required (the lvim-tech set targets 0.12)")
    end

    local missing = false
    for _, dep in ipairs({ { "lvim-utils.utils", "lvim-utils" }, { "lvim-ui", "lvim-ui" } }) do
        if pcall(require, dep[1]) then
            ok(dep[2] .. " found")
        else
            missing = true
            health.error(dep[2] .. " not found — it is required (install lvim-tech/" .. dep[2] .. ")")
        end
    end
    if missing then
        return
    end
    local config = require("lvim-qf-loc.config")

    -- lvim-picker: required by the area view + the browser (the popup, `:LvimQf browse` / `diagnostics`).
    local has_picker = pcall(require, "lvim-picker")
    if has_picker then
        ok("lvim-picker found (area view / browser available).")
    else
        warn(
            "lvim-picker not found — the area view and `:LvimQf browse` are unavailable; the native view "
                .. "(editable + preview) still works."
        )
    end

    -- the effective view + its dependency
    info("view = " .. tostring(config.view) .. "  (preview " .. (config.preview.enabled and "on" or "off") .. ")")

    -- the area browser's dock-stack membership (applies ONLY to the picker-based browser; the native quickfix
    -- window + the cursor-preview float are content-fit and never dock consumers)
    info(
        "browser dock_stack = "
            .. tostring(config.dock.dock_stack)
            .. (config.dock.dock_stack and "  (managed stack)" or "  (standalone)")
    )
    if config.view == "area" and not has_picker then
        warn("view = 'area' needs lvim-picker; falling back to the native window.")
    end

    -- ownership of quickfixtextfunc — the real conflict source. We claim it; a foreign value means
    -- another quickfix plugin is fighting for the same window.
    if not config.edit.enabled then
        info("edit.enabled = false — the native quickfix is left read-only.")
    elseif vim.o.quickfixtextfunc == "v:lua.LvimQfLocTextFunc" then
        ok("quickfixtextfunc owned by lvim-qf-loc.")
    elseif vim.o.quickfixtextfunc == "" then
        info("quickfixtextfunc unset (lvim-qf-loc sets it on setup()).")
    else
        warn(
            "quickfixtextfunc is set by something else ("
                .. vim.o.quickfixtextfunc
                .. ") — disable that plugin so lvim-qf-loc can own the quickfix."
        )
    end

    -- WHAT IS OWNED, not WHO owns it: probing `package.loaded` for a hard-coded list of other
    -- projects' module names is knowledge this plugin has no business carrying, and it goes stale
    -- the moment a new quickfix plugin appears. The `quickfixtextfunc` check above already reports
    -- the only thing that actually breaks — and it reports it for ANY foreign owner.
end

return M
