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

## Double-check

(pending)

## Open items

(pending)
