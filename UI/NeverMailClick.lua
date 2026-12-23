-- ============================================================================
-- Mailbox Forever
-- NeverMailClick.lua
--
-- Never Mail by modifier click:
--
--   Hold the chosen key (Alt by default) and left-click an item in your
--   bags. The item is never placed in any category. Do it again to undo.
--
-- The key is chosen on the settings page (Alt, Ctrl, Shift, or Off).
--
-- Works by hooking Blizzard's modified-click handler after it runs
-- (hooksecurefunc), so it never blocks or changes normal behavior.
-- Shift-click still links items in chat and Ctrl-click still opens the
-- Dressing Room for gear; Alt-click has no default action, so it is the
-- default.
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

-- ============================================================================
-- Click Check
-- ============================================================================
--
-- True only for a left click with exactly the chosen key held.
--
-- ============================================================================

local function IsNeverMailClick()

    local modifier =
        MF:GetNeverMailModifier()

    if modifier == "OFF" then
        return false
    end

    if GetMouseButtonClicked and
       GetMouseButtonClicked() ~= "LeftButton" then

        return false

    end

    local alt   = IsAltKeyDown()
    local ctrl  = IsControlKeyDown()
    local shift = IsShiftKeyDown()

    if modifier == "ALT" then
        return alt and not ctrl and not shift
    end

    if modifier == "CTRL" then
        return ctrl and not alt and not shift
    end

    if modifier == "SHIFT" then
        return shift and not alt and not ctrl
    end

    return false

end

-- ============================================================================
-- Toggle
-- ============================================================================

local function ToggleNeverMail(
    itemID,
    itemLink
)

    if MailboxForeverDB.Overrides[itemID] ==
       MF.CATEGORY_NEVER then

        MF:ClearItemOverride(
            itemID
        )

        MF.Compat:Print(
            string.format(
                L["%s can be mailed again."],
                itemLink
            )
        )

    else

        MF:SetItemOverride(
            itemID,
            MF.CATEGORY_NEVER
        )

        MF.Compat:Print(
            string.format(
                L["%s will never be mailed."],
                itemLink
            )
        )

    end

    if MF.RefreshHelpPanel then
        MF:RefreshHelpPanel()
    end

end

local function OnModifiedItemClick(
    itemLink
)

    if type(itemLink) ~= "string" or
       not IsNeverMailClick() then

        return

    end

    local itemID =
        tonumber(
            string.match(
                itemLink,
                "item:(%d+)"
            )
        )

    if itemID then

        ToggleNeverMail(
            itemID,
            itemLink
        )

    end

end

-- ============================================================================
-- Hook
-- ============================================================================
--
-- Prefer the shared modified-click handler (bags call it with the item
-- link). Older clients: hook the bag button's modified-click function.
--
-- ============================================================================

if HandleModifiedItemClick then

    hooksecurefunc(
        "HandleModifiedItemClick",
        OnModifiedItemClick
    )

elseif ContainerFrameItemButton_OnModifiedClick then

    hooksecurefunc(
        "ContainerFrameItemButton_OnModifiedClick",
        function(self, button)

            if button ~= "LeftButton" then
                return
            end

            OnModifiedItemClick(
                MF.Compat:GetBagItemLink(
                    self:GetParent():GetID(),
                    self:GetID()
                )
            )

        end
    )

end
