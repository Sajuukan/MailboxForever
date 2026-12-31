# Mailbox Forever Changelog

## 3.2.12-beta-1

- Report a problem: a button at the top right of the Help page (and
  /mf report) shows the GitHub Issues address, selected and ready to copy.

## 3.2.11

- The Style page checkbox now reads "Use this skin in all Profession Toolkit
  addons" (was "all Forever addons"). Your setting is unchanged.

## 3.2.10

- Skins now come from **Skin-it Forever** (folder `SkinItForever`), the
  new name of the Forever Skins library. Another author's addon uses the
  old `ForeverSkins` folder name, so the two could overwrite each other.
  Your skin choice is kept.

## 3.2.9

- Window Scale no longer moves the window away from the mailbox: its gap
  beside the mail window and its drop below the mail window's top stay the
  same on screen at any scale.

## 3.2.8

- The two instruction lines are indented 12 pixels, like Bank-it's help
  text, and sit centred between the title bar and the divider.

## 3.2.7

- Under a skin, the instruction lines use their own Instructions colour
  (ForeverSkins 1.7.0), so Bank-it's headings no longer change them.

## 3.2.6

- Under a skin, the "Sending to" line uses the new Status line colour
  (ForeverSkins 1.6.0).

## 3.2.5

- Style page: Edit skins and the preview open the skin editor on Mailbox
  Forever's sample (ForeverSkins 1.5.0).

## 3.2.4

- Under a skin, category tiles with items use the new "Tile with items, text"
  colour (ForeverSkins 1.4.0), so their labels can be coloured apart from
  other text.

## 3.2.3

- Under a skin, empty category tiles use the new Empty tile text colour
  (ForeverSkins 1.3.0), so they can be coloured apart from the hint line.

## 3.2.2

Includes ForeverCategories 1.0.5 (unchanged).

- The Style page's text is in Locale.lua with the rest, ready for
  translation.
- Text shadows under skins use ForeverSkins' shared helper (falls back on
  its own with an older ForeverSkins).
- The settings dropdown's list is named after Mailbox Forever, so it no
  longer clashes with the same control in the other Forever addons.

## 3.2.1

Includes ForeverCategories 1.0.5 (unchanged).

- Skins now show their true colours: the window, tiles, edges and divider
  were drawn on the game's grey tooltip texture, which made every skin dark
  and muddy (dark skins looked almost like Default).
- **Preview** on the Style page: a small sample window in the chosen skin,
  so it can be seen without closing Settings. Click it to open the skin
  editor.
- The Default choice is labelled "Default (own look)" so it fits the box.
- Title bar laid out like Profession Toolkit Forever's: the title on the
  left in a larger font, the help and settings buttons at the right,
  centred in a taller bar. The instruction lines now sit evenly between the
  title bar and the divider.
- Category counts on the icons stay white with a shadow in every skin, so
  they can be read on any icon (they disappeared on Parchment).
- Parchment's help and settings buttons have a dark fill so the icons stand
  out on the paper.
- The version shown in game now matches the release (it still said 3.0.1).

## 3.2.0

Includes ForeverCategories 1.0.5 (unchanged).

- **Style** page (Options > AddOns > Mailbox Forever > Style), listed before
  Help & Overrides. Needs the ForeverSkins folder, which comes with
  Profession Toolkit Forever.
  - **Skin**: Default (Mailbox Forever's own look, where everyone starts),
    Blizzard, Forever Dark, Gilded Night, Flat, Parchment, Graphite, or a
    custom skin. A skin recolours the window, title bar, instructions,
    category tiles (brighter when a category has items), the help and
    settings buttons and the status line.
  - **Use this skin in all Forever addons**: shares the skin with Profession
    Toolkit Forever and Bank-it Forever. Turn it off and they go back to
    their own skins.
  - **Edit skins...** opens the skin editor (also /fskins).
- Without ForeverSkins nothing changes.

## 3.1.0

Includes ForeverCategories 1.0.5 (unchanged).

- **Window Scale** slider on the settings page (0.50 to 2.00), the same
  slider as Bank-it Forever's. Applies at once.
- The mail window comes to the front when clicked, so it stacks with other
  addons' windows the way you last touched them.

## 3.0.1

Includes ForeverCategories 1.0.5 (unchanged).

- Mining is shown as **Mining & Smelting** on the settings page.
- The share checkbox's tooltip says that turning it off keeps the current
  list and separates from then on.

## 3.0.0

Includes ForeverCategories 1.0.5 (needed: copy the new ForeverCategories folder too).

- **Smarter reagent sorting.** Profession reagents now go with the
  profession that uses them most, based on the game's own recipes:
  dyes to Tailoring or Leatherworking, flux, sandpaper and Sulfuric Acid to
  Blacksmithing (the Bars button), Star Wood to Enchanting, and so on.
  Raw and refined materials sort as before.
- **New First Aid button and settings row.** Holds bandages that are an
  ingredient in a First Aid recipe and venom sacs only First Aid uses.
  Bandages that are only ever made stay never-mailed.
- **Share overrides with Bank-it Forever** (Help & Overrides page, on by
  default). Turn it off to keep Mailbox Forever's overrides separate, so an
  item can mail one way and bank another.
- Gear, potions, food and quest items used in recipes are never sorted by
  the new rules.

## 2.2.0

Includes ForeverCategories 1.0.4 (unchanged).

- New button order at the mailbox: the main professions' materials first
  (Cloth, Leather, Herb / Enchant, Disenchant, Parts / Ore, Bars, Stone /
  Gems, Elemental, Misc Trade Goods), then Cooking and Fishing, then
  Reputation and Waylaid on their own row.
- The settings page lists professions in the same grouping.
- A category button's tooltip lists the items you have overridden into it
  (the first 8, then how many more).

## 2.1.4

Includes ForeverCategories 1.0.4 (unchanged).

- The hint under BankAlt on the settings page is a lighter grey, so it is
  easier to read against the dark page.

## 2.1.3

Includes ForeverCategories 1.0.4 (unchanged).

- Dropdown art is drawn at its own size (38 pixels tall) around the
  game-size controls, so the box and arrows look the same size as the
  game's. Click areas and row spacing are unchanged.

## 2.1.2

Includes ForeverCategories 1.0.4 (unchanged).

- Dropdowns are 25 pixels tall, matching the game's exactly (measured
  without rounding).

## 2.1.1

Includes ForeverCategories 1.0.4 (unchanged).

- Dropdowns now match the game's measured sizes: a 220 x 24 box with
  26 x 24 arrows.
- Settings and Help pages use the game's thin Options scroll bar where the
  client has it.
- More room under the BankAlt hint, so it no longer touches the divider.

## 2.1.0

Includes ForeverCategories 1.0.4 (unchanged).

- **New: BankAlt.** Pick a BankAlt at the top of the settings page. Every
  profession dropdown has a new **BankAlt** choice, and professions you
  haven't set start on it, so their mail goes to your BankAlt. Change the
  BankAlt once and every profession on BankAlt follows. Professions set to
  a character are unchanged, and **None** is still there to have no
  recipient.
- When a category belongs to several professions, a character set on one
  of them is used before the BankAlt.
- Forgetting a character (Help page) moves its professions back to
  BankAlt; forgetting the BankAlt clears the BankAlt choice.
- `/mf target` shows the BankAlt and each
  profession's setting.
- Settings page sized like the game's Options pages: wider dropdowns, more
  space around the arrows and between rows. The rows scroll when the page
  is too short; the Never Mail key and Save stay at the bottom.
- Help page: the Overrides & Characters section sits closer to the text,
  with taller lists. Scroll bars only show when a list is long enough to
  scroll.

## 2.0.5

Includes ForeverCategories 1.0.4 (unchanged).

- Settings dropdowns are a little larger: taller boxes and arrows, the
  normal-size font in the box and the list, wider profession dropdowns,
  and more space between the profession rows.

## 2.0.4

Includes ForeverCategories 1.0.4 (unchanged).

- Settings dropdowns now use the game's own dropdown box art (normal,
  hover and open), the same as the Options window, alongside the game's
  arrows. On a client without that art, the drawn box from 2.0.3 is used.

## 2.0.3

Includes ForeverCategories 1.0.4 (unchanged).

- Settings dropdowns no longer look flat: the box, the arrows and the open
  list are bevelled like the game's Options dropdowns (a lighter top
  shading to a darker bottom, with a highlight along the top edge).
- The current choice shows in gold in the open list.

## 2.0.2

Includes ForeverCategories 1.0.4 (unchanged).

- **New dropdown look** on the settings page, matching the game's own
  Options dropdowns: a grey box with the choice centered, and gold arrows
  on each side to step to the previous or next choice without opening the
  list (greyed out at either end). Clicking the box still opens the full
  list.
- The Never Mail key dropdown is wider to fit the arrows.

## 2.0.1

Includes ForeverCategories 1.0.4 (unchanged).

- Settings and Help open only in the game's Settings panel (Options >
  AddOns). The old standalone windows and the Interface Options code are
  removed; WoW Forever doesn't have that API.
- Character and class names are checked for hidden ("secret") values before
  they're saved, so a protected name can't cause an error.
- Event handling cleaned up: one handler table, and events the client
  doesn't have are skipped.

## 2.0.0

First full release of Mailbox Forever 2.0: everything in the two betas
below, unchanged. Includes ForeverCategories 1.0.4.

### Upgrading from 1.x

- **Copy both folders** from the zip into your AddOns folder:
  `MailboxForever` and `ForeverCategories` (the shared sorting library).
- **Set your profession targets again** in
  **Options > AddOns > Mailbox Forever**. The old per-category recipient
  profiles are cleared on first load.
- Herbs now go to your Alchemy character.
- See the beta notes below for everything that changed.

## 2.0.0-beta-2

Includes ForeverCategories 1.0.4.

- **New required folder: ForeverCategories.** The shared sorting library is
  now its own addon folder (also used by Bank-it Forever). Copy both
  `MailboxForever` and `ForeverCategories` from the zip into your AddOns
  folder. The old `MailboxForever\Libs` folder can be deleted.
- Item overrides are shared with Bank-it Forever (1.3.0 or later) when both
  are installed; each addon keeps a copy, so either works alone.
- Sharpening stones, weightstones and other finished products are no longer
  sorted as Stone or Bars.
- Your category cache is rebuilt once.
- The saved addon version now updates on every load.
- New addon icon (AddOns list), and the logo at the top of the settings and
  Help & Overrides pages.
- Warns at login if the installed ForeverCategories folder is older than
  this version needs (for example after unzipping an older download).

## 2.0.0-beta-1

Version 2.0 is a full rebuild of Mailbox Forever for WoW Forever.

### Upgrading from 1.x

- **Set your profession targets again.** The old per-category recipient
  profiles were replaced by profession targets and are cleared on first load.
  Open **Options > AddOns > Mailbox Forever** and choose a character for each
  profession.
- **Herbs now go to your Alchemy character.** Herbalism is no longer a target;
  materials are sent to the profession that *uses* them.
- Your category cache is rebuilt automatically. No other action is needed.

### Sorting

- Materials are sorted by the game's own item types, so categories work in
  every client language and pick up new items automatically.
- Curated item lists cover what item types can't tell apart, such as ore, bars
  and stone, gems, flux, Waylaid supplies and reputation items.
- New categories: **Misc Trade Goods** (materials used by several
  professions) and **Gems** (gems and pearls, mailed to the Misc target).
- Vials (Empty, Leaded, Crystal, Imbued) travel with herbs to your
  alchemist.
- New Waylaid crates are recognized by name.
- About 100 Trade Goods / Other items are now sorted by the profession that
  uses them (spices and clams to Cooking, oils and dyes to Misc, feathers and
  Naga Scale to Tailoring, and more).
- Trade goods no profession uses, and First Aid finished products, are never
  mailed and no longer show up in `/mf unknown`.
- Soulbound, quest and locked items are never attached and are hidden from
  category counts.

### Routing

- Each category goes to the profession that uses it: ore to Mining, bars to
  Blacksmithing (then Mining), stone to Blacksmithing (then Engineering),
  herbs to Alchemy, raw fish to Cooking, and so on.
- Elemental, Reputation, Waylaid and Misc each have their own target,
  typically a bank character.

### Mailbox window

- Category buttons show their name next to the icon, in a 3-column grid.
- The window opens on the left of the mail frame when there is no room on
  the right.
- Attaching stops at the attachment limit, and the attached and skipped
  counts are accurate.
- Each category button shows how many stacks are ready to attach; empty
  categories are greyed out. Counts update as you attach, send or loot.
- Right-clicking a category shows who the mail is going to (or warns when
  no target is set) under the buttons.
- Hover a category to see its target and the items it will attach.

### Item overrides

- Drag an item from your bags onto a category button to always sort it there.
- **Never Mail:** hold **Alt** and left-click an item in your bags to keep it
  out of every category; do it again to undo. The key (Alt, Ctrl or Shift)
  can be changed, or the feature turned off, on the settings page.
- Manage overrides on the **Help & Overrides** page or with `/mf overrides`,
  `/mf clearoverride <item>` and `/mf clearoverrides`.

### Settings and help

- Settings and Help live in **Options > AddOns > Mailbox Forever**. The gear
  and **?** buttons on the mailbox window open them.
- Character dropdowns replace typing names.
- Choose the **Never Mail key** at the bottom of the settings page.
- Forget deleted characters on the Help & Overrides page. Any targets set to
  them are cleared.

### Other

- Item sorting now lives in a shared library, **ForeverCategories**
  (`Libs` folder), so Mailbox Forever and Bank-it Forever can use the same
  item lists. Nothing changes in game.
- `/mf unknown` lists only possible materials (Trade Goods, Gems and
  Reagents), grouped by item type. Gear, consumables, recipes and bags are
  no longer tracked.
- Text is ready for translation, with English as the default and fallback.
- Saved data stays small: cached categories for items not seen in 90 days
  are removed at login.

### Credits

Developed with the help of Copilot and Claude AI.
