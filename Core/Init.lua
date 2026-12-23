-- ============================================================================
-- Mailbox Forever
-- Init.lua
--
-- Addon initialization and database validation.
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

-- ============================================================================
-- Database Initialization
-- ============================================================================

function MF:InitializeDatabase()

    MailboxForeverDB = MailboxForeverDB or {}

    -- ------------------------------------------------------------------------
    -- Version Information
    --
    -- Always the version that last loaded. MF.PreviousVersion keeps the one
    -- before (nil on a fresh install) for one-time upgrade steps.
    -- ------------------------------------------------------------------------

    MF.PreviousVersion =
        MailboxForeverDB.Version

    MailboxForeverDB.Version =
        MF.VERSION

    -- ------------------------------------------------------------------------
    -- Category Data
    --
    -- Cache, Overrides, UnknownItems and CacheVersion are created and
    -- checked by the ForeverCategories library (MF:InitializeCategorizer).
    -- ------------------------------------------------------------------------

	--------------------------------------------------------------------------
	-- Known Characters
	--------------------------------------------------------------------------

	MailboxForeverDB.Characters =
		MailboxForeverDB.Characters or {}

	--------------------------------------------------------------------------
	-- Profession Targets
	--------------------------------------------------------------------------

	-- Keyed by profession name from MF.PROFESSIONS (Constants.lua).
	-- Unset professions have no entry and go to the BankAlt; a profession
	-- set to "None" holds MF.TARGET_NONE.

	MailboxForeverDB.ProfessionTargets =
		MailboxForeverDB.ProfessionTargets or {}

	--------------------------------------------------------------------------
	-- Retired Data
	--
	-- Old Profiles system and one-time metadata analysis results.
	-- Cleared so they no longer take up space in SavedVariables.
	--------------------------------------------------------------------------

	MailboxForeverDB.Profiles = nil

	MailboxForeverDB.MetadataAnalysis = nil

	MailboxForeverDB.MetadataAnalysisSummary = nil

	-- Results of the temporary /mf scantype command (removed in 2.0).

	MailboxForeverDB.ScanResults = nil

    -- ------------------------------------------------------------------------
    -- Settings
    -- ------------------------------------------------------------------------

    MailboxForeverDB.Settings =
        MailboxForeverDB.Settings or {}

    MailboxForeverDB.Settings.Debug =
        MailboxForeverDB.Settings.Debug or false

    MailboxForeverDB.Settings.NeverMailModifier =
        MailboxForeverDB.Settings.NeverMailModifier or
        MF.DEFAULT_NEVER_MAIL_MODIFIER

    MailboxForeverDB.Settings.Scale =
        MailboxForeverDB.Settings.Scale or 1

    -- "Default" is Mailbox Forever's own look (UI\Skin.lua).

    MailboxForeverDB.Settings.Skin =
        MailboxForeverDB.Settings.Skin or "Default"
end

-- ============================================================================
-- Settings Validation
-- ============================================================================

function MF:ValidateSettings()

    local settings =
        MailboxForeverDB.Settings

    if settings.Debug then
        MF.DEBUG = true
    end
end

-- ============================================================================
-- Startup Validation
-- ============================================================================

function MF:StartupValidation()

    self:InitializeCategorizer()

    self:ValidateSettings()

end

-- ============================================================================
-- Addon Initialization
-- ============================================================================

function MF:Initialize()

    self:InitializeDatabase()

    self:RegisterCurrentCharacter()

    self:StartupValidation()

    MF.Compat:Print(
        string.format(
            L["Loaded v%s"],
            self.VERSION
        )
    )

    MF.Compat:Debug(
        "Interface Version: " ..
        tostring(self.INTERFACE_VERSION)
    )
end

-- ============================================================================
-- Profession Targets
-- ============================================================================

function MF:GetProfessionTarget(
    profession
)

    if not profession then
        return nil
    end

    return MailboxForeverDB
        .ProfessionTargets[
            profession
        ]

end

function MF:SetProfessionTarget(

    profession,
    characterName

)

    if not profession then
        return
    end

    -- BankAlt is the default, kept as no entry.

    if characterName == MF.TARGET_BANKALT or
       characterName == "" then

        characterName = nil

    end

    MailboxForeverDB
        .ProfessionTargets[
            profession
        ] = characterName

end

-- ----------------------------------------------------------------------------
-- Bank Alt
-- ----------------------------------------------------------------------------

function MF:GetBankAlt()

    local name =
        MailboxForeverDB.BankAlt

    if name == "" then
        return nil
    end

    return name

end

function MF:SetBankAlt(
    characterName
)

    if characterName == "" then
        characterName = nil
    end

    MailboxForeverDB.BankAlt =
        characterName

end

-- ----------------------------------------------------------------------------
-- Resolve Profession Target
-- ----------------------------------------------------------------------------
--
-- Who actually gets mail for a profession: its character, the BankAlt when
-- it has none, or nil for "None" (or BankAlt with no BankAlt chosen).
-- Second value: true when the answer came from the BankAlt default.
--
-- ----------------------------------------------------------------------------

function MF:ResolveProfessionTarget(
    profession
)

    local target =
        self:GetProfessionTarget(
            profession
        )

    if target == MF.TARGET_NONE then
        return nil, false
    end

    if target == nil or
       target == "" then

        return self:GetBankAlt(), true

    end

    return target, false

end

-- ============================================================================
-- Never Mail Modifier
-- ============================================================================

function MF:GetNeverMailModifier()

    return MailboxForeverDB.Settings.NeverMailModifier or
           MF.DEFAULT_NEVER_MAIL_MODIFIER

end

function MF:SetNeverMailModifier(
    modifier
)

    MailboxForeverDB.Settings.NeverMailModifier =
        modifier or
        MF.DEFAULT_NEVER_MAIL_MODIFIER

end

-- Display name of the chosen key, e.g. "Alt" (translated).

function MF:GetNeverMailModifierText()

    local modifier =
        self:GetNeverMailModifier()

    for _, option in ipairs(
        MF.NEVER_MAIL_MODIFIERS
    ) do

        if option.value == modifier then
            return L[option.text]
        end

    end

    return modifier

end

-- ============================================================================
-- Debug
-- ============================================================================

function MF:SetDebug(enabled)

    enabled = not not enabled

    MF.DEBUG = enabled

    MailboxForeverDB.Settings.Debug =
        enabled

    if enabled then
        MF.Compat:Print(
            L["Debug mode enabled."]
        )
    else
        MF.Compat:Print(
            L["Debug mode disabled."]
        )
    end
end
