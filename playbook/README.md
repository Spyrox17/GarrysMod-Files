# Garry's Mod port playbook: reference files

Companion to the "Garry's Mod Port Playbook" document. Everything here comes from the MechWarrior 3 port project. Treat it as worked examples for porting any game's content into a Starfall chip, not as content to reuse.

IMPORTANT: the scripts were written to run from `/tmp/mw3/` and have that path hardcoded in places. Copy `tools/`, `templates/` and `data/` into one working folder (the scripts expect `thor/template.lua` and `thor/loader.lua` under it, and the game's extracted files in `out/`), or fix the paths first. The game's own files are not in this repo.

## tools/
- `flt.py` parses the game's model files (nodes, meshes, firepoints). `gz.py` is the lower level polygon reader (a bug with zero fourth index polygons was fixed here).
- `zrd.py` reads the game's data-definition (dfn) text format. `unpack.py` unpacks the game archives.
- `rtex.py` decodes the main texture archive (raw RGB565, flag per texture). `cpdec.py` decodes the cockpit palette textures with transparency.
- `gen_mech.py` builds nodes, meshes, firepoints and texture tiles per vehicle (coordinate conversion lives here, plus the Daishi shin clamp). `gen_cp.py` builds the cockpit mesh. `gen_lab.py` builds the load-out screen data.
- `build_mech.py` and `build_thor.py` assemble the chip head, body, mesh file and patch block, and push to the repo folder. `build_mech.py` has per-vehicle settings blocks to copy for a new vehicle.
- `jitchk.py` is the LuaJIT compile check (catches the 60 upvalue limit). `runlua.py` runs Lua under lupa. `ldrtest.py` tests the loader.
- `mk_sfx.py`, `mk_sfx2.py` cut and join sound effects. `cprender.py`, `cprender2.py`, `prev.py` render the model or cockpit offline for checking.

## templates/
- `template.lua` is the full chip template with the numbered settings sections and the `@@...@@` placeholders that the build script fills.
- `loader.lua` is the loader block (GitHub download, patch application, client and server handshake).

## data/
Converted game data and atlas rectangle JSON used as examples: material names, weapon and equipment tables, one vehicle's data definition (JSON), and `revs.json` (revision counters per vehicle).

## harness/
Lua mock harnesses for logic checks. They need mocks added for `hasPermission` and `worldToLocal` before they run newer bodies.

## example_chips/
The newest delivered chip (head, patch block, loader) and the patch block file.

Delivered bodies, meshes and textures live in `mw3/` next to this folder.

## Access list (blacklist)
`mw3/blacklist.txt` holds hashes of blocked players (SteamID, STEAM_0, STEAM_1 and 64-bit forms), server IPs and server hostnames. The loader in `templates/loader.lua` downloads it before anything else and stops if the chip's owner or server matches. Add entries with `python3 tools/blacklist.py add <steamid|steamid64|ip|hostname>` and push the file. Entries are hashes, so the file does not name anyone.
