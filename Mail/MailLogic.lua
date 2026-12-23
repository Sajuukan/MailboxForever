-- ============================================================================
-- Mailbox Forever
-- MailLogic.lua
--
-- Mail attachment and recipient management.
--
-- Responsible for:
--   - Mail attachment operations
--   - Attachment validation (soulbound / quest / locked)
--   - Attachment slot tracking
--   - Category attachment requests
--   - Recipient handling and profession target lookup
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

MF.MailLogic = {}

-- ============================================================================
-- Mailbox Validation
-- ============================================================================

function MF:IsMailboxReady()

    if not MF.Compat:IsMailboxOpen() then
        return false
    end

    if not MF.Compat:IsSendMailVisible() then
        return false
    end

    return true
end

-- ============================================================================
-- Attachment Slot Helpers
-- ============================================================================

function MF:GetAttachmentCount()

    local count = 0

    local maxAttachments =
        MF.Compat:GetMaxAttachments()

    for slot = 1, maxAttachments do

        if MF.Compat:HasSendMailItem(
            slot
        ) then

            count = count + 1

        end

    end

    return count
end

function MF:GetRemainingAttachmentSlots()

    local maxAttachments =
        MF.Compat:GetMaxAttachments()

    return maxAttachments -
           self:GetAttachmentCount()
end

function MF:IsAttachmentFull()

    return self:GetRemainingAttachmentSlots() <= 0
end

-- ============================================================================
-- Item Validation
-- ============================================================================

function MF:IsItemMailable(
    bag,
    slot
)

    if not bag or
       not slot then

        return false

    end

    local binding =
        MF.Compat:GetItemBinding(
            bag,
            slot
        )

    if binding.soulbound then

        MF.Compat:Debug(
            "Blocked Soulbound Item"
        )

        return false

    end

    if binding.questItem then

        MF.Compat:Debug(
            "Blocked Quest Item"
        )

        return false

    end

    local itemLink =
        MF.Compat:GetBagItemLink(
            bag,
            slot
        )

    MF.Compat:Debug(
        "Mailable: " ..
        tostring(itemLink)
    )

    return true

end

-- ============================================================================
-- Attachment Functions
-- ============================================================================

function MF:AttachItem(
    bag,
    slot
)

    if not self:IsMailboxReady() then
        return false
    end

    if self:IsAttachmentFull() then
        return false
    end

    if MF.Compat:IsBagItemLocked(
        bag,
        slot
    ) then

        MF.Compat:Debug(
            "Skipped Locked Item"
        )

        return false

    end

    if not self:IsItemMailable(
        bag,
        slot
    ) then

        return false

    end

    return MF.Compat:AttachContainerItem(
        bag,
        slot
    )

end


-- ============================================================================
-- Category Attachment
-- ============================================================================

function MF:AttachCategory(category)

    if not category then
        return 0
    end

    if not self:IsMailboxReady() then
        return 0
    end

    local attached = 0
    local skipped = 0

    local candidates =
        self:GetAttachmentCandidates(
            category
        )

    for _, item in ipairs(
        candidates
    ) do

        if self:IsAttachmentFull() then
            break
        end

        local success =
            self:AttachItem(
                item.bag,
                item.slot
            )

        if success then

            attached =
                attached + 1

        else

            skipped =
                skipped + 1

        end

    end

    MF.Compat:Print(

        string.format(

            L["%d attached, %d skipped."],

            attached,
            skipped

        )

    )

    return attached

end

-- ============================================================================
-- Recipient Functions
-- ============================================================================

function MF:SetRecipient(name)

    MF.Compat:SetRecipient(name)
end

-- ============================================================================
-- Profession Target Lookup
-- ============================================================================

function MF:GetCategoryProfession(
    category
)

    if not category then
        return nil
    end

    return MF.CATEGORY_PROFESSION_MAP[
        category
    ]

end

function MF:GetCategoryTarget(
    category
)

    local professions =
        self:GetCategoryProfession(
            category
        )

    if not professions then
        return nil
    end

    -- -----------------------------------------------------------------------
    -- Single profession
    -- -----------------------------------------------------------------------

    if type(professions) ~= "table" then

        return (
            self:ResolveProfessionTarget(
                professions
            )
        )

    end

    -- -----------------------------------------------------------------------
    -- Priority list: first configured target wins
    -- -----------------------------------------------------------------------

    -- A named character beats the BankAlt default, so the BankAlt is
    -- used only if no profession in the list has its own character.

    local bankAlt = nil

    for _, profession in ipairs(
        professions
    ) do

        local target, fromBankAlt =
            self:ResolveProfessionTarget(
                profession
            )

        if target then

            if not fromBankAlt then
                return target
            end

            bankAlt =
                bankAlt or target

        end

    end

    return bankAlt

end
