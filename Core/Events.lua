-- ============================================================================
-- Mailbox Forever
-- Events.lua
--
-- Event registration and event handling.
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever

-- ============================================================================
-- Event Frame
-- ============================================================================

MF.EventFrame = CreateFrame("Frame")

-- ============================================================================
-- Event Handlers
-- ============================================================================

function MF:OnAddonLoaded(loadedName)

    if loadedName ~= addonName then
        return
    end

    self:Initialize()

    self.Initialized = true

    -- Skins (only when the Skin-it Forever library is installed).

    MF.Skin:Register()

    MF.Compat:Debug(
        "ADDON_LOADED processed."
    )
end

function MF:OnMailShow()

    MF.Compat:Debug(
        "Mailbox opened."
    )

    if self.BuildBagCache then

        self:BuildBagCache()

    end

end


function MF:OnMailClosed()

    MF.Compat:Debug(
        "Mailbox closed."
    )

    if self.ClearBagCache then
        self:ClearBagCache()
    end

end

-- ============================================================================
-- Item Info Received
-- ============================================================================
--
-- The client loads item data on demand. When a bag scan sees an item whose
-- data is not loaded yet, it cannot be categorized and is tracked as
-- unknown (often with a placeholder name like "Item 10441").
--
-- When the data arrives, re-resolve that item right away:
--   - If it now has a category, it leaves the unknown list.
--   - If it is still unknown, its real name replaces the placeholder.
--
-- Then mark the bag cache dirty so the next read picks up the change.
-- Only items already on the unknown list are touched, so this is cheap.
--
-- ============================================================================

function MF:OnItemInfoReceived(
    itemID,
    success
)

    if not itemID or
       not success then

        return

    end

    if not MailboxForeverDB or
       not MailboxForeverDB.UnknownItems or
       not MailboxForeverDB.UnknownItems[itemID] then

        return

    end

    self:GetItemCategory(
        itemID
    )

    if self.ClearBagCache then

        self:ClearBagCache()

    end

end

-- ============================================================================
-- Event Dispatch
-- ============================================================================
--
-- One frame (MF.EventFrame) and one handler per event, keyed by event
-- name. Every event in this table is registered below.
--
-- ============================================================================

local EVENT_HANDLERS = {

    ADDON_LOADED = function(addonLoaded)

        MF:OnAddonLoaded(addonLoaded)

    end,

    MAIL_SHOW = function()

        MF:OnMailShow()

    end,

    MAIL_CLOSED = function()

        MF:OnMailClosed()

    end,

    GET_ITEM_INFO_RECEIVED = function(itemID, success)

        MF:OnItemInfoReceived(
            itemID,
            success
        )

    end,

    -- BAG_UPDATE fires once per bag, often several times in a row.
    -- Only mark the cache dirty here; the next read rebuilds it once.

    BAG_UPDATE = function()

        if MF.ClearBagCache then
            MF:ClearBagCache()
        end

    end,

    -- Attaching an item to mail locks it in your bags. Refresh the
    -- category counts so attached items stop being counted.

    ITEM_LOCK_CHANGED = function()

        if MF.RequestCategoryButtonRefresh then
            MF:RequestCategoryButtonRefresh()
        end

    end,

}

MF.EventFrame:SetScript(
    "OnEvent",
    function(_, event, ...)

        local handler =
            EVENT_HANDLERS[event]

        if handler then
            handler(...)
        end

    end
)

-- ============================================================================
-- Event Registration
-- ============================================================================
--
-- C_EventUtils.IsEventValid skips an event this client doesn't have
-- (RegisterEvent would throw).
--
-- ============================================================================

for event in pairs(
    EVENT_HANDLERS
) do

    if not C_EventUtils or
       not C_EventUtils.IsEventValid or
       C_EventUtils.IsEventValid(event) then

        MF.EventFrame:RegisterEvent(
            event
        )

    end

end
