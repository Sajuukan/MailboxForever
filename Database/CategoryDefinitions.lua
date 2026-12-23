-- ============================================================================
-- Mailbox Forever
-- CategoryDefinitions.lua
--
-- Master category registry.
--
-- All category definitions should be maintained here.
-- UI, Resolver, Scanner, and Mail Logic should reference this file
-- rather than hardcoding category information.
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

MF.Categories = {

    -- =====================================================================
    -- Core Profession Categories
    -- =====================================================================

    {
        id       = MF.CATEGORY_CLOTH,
        name     = L["Cloth"],
        icon     = "Interface\\Icons\\INV_Fabric_Linen_01",
        order    = 1,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_LEATHER,
        name     = L["Leather"],
        icon     = "Interface\\Icons\\INV_Misc_Pelt_Wolf_01",
        order    = 2,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_HERB,
        name     = L["Herb"],
        icon     = "Interface\\Icons\\INV_Misc_Flower_02",
        order    = 3,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_ENCHANT,
        name     = L["Enchant"],
        icon     = "Interface\\Icons\\INV_Enchant_DustSoul",
        order    = 4,
        enabled  = true,
    },

	{
		id       = MF.CATEGORY_DISENCHANT,
		name     = L["Disenchant"],
		icon     = "Interface\\Icons\\INV_Enchant_EssenceMagicLarge",
		order    = 5,
		enabled  = true,
	},

    {
        id       = MF.CATEGORY_PARTS,
        name     = L["Parts"],
        icon     = "Interface\\Icons\\INV_Gizmo_02",
        order    = 6,
        enabled  = true,
    },

    -- =====================================================================
    -- Mining Categories
    -- =====================================================================

    {
        id       = MF.CATEGORY_ORE,
        name     = L["Ore"],
        icon     = "Interface\\Icons\\INV_Ore_Copper_01",
        order    = 7,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_BARS,
        name     = L["Bars"],
        icon     = "Interface\\Icons\\INV_Ingot_02",
        order    = 8,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_STONE,
        name     = L["Stone"],
        icon     = "Interface\\Icons\\INV_Stone_06",
        order    = 9,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_GEMS,
        name     = L["Gems"],
        icon     = "Interface\\Icons\\INV_Misc_Gem_Emerald_02",
        order    = 10,
        enabled  = true,
    },

    -- =====================================================================
    -- Specialty Categories
    -- =====================================================================

    {
        id       = MF.CATEGORY_ELEMENTAL,
        name     = L["Elemental"],
        icon     = "Interface\\Icons\\Spell_Nature_ElementalAbsorption",
        order    = 11,
        enabled  = true,
    },

    -- ---------------------------------------------------------------------
    -- Misc Trade Goods
    --
    -- Materials used by more than one profession (e.g. venom sacs used by
    -- First Aid). Usually routed to a bank alt for sorting.
    -- ---------------------------------------------------------------------

    {
        id       = MF.CATEGORY_MISC,
        name     = L["Misc Trade Goods"],
        icon     = "Interface\\Icons\\INV_Misc_Bag_10",
        order    = 12,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_COOKING,
        name     = L["Cooking"],
        icon     = "Interface\\Icons\\INV_Misc_Food_15",
        order    = 13,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_FIRST_AID,
        name     = L["First Aid"],
        icon     = "Interface\\Icons\\INV_Misc_Bandage_15",
        order    = 14,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_FISHING,
        name     = L["Fishing"],
        icon     = "Interface\\Icons\\Trade_Fishing",
        order    = 15,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_REPUTATION,
        -- Starts its own row, so the secondary professions (Cooking,
        -- First Aid, Fishing) keep a row to themselves.
        newRow   = true,
        name     = L["Reputation"],
        icon     = "Interface\\Icons\\INV_Misc_Note_01",
        order    = 16,
        enabled  = true,
    },

    {
        id       = MF.CATEGORY_WAYLAID,
        name     = L["Waylaid"],
        icon     = "Interface\\Icons\\INV_Crate_03",
        order    = 17,
        enabled  = true,
    },

}

-- ============================================================================
-- Button Grid
-- ============================================================================
--
-- The mailbox buttons fill rows of MF.BUTTONS_PER_ROW in category order; a
-- category with newRow = true starts a new row. Returns the grid slot
-- (1-based, row by row) of each enabled category, in the same order as
-- GetEnabledCategories, and the number of slots used.
--
-- ============================================================================

function MF:GetCategoryGridSlots()

    local slots = {}

    local slot = 0

    for _, category in ipairs(
        self:GetEnabledCategories()
    ) do

        local column =
            slot % MF.BUTTONS_PER_ROW

        if category.newRow and
           column ~= 0 then

            slot =
                slot + (MF.BUTTONS_PER_ROW - column)

        end

        slot = slot + 1

        table.insert(
            slots,
            slot
        )

    end

    return slots, slot

end

-- ============================================================================
-- Category Lookup Table
-- ============================================================================
--
-- Provides fast access by category ID.
--
-- Example:
--
-- local category = MF:GetCategory(MF.CATEGORY_HERB)
--
-- ============================================================================

MF.CategoryLookup = {}

for _, category in ipairs(MF.Categories) do

    MF.CategoryLookup[category.id] = category

end

-- ============================================================================
-- Public API
-- ============================================================================

function MF:GetCategory(categoryID)

    return self.CategoryLookup[categoryID]

end

function MF:GetCategoryName(categoryID)

    local category = self:GetCategory(categoryID)

    if not category then
        return L["Unknown"]
    end

    return category.name
end

function MF:GetEnabledCategories()

    local categories = {}

    for _, category in ipairs(self.Categories) do

        if category.enabled then

            table.insert(
                categories,
                category
            )

        end
    end

    return categories
end
