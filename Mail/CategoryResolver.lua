-- ============================================================================
-- Mailbox Forever
-- CategoryResolver.lua
--
-- Connects Mailbox Forever to the shared ForeverCategories library
-- (the ForeverCategories addon), which decides every item's material type.
-- Mailbox Forever's category IDs are the library's type IDs.
--
-- Also keeps the known-characters list used by the recipient menus.
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

local FC = LibStub("ForeverCategories-1.0")

MF.Categorizer = FC

-- ============================================================================
-- Library Setup
-- ============================================================================
--
-- Hands the library MailboxForeverDB (Cache, Overrides, UnknownItems,
-- CacheVersion) and refreshes bag counts whenever its data changes.
-- Called from StartupValidation, after InitializeDatabase.
--
-- ============================================================================

function MF:InitializeCategorizer()

    --------------------------------------------------------------------------
    -- Library Version Check
    --
    -- Warns (once, at login) if the installed ForeverCategories is older
    -- than this version of Mailbox Forever needs, for example after an
    -- older addon zip was unzipped over a newer one. Keeps running.
    --------------------------------------------------------------------------

    local _, libraryMinor =
        LibStub(
            "ForeverCategories-1.0"
        )

    if libraryMinor < MF.FC_MIN_MINOR then

        MF.Compat:Print(
            string.format(
                L["Mailbox Forever needs ForeverCategories 1.0.%d or newer (found 1.0.%d). Install the ForeverCategories folder from the latest Mailbox Forever or Bank-it Forever download."],
                MF.FC_MIN_MINOR,
                libraryMinor
            )
        )

    end

    FC:RegisterCallback(
        MF,
        function()

            if MF.ClearBagCache then
                MF:ClearBagCache()
            end

        end
    )

    if FC:Initialize(MailboxForeverDB) then

        MF.Compat:Print(
            L["Category cache rebuilt."]
        )

    end

    -- Mailbox Forever's own view: its overrides, shared with Bank-it
    -- Forever or kept separate (the Help page's checkbox). An older library
    -- has no views; then the library's own calls are used.

    MF.FCView =
        FC.GetView and
        FC:GetView(MailboxForeverDB) or
        FC

    local trimmed =
        FC:TrimCache(
            MF.CACHE_MAX_AGE_DAYS
        )

    MF.Compat:Debug(
        "Cache trimmed: " ..
        tostring(trimmed) ..
        " old entries."
    )

end

-- ============================================================================
-- Character Registration
-- ============================================================================

-- ----------------------------------------------------------------------------
-- Current Character Name
-- ----------------------------------------------------------------------------
--
-- WoW Forever names are "FirstName LastName" (UnitName's second return is
-- the surname, not a realm). Returns fullName, firstName.
--
-- Unit names can be secret strings on WoW Forever (comparing or joining
-- one throws), so a secret name is treated as not available yet.
--
-- ----------------------------------------------------------------------------

function MF:GetCurrentCharacterName()

    local firstName,
          lastName =
        UnitName("player")

    if not firstName then
        return nil
    end

    if issecretvalue and
       (issecretvalue(firstName) or issecretvalue(lastName)) then

        return nil

    end

    if lastName and
       lastName ~= "" then

        return firstName .. " " .. lastName,
               firstName

    end

    return firstName,
           firstName

end

function MF:RegisterCurrentCharacter()

    local fullName,
          firstName =
        self:GetCurrentCharacterName()

    if not fullName then
        return
    end

    local className =
        select(
            2,
            UnitClass("player")
        )

    -- UnitClass can be secret too; store no class rather than a secret.

    if issecretvalue and
       issecretvalue(className) then

        className = nil

    end

    local level =
        UnitLevel("player")

    --------------------------------------------------------------------------
    -- Remove legacy short-name entries
    --------------------------------------------------------------------------

    if fullName ~= firstName then

        local existing =
            MailboxForeverDB.Characters[
                firstName
            ]

        if existing and
           not existing.class and
           not existing.level then

            MailboxForeverDB.Characters[
                firstName
            ] = nil

        end

    end

    --------------------------------------------------------------------------
    -- Store / Update Character
    --------------------------------------------------------------------------

    MailboxForeverDB.Characters[
        fullName
    ] = {

        name =
            fullName,

        class =
            className,

        level =
            level,

        lastSeen =
            time(),

    }

end

-- ----------------------------------------------------------------------------
-- Remove Known Character
-- ----------------------------------------------------------------------------
--
-- Forgets a character (for example, one that was deleted) and clears any
-- profession targets pointing to it.
--
-- Returns:
--   ok                 false if the character is the one logged in
--   clearedProfessions array of profession names whose target was cleared
--
-- ----------------------------------------------------------------------------

function MF:RemoveKnownCharacter(
    characterName
)

    if not characterName then
        return false, {}
    end

    -- The logged-in character would be re-added immediately.

    if characterName ==
       self:GetCurrentCharacterName() then

        return false, {}

    end

    MailboxForeverDB.Characters[
        characterName
    ] = nil

    local cleared = {}

    -- Forgetting the BankAlt clears the choice; its professions then have
    -- no recipient until another BankAlt is chosen.

    if MailboxForeverDB.BankAlt == characterName then

        MailboxForeverDB.BankAlt = nil

        table.insert(
            cleared,
            "BankAlt"
        )

    end

    for profession, target in pairs(
        MailboxForeverDB.ProfessionTargets
    ) do

        if target == characterName then

            MailboxForeverDB.ProfessionTargets[
                profession
            ] = nil

            table.insert(
                cleared,
                profession
            )

        end

    end

    table.sort(
        cleared
    )

    return true, cleared

end

-- ============================================================================
-- Categories
-- ============================================================================

-- Category ID for an item, or nil if unknown.
--
--   1. The player's override, if any.
--   2. A profession reagent whose recipes mostly belong to one profession
--      joins that profession's category (MF.REAGENT_PROFESSION_CATEGORY).
--      Base and refined materials skip this: their recipe counts miss the
--      refining step (Linen Cloth is mostly used as Bolts).
--   3. The item's material type from ForeverCategories.

function MF:GetItemCategory(itemID)

    local view =
        MF.FCView or FC

    local override =
        view:GetItemOverride(
            itemID
        )

    if override then
        return override
    end

    if FC.GetItemTier and
       FC:GetItemTier(itemID) == FC.TIER.REAGENT then

        local profession =
            FC:GetItemMainProfession(
                itemID
            )

        local category =
            profession and
            MF.REAGENT_PROFESSION_CATEGORY[profession]

        if category then
            return category
        end

    end

    return view:GetItemType(itemID)

end

-- ----------------------------------------------------------------------------
-- User Overrides
-- ----------------------------------------------------------------------------
--
-- An override always wins. category may be any category ID, or
-- MF.CATEGORY_NEVER to keep the item out of every category.
-- Bag counts refresh through the library's data-changed callback.
--
-- ----------------------------------------------------------------------------

function MF:SetItemOverride(
    itemID,
    category
)

    (MF.FCView or FC):SetItemOverride(
        itemID,
        category
    )

end

function MF:ClearItemOverride(
    itemID
)

    return (MF.FCView or FC):ClearItemOverride(
        itemID
    )

end

function MF:ClearAllItemOverrides()

    return (MF.FCView or FC):ClearAllItemOverrides()

end

-- ----------------------------------------------------------------------------
-- Share Overrides
-- ----------------------------------------------------------------------------
--
-- On (default): overrides are shared with Bank-it Forever, newest change
-- wins. Off: Mailbox Forever keeps its own. Saved by the library in
-- MailboxForeverDB.ShareOverrides.
--
-- ----------------------------------------------------------------------------

function MF:IsSharingOverrides()

    local view = MF.FCView

    return not (view and view.IsSharingOverrides) or
           view:IsSharingOverrides()

end

function MF:SetShareOverrides(
    share
)

    local view = MF.FCView

    if view and view.SetShareOverrides then

        view:SetShareOverrides(
            share
        )

    end


end

-- Display name for a category ID, including the "never mail" override.

function MF:GetOverrideCategoryName(
    category
)

    if category == MF.CATEGORY_NEVER then
        return L["Never Mail"]
    end

    return self:GetCategoryName(
        category
    )

end
