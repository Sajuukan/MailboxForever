-- ============================================================================
-- Mailbox Forever
-- Skin.lua
--
-- Skins from the Skin-it Forever library (its own addon; the
-- CurseForge app installs it). Without that folder nothing here changes anything.
--
-- "Default" is Mailbox Forever's own look and where every player starts.
-- The skin only changes when the player picks one on the Style page, or
-- turns on "use this skin in all Forever addons" on any addon's Style page.
--
-- Painted by a skin:
--   window       background, border, title, title bar strip
--   instructions the two lines and the divider under them
--   tiles        background and border (brighter when the category has
--                items), label, Graphite's side bar (the stack count on the
--                icon keeps the game's white so it reads on any icon)
--   buttons      the help and settings buttons in the title bar
--   status line  "Sending to ..." under the tiles
--
-- ============================================================================

local addonName, ns = ...

local MF = MailboxForever

MF.Skin = {
    name    = "Default",
    current = nil,
}

local Skin = MF.Skin

-- ============================================================================
-- Default Look
-- ============================================================================
--
-- The colours Mailbox Forever is built with, restored for Default.
--
-- ============================================================================

local DEFAULT = {

    windowBg     = { 0, 0, 0, 0.75 },
    windowBorder = { 1, 1, 1, 0.65 },
    titleText    = { 1, 0.82, 0, 1 },
    instructions = { 1, 0.82, 0, 1 },
    divider      = { 1, 1, 1, 0.25 },
    status       = { 1, 1, 1, 1 },
    tileBg       = { 0, 0, 0, 0.35 },
    tileBorder   = { 1, 1, 1, 0.65 },
    count        = { 1, 1, 1, 1 },

}

local WHITE_TEXTURE =
    "Interface\\Buttons\\WHITE8X8"

-- Mailbox Forever draws its panels, edges and divider with the game's
-- tooltip background, which is grey: a skin colour over it comes out dark
-- and muddy. Skins swap in plain white so their colours show true; Default
-- puts the tooltip texture back.

local DEFAULT_TEXTURE =
    "Interface\\Tooltips\\UI-Tooltip-Background"

-- Mailbox Forever's own look, shaped like a skin, for the Style page
-- preview when "Default" is chosen (no title strip; gold labels).

function Skin:DefaultLook()

    local gold  = { 1, 0.82, 0, 1 }
    local edge  = { 1, 1, 1, 0.65 }
    local tile  = { 0, 0, 0, 0.35 }
    local clear = { 0, 0, 0, 0 }

    return {
        isDefaultLook = true,
        gameButtons   = true,
        colors        = {
            windowBg         = { 0, 0, 0, 0.75 },
            windowBorder     = edge,
            titleBg          = clear,
            titleLine        = clear,
            titleText        = gold,
            footerBg         = clear,
            line             = { 1, 1, 1, 0.25 },
            text             = gold,
            mutedText        = { 0.5, 0.5, 0.5, 1 },
            sectionText      = gold,
            accent           = gold,
            countText        = { 1, 1, 1, 1 },
            good             = { 0.3, 1, 0.3, 1 },
            warn             = { 1, 0.6, 0.2, 1 },
            bad              = { 1, 0.3, 0.3, 1 },
            tileBg           = tile,
            tileBorder       = edge,
            tileActiveBg     = tile,
            tileActiveBorder = edge,
            tileBar          = clear,
            boxBg            = tile,
            boxBorder        = edge,
            boxTitleBg       = clear,
            iconFrame        = clear,
        },
    }

end

-- ============================================================================
-- Library
-- ============================================================================

function Skin:HasLibrary()

    return type(SkinItForever) == "table" and
           SkinItForever.Resolve ~= nil

end

-- Picks up the skin in use (own choice, or the shared one).

local function Resolve()

    Skin.name    = "Default"
    Skin.current = nil

    if not Skin:HasLibrary() or
       not MailboxForeverDB or
       not MailboxForeverDB.Settings then

        return

    end

    Skin.name,
    Skin.current =
        SkinItForever:Resolve(
            MailboxForeverDB.Settings.Skin or "Default"
        )

end

-- Skin colour for a token, or the Default colour when no skin is in use.

local function Color(
    token,
    default
)

    if Skin.current then

        local color =
            SkinItForever:GetColor(
                Skin.current,
                token
            )

        if color then
            return color
        end

    end

    return default

end

local function Paint(
    texture,
    color
)

    if texture and color then

        -- Panels, edges and divider: true colours under a skin.

        if rawget(texture, "mfFill") then

            texture:SetTexture(
                Skin.current and WHITE_TEXTURE or DEFAULT_TEXTURE
            )

        end

        texture:SetVertexColor(
            color[1],
            color[2],
            color[3],
            color[4] or 1
        )

    end

end

local function PaintText(
    fontString,
    color
)

    if not fontString or
       not color then

        return

    end

    if Skin:HasLibrary() and
       SkinItForever.PaintText then

        -- Colour plus the skin's text shadow (SkinItForever 1.2.0+).

        SkinItForever:PaintText(
            fontString,
            color,
            Skin.current
        )

    else

        fontString:SetTextColor(
            color[1],
            color[2],
            color[3],
            color[4] or 1
        )

    end

end

-- Marks textures that were built on the tooltip background.

local function MarkFill(
    texture
)

    if texture then

        texture.mfFill = true

    end

end

local function MarkFrame(
    frame
)

    MarkFill(
        frame.Background
    )

    if frame.Borders then

        for _, border in ipairs(
            frame.Borders
        ) do

            MarkFill(
                border
            )

        end

    end

end

-- Stack counts drawn over icons: white with the font's own shadow,
-- whatever the skin.

local function KeepGameCount(
    fontString
)

    if not fontString then
        return
    end

    fontString:SetTextColor(
        DEFAULT.count[1],
        DEFAULT.count[2],
        DEFAULT.count[3],
        1
    )

    -- No skin passed: the font keeps its own shadow.

    if Skin:HasLibrary() and
       SkinItForever.PaintText then

        SkinItForever:PaintText(
            fontString,
            nil,
            nil
        )

    end

end

local function PaintBorders(
    frame,
    color
)

    if not frame.Borders then
        return
    end

    for _, border in ipairs(
        frame.Borders
    ) do

        Paint(
            border,
            color
        )

    end

end

-- ============================================================================
-- Tiles
-- ============================================================================
--
-- Called from UpdateCategoryButton after it sets the Default colours,
-- so in Default this only removes anything a skin added.
--
-- ============================================================================

local function GetTileBar(
    button
)

    local bar =
        rawget(button, "SkinBar")

    if bar then
        return bar
    end

    bar =
        button:CreateTexture(
            nil,
            "BORDER",
            nil,
            3
        )

    bar:SetTexture(
        WHITE_TEXTURE
    )

    bar:SetPoint(
        "TOPLEFT",
        button,
        "TOPLEFT",
        0,
        0
    )

    bar:SetPoint(
        "BOTTOMLEFT",
        button,
        "BOTTOMLEFT",
        0,
        0
    )

    bar:SetWidth(
        3
    )

    bar:Hide()

    button.SkinBar =
        bar

    return bar

end

function Skin:PaintTile(
    button,
    isEmpty
)

    local skin =
        self.current

    MarkFrame(
        button
    )

    if not skin then

        Paint(
            button.Background,
            DEFAULT.tileBg
        )

        PaintBorders(
            button,
            DEFAULT.tileBorder
        )

        KeepGameCount(
            button.Count
        )

        -- Label colour was already set by UpdateCategoryButton; only the
        -- shadow needs putting back.

        local r,
              g,
              b =
            button.Label:GetTextColor()

        PaintText(
            button.Label,
            {
                r,
                g,
                b,
                1,
            }
        )

        if rawget(button, "SkinBar") then

            button.SkinBar:Hide()

        end

        return

    end

    local active =
        not isEmpty

    Paint(
        button.Background,
        Color(
            active and "tileActiveBg" or "tileBg",
            DEFAULT.tileBg
        )
    )

    PaintBorders(
        button,
        Color(
            active and "tileActiveBorder" or "tileBorder",
            DEFAULT.tileBorder
        )
    )

    -- Tiles have their own label colours (Text / Muted text until a skin
    -- sets them; older SkinItForever versions only have those two).
    local labelColor

    if active then

        labelColor =
            Color(
                "tileText",
                nil
            ) or
            Color(
                "text",
                DEFAULT.titleText
            )

    else

        labelColor =
            Color(
                "emptyTileText",
                nil
            ) or
            Color(
                "mutedText",
                DEFAULT.titleText
            )

    end

    PaintText(
        button.Label,
        labelColor
    )

    -- The count sits on the item icon (dark art), so it keeps the game's
    -- white with a shadow in every skin, like the game's own stack counts.

    KeepGameCount(
        button.Count
    )

    -- Side bar on tiles with items (Graphite); hidden when its colour is
    -- fully transparent.

    local barColor =
        SkinItForever:GetColor(
            skin,
            "tileBar"
        )

    local bar =
        GetTileBar(
            button
        )

    if active and
       barColor and
       (barColor[4] or 1) > 0 then

        Paint(
            bar,
            barColor
        )

        bar:Show()

    else

        bar:Hide()

    end

end

-- ============================================================================
-- Window
-- ============================================================================

function Skin:ApplyToWindow()

    local frame =
        MF.MailFrame

    if not frame then
        return
    end

    local skin =
        self.current

    MarkFrame(
        frame
    )

    if frame.Instructions then

        MarkFill(
            frame.Instructions.divider
        )

    end

    Paint(
        frame.Background,
        Color(
            "windowBg",
            DEFAULT.windowBg
        )
    )

    PaintBorders(
        frame,
        Color(
            "windowBorder",
            DEFAULT.windowBorder
        )
    )

    PaintText(
        frame.Title,
        Color(
            "titleText",
            DEFAULT.titleText
        )
    )

    -- Title bar strip (skins only).

    if frame.TitleStrip then

        frame.TitleStrip:SetShown(
            skin ~= nil
        )

        frame.TitleStripLine:SetShown(
            skin ~= nil
        )

        if skin then

            Paint(
                frame.TitleStrip,
                Color(
                    "titleBg",
                    DEFAULT.windowBg
                )
            )

            Paint(
                frame.TitleStripLine,
                Color(
                    "titleLine",
                    DEFAULT.divider
                )
            )

        end

    end

    local instructions =
        frame.Instructions

    if instructions then

        PaintText(
            instructions.firstLine,
            Color(
                "instructionText",
                nil
            ) or
            Color(
                "sectionText",
                DEFAULT.instructions
            )
        )

        PaintText(
            instructions.secondLine,
            Color(
                "instructionText",
                nil
            ) or
            Color(
                "sectionText",
                DEFAULT.instructions
            )
        )

        Paint(
            instructions.divider,
            Color(
                "line",
                DEFAULT.divider
            )
        )

    end

    -- The status line has its own colour (Text until a skin sets it;
    -- older SkinItForever versions only have Text).
    PaintText(
        frame.StatusText,
        Color(
            "statusText",
            nil
        ) or
        Color(
            "text",
            DEFAULT.status
        )
    )

    -- Help and settings buttons: small filled squares under a skin. Default
    -- and Blizzard keep the game's own button art.

    if self:HasLibrary() then

        SkinItForever:SkinButton(
            frame.SettingsButton,
            skin,
            "icon",
            addonName
        )

        SkinItForever:SkinButton(
            frame.HelpButton,
            skin,
            "icon",
            addonName
        )

    end

    MF:RefreshCategoryButtons()

end

-- ============================================================================
-- Apply / Register
-- ============================================================================

function Skin:Apply()

    Resolve()

    self:ApplyToWindow()

    if MF.RefreshStylePanel then

        MF:RefreshStylePanel()

    end

end

-- Called once Mailbox Forever's saved settings are loaded.

function Skin:Register()

    Resolve()

    if not self:HasLibrary() then
        return
    end

    SkinItForever:RegisterAddon(
        addonName,
        "Mailbox Forever",
        function()

            Skin:Apply()

        end,
        function(
            oldName,
            newName
        )

            if MailboxForeverDB.Settings.Skin == oldName then

                MailboxForeverDB.Settings.Skin =
                    newName

            end

        end
    )

end
