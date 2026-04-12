# Advanced Inventory / Player Bank (Updated 2026)

After like 4 years here my new version (on Steam): [Advanced Inventory [2026 Update]](https://steamcommunity.com/sharedfiles/filedetails/?id=2762972423)

And on Github too: [Advanced Inventory GitHub](https://github.com/GMFelixfex/advanced_inventory)

This mod adds the Inventory/Player Bank from Noita Together as a standalone mod, updated for a newer version of Noita, with several bug fixes, QoL improvements, and a new UI.


## Features per version

**Original: [Noita Together Player Bank](https://steamcommunity.com/sharedfiles/filedetails/?id=2468614985)**
- Infinite Inventory/Player Bank
- Simple UI
- Semi-functional search box
- Simple sorting

**Updated Version: [Noita Together Player Bank - Updated](https://steamcommunity.com/sharedfiles/filedetails/?id=2815382087)**
- New UI
- Fixed sorting
- Sorting tabs
- More QoL improvements

**Advanced Inventory (Pre-2026)**
- Global Inventory/Player Bank
- Global pickup/spit-out of items

**Advanced Inventory (2026)**
- Updated UI
- Hotkey controls
- Start settings
- Item stacks
- Wand stripping (removes spells from wands when putting them into the Bank)
- Updated global pickup/spitout of items
- Complex sorting
- Draggable Bank UI
- Auto-sorting
- Faster bank algorithms
- Fixed search box
- Fixed item tabs
- Fixed always-casts
- Numerous smaller bug fixes and QoL improvements


## Explanation of the most important features

### UI
- The new drag button (under the close button) lets you drag the Bank UI around the screen.
- The search box is fully functional and lets you search items in your Bank without moving the player.
- Page arrow buttons allow right-click for faster navigation.

### Toggle Features
- **Global Pickup:** Items near you go directly into the Bank instead of the holy mountain (toggleable / hotkey).
- **Global Spit-out:** Items spit out from the Bank go into your inventory instead of the holy mountain (toggleable / hotkey).
- **Wand Stripping:** When placing a wand into the Bank, all spells are removed and stored as separate stacks in the Bank.
- **Auto-Sorting:** The Bank automatically sorts itself on item insert using the selected sorting option (may slow performance for very large banks).

### Sorting
Multiple sorting options:
- **Unsorted:** No sorting; preserves insertion order.
- **Standard:** By type, then name.
- **Alphabetical:** Name A → Z.
- **Reverse Alphabetical:** Name Z → A.
- **Item Count:** Count high → low.
- **Reverse Item Count:** Count low → high.

Click the sort button to cycle options; tooltips show next/previous options (left/right click).

### Item Tabs
- Filter by type (All, Wand, Spell, Item).
- Tabs include buttons for sorting by parameters; left-click to add a parameter, right-click to exclusively select it.

### Item Stacks
- Items stack in the Bank infinitely, so you can have many of the same item without taking additional space. The display shows up to 99 and then shows "99+."
- Wands do not stack, but with wand stripping you can store many spells from wands in the Bank without consuming much space.
- Because of the more efficient save format, you can generally store many more items without major performance issues, but very large banks (especially with auto-sorting enabled) can still cause slowdowns.

## Hotkeys
- Open/Close Bank: `B` (configurable)
- Drop Item: `Q` (configurable)
- Global Pickup: `V` (configurable)
- Global Spit-out: `N` (configurable)

## Compatibility
- M-Nee: A Hotkey framework, allows you to set hotkeys for the Bank features within the M-Nee settings instead of using the built-in ones.
- Quick-Drop: The drop Item Hotkey gets replaced by the Quick-Drop hotkey when Quick-Drop is installed, so you can use the same hotkey for both features without conflicts.

## Tips
- Go to your settings and set the start options; every future run will use these options when spawning.
- To keep performance up in very long runs, discard unused wands, they clog the Bank and are not stackable. The same applies to mixed flasks or pouches.
- Keep Wand Stripping enabled: stripped wands are cheaper performance-wise than unstripped ones, which helps if you have many wands in the Bank.
- Keep Auto-Sorting disabled if you have a very large number of items in the Bank.
- For global pickup/spitout, you can set hotkeys, I use them quite often, especially global-pickup for throwing items without picking them up again. So make sure to set them to your preferences.
- If you use M-Nee you can set hotkeys within the M-Nee settings instead of using the built-in ones.

## Thanks
- Thanks to [Soler91](https://steamcommunity.com/id/Soler91) (original mod author) for the original Player Bank.
- Thanks to [Rib](https://steamcommunity.com/profiles/76561198068438244) for the updated NT-Bank UI inspiration.
- Thanks to [Lamia](https://steamcommunity.com/id/lamia_zamia) for textbox and hotkey/settings code.
- Thanks to the great people on the Noita Discord for answering questions and helping with problems. :D

## Planned Features:
- Compatibility for all Pickups including modded ones
- Hold-Hotkey for picking item up instead of toggling global pickup
- Testing with Entangled Worlds and other mods to ensure compatibility


## Feature Requests
If you have feature requests, comment on the Steam Workshop page or contact Discord: `@Felixfex`.

## Bugs
If you find bugs, report them in the Steam Workshop comments or contact Discord: `@Felixfex`.

## Disclaimer
> This update WILL break any Banks in existing runs. Start a new run when using this update for the first time. Existing Banks may appear empty but the mod should not crash.

**Rating is appreciated** if you like the mod, it helps and motivates further updates. :)
