-- ============================================================================
-- Mailbox Forever
-- Constants.lua
--
-- Global constants used throughout the addon.
-- ============================================================================

local addonName, ns = ...

MailboxForever = MailboxForever or {}

local MF = MailboxForever

-- ============================================================================
-- Version Information
-- ============================================================================

MF.VERSION = "3.2.11-beta-1"

MF.INTERFACE_VERSION = 16001

-- Addon logo (Media folder): see UIHelpers:CreateLogoHeader.
MF.LOGO = {

    path  = "Interface\\AddOns\\MailboxForever\\Media\\Logo",

    width = 0.756,

}

-- Cached categories for items not seen in this many days are dropped at
-- login. They are re-categorized instantly if the item shows up again.
MF.CACHE_MAX_AGE_DAYS = 90

-- Oldest ForeverCategories library MINOR this version works with
-- (library version 1.0.<MINOR>). Raise it when Mailbox Forever starts
-- using something newer from the library.
MF.FC_MIN_MINOR = 5

-- ============================================================================
-- Mail Categories
-- ============================================================================
--
-- These IDs are the ForeverCategories library's TYPE IDs (FC.TYPE) and are
-- stored in saved overrides and caches, so they must never change.
--

MF.CATEGORY_CLOTH      = "CLOTH"
MF.CATEGORY_LEATHER    = "LEATHER"
MF.CATEGORY_HERB       = "HERB"
MF.CATEGORY_ENCHANT    = "ENCHANT"
MF.CATEGORY_DISENCHANT = "DISENCHANT"
MF.CATEGORY_PARTS      = "PARTS"

MF.CATEGORY_ORE        = "ORE"
MF.CATEGORY_BARS       = "BARS"
MF.CATEGORY_STONE      = "STONE"
MF.CATEGORY_GEMS       = "GEMS"
MF.CATEGORY_ELEMENTAL  = "ELEMENTAL"

MF.CATEGORY_COOKING    = "COOKING"
MF.CATEGORY_FISHING    = "FISHING"
MF.CATEGORY_REPUTATION = "REPUTATION"
MF.CATEGORY_WAYLAID    = "WAYLAID"
MF.CATEGORY_MISC       = "MISC"
MF.CATEGORY_FIRST_AID  = "FIRST_AID"

-- Special override value: the item is never placed in any category,
-- so it is never mailed. Not a button; only used by user overrides.
MF.CATEGORY_NEVER      = "NEVER"

-- ============================================================================
-- Bank Alt
-- ============================================================================
--
-- A profession target is a character name, or one of these:
--   nil (no entry)  -> the BankAlt (the character chosen as BankAlt on the
--                      settings page); new or unset professions start here
--   TARGET_NONE     -> no recipient: right-click attaches, you type the name
--
-- ============================================================================

MF.TARGET_NONE    = "__NONE__"
MF.TARGET_BANKALT = "__BANKALT__"  -- dropdown value only; saved as nil

-- ============================================================================
-- Profession Targets
-- ============================================================================
--
-- Master list of configurable targets, in Settings Panel display order.
-- Some entries are not real professions (Disenchant, Elemental, Reputation,
-- Waylaid, Misc); they are routing targets, typically a bank alt.
--
-- ============================================================================

MF.PROFESSIONS = {

    -- Same grouping as the mailbox buttons: main professions and their
    -- materials, then secondary professions, then Reputation and Waylaid.

    "Tailoring",
    "Leatherworking",
    "Alchemy",
    "Enchanting",
    "Disenchant",
    "Engineering",
    "Mining",
    "Blacksmithing",
    "Elemental",
    "Misc",
    "Cooking",
    "First Aid",
    "Fishing",
    "Reputation",
    "Waylaid",

}

-- ============================================================================
-- Category -> Profession Mapping
-- ============================================================================
--
-- Items route to the profession that USES them.
--
-- A value may be a single profession, or a list in priority order.
-- For lists, the first profession with a configured target wins.
--
-- ============================================================================

MF.CATEGORY_PROFESSION_MAP = {

    [MF.CATEGORY_CLOTH]      = "Tailoring",
    [MF.CATEGORY_LEATHER]    = "Leatherworking",
    [MF.CATEGORY_HERB]       = "Alchemy",
    [MF.CATEGORY_ENCHANT]    = "Enchanting",
    [MF.CATEGORY_DISENCHANT] = "Disenchant",

    [MF.CATEGORY_PARTS]      = "Engineering",

    [MF.CATEGORY_ORE]        = "Mining",
    [MF.CATEGORY_BARS]       = { "Blacksmithing", "Mining" },
    [MF.CATEGORY_STONE]      = { "Blacksmithing", "Engineering" },

    -- Gems are used by several professions, so they go to the Misc target
    -- (usually a bank character) rather than one profession.
    [MF.CATEGORY_GEMS]       = "Misc",

    [MF.CATEGORY_COOKING]    = "Cooking",
    [MF.CATEGORY_FIRST_AID]  = "First Aid",
    [MF.CATEGORY_FISHING]    = "Fishing",

    [MF.CATEGORY_ELEMENTAL]  = "Elemental",
    [MF.CATEGORY_REPUTATION] = "Reputation",
    [MF.CATEGORY_WAYLAID]    = "Waylaid",
    [MF.CATEGORY_MISC]       = "Misc",

}

-- ============================================================================
-- Reagent Routing
-- ============================================================================
--
-- A profession reagent (vials, thread, dyes, flux...) whose recipes mostly
-- belong to one profession (60% or more; ForeverCategories decides) joins
-- that profession's category, so it is mailed with that profession's
-- materials. Keys are ForeverCategories profession keys. Professions not
-- listed (Herbalism, Skinning) keep the item's normal category.
--
-- ============================================================================

MF.REAGENT_PROFESSION_CATEGORY = {

    ["Tailoring"]      = MF.CATEGORY_CLOTH,
    ["Leatherworking"] = MF.CATEGORY_LEATHER,
    ["Alchemy"]        = MF.CATEGORY_HERB,
    ["Enchanting"]     = MF.CATEGORY_ENCHANT,
    ["Engineering"]    = MF.CATEGORY_PARTS,
    ["Mining"]         = MF.CATEGORY_ORE,
    ["Blacksmithing"]  = MF.CATEGORY_BARS,
    ["Cooking"]        = MF.CATEGORY_COOKING,
    ["First Aid"]      = MF.CATEGORY_FIRST_AID,
    ["Fishing"]        = MF.CATEGORY_FISHING,

}

-- ============================================================================
-- Never Mail Click
-- ============================================================================
--
-- Holding this key and left-clicking an item in your bags toggles
-- "Never Mail" for that item. Chosen on the settings page.
--
-- ============================================================================

MF.NEVER_MAIL_MODIFIERS = {

    { value = "ALT",   text = "Alt" },
    { value = "CTRL",  text = "Ctrl" },
    { value = "SHIFT", text = "Shift" },
    { value = "OFF",   text = "Off" },

}

MF.DEFAULT_NEVER_MAIL_MODIFIER = "ALT"

-- ============================================================================
-- Mail System
-- ============================================================================

MF.DEFAULT_MAX_ATTACHMENTS = 12

-- ============================================================================
-- UI Settings
-- ============================================================================

-- Category buttons: icon + name label, laid out in a grid.

MF.BUTTON_SIZE = 32          -- icon size

MF.BUTTON_PADDING = 2        -- space between the button border and the icon

MF.BUTTON_HEIGHT =           -- full button height (icon + padding)
    MF.BUTTON_SIZE +
    (MF.BUTTON_PADDING * 2)

MF.BUTTON_CELL_WIDTH = 128   -- full button width: icon + label

MF.BUTTON_LABEL_WIDTH = 84   -- label wraps to two lines if longer

MF.BUTTON_SPACING = 4        -- gap between buttons, both directions

MF.BUTTONS_PER_ROW = 3

-- ============================================================================
-- Debug
-- ============================================================================

MF.DEBUG = false