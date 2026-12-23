-- ============================================================================
-- Mailbox Forever
-- SettingsPanel.lua
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

MF.SettingsPanel = nil

-- Single source of truth lives in Constants.lua
local PROFESSIONS = MF.PROFESSIONS

-- ============================================================================
-- Layout
-- ============================================================================
--
-- Sized like the game's own Options pages: label column on the left,
-- controls lined up at CONTROL_X, rows 35 pixels apart. The rows scroll
-- when the page is too short for them; the Never Mail key and Save stay
-- fixed at the bottom.
--
-- ============================================================================

local DESCRIPTION_Y  = -52
local CONTROL_X      = 175
local DROPDOWN_WIDTH = 284   -- 26 + 6 + 220 box + 6 + 26, as the game
local ROW_SPACING    = 35
local MODIFIER_WIDTH = 150
local SCALE_WIDTH    = 250
local SCALE_ROW_Y    = 68    -- centre of the Window Scale row, from the bottom
local SCROLL_BOTTOM  = 100   -- scroll area ends above the Window Scale row

local DESCRIPTION_TEXT = L["SETTINGS_DESCRIPTION"]

local function GetKnownCharacterNames()

    local characters = {}

    if not MailboxForeverDB or
       not MailboxForeverDB.Characters then
        return characters
    end

    for characterName in pairs(
        MailboxForeverDB.Characters
    ) do

        table.insert(
            characters,
            characterName
        )

    end

    table.sort(
        characters
    )

    return characters

end

-- ============================================================================
-- Character Options
-- ============================================================================
--
-- Profession dropdowns: "BankAlt", "None", then every known character.
-- The BankAlt dropdown: "None", then every known character.
-- A saved character that is not known (for example, entered before
-- dropdowns existed) is kept and marked "(not seen)".
--
-- ============================================================================

local function GetCharacterOptions(
    currentValue,
    includeBankAlt
)

    local options = {}

    if includeBankAlt then

        table.insert(
            options,
            {
                value = MF.TARGET_BANKALT,
                text  = L["BankAlt"],
            }
        )

    end

    table.insert(
        options,
        {
            value = MF.TARGET_NONE,
            text  = L["None"],
        }
    )

    local found =
        currentValue == nil or
        currentValue == MF.TARGET_NONE or
        currentValue == MF.TARGET_BANKALT

    for _, characterName in ipairs(
        GetKnownCharacterNames()
    ) do

        table.insert(
            options,
            {
                value = characterName,
                text  = characterName,
            }
        )

        if characterName == currentValue then
            found = true
        end

    end

    if not found then

        table.insert(
            options,
            {
                value = currentValue,
                text  = string.format(
                    L["%s (not seen)"],
                    currentValue
                ),
            }
        )

    end

    return options

end

function MF:RefreshSettingsPanel()

    if not self.SettingsPanel then
        return
    end

    self.SettingsPanel.BankAltDropdown:SetSelectedValue(
        self:GetBankAlt() or MF.TARGET_NONE
    )

    if self.SettingsPanel.ScaleSlider then

        self.SettingsPanel.ScaleSlider:SetDisplayValue(
            MailboxForeverDB.Settings.Scale or 1
        )

    end

    for _, row in ipairs(
        self.SettingsPanel.Rows
    ) do

        -- No entry means the BankAlt default.

        row.dropdown:SetSelectedValue(
            self:GetProfessionTarget(
                row.profession
            ) or MF.TARGET_BANKALT
        )

    end

    if self.SettingsPanel.ModifierDropdown then

        self.SettingsPanel.ModifierDropdown:SetSelectedValue(
            self:GetNeverMailModifier()
        )

    end

end

-- ============================================================================
-- Dropdown Row
-- ============================================================================
--
-- A gold label at the left and a character dropdown at CONTROL_X.
--
-- ============================================================================

local function CreateDropdownRow(
    parent,
    labelText,
    yOffset,
    includeBankAlt
)

    local label =
        MF.UIHelpers:CreateLabel(
            parent,
            labelText,
            "TOPLEFT",
            25,
            yOffset
        )

    local dropdown

    dropdown =
        MF.UIHelpers:CreateDropdown(
            parent,
            DROPDOWN_WIDTH,
            function()

                return GetCharacterOptions(
                    dropdown:GetSelectedValue(),
                    includeBankAlt
                )

            end
        )

    dropdown:SetPoint(
        "TOPLEFT",
        parent,
        "TOPLEFT",
        CONTROL_X,
        yOffset + 6
    )

    return label, dropdown

end

-- ============================================================================
-- Target Rows (BankAlt, then each profession)
-- ============================================================================
--
-- Built on the scroll frame's content. Returns the content height.
--
-- ============================================================================

local function CreateTargetRows(
    frame,
    content
)

    local yOffset = -10

    -- -----------------------------------------------------------------------
    -- BankAlt
    -- -----------------------------------------------------------------------

    local _, bankAltDropdown =
        CreateDropdownRow(
            content,
            L["BankAlt"],
            yOffset,
            false
        )

    frame.BankAltDropdown =
        bankAltDropdown

    local hint =
        content:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    -- Light grey: reads as a hint but stays clear on the dark page.

    hint:SetTextColor(
        MF.UIHelpers.HINT_COLOR[1],
        MF.UIHelpers.HINT_COLOR[2],
        MF.UIHelpers.HINT_COLOR[3]
    )

    hint:SetPoint(
        "TOPLEFT",
        content,
        "TOPLEFT",
        CONTROL_X,
        yOffset - 26
    )

    hint:SetWidth(
        DROPDOWN_WIDTH
    )

    hint:SetJustifyH(
        "LEFT"
    )

    hint:SetText(
        L["Professions set to BankAlt are mailed to this character."]
    )

    yOffset =
        yOffset - ROW_SPACING - 34

    MF.UIHelpers:CreateDivider(
        content,
        yOffset + 12,
        25
    )

    -- -----------------------------------------------------------------------
    -- Professions
    -- -----------------------------------------------------------------------

    frame.Rows = {}

    for _, profession in ipairs(
        PROFESSIONS
    ) do

        local label, dropdown =
            CreateDropdownRow(
                content,
                L[profession],   -- display name; the saved key stays English
                yOffset,
                true
            )

        table.insert(
            frame.Rows,
            {
                profession = profession,
                dropdown   = dropdown,
                label      = label,
            }
        )

        yOffset =
            yOffset - ROW_SPACING

    end

    return -yOffset

end

-- ============================================================================
-- Save Profession Targets
-- ============================================================================

local function SaveProfessionTargets(
    frame
)

    local bankAlt =
        frame.BankAltDropdown:GetSelectedValue()

    MF:SetBankAlt(
        bankAlt ~= MF.TARGET_NONE and bankAlt or nil
    )

    for _, row in ipairs(
        frame.Rows
    ) do

        MF:SetProfessionTarget(
            row.profession,
            row.dropdown:GetSelectedValue()
        )

    end

    MF.Compat:Print(
        L["Profession targets saved."]
    )

end

-- ============================================================================
-- Create Save Button
-- ============================================================================

local function CreateSettingsSaveButton(
    frame
)

    local saveButton =
        MF.UIHelpers:CreateSaveButton(
            frame
        )

    -- Bottom-right, leaving room for the Never Mail setting on the left.

    saveButton:ClearAllPoints()

    saveButton:SetPoint(
        "BOTTOMRIGHT",
        frame,
        "BOTTOMRIGHT",
        -25,
        20
    )

    saveButton:SetScript(
        "OnClick",
        function()

            SaveProfessionTargets(
                frame
            )

            MF:SetNeverMailModifier(
                frame.ModifierDropdown:GetSelectedValue()
            )

            if MF.RefreshHelpPanel then
                MF:RefreshHelpPanel()
            end

        end
    )

    return saveButton

end

-- ============================================================================
-- Never Mail Key
-- ============================================================================
--
-- Which key + left-click toggles Never Mail on an item in your bags.
-- Saved with the Save button, like the profession targets.
--
-- ============================================================================

local function GetModifierOptions()

    local options = {}

    for _, option in ipairs(
        MF.NEVER_MAIL_MODIFIERS
    ) do

        table.insert(
            options,
            {
                value = option.value,
                text  = L[option.text],
            }
        )

    end

    return options

end

local function CreateNeverMailSetting(
    frame
)

    local label =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    label:SetPoint(
        "BOTTOMLEFT",
        frame,
        "BOTTOMLEFT",
        25,
        25
    )

    label:SetText(
        L["Never Mail key + Left Click:"]
    )

    local dropdown =
        MF.UIHelpers:CreateDropdown(
            frame,
            MODIFIER_WIDTH,
            GetModifierOptions
        )

    dropdown:SetPoint(
        "LEFT",
        label,
        "RIGHT",
        8,
        0
    )

    frame.ModifierDropdown =
        dropdown

end

-- ============================================================================
-- Window Scale
-- ============================================================================
--
-- Same slider as Bank-it Forever. Applies at once (not with Save).
--
-- ============================================================================

local function CreateScaleSetting(
    frame
)

    -- Label on the left like the rows above; slider lined up with
    -- the dropdowns.

    local label =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormal"
        )

    label:SetPoint(
        "LEFT",
        frame,
        "BOTTOMLEFT",
        25,
        SCALE_ROW_Y
    )

    label:SetText(
        L["Window Scale"]
    )

    local slider =
        MF.UIHelpers:CreateSlider(
            frame,
            "",
            SCALE_WIDTH,
            {
                minValue = 0.5,
                maxValue = 2,
                step     = 0.05,
                format   = "%.2f",
                onChange = function(value)

                    MF:SetMailFrameScale(
                        value
                    )

                end,
            }
        )

    slider:SetPoint(
        "LEFT",
        frame,
        "BOTTOMLEFT",
        CONTROL_X,
        SCALE_ROW_Y
    )

    slider:SetDisplayValue(
        MailboxForeverDB.Settings.Scale or 1
    )

    frame.ScaleSlider =
        slider

end

-- ============================================================================
-- Build Settings Window
-- ============================================================================
--
-- Built inside the game's Options > AddOns page (the Options window
-- handles closing).
--
-- ============================================================================

local function BuildSettingsWindow(frame)

    MF.UIHelpers:CreateLogoHeader(
        frame,
        MF.LOGO,
        -20
    )

    -- -----------------------------------------------------------------------
    -- Description
    -- -----------------------------------------------------------------------

    local description =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlight"
        )

    description:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        25,
        DESCRIPTION_Y
    )

    description:SetPoint(
        "RIGHT",
        frame,
        "RIGHT",
        -25,
        0
    )

    description:SetJustifyH(
        "LEFT"
    )

    description:SetText(
        DESCRIPTION_TEXT
    )

    -- -----------------------------------------------------------------------
    -- Target Rows (scroll when the page is too short)
    -- -----------------------------------------------------------------------

    local scroll =
        CreateFrame(
            "ScrollFrame",
            "MailboxForeverSettingsScroll",
            frame,
            MF.UIHelpers:GetScrollFrameTemplate()
        )

    scroll:SetPoint(
        "TOPLEFT",
        description,
        "BOTTOMLEFT",
        -25,
        -12
    )

    scroll:SetPoint(
        "BOTTOMRIGHT",
        frame,
        "BOTTOMRIGHT",
        -30,
        SCROLL_BOTTOM
    )

    local content =
        CreateFrame(
            "Frame",
            nil,
            scroll
        )

    content:SetWidth(
        CONTROL_X + DROPDOWN_WIDTH + 20
    )

    content:SetHeight(
        CreateTargetRows(
            frame,
            content
        )
    )

    scroll:SetScrollChild(
        content
    )

    local function UpdateScrollBar()

        MF.UIHelpers:UpdateScrollBar(
            scroll,
            content:GetHeight()
        )

    end

    scroll:HookScript(
        "OnSizeChanged",
        UpdateScrollBar
    )

    scroll:HookScript(
        "OnShow",
        UpdateScrollBar
    )

	CreateNeverMailSetting(
		frame
	)

	CreateScaleSetting(
		frame
	)

	CreateSettingsSaveButton(
		frame
	)

end

-- ============================================================================
-- Embedded Settings (Options > AddOns > Mailbox Forever)
-- ============================================================================
--
-- Called by OptionsCategory.lua the first time the page is shown.
--
-- ============================================================================

function MF:BuildEmbeddedSettings(
    frame
)

    if frame.isBuilt then
        return
    end

    BuildSettingsWindow(
        frame
    )

    frame.isBuilt = true

    MF.SettingsPanel =
        frame

end

-- ============================================================================
-- Show Settings Panel
-- ============================================================================
--
-- Opens the Options > AddOns page. WoW Forever always has the Settings
-- panel; the message is only for a client without it.
--
-- ============================================================================

function MF:ShowSettingsPanel()

    if not MF.Options:Open(
        "settings"
    ) then

        MF.Compat:Print(
            L["The options pages need the game's Settings panel, which this client doesn't have."]
        )

    end

end
