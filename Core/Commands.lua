-- ============================================================================
-- Mailbox Forever
-- Commands.lua
--
-- Slash command support.
--
-- ============================================================================
--
-- Commands:
--
--   /mf, /mf help                     Show commands
--   /mf unknown                       Show unknown items (grouped by type)
--   /mf characters                    List known characters
--   /mf target                        Show profession targets
--   /mf settarget <profession> <name> Set a profession target
--   /mf settings                      Open settings
--   /mf overrides                     List item overrides
--   /mf clearoverride <item>          Remove one override (link or ID)
--   /mf clearoverrides                Remove all overrides
--   /mf debug                         Toggle debug mode
--   /mf resetcache                    Clear category cache
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

-- ============================================================================
-- Help
-- ============================================================================

-- Command words stay English; only the descriptions are translated.

local HELP_LINES = {

    { "/mf help",                                  "Show commands" },
    { "/mf unknown",                               "Show unknown items" },
    { "/mf characters",                            "List characters" },
    { "/mf target",                                "Show profession targets" },
    { "/mf settarget <profession> <character>",    "Set a profession target" },
    { "/mf settings",                              "Open settings" },
    { "/mf overrides",                             "List item overrides" },
    { "/mf clearoverride <item link or ID>",       "Remove an override" },
    { "/mf clearoverrides",                        "Remove all overrides" },
    { "/mf debug",                                 "Toggle debug mode" },
    { "/mf resetcache",                            "Clear category cache" },
    { "/mf report",                                "Show the address for reporting a problem" },

}

local function ShowHelp()

    MF.Compat:Print(
        L["Mailbox Forever Commands"]
    )

    for _, line in ipairs(
        HELP_LINES
    ) do

        MF.Compat:Print(
            line[1] ..
            " - " ..
            L[line[2]]
        )

    end

end

-- ============================================================================
-- Output Helpers
-- ============================================================================

local function PrintSection(
    title,
    lines
)

    MF.Compat:Print(
        "=== " ..
        title ..
        " (" ..
        tostring(#lines) ..
        ") ==="
    )

    if #lines == 0 then

        MF.Compat:Print(
            L["None"]
        )

        return

    end

    table.sort(
        lines
    )

    for _, line in ipairs(
        lines
    ) do

        MF.Compat:Print(
            line
        )

    end

end

-- ============================================================================
-- Unknown Items
-- ============================================================================
--
-- Groups tracked unknown items by the game's own item type:
--
--   Possible Materials  Trade Goods (classID 7) - review these
--   Other               Gems and Reagents, sorted by type
--
-- Only possible materials are tracked (see ForeverCategories.lua).
--
-- Each line shows [Type / Subtype] so related items cluster together.
--
-- Every entry is re-checked against the current rules first, so items
-- that now have a category (after a rule or list change) drop off
-- immediately instead of waiting for the next bag scan.
--
-- ============================================================================

local TRADE_GOODS_CLASS_ID = 7

local function BuildUnknownEntry(
    itemID,
    data
)

    local itemName =
        type(data) == "table" and
        data.name or
        string.format(
            L["Item %d"],
            itemID
        )

    local classID,
          _,
          itemType,
          itemSubType =
        MF.Compat:GetItemClassIDs(
            itemID
        )

    -- -----------------------------------------------------------------------
    -- Type Label
    -- -----------------------------------------------------------------------

    local typeLabel =
        tostring(
            itemType or
            L["Unknown Type"]
        )

    if itemSubType and
       itemSubType ~= "" and
       itemSubType ~= itemType then

        typeLabel =
            typeLabel ..
            " / " ..
            itemSubType

    end

    local entry =
        "[" ..
        typeLabel ..
        "] " ..
        tostring(itemName) ..
        " (" ..
        tostring(itemID) ..
        ")"

    return entry,
           classID == TRADE_GOODS_CLASS_ID

end

local function ShowUnknownItems()

    if not MailboxForeverDB or
       not MailboxForeverDB.UnknownItems then

        MF.Compat:Print(
            L["No unknown items tracked."]
        )

        return

    end

    -- -----------------------------------------------------------------------
    -- Re-check every entry against the current rules
    -- -----------------------------------------------------------------------

    local itemIDs = {}

    for itemID in pairs(
        MailboxForeverDB.UnknownItems
    ) do

        table.insert(
            itemIDs,
            itemID
        )

    end

    for _, itemID in ipairs(
        itemIDs
    ) do

        MF:GetItemCategory(
            itemID
        )

    end

    -- -----------------------------------------------------------------------
    -- Group what is still unknown
    -- -----------------------------------------------------------------------

    local materials = {}
    local others = {}

    for itemID, data in pairs(
        MailboxForeverDB.UnknownItems
    ) do

        local entry,
              isTradeGoods =
            BuildUnknownEntry(
                itemID,
                data
            )

        if isTradeGoods then

            table.insert(
                materials,
                entry
            )

        else

            table.insert(
                others,
                entry
            )

        end

    end

    PrintSection(
        L["Possible Materials"],
        materials
    )

    MF.Compat:Print(
        "--------------------"
    )

    PrintSection(
        L["Other"],
        others
    )

    MF.Compat:Print(
        "--------------------"
    )

    MF.Compat:Print(
        string.format(
            L["%d unknown item(s) tracked."],
            #materials + #others
        )
    )

end

-- ============================================================================
-- Characters
-- ============================================================================

-- Lists every known character, sorted, with level and class when known.
-- (Use the Help & Overrides page to forget a deleted character.)

local function ShowCharacters()

    local lines = {}

    for characterName, data in pairs(
        MailboxForeverDB.Characters or {}
    ) do

        local line =
            characterName

        if type(data) == "table" and
           data.level then

            -- Class is stored as a token (e.g. "MAGE"); show the
            -- game's own name for it in the player's language.

            local className =
                data.class and
                LOCALIZED_CLASS_NAMES_MALE and
                LOCALIZED_CLASS_NAMES_MALE[data.class] or
                data.class or
                ""

            line =
                line ..
                " (" ..
                tostring(data.level) ..
                " " ..
                tostring(className) ..
                ")"

        end

        table.insert(
            lines,
            line
        )

    end

    PrintSection(
        L["Known Characters"],
        lines
    )

end

-- ============================================================================
-- Profession Targets
-- ============================================================================

local function ShowProfessionTargets()

    if not MailboxForeverDB or
       not MailboxForeverDB.ProfessionTargets then

        return

    end

    MF.Compat:Print(
        "=== " .. L["Profession Targets"] .. " ==="
    )

    MF.Compat:Print(
        L["BankAlt"] ..
        " -> " ..
        (MF:GetBankAlt() or L["None"])
    )

    for _, profession in ipairs(
        MF.PROFESSIONS
    ) do

        local target =
            MF:GetProfessionTarget(
                profession
            )

        local shown

        if target == MF.TARGET_NONE then

            shown = L["None"]

        elseif target == nil or
               target == "" then

            shown = L["BankAlt"]

        else

            shown = target

        end

        MF.Compat:Print(
            L[profession] ..
            " -> " ..
            shown
        )

    end

end

local function SetProfessionTarget(
    profession,
    characterName
)

    if not profession or
       not characterName then

        return false

    end

    MF:SetProfessionTarget(

        profession,
        characterName

    )

    MF.Compat:Print(

        string.format(
            L["%s target set to %s"],
            L[profession],
            characterName
        )

    )

    return true

end

-- ============================================================================
-- Item Overrides
-- ============================================================================
--
-- Overrides are created by dropping an item on a category button (or the
-- Never Mail button) at the mailbox. These commands list and remove them.
--
-- ============================================================================

local function ShowOverrides()

    local lines = {}

    for itemID, category in pairs(
        MailboxForeverDB.Overrides or {}
    ) do

        local itemName =
            MF.Compat:GetItemInfo(
                itemID
            ) or
            string.format(
                L["Item %d"],
                itemID
            )

        table.insert(
            lines,
            "[" ..
            MF:GetOverrideCategoryName(
                category
            ) ..
            "] " ..
            tostring(itemName) ..
            " (" ..
            tostring(itemID) ..
            ")"
        )

    end

    PrintSection(
        L["Item Overrides"],
        lines
    )

end

local function ClearOverride(
    rawArgument
)

    local itemID =
        tonumber(
            string.match(
                rawArgument or "",
                "item:(%d+)"
            ) or
            string.match(
                rawArgument or "",
                "^%s*(%d+)%s*$"
            )
        )

    if not itemID then

        MF.Compat:Print(
            L["Usage: /mf clearoverride <item link or ID>"]
        )

        return

    end

    if MF:ClearItemOverride(
        itemID
    ) then

        MF.Compat:Print(
            string.format(
                L["Override removed for item %d."],
                itemID
            )
        )

    else

        MF.Compat:Print(
            string.format(
                L["No override found for item %d."],
                itemID
            )
        )

    end

end

local function ClearAllOverrides()

    local count =
        MF:ClearAllItemOverrides()

    MF.Compat:Print(
        string.format(
            L["%d override(s) removed."],
            count
        )
    )

end

-- ============================================================================
-- Cache
-- ============================================================================

local function ResetCache()

    MF.Categorizer:ClearCache()

    MF.Compat:Print(
        L["Category cache cleared."]
    )
end

-- ============================================================================
-- Debug Toggle
-- ============================================================================

local function ToggleDebug()

    MF:SetDebug(
        not MF.DEBUG
    )

end

-- ============================================================================
-- Slash Handler
-- ============================================================================

local function HandleSlashCommand(msg)

    -- Trim leading/trailing spaces so "/mf unknown " still matches.

    local rawMsg =
        string.match(
            msg or "",
            "^%s*(.-)%s*$"
        )

    local msg =
        string.lower(
            rawMsg
        )

    if msg == "" then

        ShowHelp()

        return

    end

    if msg == "help" then

        ShowHelp()

        return

    end

	if msg == "report" then

		MF:ShowReportProblem()

		return

	end

	if msg == "unknown" then

		ShowUnknownItems()

		return
	end

	if msg == "characters" then

		ShowCharacters()

		return

	end

	if msg == "target" then

		ShowProfessionTargets()

		return

	end

	if string.sub(
		   msg,
		   1,
		   10
	   ) == "settarget " then

		local profession,
			  characterName =
			string.match(

				rawMsg,

				"^settarget%s+(%S+)%s+(.+)$"

			)

		if profession and
		   characterName then

			SetProfessionTarget(

				profession,
				characterName

			)

		else

			MF.Compat:Print(

				L["Usage: /mf settarget profession character"]

			)

		end

		return

	end

	if msg == "overrides" then

		ShowOverrides()

		return

	end

	if msg == "clearoverrides" then

		ClearAllOverrides()

		return

	end

	if string.sub(
		   msg,
		   1,
		   13
	   ) == "clearoverride" then

		ClearOverride(
			string.sub(
				rawMsg,
				14
			)
		)

		return

	end

	if msg == "settings" then

		MF:ShowSettingsPanel()

		return

	end

    if msg == "debug" then

        ToggleDebug()

        return

    end

    if msg == "resetcache" then

        ResetCache()

        return

    end

    MF.Compat:Print(
        L["Unknown command."]
    )

    ShowHelp()
end

-- ============================================================================
-- Slash Command Registration
-- ============================================================================

SLASH_MAILBOXFOREVER1 = "/mf"

SlashCmdList["MAILBOXFOREVER"] =
    HandleSlashCommand

-- ============================================================================
-- Startup
-- ============================================================================

MF.Compat:Debug(
    "Commands initialized."
)