-- ============================================================================
-- Mailbox Forever
-- BagScanner.lua
--
-- Responsible for:
--   - Scanning all player bags
--   - Building item records
--   - Category filtering
--   - Category summaries
--
-- Does NOT:
--   - Attach mail
--   - Create UI
--   - Manage mailbox operations
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever

MF.BagScanner = {}

-- ============================================================================
-- Item ID Extraction
-- ============================================================================

local function GetItemID(itemLink)

    if not itemLink then
        return nil
    end

    local itemID =
        string.match(
            itemLink,
            "item:(%d+)"
        )

    if itemID then
        return tonumber(itemID)
    end

    return nil
end

-- ============================================================================
-- Item Record Creation
-- ============================================================================

local function CreateItemRecord(
    bag,
    slot
)

    local itemLink =
        MF.Compat:GetBagItemLink(
            bag,
            slot
        )

    if not itemLink then
        return nil
    end

    local itemID =
        GetItemID(itemLink)

    if not itemID then
        return nil
    end

    local itemInfo =
        MF.Compat:GetBagItemInfo(
            bag,
            slot
        )

    local name,
          link,
          quality,
          level,
          reqLevel,
          class,
          subclass =
        MF.Compat:GetItemInfo(
            itemID
        )

    local category =
        MF:GetItemCategory(
            itemID
        )

    -- -----------------------------------------------------------------------
    -- Binding (tooltip scan)
    --
    -- Only categorized items are scanned. Uncategorized items never
    -- appear in category displays, so scanning them is wasted work.
    -- -----------------------------------------------------------------------

    local soulbound = false
    local questItem = false

    if category then

        local binding =
            MF.Compat:GetItemBinding(
                bag,
                slot
            )

        soulbound = binding.soulbound
        questItem = binding.questItem

    end

    return {

        itemID = itemID,

        name = name,

        link = itemLink,

        category = category,

        class = class,

        subclass = subclass,

        soulbound = soulbound,

        questItem = questItem,

        mailable =
            not soulbound and
            not questItem,

        count =
            itemInfo and
            itemInfo.count or 1,

        texture =
            itemInfo and
            itemInfo.texture or nil,

        quality =
            itemInfo and
            itemInfo.quality or nil,

        bag = bag,

        slot = slot,

    }

end

-- ============================================================================
-- Full Bag Scan
-- ============================================================================

function MF:GetBagItems()

    if self.BagCache and
       not self.BagCacheDirty then
        return self.BagCache
    end

    local items = {}

    for bag = 0, 5 do

        local slots =
            MF.Compat:GetBagSlotCount(
                bag
            )

        for slot = 1, slots do

            local item =
                CreateItemRecord(
                    bag,
                    slot
                )

            if item then

                table.insert(
                    items,
                    item
                )

            end

        end

    end

    self.BagCache =
        items

    self.BagCacheDirty =
        false

    return items

end

function MF:ClearBagCache()

    self.BagCache = nil

    self.BagCacheDirty = true

    -- Let the UI know (bag change, override change, cache reset).
    -- Defined by CategoryButtons.lua; the scanner never touches UI itself.

    if self.OnBagDataChanged then
        self:OnBagDataChanged()
    end

end

function MF:BuildBagCache()

    self:ClearBagCache()

    self:GetBagItems()

end

-- ============================================================================
-- Category Filtering
-- ============================================================================
--
-- Returns only MAILABLE items in the category.
-- Soulbound and quest items are excluded from counts, tooltips, and
-- attachment lists for every category.
--
-- ============================================================================

function MF:GetItemsByCategory(
    category
)

    local items =
        self:GetBagItems()

    local results = {}

    for _, item in ipairs(
        items
    ) do

        if item.category == category and
           item.mailable then

            table.insert(
                results,
                item
            )

        end

    end

    return results

end

-- ============================================================================
-- Stack Count
-- ============================================================================

function MF:GetStackCountByCategory(
    category
)

    return #self:GetItemsByCategory(
        category
    )

end

-- ============================================================================
-- Item Count
-- ============================================================================

function MF:GetItemCountByCategory(
    category
)

    local count = 0

    local items =
        self:GetItemsByCategory(
            category
        )

    for _, item in ipairs(
        items
    ) do

        count =
            count +
            (item.count or 0)

    end

    return count

end

-- ============================================================================
-- Attachment Candidates
-- ============================================================================
--
-- Returns items sorted for mailbox attachment.
--
-- Largest stacks first.
--
-- ============================================================================

function MF:GetAttachmentCandidates(
    category
)

    local items =
        self:GetItemsByCategory(
            category
        )

    table.sort(

        items,

        function(a, b)

            local countA =
                a.count or 0

            local countB =
                b.count or 0

            return countA > countB
        end
    )

    return items
end

-- ============================================================================
-- Category Summary
-- ============================================================================

function MF:GetCategorySummary()

    local summary = {}

    for _,
        categoryInfo
    in ipairs(MF.Categories) do

        local category =
            categoryInfo.id

        summary[category] = {

            stacks =
                self:GetStackCountByCategory(
                    category
                ),

            items =
                self:GetItemCountByCategory(
                    category
                ),
        }
    end

    return summary
end
