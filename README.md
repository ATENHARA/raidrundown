# Raid Rundown

A World of Warcraft: Forever addon that posts short boss notes to raid chat. Pick a boss, click a button, and the whole raid sees what to do. Only the person posting needs the addon.

It covers all 23 bosses in Hyjal Summit, Barrow Deeps and Onyxia's Lair.

## Setup

1. **[Download RaidRundown.zip](https://github.com/ATENHARA/raidrundown/releases/latest/download/RaidRundown.zip)**
2. Close the game.
3. Open the zip and copy the `RaidRundown` folder into your AddOns folder, usually:

   `C:\Program Files (x86)\World of Warcraft\_forever_\Interface\AddOns`

   It should end up as `AddOns\RaidRundown\RaidRundown.toc`.
4. Start the game and type `/rr`.

**Nothing happens?** Click **AddOns** on the character select screen and check that Raid Rundown is listed and ticked. If it isn't listed, the folder is in the wrong place, often one level too deep (`RaidRundown\RaidRundown`).

**To update,** download the zip again, replace the folder and type `/reload` if you're in game. If anything looks wrong, restart the game.

## How to use it

Type `/rr`, pick a raid and a boss, then click:

| Button | Posts |
|---|---|
| **Brief** | the two lines that matter most |
| **Full** | every mechanic, one line each |
| **Any mechanic in the list** | just that one |
| **Guide link** | a link to the boss's video guide on wowfguides.com |

- **Shift-click** anything to see it yourself without posting.
- Notes go to raid chat, or to party or instance chat if that's the group you're in.
- A full rundown takes a few seconds, because lines go out one at a time. **Stop** ends it early.
- **Post before the pull.** The game can block addon chat during boss fights. The window tells you if it does.

## What the icons mean

| Icon | Meaning |
|---|---|
| Star | boss name |
| Skull | kills you or wipes the raid |
| Cross | move or avoid |
| Circle | where to stand |
| Square | tanks |
| Triangle | healing and dispels |
| Diamond | adds and damage |
| Moon | phase change |

## About the notes

The strategy mostly follows the excellent guides on [wowfguides.com](https://wowfguides.com/), summarized in this addon's own words. Details also come from [Method's guides](https://www.method.gg/wow-forever/raids), Deadly Boss Mods' timings and the game's spell data. Watch the full guides if you're new to a fight.

Notes were last checked on 2026-12-22, and bosses can change with hotfixes. Spotted a mistake? [Open an issue](https://github.com/ATENHARA/raidrundown/issues).

To change a note for yourself, edit `RaidRundown\Data.lua` and type `/reload`. Keep a copy, because updating replaces that file.

## For developers

`luajit tests/run.lua` runs the tests, including that every line fits in a chat message. `python tools/status.py` checks whether anything needs updating.

MIT license. Not affiliated with or endorsed by Blizzard Entertainment, wowfguides.com, Method or Deadly Boss Mods.
