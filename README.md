# luashitacast

LuAshitacast job files for the addon on HorizonXI.

## Layout

| Path | Copied to |
| --- | --- |
| `*.lua` (job files + `settings.lua`) | the character folder you pick, e.g. `LuAshitacast\Jcofer_177316` |
| `common\` | `LuAshitacast\common` (always) |
| `tools\` | not copied (validator and syntax checker used while editing) |
| `_backups\` | not copied (older versions of changed files) |

Shared files in `common\`:

| File | What it does |
| --- | --- |
| `gcinclude-rag.lua` | commands, weapon lock, lockstyle and settings shared by every job |
| `gcmelee.lua` / `gcmage.lua` | logic shared by melee jobs / mage jobs |
| `gcdisplay-rag.lua` | the bar at the top of the screen (`positionOnLoad_y` sets its height) |
| `gearlevel.lua` | the Gear Lv checkbox and dropdown next to the bar |
| `starting.lua` | level 1-9 idle gear |
| `sets.lua` | holiday and `/healing` gear |
| `resting.lua` | HP / MP gear while resting |

## Copying into the game

Run `1 - copy.bat` from this folder (`LuAshitacast\claude_files`). It always copies `common\`, then asks which character folder gets the job files:

1. Jcofer_177316
2. Jcoferbastok_183506
3. Jcoferwindurst_186031
4. All three
5. None (common only)

Files are copied over the old ones. Nothing in the destination is deleted.
Type `/lac reload` in game to load the new files.

## Commands

Commands for every job. Typing a set command again turns it off.

| Command | What it does |
| --- | --- |
| `/idle` | switch between the Normal and Alternate idle sets |
| `/dt` (`/pdt`), `/mdt`, `/evasion` (`/eva`), `/override` (`/or`) | wear that set |
| `/fireres`, `/iceres`, `/lightningres`, `/earthres`, `/windres`, `/waterres` | wear that resistance set (short: `/fres` `/ires` `/lres` `/eres` `/ares` `/wres`) |
| `/healing` | healing gear over your idle gear |
| `/kite` | movement gear |
| `/christmas` (`/xmas`), `/halloween`, `/thanksgiving`, `/easter`, `/summer` (`/sunbreeze`), `/yukata` | holiday idle gear |
| `/holiday`, `/holiday off` | show or turn off the holiday set |
| `/weaponlock`, `/weaponlock on`, `/weaponlock off` | weapon lock: above 150 TP no set changes Main, Sub or Range |
| `/gearlevel <1-75>`, `/gearlevel on`, `/gearlevel off` (`/glv`) | only use gear of that level and below, in every set (same as the Gear Lv checkbox and dropdown) |
| `/lock`, `/lockset <number>` | lock all gear / wear a LockSet and lock it |
| `/weapon <1-3>` (`/wl`) | pick or cycle the weapon loadout (not BLM) |
| `/lag` | turn midcast delays off or on |
| `/gcdisplay` | show or hide the bar |

Job-only commands are in `LuAshitacast\Commands.md`.

## Item names

Use the short name shown in the item's window, e.g. `Mst. Helm +1`, not `Monster Helm +1`. An item with the wrong name is skipped without an error.

## Checking files after editing

```
node tools/syntax.js PLD.lua
python3 -I tools/validate_job.py PLD.lua NIN.lua
```

The validator checks every job file you list. `syntax.js` takes one file at a time.
