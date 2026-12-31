-- ============================================================================
-- Mailbox Forever
-- HelpPanel.lua
--
-- Help & Overrides page (Options > AddOns > Mailbox Forever), opened from
-- the "?" button on the mail window.
--
-- Responsible for:
--   - Explaining how to use the addon
--   - Left half:  item override list, Clear All, Never Mail key hint
--   - Right half: known character list (forget deleted characters)
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

MF.HelpPanel = nil

-- ============================================================================
-- Layout Constants
-- ============================================================================


local COLUMN_LEFT   = 20    -- x of the left half
local COLUMN_RIGHT  = 310   -- x of the right half
local LIST_WIDTH    = 250
local LIST_HEIGHT   = 176

local SECTION_Y     = -243  -- "Overrides & Characters" header
local TITLE_Y       = -271  -- column titles
local LIST_Y        = -291  -- top of both lists

local HELP_TEXT = L["HELP_TEXT"]

-- ============================================================================
-- Row Data
-- ============================================================================

local function GetOverrideRows()

    local rows = {}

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
            rows,
            {
                key = itemID,

                text =
                    "[" ..
                    MF:GetOverrideCategoryName(
                        category
                    ) ..
                    "] " ..
                    tostring(itemName),
            }
        )

    end

    table.sort(
        rows,
        function(a, b)
            return a.text < b.text
        end
    )

    return rows

end

local function GetCharacterRows()

    local rows = {}

    local currentName =
        MF:GetCurrentCharacterName()

    for characterName, data in pairs(
        MailboxForeverDB.Characters or {}
    ) do

        local text =
            characterName

        if type(data) == "table" and
           data.level then

            text =
                text ..
                "  |cff999999(" ..
                tostring(data.level) ..
                ")|r"

        end

        if characterName == currentName then

            text =
                text ..
                "  |cff33ff99" .. L["you"] .. "|r"

        end

        table.insert(
            rows,
            {
                key  = characterName,
                text = text,
            }
        )

    end

    table.sort(
        rows,
        function(a, b)
            return a.key < b.key
        end
    )

    return rows

end

-- ============================================================================
-- Row Click Actions
-- ============================================================================

local function RemoveOverride(
    itemID,
    text
)

    MF:ClearItemOverride(
        itemID
    )

    MF.Compat:Print(
        string.format(
            L["Override removed: %s"],
            tostring(text)
        )
    )

    MF:RefreshHelpPanel()

end

local function ForgetCharacter(
    characterName
)

    local ok,
          cleared =
        MF:RemoveKnownCharacter(
            characterName
        )

    if not ok then

        MF.Compat:Print(
            L["You can't forget the character you are logged in as."]
        )

        return

    end

    local message =
        string.format(
            L["Forgot %s."],
            characterName
        )

    if #cleared > 0 then

        -- Show profession names in the player's language.

        local clearedNames = {}

        for _, profession in ipairs(
            cleared
        ) do

            table.insert(
                clearedNames,
                L[profession]
            )

        end

        message =
            message ..
            " " ..
            string.format(
                L["Cleared targets: %s."],
                table.concat(
                    clearedNames,
                    ", "
                )
            )

    end

    MF.Compat:Print(
        message
    )

    MF:RefreshHelpPanel()

    if MF.RefreshSettingsPanel then
        MF:RefreshSettingsPanel()
    end

end

-- ============================================================================
-- Clear All Button
-- ============================================================================
--
-- Two clicks to confirm: the first click changes the label, the second
-- clears. Closing the page resets it.
--
-- ============================================================================

local CLEAR_ALL_TEXT = L["Clear All Overrides"]
local CLEAR_CONFIRM  = L["Click again to confirm"]

local function CreateClearAllButton(
    frame
)

    local button =
        MF.UIHelpers:CreateButton(
            frame,
            150,
            24,
            CLEAR_ALL_TEXT
        )

    button:SetPoint(
        "BOTTOMLEFT",
        frame,
        "BOTTOMLEFT",
        COLUMN_LEFT,
        20
    )

    button:SetScript(
        "OnClick",
        function(self)

            if self:GetText() ~= CLEAR_CONFIRM then

                self:SetText(
                    CLEAR_CONFIRM
                )

                return

            end

            local count =
                MF:ClearAllItemOverrides()

            MF.Compat:Print(
                string.format(
                    L["%d override(s) removed."],
                    count
                )
            )

            self:SetText(
                CLEAR_ALL_TEXT
            )

            MF:RefreshHelpPanel()

        end
    )

    frame.ClearAllButton =
        button

    return button

end

-- ============================================================================
-- Never Mail Hint
-- ============================================================================
--
-- The Options window blocks dragging items, so Never Mail is done with a
-- modifier click in your bags instead. This line shows the current key.
--
-- ============================================================================

local function GetNeverMailHintText()

    if MF:GetNeverMailModifier() == "OFF" then

        return L["Never Mail click is off (see settings page)."]

    end

    return string.format(
        L["Never Mail: %s + Left Click an item in your bags."],
        "|cffffd100" .. MF:GetNeverMailModifierText() .. "|r"
    )

end

local function CreateNeverMailHint(
    frame,
    anchor
)

    local hint =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormalSmall"
        )

    hint:SetPoint(
        "BOTTOMLEFT",
        anchor,
        "TOPLEFT",
        0,
        8
    )

    hint:SetWidth(
        LIST_WIDTH
    )

    hint:SetJustifyH(
        "LEFT"
    )

    frame.NeverMailHint =
        hint

    return hint

end

-- ============================================================================
-- Column Title
-- ============================================================================

local function CreateColumnTitle(
    frame,
    text,
    x
)

    local title =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    title:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        x,
        TITLE_Y
    )

    title:SetText(
        text
    )

    return title

end

-- ============================================================================
-- Left Half: Item Overrides
-- ============================================================================

local function CreateOverrideColumn(
    frame
)

    CreateColumnTitle(
        frame,
        L["Item Overrides"],
        COLUMN_LEFT
    )

    local list =
        MF.UIHelpers:CreateScrollList(
            frame,
            "MailboxForeverOverrideScroll",
            LIST_WIDTH,
            LIST_HEIGHT,
            {
                emptyText    = L["No overrides yet."],
                tooltipTitle = L["Remove Override"],
                tooltipText  = L["Click to return this item to normal sorting."],
                onRowClick   = RemoveOverride,
            }
        )

    list:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        COLUMN_LEFT,
        LIST_Y
    )

    frame.OverrideList =
        list

    local clearAll =
        CreateClearAllButton(
            frame
        )

    local hint =
        CreateNeverMailHint(
            frame,
            clearAll
        )

    -- Share overrides with Bank-it Forever (on by default).

    local share =
        MF.UIHelpers:CreateCheckbox(
            frame,
            L["Share overrides with Bank-it Forever"],
            L["On: an override set in either addon applies to both. Off: Mailbox Forever keeps its own, starting from the current list, so an item can mail one way and bank another."],
            function(checked)

                MF:SetShareOverrides(
                    checked
                )

                MF:RefreshHelpPanel()

            end
        )

    share:SetPoint(
        "BOTTOMLEFT",
        hint,
        "TOPLEFT",
        -4,
        4
    )

    frame.ShareCheckbox =
        share

end

-- ============================================================================
-- Right Half: Known Characters
-- ============================================================================

local function CreateCharacterColumn(
    frame
)

    CreateColumnTitle(
        frame,
        L["Known Characters"],
        COLUMN_RIGHT
    )

    local list =
        MF.UIHelpers:CreateScrollList(
            frame,
            "MailboxForeverCharacterScroll",
            LIST_WIDTH,
            LIST_HEIGHT,
            {
                emptyText    = L["No characters yet."],
                tooltipTitle = L["Forget Character"],
                tooltipText  =
                    L["Click to remove a deleted character from the settings dropdowns. Any targets set to it are cleared."],
                onRowClick   = ForgetCharacter,
            }
        )

    list:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        COLUMN_RIGHT,
        LIST_Y
    )

    frame.CharacterList =
        list

    local hint =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontDisableSmall"
        )

    hint:SetPoint(
        "BOTTOMLEFT",
        frame,
        "BOTTOMLEFT",
        COLUMN_RIGHT,
        26
    )

    hint:SetWidth(
        LIST_WIDTH
    )

    hint:SetJustifyH(
        "LEFT"
    )

    hint:SetText(
        L["Click a character to forget it."]
    )

end

-- ============================================================================
-- Report A Problem
-- ============================================================================
--
-- A small window holding the GitHub Issues address, selected and ready to
-- copy (links can't be clicked in game). Typing doesn't change it. Its own
-- window, not a StaticPopup: writing to Blizzard's popup table taints it.
--
-- ============================================================================

local ISSUES_URL =
    "https://github.com/Sajuukan/MailboxForever/issues"

local REPORT_DIALOG_NAME =
    "MailboxForeverReportDialog"

local reportDialog

local function BuildReportDialog()

    local dialog =
        CreateFrame(
            "Frame",
            REPORT_DIALOG_NAME,
            UIParent,
            "BackdropTemplate"
        )

    dialog:SetSize(
        420,
        118
    )

    dialog:SetPoint(
        "CENTER",
        UIParent,
        "CENTER",
        0,
        120
    )

    dialog:SetFrameStrata(
        "FULLSCREEN_DIALOG"
    )

    dialog:SetToplevel(
        true
    )

    dialog:EnableMouse(
        true
    )

    dialog:SetBackdrop({
        bgFile   = "Interface\\DialogFrame\\UI-DialogBox-Background",
        edgeFile = "Interface\\DialogFrame\\UI-DialogBox-Border",
        tile     = true,
        tileSize = 32,
        edgeSize = 32,
        insets   = { left = 11, right = 12, top = 12, bottom = 11 },
    })

    dialog:Hide()

    table.insert(
        UISpecialFrames,
        REPORT_DIALOG_NAME
    )

    local title =
        dialog:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    title:SetPoint(
        "TOP",
        dialog,
        "TOP",
        0,
        -18
    )

    title:SetText(
        L["Report a problem"]
    )

    local hint =
        dialog:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    hint:SetPoint(
        "TOP",
        title,
        "BOTTOM",
        0,
        -6
    )

    hint:SetText(
        L["Press Ctrl+C to copy, then paste it into your browser."]
    )

    local box =
        CreateFrame(
            "EditBox",
            nil,
            dialog,
            "InputBoxTemplate"
        )

    box:SetSize(
        360,
        22
    )

    box:SetPoint(
        "TOP",
        hint,
        "BOTTOM",
        0,
        -10
    )

    box:SetAutoFocus(
        false
    )

    box:SetFontObject(
        "GameFontHighlightSmall"
    )

    box:SetScript(
        "OnTextChanged",
        function(self, userInput)

            if userInput then

                self:SetText(
                    ISSUES_URL
                )

                self:HighlightText()

            end

        end
    )

    box:SetScript(
        "OnEditFocusGained",
        function(self)

            self:HighlightText()

        end
    )

    box:SetScript(
        "OnEscapePressed",
        function()

            dialog:Hide()

        end
    )

    box:SetScript(
        "OnEnterPressed",
        function()

            dialog:Hide()

        end
    )

    local close =
        CreateFrame(
            "Button",
            nil,
            dialog,
            "UIPanelCloseButton"
        )

    close:SetPoint(
        "TOPRIGHT",
        dialog,
        "TOPRIGHT",
        -4,
        -4
    )

    dialog:SetScript(
        "OnShow",
        function()

            box:SetText(
                ISSUES_URL
            )

            box:SetCursorPosition(
                0
            )

            box:SetFocus()

            box:HighlightText()

        end
    )

    dialog.box =
        box

    return dialog

end

function MF:ShowReportProblem()

    reportDialog =
        reportDialog or
        BuildReportDialog()

    reportDialog:Show()

end

-- The button at the top right of the Help page, beside the logo.
local function CreateReportButton(
    frame
)

    local button =
        MF.UIHelpers:CreateButton(
            frame,
            130,
            22,
            L["Report a problem"]
        )

    button:SetPoint(
        "TOPRIGHT",
        frame,
        "TOPRIGHT",
        -12,
        -9
    )

    button:SetScript(
        "OnClick",
        function()

            MF:ShowReportProblem()

        end
    )

    return button

end

-- ============================================================================
-- Build Help Window
-- ============================================================================
--
-- Built inside the game's Options > AddOns page (the Options window
-- handles closing).
--
-- ============================================================================

local function BuildHelpWindow(frame)

    MF.UIHelpers:CreateLogoHeader(
        frame,
        MF.LOGO,
        -20,
        "- " .. L["Help"]
    )

    CreateReportButton(
        frame
    )

    -- -----------------------------------------------------------------------
    -- How To Use
    -- -----------------------------------------------------------------------

    local helpText =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    helpText:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        COLUMN_LEFT,
        -52
    )

    helpText:SetWidth(
        (COLUMN_RIGHT - COLUMN_LEFT) + LIST_WIDTH
    )

    helpText:SetJustifyH(
        "LEFT"
    )

    helpText:SetText(
        HELP_TEXT
    )

    -- -----------------------------------------------------------------------
    -- Overrides & Characters (two halves)
    -- -----------------------------------------------------------------------

    MF.UIHelpers:CreateSectionHeader(
        frame,
        L["Overrides & Characters"],
        SECTION_Y
    )

    CreateOverrideColumn(
        frame
    )

    CreateCharacterColumn(
        frame
    )

end

-- ============================================================================
-- Refresh
-- ============================================================================

function MF:RefreshHelpPanel()

    local frame =
        self.HelpPanel

    if not frame or
       not frame:IsShown() then

        return

    end

    frame.OverrideList:SetRows(
        GetOverrideRows()
    )

    frame.CharacterList:SetRows(
        GetCharacterRows()
    )

    frame.NeverMailHint:SetText(
        GetNeverMailHintText()
    )

    frame.ShareCheckbox:SetChecked(
        MF:IsSharingOverrides()
    )

end

-- ============================================================================
-- Reset On Hide
-- ============================================================================

local function ResetClearAllOnHide(
    frame
)

    frame:HookScript(
        "OnHide",
        function(self)

            self.ClearAllButton:SetText(
                CLEAR_ALL_TEXT
            )

        end
    )

end

-- ============================================================================
-- Embedded Help (Options > AddOns > Mailbox Forever > Help & Overrides)
-- ============================================================================
--
-- Called by OptionsCategory.lua the first time the page is shown.
--
-- ============================================================================

function MF:BuildEmbeddedHelp(
    frame
)

    if frame.isBuilt then
        return
    end

    BuildHelpWindow(
        frame
    )

    ResetClearAllOnHide(
        frame
    )

    frame.isBuilt = true

    MF.HelpPanel =
        frame

end

-- ============================================================================
-- Show Help Panel
-- ============================================================================
--
-- Opens the Options > AddOns page. WoW Forever always has the Settings
-- panel; the message is only for a client without it.
--
-- ============================================================================

function MF:ShowHelpPanel()

    if not MF.Options:Open(
        "help"
    ) then

        MF.Compat:Print(
            L["The options pages need the game's Settings panel, which this client doesn't have."]
        )

    end

end
