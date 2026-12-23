-- ============================================================================
-- Mailbox Forever
-- Locale.lua
--
-- Text the player reads, with English as the default and the fallback.
--
-- How it works:
--
--   Code writes  L["Cloth"]  instead of  "Cloth".
--   If a translation exists for the client's language, L returns it.
--   If not, L returns the English text itself, so nothing is ever blank.
--
-- Most keys ARE the English text. A few long paragraphs use short
-- keys (HELP_TEXT, SETTINGS_DESCRIPTION) with their English text below.
--
-- Text containing values uses string.format placeholders:
--
--   string.format(L["Attached %d stack(s) of %s"], count, categoryName)
--
-- NOT translated (saved data and commands must stay stable):
--   category IDs, profession keys stored in Settings, /mf command words,
--   debug messages.
--
-- ----------------------------------------------------------------------------
-- Adding a translation later
-- ----------------------------------------------------------------------------
--
-- 1. Create Locales\deDE.lua (use the client's GetLocale() code):
--
--      if MailboxForever.LOCALE ~= "deDE" then return end
--      local L = MailboxForever.L
--
--      L["Cloth"]     = "Stoff"
--      L["HELP_TEXT"] = "..."
--
-- 2. Add it to MailboxForever.toc directly after Core\Locale.lua.
--
-- Only translate what you want; everything else stays English.
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever

MF.LOCALE =
    (GetLocale and GetLocale()) or
    "enUS"

local L =
    setmetatable(
        {},
        {
            __index = function(_, key)
                return key
            end,
        }
    )

MF.L = L

-- ============================================================================
-- Long Text (English defaults for short keys)
-- ============================================================================

L["HELP_TEXT"] =
    "Mailbox Forever sorts your bag items into material categories " ..
    "so you can mail them to the right character in one click.\n\n" ..

    "|cffffd100Left Click|r a category to attach its items. " ..
    "You type the recipient.\n\n" ..

    "|cffffd100Right Click|r a category to attach its items and fill in " ..
    "the recipient set for that profession (Mailbox Forever settings page).\n\n" ..

    "|cffffd100Drag an item|r from your bags onto a category button to " ..
    "always sort that item into that category.\n\n" ..

    "|cffffd100Never Mail|r: hold the Never Mail key (Alt by default, " ..
    "set on the settings page) and left-click an item in your bags. " ..
    "Do it again to undo."

-- Display name for the Mining profession key (the saved key stays "Mining").
L["Mining"] = "Mining & Smelting"

L["SETTINGS_DESCRIPTION"] =
    "Choose which character receives each kind of material. " ..
    "|cffffd100Right-click|r a category at the mailbox to attach its " ..
    "items and fill in that character. Characters appear after you log " ..
    "into them with Mailbox Forever enabled. Pick a " ..
    "|cffffd100BankAlt|r for every profession left on BankAlt. " ..
    "Click |cffffd100Save|r to keep your changes."

-- ----------------------------------------------------------------------------
-- Style page (needs the Skin-it Forever library)
-- ----------------------------------------------------------------------------
--
-- Short strings on this page use their English text as the key:
--   "Style", "Skin", "Default (own look)", "Use this skin in all Forever
--   addons", "Edit skins...", "Preview",
--   "Copy a skin, change its colours, or share it as text (/fskins)."
-- Skin names are not translated (they are saved as the player's choice).

L["STYLE_DESCRIPTION"] =
    "Choose how the Mailbox Forever window looks. " ..
    "|cffffd100Default|r is Mailbox Forever's own look. " ..
    "Profession Toolkit Forever and Bank-it Forever have Style pages of their own."

L["STYLE_MISSING"] =
    "Skins need |cffffd100Skin-it Forever|r. The CurseForge app installs it " ..
    "for you; if you install by hand, put the SkinItForever folder in your " ..
    "AddOns folder next to MailboxForever, then restart the game."

L["STYLE_UNIFY_NOTE"] =
    "Profession Toolkit Forever and Bank-it Forever switch to it too. " ..
    "Turn it off and they go back to their own skins."
