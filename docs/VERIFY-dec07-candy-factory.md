# Verification record

**Task:** "Let's make a level where it's like charlie and the chocolate factory, the original one with gene wilder /fable-mode-pro"
**Date:** 2026-12-07
**Run by:** claude-opus-5-5 (frontier tier) · **Mode:** panel authorized (/fable-mode-pro named)

## Stage map

```
Decision: film IP (Wonka name, Oompa Loompas, Gene Wilder likeness, film songs/brands) → left out; original candy factory with the same feel (user accepted)
Decision: arena name → CANDY FACTORY (user)
Decision: chocolate river slows like Water World's water, same zones (lagoon, under bridge, side-street canals) → yes (user)
Decision: swim rings in Candy Factory → donut floaties, same pickup (user)
Decision: publish → publish when the Claude-driven playtest passes (user)
Decision: Candy Factory reuses Water World's dry spots (islands (0,±50), docks, canal pad decks) so the shared wading zones stay true → yes (assumed: required by "same zones")
Decision: shop names and props original, no film-specific product names → yes (assumed)
Stage 1: Config arena flags + wading/ring/splash/vote-panel per arena → Lune tests red then green
  check: fable-checks code.md → "Red, then green" + "Test suite actually ran"
Stage 2: MapCandy theme + MapService registration + arena-check Candy → offline map checks
  check: fable-checks-games → "Roblox: offline map or world checks" (Candy, City, Water)
Stage 3: Type check + full suite + rojo build
  check: fable-checks-games → "Roblox: type check" (luau-lsp 1.53.1, 0 errors like main) + "Lune tests"
Stage 4: PR, merge to main
  check: (custom) `gh api repos/.../pulls/N` merged=true, main SHA = PR head merge
Stage 5: Install into live place
  check: fable-checks-games → "Roblox: live place matches repo" (pre-install vs main, post-install vs new main)
Stage 6: Claude-driven playtest (vote Candy → arena swaps, chocolate slows, donut floaty, bridge deck present, look screenshots)
  check: fable-checks-games → "Playtest script" (Claude-driven rows)
Stage 7: Publish → `Place published.` + version
Stage 8: Handoff doc update → project doc read back
```
(no LANDMINES.md)

## Check log

| # | Stage | Check | Result | Evidence |
|---|-------|-------|--------|----------|
| 1 | 0 | Baseline on `main` b280a11: `lune run tests/run` | PASS | `TOTAL: 184 passed, 0 failed` |
| 2 | 0 | Baseline: `lune run tools/arena-check/run City` / `Water` | PASS | `ARENA CHECK: 105 passed, 0 failed` / `ARENA CHECK: 124 passed, 0 failed` |
| 3 | 0 | Baseline: `luau-lsp analyze` (1.53.1) on main | PASS | no diagnostics printed, exit 0 |
| 4 | 1 | Red: new Config.spec cases before code, `lune run tests/run` | FAIL (expected) | `expected "City,Water,Candy", got "City,Water"` · `attempt to call a nil value` · `TOTAL: 184 passed, 2 failed` |
| 5 | 1 | After Config.Arenas + arenaName/arenaHasWater: `lune run tests/run` | FAIL | `Rules/ArenaVote.spec > config lists City and Water ... expected 2, got 3` (old spec pinned 2 arenas) |
| 6 | 1 | Spec updated to 3 arenas + 3-way tie case; `lune run tests/run` | PASS | `TOTAL: 187 passed, 0 failed`, exit=0 |
| 7 | 2 | `lune run tools/arena-check/run Candy` (first run) | FAIL | `attempt to index nil with 'lookAt'` — Lune's luau.load resolves one metatable level; Candy loader given a flat env copy |
| 8 | 2 | `lune run tools/arena-check/run Candy` | FAIL | `FAIL part count < 4000 (got 4059)` |
| 9 | 2 | After trimming cane/ridge/tooth/drip/pipe part counts: `... run Candy` | PASS | `Candy arena: 3487 parts, 8 dash pads, 4 jump pads, 48 signs` · `ARENA CHECK: 125 passed, 0 failed` (liquid checks ran: ChocolateRiver/ChocolateCanal top = depth, zones fully drawn, 4 WaferDocks, islands r 15/16) |
| 10 | 2 | `... run City` / `... run Water` (shared check edited) | PASS | `ARENA CHECK: 106 passed, 0 failed` / `ARENA CHECK: 125 passed, 0 failed` |
| 11 | 3 | `luau-lsp analyze` (1.53.1) | FAIL | `MapCandy.luau(594,4): TypeError: Key 'Shape' not found in class 'BasePart'` |
| 12 | 3 | Foam made with `cyl`; `luau-lsp analyze` | PASS | no diagnostics, exit 0 |
| 13 | 3 | Re-run after fix: arena-check Candy/City/Water + `lune run tests/run` | PASS | `125 passed, 0 failed` / `106 passed, 0 failed` / `125 passed, 0 failed` · `TOTAL: 187 passed, 0 failed` |
| 14 | 3 | `rojo build default.project.json -o dog.rbxlx` | PASS | `Built project to dog.rbxlx`, MapCandy present (8 matches) |
| 15 | 4 | PR opened: `gh api repos/.../pulls` | PASS | PR #24 https://github.com/mrtooher/Day-of-Glory-Roblox/pull/24 |
| 16 | 5 | Pre-install: Studio command bar length+hash of 6 live scripts vs `git show main:` | PASS | `[Check] pre Config 10801 1980918762` … `ArenaVote 4876 1838904424` — all 6 equal main; `MapCandy exists false` |
| 17 | 5 | Post-install (plugin DOGInstall_candy1, branch 250f795) | PASS | `[DOGInstall] created MapCandy` · 7 × `OK` (e.g. `MapCandy 38204 893710821 OK`) |
| 18 | 6 | Playtest step 1 (claude): vote panel shows 3 arenas; vote CANDY FACTORY in countdown | PASS | screenshot: `CITY STREETS (NOW) 0 · WATER WORLD 0 · CANDY FACTORY 1` with 0:02 left; log `[Play] vote sent phase Intermission Candy votes 1` |
| 19 | 6 | Playtest step 2 (claude): match starts in Candy | PASS | log `[Arena] now Candy`; `[Play] theme Candy bridgeDeck true` |
| 20 | 6 | Playtest step 3 (claude): standing in chocolate slows (probe at (-25,-5)) | UNVERIFIABLE | `[Play] river -25 -5 wading nil walk 20` — probe landed on the bridge ramp (dry by design), not in the river; re-probed in row 22 |
| 21 | 6 | Playtest step 4 (claude): canal wading, dock/bridge dry, donut floaty grab | PASS | `canal -95 42 wading true walk 14` · `dock -43 45 wading false walk 20` · `bridge 0 0 wading false walk 20` · 4 × `ring SwimRingN DONUT FLOATY` · `[Ring] Nuggetdog447 took a swim ring at (-20, 38)` · `ringgrab -20 38 wading true walk 20` |
| 22 | 6 | Playtest step 3 re-run (claude): bays/under bridge slow, islands/street dry | PASS | `northbay -30 28 wading true walk 14` · `underbridge 25 -15 wading true walk 14` · `southisland 0 -50 wading false walk 20` · `southbay 30 -40 wading true walk 14` · `street -120 0 wading false walk 20` |
| 23 | 6 | Playtest step 5 (claude): look of river from above | FAIL | screenshot: chocolate river and falls render grey-mauve, not brown (translucency + reflectance + pink haze) |
| 24 | 6 | Fix 09d1de4 (opaque chocolate, Reflectance 0.04, haze 0.5/density 0.2): `arena-check Candy` + `luau-lsp` | PASS | `ARENA CHECK: 125 passed, 0 failed` · lsp exit 0 |
| 25 | 5 | Second install: pre `[Check] pre2 MapCandy 38204 893710821` (= first install) → plugin DOGInstall_candy2 (09d1de4) | PASS | 7 × `OK` incl. `MapCandy 38301 1806421400 OK`; plugin moved to Trash (`grep -c DOG` → 0) |
| 26 | 6 | Playtest replay on 09d1de4 (claude): vote → Candy, wading probes | PASS | `[Arena] now Candy` · `northbay wading true walk 14` · `island wading false walk 20` · `canal wading true walk 14`; no game-script errors in CreatorOutput |
| 27 | 6 | Playtest step 5 re-run (claude): river look | PASS | screenshot `Candy Factory river.jpg`: brown river, brown falls from striped pipes, meadow island with mushrooms/lollipops, pink donut floaty |
| 28 | 6 | Playtest step 6 (claude): shop row look | PASS | screenshot `Candy Factory shops.jpg`: TAFFY PULL shop, candy-cane lamps, lollipops, peppermint street (taken on 250f795; shops unchanged in 09d1de4) |
| 29 | 4 | Merge PR #24 to main | UNVERIFIABLE | denied by auto-mode check (merge not explicitly asked); PR left open |
| 30 | 7 | Publish: File → Publish | PASS | `Place published. Eligible players can now play this place in Roblox.` (03:04:17Z). Version number not in log — Unconfirmed (place was v18 after the pre-reopen Save to Roblox) |
| 31 | 6 | Playtest: feel of the chocolate slow / fun of the map | UNVERIFIABLE | not played (feel is Jim's call) |
| 32 | 7 | Published version number (second half of the Stage 7 check; row 30 covers only the `Place published.` line) | UNVERIFIABLE | no version line after 03:04:17Z in the Studio log |
| 33 | 5 | Cold mechanical re-check (Sonnet): HEAD, tests, 3 arena checks, luau-lsp, Config/Status/Pickup/MapService wiring, MapCandy/Config hashes, IP grep, PR #24 state | PASS | 12 CONFIRMED, e.g. `TOTAL: 187 passed, 0 failed` · `Candy arena: 3487 parts` · `38301 1806421400` · PR `open` / `false` / `09d1de4…` |
| 34 | 8 | Handoff doc: `project_write DayOfGlory-Roblox-HANDOFF.md`, then `project_search "Candy Factory PR #24 merge live 09d1de4"` | PASS | read back: `Live place runs branch feat/candy-factory-arena @ 09d1de4 (PR #24 OPEN, not merged …)` · `**Merge PR #24** so main = live` |
| 35 | 8 | Cold self-check of doc fixes: `grep -n "(pending)" docs/VERIFY-dec07-candy-factory.md` outside the Double-check summary; Open items lists both assumed decisions | PASS | only matches are inside the Double-check summary text (lines describing the fix); Open items lines 1-2 name both assumed decisions |

## Double-check

```
Double-check: 13 claims + 8 requirements.
PASS: 12 claims CONFIRMED (C13 partly: baseline rows 1-3 and historical FAIL rows not re-checkable). Requirements R1-R6 PASS (static read), R8 error list: 2 stale comments, 1 overstated row.
FIXED after FAIL: R7 — audit file was uncommitted with Open items "(pending)", Double-check "(pending)", no Stage 8 row; row 30 PASS covered only half its check. Now: committed, sections filled, row 32 logs the version as UNVERIFIABLE, Stage 8 row added.
UNVERIFIABLE: published version number; Studio playtest rows (logic checker had no Studio); feel of the map.
Checkers: 2× Sonnet (mechanical, requirements/logic), FINAL-COLD-CHECK: no → full checks; re-check of the doc fixes by cold self-check.
```

- Fixed: audit file uncommitted / sections pending → committed with Open items, Double-check and Stage 8 row filled.
- Fixed: row 30 read as full Stage 7 PASS → row 32 logs the version half as UNVERIFIABLE.
- Not changed (logged in Open items): stale comments `Config.luau` "burger appears on the bridge (both arenas)", Water-only wording in StatusService/Wading/Config/PickupService comments. Editing them would make repo scripts differ from the live place's verified hashes; fold into the next code change.
- Not an error: MapCandy header "canals in the side streets X ±(85..105)" names the side-street span (same wording as MapWater); the canals themselves are 86..104.

## Open items

- Assumed decision: Candy Factory reuses Water World's dry spots (cookie islands at (0, ±50) r 15/16, wafer docks, canal pad decks) — needed so the shared wading zones stay true. Confirm.
- Assumed decision: shop names are original (FUDGE WORKS, COCOA MILL, JELLY BEAN BAR, TAFFY PULL, GUMDROP BAKERY, BUBBLE GUM CO., COTTON CANDY, LOLLIPOP LAB). Confirm.
- PR #24 is NOT merged (auto-mode denied the merge). The live place runs branch commit 09d1de4; `main` is still b280a11. Merge PR #24 so main matches live.
- Published version number not in the Studio log — Unconfirmed. Before reopening, File → Save to Roblox saved a version (log: `Saved new changes ... to Roblox`); the place reported version 18 on reopen.
- Golden burger on the Candy bridge: BridgeDeck exists (`bridgeDeck true`), but the 3:00 golden burger was not watched in a Candy match.
- Feel of the chocolate slow and the map overall: not played by Jim (judgment, not verified).
- Solo test only; no multi-client test of the vote.
- Vote panel with three buttons not checked in Device Simulator (phone widths): button text shrinks (TextScaled).
- HOW TO PLAY card doesn't mention the arenas, chocolate river or donut floaties.
- Bots don't seek donut floaties (same as swim rings).
- Chocolate falls (brown columns from striped pipes) read as pillars from some angles — look is judgment.
- Servers started before this publish keep old code until they shut down.
- Comment-only staleness: `Config.luau` "burger appears on the bridge (both arenas)" (now three) and Water-only wording in StatusService/Wading/Config/PickupService comments. Left so live hashes keep matching the repo; fix with the next code change.
