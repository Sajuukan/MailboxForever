-- ============================================================================
-- Mailbox Forever
-- MailUI.lua
--
-- Main mailbox interface.
--
-- Responsible for:
--   - Creating the category button container
--   - Anchoring to Send Mail frame
--   - Show / Hide management
--   - Building category buttons
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever
local L  = MF.L

MF.UI = {}

-- ============================================================================
-- Frame Constants
-- ============================================================================

-- Width and height are calculated from the category grid
-- (see GetMailFrameSize), so adding categories never needs a manual resize.

local FRAME_PADDING    = 8    -- left / right / bottom padding
local BUTTONS_TOP      = 78   -- space above the grid (title bar + instructions)
local STATUS_HEIGHT    = 18   -- "Sending to" line below the grid
local TITLE_STRIP_HEIGHT = 30 -- title bar: title on the left, buttons on the right
                              -- (same layout as Profession Toolkit Forever)
local INSTRUCTIONS_TOP = 37   -- first instruction line, just below the title bar
local HEADER_BUTTON_SIZE = 22

local function GetGridSize()

    local _, count =
        MF:GetCategoryGridSlots()

    local rows =
        math.ceil(
            count /
            MF.BUTTONS_PER_ROW
        )

    local width =
        (MF.BUTTONS_PER_ROW * MF.BUTTON_CELL_WIDTH) +
        ((MF.BUTTONS_PER_ROW - 1) * MF.BUTTON_SPACING)

    local height =
        (rows * MF.BUTTON_HEIGHT) +
        (math.max(rows - 1, 0) * MF.BUTTON_SPACING)

    return width, height

end

local function GetMailFrameSize()

    local gridWidth,
          gridHeight =
        GetGridSize()

    return gridWidth + (FRAME_PADDING * 2),
           BUTTONS_TOP + gridHeight + STATUS_HEIGHT + FRAME_PADDING

end

-- ============================================================================
-- Settings Button
-- ============================================================================

local function CreateMailSettingsButton(
    frame
)

    local settingsButton =
        MF.UIHelpers:CreateIconButton(
            frame,
            HEADER_BUTTON_SIZE,
            "Interface\\Buttons\\UI-OptionsButton",
            L["Mailbox Forever Settings"],
            {
                {
                    text =
                        L["Configure profession recipients."]
                }
            }
        )

    -- Right end of the title bar, centred in it.

    settingsButton:SetPoint(
        "RIGHT",
        frame,
        "TOPRIGHT",
        -6,
        -(1 + TITLE_STRIP_HEIGHT / 2)
    )

    settingsButton:SetScript(
        "OnClick",
        function()
            MF:ShowSettingsPanel()
        end
    )

    return settingsButton

end

-- ============================================================================
-- Help Button
-- ============================================================================
--
-- Opens the Help & Overrides panel.
--
-- ============================================================================

local function CreateHelpButton(
    frame,
    anchor
)

    local helpButton =
        MF.UIHelpers:CreateIconButton(
            frame,
            HEADER_BUTTON_SIZE,
            "Interface\\Icons\\INV_Misc_QuestionMark",
            L["Help & Overrides"],
            {
                {
                    text =
                        L["How to use Mailbox Forever, and manage item overrides."]
                }
            }
        )

    helpButton:SetPoint(
        "TOPRIGHT",
        anchor,
        "TOPLEFT",
        -4,
        0
    )

    helpButton:SetScript(
        "OnClick",
        function()
            MF:ShowHelpPanel()
        end
    )

    return helpButton

end

-- ============================================================================
-- Category Button Container
-- ============================================================================

local function CreateCategoryButtonContainer(
    frame
)

    local container =
        CreateFrame(
            "Frame",
            nil,
            frame
        )

    local gridWidth,
          gridHeight =
        GetGridSize()

    container:SetWidth(
        gridWidth
    )

    container:SetHeight(
        gridHeight
    )

    container:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        FRAME_PADDING,
        -BUTTONS_TOP
    )

    frame.ButtonContainer =
        container

    return container

end

-- ============================================================================
-- Status Line
-- ============================================================================
--
-- Short message under the buttons, e.g. "Sending to: Ann Smith" after a
-- right-click. Fades out after STATUS_SECONDS.
--
-- ============================================================================

local STATUS_SECONDS = 6

local function CreateStatusLine(
    frame
)

    local status =
        frame:CreateFontString(
            nil,
            "OVERLAY",
            "GameFontHighlightSmall"
        )

    status:SetPoint(
        "BOTTOMLEFT",
        frame,
        "BOTTOMLEFT",
        FRAME_PADDING,
        FRAME_PADDING
    )

    status:SetJustifyH(
        "LEFT"
    )

    frame.StatusText =
        status

end

function MF:ShowMailStatus(
    text
)

    local frame =
        self.MailFrame

    if not frame or
       not frame.StatusText then

        return

    end

    frame.StatusText:SetText(
        text or ""
    )

    -- Each message gets a token so an older timer never hides a newer one.

    frame.statusToken =
        (frame.statusToken or 0) + 1

    local token =
        frame.statusToken

    if C_Timer and
       C_Timer.After then

        C_Timer.After(
            STATUS_SECONDS,
            function()

                if frame.statusToken == token then

                    frame.StatusText:SetText(
                        ""
                    )

                end

            end
        )

    end

end

-- ============================================================================
-- Build Mail Window
-- ============================================================================

local function BuildMailWindow(
    frame
)

    frame.Title =
        MF.UIHelpers:CreateWindowTitle(
            frame,
            "Mailbox Forever"
        )

    -- Title on the left of the title bar, larger, as in Profession Toolkit.

    frame.Title:SetFontObject(
        GameFontNormalLarge
    )

    frame.Title:ClearAllPoints()

    frame.Title:SetPoint(
        "LEFT",
        frame,
        "TOPLEFT",
        12,
        -(1 + TITLE_STRIP_HEIGHT / 2)
    )

    -- Title bar strip: only shown by skins (Skin.lua), hidden in Default.

    local strip =
        frame:CreateTexture(
            nil,
            "BACKGROUND",
            nil,
            2
        )

    strip:SetTexture(
        "Interface\\Buttons\\WHITE8X8"
    )

    strip:SetPoint(
        "TOPLEFT",
        frame,
        "TOPLEFT",
        1,
        -1
    )

    strip:SetPoint(
        "TOPRIGHT",
        frame,
        "TOPRIGHT",
        -1,
        -1
    )

    strip:SetHeight(
        TITLE_STRIP_HEIGHT
    )

    strip:Hide()

    local stripLine =
        frame:CreateTexture(
            nil,
            "BORDER",
            nil,
            2
        )

    stripLine:SetTexture(
        "Interface\\Buttons\\WHITE8X8"
    )

    stripLine:SetPoint(
        "TOPLEFT",
        strip,
        "BOTTOMLEFT",
        0,
        0
    )

    stripLine:SetPoint(
        "TOPRIGHT",
        strip,
        "BOTTOMRIGHT",
        0,
        0
    )

    stripLine:SetHeight(
        1
    )

    stripLine:Hide()

    frame.TitleStrip =
        strip

    frame.TitleStripLine =
        stripLine

    frame.Instructions =
        MF.UIHelpers:CreateInstructionSection(
        frame,
        L["Left Click - Attach Items"],
        L["Right Click - Attach + Fill Recipient"],
        -INSTRUCTIONS_TOP,
        -- The gap between the title bar's line and the first line.
        INSTRUCTIONS_TOP - TITLE_STRIP_HEIGHT - 2
    )

    local settingsButton =
        CreateMailSettingsButton(
            frame
        )

    frame.SettingsButton =
        settingsButton

    frame.HelpButton =
        CreateHelpButton(
            frame,
            settingsButton
        )

    local buttonContainer =
        CreateCategoryButtonContainer(
            frame
        )

    CreateStatusLine(
        frame
    )

    return buttonContainer

end

-- ============================================================================
-- Screen-Aware Position
-- ============================================================================
--
-- Default: to the RIGHT of the Send Mail frame.
-- If that would run past the right edge of the screen, place it to the
-- LEFT of the Send Mail frame instead.
--
-- Positions are compared in screen pixels (effective scale), so this works
-- with any UI scale. Re-checked every time the Send Mail frame is shown,
-- in case the mail window or UI scale changed.
--
-- ============================================================================

local FRAME_GAP    = 10   -- space between the mail frame and this panel
local FRAME_OFFSET = -32  -- vertical offset from the mail frame's top

local function FitsOnRight(
    frame
)

    local mailRight =
        SendMailFrame:GetRight()

    local screenRight =
        UIParent:GetRight()

    -- Layout not ready yet: keep the default side.

    if not mailRight or
       not screenRight then

        return true

    end

    local mailScale =
        SendMailFrame:GetEffectiveScale()

    -- The panel has its own scale (Window Scale setting).

    local panelRightEdge =
        (mailRight + FRAME_GAP) * mailScale +
        frame:GetWidth() * frame:GetEffectiveScale()

    local screenRightEdge =
        screenRight *
        UIParent:GetEffectiveScale()

    return panelRightEdge <= screenRightEdge

end

local function PositionMailFrame(
    frame
)

    frame:ClearAllPoints()

    -- Offsets are in this window's own (scaled) units: divide by its
    -- scale so the gap and drop stay the same on screen at any Window
    -- Scale.

    local scale =
        frame:GetScale() or 1

    if FitsOnRight(
        frame
    ) then

        frame:SetPoint(
            "TOPLEFT",
            SendMailFrame,
            "TOPRIGHT",
            FRAME_GAP / scale,
            FRAME_OFFSET / scale
        )

    else

        frame:SetPoint(
            "TOPRIGHT",
            SendMailFrame,
            "TOPLEFT",
            -FRAME_GAP / scale,
            FRAME_OFFSET / scale
        )

    end

end

-- ============================================================================
-- Main Frame
-- ============================================================================

function MF:CreateMailUI()

    if self.MailFrame then
        return
    end

    if not SendMailFrame then
        return
    end

	local frameWidth,
	      frameHeight =
		GetMailFrameSize()

	local frame =
		MF.UIHelpers:CreateEmbeddedWindowFrame(
			"MailboxForeverFrame",
			SendMailFrame,
			frameWidth,
			frameHeight
		)

    frame:SetScale(
        MailboxForeverDB.Settings.Scale or 1
    )

    -- Comes to the front when clicked, so it stacks with other windows
    -- the way you last touched them.

    frame:SetToplevel(
        true
    )

    PositionMailFrame(
        frame
    )

    -- Re-check the side whenever the Send Mail tab opens.

    SendMailFrame:HookScript(
        "OnShow",
        function()

            PositionMailFrame(
                frame
            )

            MF:RefreshCategoryButtons()

        end
    )

    frame:Hide()

	-- -----------------------------------------------------------------------
	-- Window Construction
	-- -----------------------------------------------------------------------

	local buttonContainer =
		BuildMailWindow(
			frame
		)

    self.MailFrame =
        frame

	-- -----------------------------------------------------------------------
	-- Category Buttons
	-- -----------------------------------------------------------------------

	self:CreateCategoryButtons(
		buttonContainer
	)

	-- Paint the chosen skin (Default leaves the window as built).

	MF.Skin:ApplyToWindow()

	MF.Compat:Debug(
		"Mailbox UI created."
	)
end

-- ============================================================================
-- Show
-- ============================================================================

function MF:ShowMailUI()

    if not self.MailFrame then

        self:CreateMailUI()

    end

    if self.MailFrame then

        PositionMailFrame(
            self.MailFrame
        )

        self.MailFrame:Show()

        self:RefreshCategoryButtons()

    end
end

-- ============================================================================
-- Hide
-- ============================================================================

function MF:HideMailUI()

    if self.MailFrame then

        self.MailFrame:Hide()

        -- Don't show an old "Sending to" next time the mailbox opens.

        self.MailFrame.StatusText:SetText(
            ""
        )

    end
end

-- ============================================================================
-- Mailbox Hooks
-- ============================================================================

local originalMailShow =
    MF.OnMailShow

MF.OnMailShow = function(self)

    if originalMailShow then

        originalMailShow(
            self
        )

    end

    self:ShowMailUI()
end

local originalMailClosed =
    MF.OnMailClosed

MF.OnMailClosed = function(self)

    if originalMailClosed then

        originalMailClosed(
            self
        )

    end

    self:HideMailUI()
end

-- ============================================================================
-- Window Scale
-- ============================================================================

function MF:SetMailFrameScale(
    scale
)

    MailboxForeverDB.Settings.Scale =
        scale

    if self.MailFrame then

        self.MailFrame:SetScale(
            scale
        )

        PositionMailFrame(
            self.MailFrame
        )

    end

end
