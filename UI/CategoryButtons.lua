-- ============================================================================
-- Mailbox Forever
-- CategoryButtons.lua
--
-- Dynamic category button creation.
--
-- All buttons are generated from CategoryDefinitions.lua.
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

MF.CategoryButtons = {}

-- ============================================================================
-- Button Storage
-- ============================================================================

MF.Buttons = {}

-- ============================================================================
-- Tooltip Summary
-- ============================================================================

local function AddCategorySummary(
    categoryID
)

    local itemCount =
        MF:GetItemCountByCategory(
            categoryID
        )

    local stackCount =
        MF:GetStackCountByCategory(
            categoryID
        )

    MF.UIHelpers:AddTooltipLine(
        string.format(
            L["%s stack(s)"],
            "|cff00ff00" .. tostring(stackCount) .. "|r"
        )
    )

    MF.UIHelpers:AddTooltipLine(
        string.format(
            L["%s total item(s)"],
            "|cff00ff00" .. tostring(itemCount) .. "|r"
        )
    )

end

-- ============================================================================
-- Tooltip Items
-- ============================================================================

local function AddCategoryItems(
    categoryID
)

    local items =
        MF:GetItemsByCategory(
            categoryID
        )

    table.sort(
        items,
        function(a, b)
            return
                (a.count or 0) >
                (b.count or 0)
        end
    )

    local displayed = 0
    local maxDisplay = 10

    for _, item in ipairs(
        items
    ) do

        displayed =
            displayed + 1

        if displayed >
           maxDisplay then
            break
        end

        MF.UIHelpers:AddTooltipLine(
            "|cffffd100" ..
            tostring(item.name) ..
            "|r |cff00ff00x" ..
            tostring(item.count) ..
            "|r"
        )

    end

    if #items >
       maxDisplay then

        MF.UIHelpers:AddTooltipLine(
            "...",
            0.7,
            0.7,
            0.7
        )

    end

end

-- ============================================================================
-- Tooltip Overrides
-- ============================================================================
--
-- Items the player has overridden into this category: the first few by
-- name, then a count of the rest (the Help page has the full list).
--
-- ============================================================================

local MAX_OVERRIDES_SHOWN = 8

local function AddCategoryOverrides(
    categoryID
)

    local names = {}

    for itemID, category in pairs(
        MailboxForeverDB.Overrides or {}
    ) do

        if category == categoryID then

            table.insert(
                names,
                MF.Compat:GetItemInfo(
                    itemID
                ) or
                string.format(
                    L["Item %d"],
                    itemID
                )
            )

        end

    end

    if #names == 0 then
        return
    end

    table.sort(
        names
    )

    MF.UIHelpers:AddTooltipLine(
        string.format(
            L["Item overrides (%d)"],
            #names
        ),
        1,
        0.82,
        0
    )

    for index = 1, math.min(
        #names,
        MAX_OVERRIDES_SHOWN
    ) do

        MF.UIHelpers:AddTooltipLine(
            names[index],
            0.9,
            0.9,
            0.9
        )

    end

    if #names > MAX_OVERRIDES_SHOWN then

        MF.UIHelpers:AddTooltipLine(
            string.format(
                L["+%d more (see Help & Overrides)"],
                #names - MAX_OVERRIDES_SHOWN
            ),
            0.7,
            0.7,
            0.7
        )

    end

    MF.UIHelpers:AddTooltipLine(
        " "
    )

end

-- ============================================================================
-- Category Tooltip
-- ============================================================================

local function BuildCategoryTooltip(
    categoryID,
    owner
)

    GameTooltip:SetOwner(
        owner,
        "ANCHOR_RIGHT"
    )

    local category =
        MF:GetCategory(
            categoryID
        )

    if not category then

        GameTooltip:Show()

        return

    end

    GameTooltip:SetText(
        category.name
    )

    local target =
        MF:GetCategoryTarget(
            categoryID
        )

    MF.UIHelpers:AddTooltipLine(
        " "
    )

    if target and
       target ~= "" then

        MF.UIHelpers:AddTooltipLine(
            string.format(
                L["Target: %s"],
                "|cff00ff00" .. target .. "|r"
            )
        )

    else

        MF.UIHelpers:AddTooltipLine(
            string.format(
                L["Target: %s"],
                "|cffff4040" .. L["Not Configured"] .. "|r"
            )
        )

    end

    MF.UIHelpers:AddTooltipLine(
        " "
    )

    AddCategorySummary(
        categoryID
    )

    MF.UIHelpers:AddTooltipLine(
        " "
    )

    AddCategoryItems(
        categoryID
    )

    MF.UIHelpers:AddTooltipLine(
        " "
    )

    AddCategoryOverrides(
        categoryID
    )

    MF.UIHelpers:AddTooltipLine(
        string.format(
            L["Drop an item here to always sort it into %s."],
            category.name
        ),
        0.6,
        0.6,
        0.6
    )

    GameTooltip:Show()

end

-- ============================================================================
-- Category Tooltip Events
-- ============================================================================

local function ShowCategoryTooltip(
    button
)

    BuildCategoryTooltip(
        button.CategoryID,
        button
    )

end

local function HideCategoryTooltip()

    GameTooltip:Hide()

end

-- ============================================================================
-- Mail Preparation
-- ============================================================================

local function PrepareMailForCategory(
    categoryID,
    mouseButton
)

    local category =
        MF:GetCategory(
            categoryID
        )

    if category then

        MF.Compat:SetSubject(
            string.format(
                L["%s Materials"],
                category.name
            )
        )

    end

    if mouseButton ==
       "RightButton" then

        local recipient =
            MF:GetCategoryTarget(
                categoryID
            )

        if recipient and
           recipient ~= "" then

            MF:SetRecipient(
                recipient
            )

            MF:ShowMailStatus(
                string.format(
                    L["Sending to: %s"],
                    "|cff00ff00" .. recipient .. "|r"
                )
            )

        elseif category then

            MF:ShowMailStatus(
                "|cffff4040" ..
                string.format(
                    L["No target set for %s."],
                    category.name
                ) ..
                "|r"
            )

        end

    end

end

-- ============================================================================
-- Mail Completion
-- ============================================================================

local function CompleteMailAction(
    categoryID,
    mouseButton,
    attached
)

    if mouseButton ==
       "LeftButton" then

        MF.Compat:FocusRecipient()

    end

    MF.Compat:Print(
        string.format(
            L["Attached %d stack(s) of %s"],
            attached,
            MF:GetCategoryName(
                categoryID
            )
        )
    )

end

-- ============================================================================
-- Item Override (drop an item on a button)
-- ============================================================================
--
-- If the cursor holds an item, assign it to categoryID as a user override
-- and put it back. Returns true if an item was assigned.
--
-- Shared with MailUI's "Never Mail" button (categoryID = MF.CATEGORY_NEVER).
--
-- ============================================================================

function MF:AssignCursorItem(
    categoryID
)

    local itemID,
          itemLink =
        MF.Compat:GetCursorItem()

    if not itemID then
        return false
    end

    MF:SetItemOverride(
        itemID,
        categoryID
    )

    MF.Compat:ClearCursor()

    local itemText =
        itemLink or
        string.format(
            L["Item %d"],
            itemID
        )

    if categoryID == MF.CATEGORY_NEVER then

        MF.Compat:Print(
            string.format(
                L["%s will never be mailed."],
                itemText
            )
        )

    else

        MF.Compat:Print(
            string.format(
                L["%s will always sort into %s."],
                itemText,
                MF:GetCategoryName(
                    categoryID
                )
            )
        )

    end

    if MF.RefreshHelpPanel then
        MF:RefreshHelpPanel()
    end

    return true

end

local function OnReceiveDrag(
    self
)

    MF:AssignCursorItem(
        self.CategoryID
    )

end

-- ============================================================================
-- Button State (counts + dimming)
-- ============================================================================
--
-- Each button shows how many stacks are ready to attach. Items already
-- attached to the mail are locked in your bags and are not counted.
-- Categories with nothing ready are dimmed (grey icon and name).
--
-- Refreshes run while the mail window is open: on open, on bag changes,
-- on item lock changes (attaching), and on override changes. Several
-- requests in a row are combined into one refresh.
--
-- ============================================================================

local LABEL_COLOR_NORMAL = { 1.0, 0.82, 0.0 }   -- default gold
local LABEL_COLOR_EMPTY  = { 0.5, 0.5, 0.5 }    -- dimmed grey

local REFRESH_DELAY = 0.1

local refreshPending = false

local function CountReadyStacks(
    categoryID
)

    local count = 0

    for _, item in ipairs(
        MF:GetItemsByCategory(
            categoryID
        )
    ) do

        if not MF.Compat:IsBagItemLocked(
            item.bag,
            item.slot
        ) then

            count = count + 1

        end

    end

    return count

end

local function UpdateCategoryButton(
    button
)

    local count =
        CountReadyStacks(
            button.CategoryID
        )

    local isEmpty =
        count == 0

    button.Count:SetText(
        isEmpty and "" or tostring(count)
    )

    button.Icon:SetDesaturated(
        isEmpty
    )

    local color =
        isEmpty and
        LABEL_COLOR_EMPTY or
        LABEL_COLOR_NORMAL

    button.Label:SetTextColor(
        color[1],
        color[2],
        color[3]
    )

    -- A skin recolours the tile and its text (no change in Default).

    MF.Skin:PaintTile(
        button,
        isEmpty
    )

end

function MF:RefreshCategoryButtons()

    for _, button in ipairs(
        MF.Buttons
    ) do

        UpdateCategoryButton(
            button
        )

    end

end

function MF:RequestCategoryButtonRefresh()

    if not self.MailFrame or
       not self.MailFrame:IsShown() then

        return

    end

    if not C_Timer or
       not C_Timer.After then

        self:RefreshCategoryButtons()

        return

    end

    if refreshPending then
        return
    end

    refreshPending = true

    C_Timer.After(
        REFRESH_DELAY,
        function()

            refreshPending = false

            MF:RefreshCategoryButtons()

        end
    )

end

-- Called by BagScanner whenever bag data changes.

function MF:OnBagDataChanged()

    self:RequestCategoryButtonRefresh()

end

-- ============================================================================
-- Click Handler
-- ============================================================================

local function OnClick(
    self,
    mouseButton
)

    local categoryID =
        self.CategoryID

    -- Clicking with an item on the cursor assigns it instead of mailing.

    if MF:AssignCursorItem(
        categoryID
    ) then

        return

    end

    PrepareMailForCategory(
        categoryID,
        mouseButton
    )

    local attached =
        MF:AttachCategory(
            categoryID
        )

    CompleteMailAction(
        categoryID,
        mouseButton,
        attached
    )

end

-- ============================================================================
-- Category Button Icon
-- ============================================================================

local function CreateCategoryButtonIcon(
    button,
    category
)

    local texture =
        button:CreateTexture(
            nil,
            "ARTWORK"
        )

    texture:SetWidth(
        MF.BUTTON_SIZE
    )

    texture:SetHeight(
        MF.BUTTON_SIZE
    )

    texture:SetPoint(
        "LEFT",
        button,
        "LEFT",
        MF.BUTTON_PADDING,
        0
    )

    texture:SetTexture(
        category.icon
    )

    return texture

end

-- ============================================================================
-- Category Button Count
-- ============================================================================
--
-- Stack count in the icon's bottom-right corner, like bag item counts.
--
-- ============================================================================

local function CreateCategoryButtonCount(
    button,
    icon
)

    local count =
        button:CreateFontString(
            nil,
            "OVERLAY",
            "NumberFontNormal"
        )

    count:SetPoint(
        "BOTTOMRIGHT",
        icon,
        "BOTTOMRIGHT",
        -2,
        2
    )

    count:SetJustifyH(
        "RIGHT"
    )

    return count

end

-- ============================================================================
-- Category Button Label
-- ============================================================================

local function CreateCategoryButtonLabel(
    button,
    icon,
    category
)

    local label =
        button:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontNormalSmall"
        )

    label:SetPoint(
        "LEFT",
        icon,
        "RIGHT",
        6,
        0
    )

    label:SetWidth(
        MF.BUTTON_LABEL_WIDTH
    )

    label:SetJustifyH(
        "LEFT"
    )

    label:SetText(
        category.name
    )

    return label

end

-- ============================================================================
-- Category Button Position
-- ============================================================================

local function SetCategoryButtonPosition(
    button,
    parent,
    index
)

    local row =
        math.floor(
            (index - 1) /
            MF.BUTTONS_PER_ROW
        )

    local column =
        (index - 1) -
        (
            row *
            MF.BUTTONS_PER_ROW
        )

    button:SetPoint(
        "TOPLEFT",
        parent,
        "TOPLEFT",
        column *
        (
            MF.BUTTON_CELL_WIDTH +
            MF.BUTTON_SPACING
        ),
        -(
            row *
            (
                MF.BUTTON_HEIGHT +
                MF.BUTTON_SPACING
            )
        )
    )

end

-- ============================================================================
-- Category Button Events
-- ============================================================================

local function RegisterCategoryButtonEvents(
    button
)

    button:RegisterForClicks(
        "LeftButtonUp",
        "RightButtonUp"
    )

    button:SetScript(
        "OnClick",
        OnClick
    )

    button:SetScript(
        "OnReceiveDrag",
        OnReceiveDrag
    )

	button:SetScript(
		"OnEnter",
		ShowCategoryTooltip
	)

	button:SetScript(
		"OnLeave",
		HideCategoryTooltip
	)

end

-- ============================================================================
-- Create Single Button
-- ============================================================================

function MF:CreateCategoryButton(

    parent,

    category,

    index

)

    local button =
        CreateFrame(

            "Button",

            "MailboxForeverButton" ..
                tostring(index),

            parent

        )

    button:SetWidth(
        MF.BUTTON_CELL_WIDTH
    )

    button:SetHeight(
        MF.BUTTON_HEIGHT
    )

    button.CategoryID =
        category.id

	-- -----------------------------------------------------------------------
	-- Border + Background (same style as the panel)
	-- -----------------------------------------------------------------------

	MF.UIHelpers:CreatePanelFrame(
		button,
		0.35
	)

	-- -----------------------------------------------------------------------
	-- Icon + Label
	-- -----------------------------------------------------------------------

	button.Icon =
		CreateCategoryButtonIcon(
			button,
			category
		)

	button.Label =
		CreateCategoryButtonLabel(
			button,
			button.Icon,
			category
		)

	button.Count =
		CreateCategoryButtonCount(
			button,
			button.Icon
		)

	-- Whole cell lights up on hover (icon and label are one target).

	button:SetHighlightTexture(
		"Interface\\QuestFrame\\UI-QuestTitleHighlight",
		"ADD"
	)

	-- -----------------------------------------------------------------------
	-- Grid Position
	-- -----------------------------------------------------------------------

	SetCategoryButtonPosition(
		button,
		parent,
		index
	)

	-- -----------------------------------------------------------------------
	-- Events
	-- -----------------------------------------------------------------------

	RegisterCategoryButtonEvents(
		button
	)

    table.insert(
        MF.Buttons,
        button
    )

    return button
end

-- ============================================================================
-- Build Buttons
-- ============================================================================

function MF:CreateCategoryButtons(
    parent
)

    if not parent then
        return
    end

    local categories =
        MF:GetEnabledCategories()

    local slots =
        MF:GetCategoryGridSlots()

    for index,
        category
    in ipairs(categories) do

        local button =
            MF:CreateCategoryButton(

                parent,

                category,

                index

            )

        -- Place it by grid slot (rows can break early; see newRow).

        if button then

            button:ClearAllPoints()

            SetCategoryButtonPosition(
                button,
                parent,
                slots[index]
            )

        end
    end
end
