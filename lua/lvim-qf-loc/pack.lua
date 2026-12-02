-- lvim-qf-loc.pack: what this plugin takes from other plugins. lvim-pack installs `requires` and loads them first; `optional` is used
-- when it happens to be there and is never installed for this plugin's sake.
---@module "lvim-qf-loc.pack"

return {
    requires = {
        "lvim-tech/lvim-ui",
    },
    optional = {
        "lvim-tech/lvim-fuzzy-picker",
        "lvim-tech/lvim-utils",
    },
}
