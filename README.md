# luashitacast

LuAshitacast job files for the addon on HorizonXI.

## Layout

| Path | Copied to |
| --- | --- |
| `*.lua` (job files + `settings.lua`) | the character folder you pick, e.g. `LuAshitacast\Jcofer_177316` |
| `common\` | `LuAshitacast\common` (always) |

Shared files in `common\`: `starting.lua` (Lv1-9 gear), `sets.lua` (holiday and /healing gear), `resting.lua` (gear while resting).
| `tools\` | not copied (validator and syntax checker used while editing) |

## Copying into the game

Run `1 - copy.bat` from this folder (`LuAshitacast\claude_files`). It always copies `common\`, then asks which character folder gets the job files:

1. Jcofer_177316
2. Jcoferbastok_183506
3. Jcoferwindurst_186031
4. All three
5. None (common only)

Files are copied over the old ones. Nothing in the destination is deleted.
