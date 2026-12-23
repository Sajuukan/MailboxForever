-- ============================================================================
-- Mailbox Forever
-- Compat.lua
--
-- WoW Forever (16001) compatibility layer.
--
-- All Blizzard API calls that may differ between client versions should be
-- accessed through this layer whenever possible.
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever

MF.Compat = {}

-- ============================================================================
-- Mailbox
-- ============================================================================

function MF.Compat:IsMailboxOpen()

    return MailFrame and MailFrame:IsVisible()

end

function MF.Compat:IsSendMailVisible()

    return SendMailFrame and SendMailFrame:IsVisible()

end

function MF.Compat:GetMaxAttachments()

    if ATTACHMENTS_MAX_SEND then
        return ATTACHMENTS_MAX_SEND
    end

    return MF.DEFAULT_MAX_ATTACHMENTS

end

-- ============================================================================
-- Mail Attachments
-- ============================================================================

function MF.Compat:AttachContainerItem(
    bag,
    slot
)

    if not bag or
       not slot then

        return false

    end

    if not C_Container or
       not C_Container.PickupContainerItem or
       not ClickSendMailItemButton then

        return false

    end

    -- -----------------------------------------------------------------------
    -- Never disturb something the player is already holding
    -- -----------------------------------------------------------------------

    if CursorHasItem and
       CursorHasItem() then

        return false

    end

    -- -----------------------------------------------------------------------
    -- Pick Up
    -- -----------------------------------------------------------------------

    C_Container.PickupContainerItem(
        bag,
        slot
    )

    if CursorHasItem and
       not CursorHasItem() then

        return false

    end

    -- -----------------------------------------------------------------------
    -- Drop Into Mail
    -- -----------------------------------------------------------------------

    ClickSendMailItemButton()

    -- Still holding it means the mail did not accept it.

    if CursorHasItem and
       CursorHasItem() then

        ClearCursor()

        return false

    end

    return true

end

-- ----------------------------------------------------------------------------
-- Attachment Slot State
-- ----------------------------------------------------------------------------
--
-- True if the Send Mail attachment slot holds an item.
-- Uses GetSendMailItem (verified on WoW Forever: returns the item name).
--
-- ----------------------------------------------------------------------------

function MF.Compat:HasSendMailItem(
    slot
)

    if not slot or
       not GetSendMailItem then

        return false

    end

    return GetSendMailItem(
        slot
    ) ~= nil

end

-- ============================================================================
-- Bag Functions
-- ============================================================================

function MF.Compat:GetBagSlotCount(bag)

    if C_Container and
       C_Container.GetContainerNumSlots then

        return
            C_Container.GetContainerNumSlots(bag)
            or 0

    end

    return 0

end

function MF.Compat:GetBagItemLink(bag, slot)

    if C_Container and
       C_Container.GetContainerItemLink then

        local link =
            C_Container.GetContainerItemLink(
                bag,
                slot
            )

        return link

    end

    return nil

end

function MF.Compat:GetBagItemInfo(bag, slot)

    if not C_Container or
       not C_Container.GetContainerItemInfo then

        return nil

    end

    local info =
        C_Container.GetContainerItemInfo(
            bag,
            slot
        )

    if not info then
        return nil
    end

    return {

        texture =
            info.iconFileID,

        count =
            info.stackCount,

        locked =
            info.isLocked,

        quality =
            info.quality,

        readable =
            false,

    }

end

-- ----------------------------------------------------------------------------
-- Bag Item Lock State
-- ----------------------------------------------------------------------------
--
-- Items already attached to mail (or on the cursor) are locked.
-- Live check: does not rely on cached bag records.
--
-- ----------------------------------------------------------------------------

function MF.Compat:IsBagItemLocked(
    bag,
    slot
)

    local info =
        self:GetBagItemInfo(
            bag,
            slot
        )

    return info ~= nil and
           info.locked == true

end

-- ============================================================================
-- Cursor
-- ============================================================================

-- Returns itemID, itemLink if the cursor is holding an item, else nil.

function MF.Compat:GetCursorItem()

    if not GetCursorInfo then
        return nil
    end

    local cursorType,
          itemID,
          itemLink =
        GetCursorInfo()

    if cursorType ~= "item" then
        return nil
    end

    return itemID, itemLink

end

function MF.Compat:ClearCursor()

    if ClearCursor then
        ClearCursor()
    end

end

-- ============================================================================
-- Item Functions
-- ============================================================================

function MF.Compat:GetItemInfo(itemID)

    if not C_Item or
       not C_Item.GetItemInfo then

        return nil

    end

    return C_Item.GetItemInfo(itemID)

end

-- ----------------------------------------------------------------------------
-- Item Class IDs
-- ----------------------------------------------------------------------------
--
-- Returns classID, subclassID, itemType, itemSubType.
--
-- classID / subclassID are locale-independent (use these for logic).
-- itemType / itemSubType are display names (use these for output only).
--
-- Prefers GetItemInfoInstant, which works even when the item is not yet
-- cached by the client. Falls back to GetItemInfo.
--
-- ----------------------------------------------------------------------------

function MF.Compat:GetItemClassIDs(
    itemID
)

    if not itemID or
       not C_Item then

        return nil

    end

    if C_Item.GetItemInfoInstant then

        local _,
              itemType,
              itemSubType,
              _, _,
              classID,
              subclassID =
            C_Item.GetItemInfoInstant(
                itemID
            )

        if classID then

            return classID, subclassID, itemType, itemSubType

        end

    end

    if C_Item.GetItemInfo then

        local _, _, _, _, _,
              itemType,
              itemSubType,
              _, _, _, _,
              classID,
              subclassID =
            C_Item.GetItemInfo(
                itemID
            )

        return classID, subclassID, itemType, itemSubType

    end

    return nil

end

-- ============================================================================
-- Item Binding
-- ============================================================================
--
-- Uses the game's own binding data (verified on WoW Forever):
--
--   C_Item.IsBound(ItemLocation)   true for soulbound and quest items
--   bindType (GetItemInfo #14)     4 = Quest Item
--
-- Account-bound items are NOT treated as soulbound: they can be mailed
-- between your own characters.
--
-- No tooltip scanning, so it is fast and language-independent.
--
-- ============================================================================

local BIND_TYPE_QUEST = 4

-- ----------------------------------------------------------------------------
-- Item Binding Check
-- ----------------------------------------------------------------------------
--
-- Returns:
--
--   {
--       soulbound = true/false,
--       questItem = true/false,
--   }
--
-- Either flag means the item cannot be mailed.
--
-- ----------------------------------------------------------------------------

function MF.Compat:GetItemBinding(
    bag,
    slot
)

    local binding = {

        soulbound = false,

        questItem = false,

    }

    if not bag or
       not slot or
       not C_Item or
       not C_Container or
       not C_Container.GetContainerItemID then

        return binding

    end

    local itemID =
        C_Container.GetContainerItemID(
            bag,
            slot
        )

    -- Empty slot
    if not itemID then
        return binding
    end

    -- -----------------------------------------------------------------------
    -- Quest Item
    -- -----------------------------------------------------------------------

    if C_Item.GetItemInfo then

        local bindType =
            select(
                14,
                C_Item.GetItemInfo(
                    itemID
                )
            )

        binding.questItem =
            bindType == BIND_TYPE_QUEST

    end

    -- -----------------------------------------------------------------------
    -- Soulbound (excluding account-bound)
    -- -----------------------------------------------------------------------

    if ItemLocation and
       C_Item.IsBound then

        local location =
            ItemLocation:CreateFromBagAndSlot(
                bag,
                slot
            )

        if location and
           C_Item.IsBound(
               location
           ) then

            local accountBound =
                C_Item.IsItemBindToAccount and
                C_Item.IsItemBindToAccount(
                    itemID
                )

            binding.soulbound =
                not accountBound

        end

    end

    return binding

end

-- ============================================================================
-- Mail Recipient
-- ============================================================================

function MF.Compat:SetRecipient(name)

    if not SendMailNameEditBox then
        return
    end

    SendMailNameEditBox:SetText(name)

end

function MF.Compat:FocusRecipient()

    if not SendMailNameEditBox then
        return
    end

    SendMailNameEditBox:SetFocus()

end

-- ============================================================================
-- Mail Subject
-- ============================================================================

function MF.Compat:SetSubject(subject)

    if not SendMailSubjectEditBox then
        return
    end

    SendMailSubjectEditBox:SetText(subject)

end

-- ============================================================================
-- Chat Output
-- ============================================================================

function MF.Compat:Print(message)

    if DEFAULT_CHAT_FRAME then

        DEFAULT_CHAT_FRAME:AddMessage(
            "|cff33ff99Mailbox Forever|r: " ..
            tostring(message)
        )

    end

end

function MF.Compat:Debug(message)

    if not MF.DEBUG then
        return
    end

    self:Print("[DEBUG] " .. tostring(message))

end
