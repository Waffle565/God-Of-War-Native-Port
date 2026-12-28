# Fair readiness (14 January 2027): GoW 1 and GoW II on the Switch

This is a desk review (agent fair-ready, 2026-12-25; second pass the same day by agent fair-ready2: controller,
HOME button, 1080p, the audio items' console coverage, GoW 1 tests on the installed build, the console test order).
It was read-only: no console use, no build, no game run. It
covers what the docs, logs and code say about showing both Switch ports at the fair. There, visitors play both
games docked on a TV. Afterwards the user plays both games handheld from start to finish. Every claim cites
file:line. Repos: **G1** = `C:\Users\lovas\Claude\God Of War` (this repo), **G2** = `C:\Users\lovas\Claude\God Of
War II`.

Evidence classes, kept strictly apart:
- **CONSOLE**: measured or seen on the real Switch.
- **PC**: seen only on the PC build (the oracle).
- **NOT TESTED**: no record of it anywhere.
- **ESTIMATE**: inferred by this review, never measured.
- **USER**: the user's own statement, relayed by the coordinator.

Installed defaults:
- GoW II: `update_comb12`, main md5 a1b7785a (G2 docs/status.md:4; since 2026-12-28 evening, agent comb12-inst: update_comb11d
  + the GPU cut GOW_GPU_CUT_MESHSEL on by default, five perf flags on, 196 deko3d shaders; G2 docs/performance.md "comb12
  install"). Fallback: `update_comb11d` b6136cfe (rollback comb12 -> comb11d -> comb12 tested 2026-12-28); older
  fallback `update_irxfix` 61d8e6a8. Not tested on comb12 / comb11d: docked / TV. Most GoW II findings below were made
  on update_irxfix.
- GoW 1: `update_dips40s` + FAILGT, exefs md5 a9bd347c (G1 docs/status.md:9-11).

## Summary (no spoilers: level codes only)

**Blockers for the fair, in order:**
1. **Neither game has ever run docked on the console.** Every console test was handheld, by rule (G2
   docs/switch.md:199-201, G1 docs/status.md:13). Docked play, the TV picture, HDMI audio and a dock↔handheld
   switch are all NOT TESTED (section "Dock mode").
2. **The test bot's virtual controller can take player 1.** Both games read only player 1 + handheld
   (G2 ps2_pad.cpp:57-64, G1 ps2_pad.cpp:58; G2 docs/switch.md:255-257). Docked there is no handheld input, so a
   visitor's controller that the system numbers as player 2 is ignored. At the fair the user plays with **one wired
   Pro Controller zip-tied to the table**: turn usb-botbase off, keep the Joy-Cons away, make the Pro player 1
   (operator checklist in section "Controller at the fair"). A disconnect never pauses the game (same section).
3. **GoW 1: no continuous session longer than ~8 min**; neither game has a sleep/resume or button-mashing test
   (section "Never tested"). GoW II has run 1 h twice in one process, handheld (stable, no memory growth, reloads
   fine), and its heat test was stopped at 15 min: the board temperature was still rising toward the 48 C limit
   (section "GoW II long runs and heat").
4. **The HOME button lets a visitor leave the game** and reach the profiles, System Settings and the home menu. The
   games could block it (libnx calls exist, not used); non-code measures first (section "HOME button").
5. ~~**GoW II: 4 of the 5 natively fixed audio items never ran on the console**~~ **Done 2026-12-26 (fair series):**
   PEGA30, SPIR37, SPIR38 ran on the console (test package, warps) with no hang and no audio error; the PEGA30 boss
   fight itself not reached (section "Fair console series").
- GoW 1 console tests run on the installed update_dips40s as it is (user decision 2026-12-25), on the test profile
  "claude" with a copy of the user's save; rules in section "Save safety". The separate test copy of the first pass
  is obsolete.
- Console test order: section "Console test order" (dock / TV / controller items with the user, time to agree).

**Normal playthrough evidence (what really reached the screen in order, not by warps):**
- **GoW 1: USER.** The user started a real playthrough on update_dips40s and says it runs well. The point reached
  is not recorded in any doc or log (searched G1 docs/ and port/switch/logs). Earlier console play from a new game
  stopped in early levels: two console-only crashes there were fixed (G1 docs/history/status-2026-10.md:1048-1070),
  and the console's old shared card held saves at ATHN02A / ATHN02C only, 0:36 and 0:57 play time
  (G1 docs/saves.md:56). Everything later was reached by warps: the 108-zone sweep and the boss warps
  (G1 docs/switch-sweep.md:185-213).
- **GoW II: nothing beyond the opening.** On the console: New Game, intro movie and the first fight area
  (G2 docs/switch.md:283-293, docs/lang-audio.md:100-105). All other console runs started from card copies with Load:
  the phase-1b fight card, the RHOD50 card, and BOG80 / PEGA50 / ATLAS220 / ZEUS10 / PAL80
  (G2 docs/performance.md:205-263, docs/optimize-plan.md:283-301). The 190-item full check is **PC only**, and every
  item there is a Load + forced warp from a card (G2 docs/fullcheck.md:209-212, 338-344). No real level transition
  after the opening, no real save in a user profile (G2 docs/saves.md:84-86) and no user play are recorded.

**Best demo candidates (CONSOLE-measured, handheld):**
- **GoW II:**
  - the phase-1b fight route: 47-55 fps mean, worst 5 s window 44-52 (G2 docs/performance.md:255-263);
  - RHOD50 gameplay: 54.5-56.8 fps (G2 docs/performance.md:258-262). The in-engine sequence that follows runs at
    ~31 fps, so stop before it.
- **GoW 1:** PAND04E 59.2 / 59.8 (G1 docs/switch-sweep.md:200), ATRET01B 49-57 min / 57-60 mean
  (G1 docs/performance.md:1636), the PAND02I and ARENA27 fight zones 50-55 / 57-58 (G1 docs/switch-sweep.md:208-209).
- **Avoid in GoW 1:** ATHN06C (~38), OLYMP02 (~43) and ATHN01D (~43-47), the lowest zones
  (G1 docs/performance.md:1217-1221).
- **Avoid in GoW II:** PEGA40 entered by any route other than its neighbours (G2 docs/fullcheck.md:200-205), and the
  DIFF items below.

**Console time (ESTIMATE, details at the end):**
- GoW II: ~6 h.
- GoW 1: ~6 h (no install step: tests run on the installed dips40s).
- The user must be there for the dock, TV and controller items (~1.5 h of the total).

## Aperto (2026-12-26)
Foglio per lo stand: [fair-operator-sheet.md](fair-operator-sheet.md). Sessione con la TV e l'utente (~1,5 h):
[tv-session-plan.md](tv-session-plan.md).
- **Calore nel dock non misurato sul default.** Nessuna delle due build installate ha un misuratore; finora solo
  modalità portatile sul caricatore (GoW II ora fredda r32: PCB max 46.8 C). Nel dock (GPU 768, meno aria) atteso
  più caldo. GoW II si misura col pacchetto update_irxpwr2 (stesso codice + misuratore, punto (c) di
  tv-session-plan.md); GoW 1 non ha nessuna build con misuratore.
- **Lo scontro principale di PEGA30 non è stato raggiunto** sulla console: r41 è arrivato al punto di warp del
  livello, senza blocchi né errori audio (sezione "Fair console series").
- **La camminata nella direzione dei visitatori** (da Nuova partita al primo cambio di zona, in avanti) non è mai
  stata fatta sulla console: l'unico passaggio camminato è RHOD16 -> RHOD15 all'indietro, con una build di prova
  (r40). Lo gioca l'utente nel punto (b) della sessione con la TV.
- **Calo a ~43 fps nei combattimenti affollati dei livelli avanzati** (SPIR37: 53 -> ~44, min 38.8; SPIR38:
  53 -> 43, min 36.2; portatile). I visitatori partono dall'inizio e difficilmente ci arrivano; nel dock (GPU 768)
  la stima è migliore, non misurata.

---

## GoW II (G2), default update_comb12 since 2026-12-28 evening (update_comb11d from the morning, update_irxfix before; the findings below are from irxfix unless dated later)

### 1. Open hangs, crashes, visible defects
| # | what | where / route | class | source |
|---|---|---|---|---|
| 1 | CRASH on a forced warp into PEGA40 (JALR through a garbage vtable) | PEGA40 warped from the RHOD50 or PEGA50 card. Warped from its neighbour PEGA42 it runs at 48-59 fps. The level is reached only from PEGA35 / PEGA42, so this is judged a test-hook artifact, not a port bug | PC | G2 docs/fullcheck.md:200-205, 356 |
| 2 | DIFF vs PCSX2: animation / camera / sea phase | ATLAS247, BOG225, ISLE15, RHOD15, the BOG225 boss item (QTE poses), and the RHOD50 boss item (opening-scene camera, mad ~10) | PC | G2 docs/fullcheck.md:342, 357, 115-117 |
| 3 | IRXCODE sites, now native in irxfix: SMPD 0x4ac8 bank 0 / -1 (PEGA30, the PEGA30 boss item, SPIR37, SPIR38) and the 0x5584 stream eviction (the RHOD50 boss item). On the Switch the old code lost the RPC result (sound lost, or a hang if the EE waits) | fixed on PC (4 PASS + 1 DIFF, IRX 0). **CONSOLE, update_irxfix, 14 runs** (r13, r14, r17-r28, sw-clk1, handheld): the phase-1b fight route and the RHOD50 Load running on into the following in-engine sequence (the RHOD50 boss item's opening, the last scene of that group; r14, r21-r24 = 5 runs, plus the install run i1): ACCEPT ok in all 14, LOADCHK ok, IRX code 0, IRX error reports 0, native error paths 0, audio missing 0 / dropped 0. **So the RHOD50 boss item is console-tested; PEGA30, the PEGA30 boss item, SPIR37 and SPIR38 never ran on the console** | G2 docs/fullcheck.md:353-360, docs/iop-native.md:2117-2142, docs/performance.md:237-241, 251-262, 284-285, docs/status.md:4, 82 |
| 4 | "STREAMER ERROR OUT OF BUFFERS" -> 0x67e4 returns **-2** (no free stream slot): the native eviction path | RHOD50 boss item (13-14 times in the slow IRX-code PC runs). The native runs never reach it, on the PC or on the console ("native error paths 0" in all 14 console runs), so the native eviction is **not oracle-checked and never executed anywhere**. At worst one sound stream does not start | PC; CONSOLE: the level runs clean, the branch is not taken | G2 docs/iop-native.md:2129-2146, docs/performance.md:284-285 |
| 5 | `[gs-hw] mesh program (stage family N) link failed ... too many instructions` | every comb10 PC log | PC only (NVIDIA GL). deko3d builds the stage | G2 docs/fullcheck.md:180-186, 362 |
| 6 | RHOD50 in-engine sequence ~31 fps (GameThread ~98 % busy) | RHOD50 Load, after ~16 windows of gameplay | CONSOLE | G2 docs/performance.md:241-244, 258-262 |
| 7 | Load of a save into a hang (SMPD 0x7958) | update_comb3 Load from the menu, fixed since | CONSOLE (fixed). The irxfix install run passed LOADCHK on RHOD50 | G2 docs/fullcheck.md:209-211, docs/status.md:82 |

None of the fixed items (the RHOD50 hang c9f467b, the sky blocks, the intro movie at 0.55x) is open
(G2 docs/fullcheck.md:148-170, docs/gs.md:133, docs/switch.md:377).

### 2. Never tested on the real Switch (GoW II)
| item | status | source |
|---|---|---|
| continuous 1-2 h play | **CONSOLE, handheld on the charger, 2026-12-25**: two 1-h runs in one process each (RHOD50 card copy): stable, no progressive fps drop, 36 loads in all (death + continue, checkpoint restart, quit to title + Load) fine, memory flat after the second Load. Heat: stopped at 15 min of fighting, board 46.6 C and still rising (section "GoW II long runs and heat"). Docked: NOT TESTED | G2 docs/performance.md "Long runs for the fair" |
| sleep / resume, HOME suspend + resume | **NOT TESTED**. The code: the 2 s keeper re-applies the clocks after HOME / sleep. No hook before sleep | G2 ps2_switch_runtime.cpp:107-109, 174-197; docs/performance.md:74-81 |
| handheld ↔ dock switch | **NOT TESTED**. All console tests handheld by rule | G2 docs/switch.md:199-201 |
| save + load | **CONSOLE on test card copies only** (2026-11-12: save into slot 2, read back on a fresh boot; Load slot 1 -> gameplay; 2026-11-15 full check: save, then load of the console save). **NOT TESTED** in a user profile: the users' folders held no GoW II saves | G2 docs/saves.md:83-92, docs/ee-native.md:176-178 |
| movies / FMV | **CONSOLE**: intro movie 29.7 pictures/s in sync (2026-11-09), Italian dub to the end (2026-11-15). Other movies: PC only (full check) | G2 docs/switch.md:377, docs/lang-audio.md:100-105, docs/fullcheck.md:188-199 |
| menus / options / language | **CONSOLE**: title menu, save / load menus, system Italian + GOW_TEXT=en (2026-11-15). Options menu: NOT TESTED. Other languages: PC only | G2 docs/lang-audio.md:100-108, docs/switch.md:285-293 |
| controller | **CONSOLE**: only the bot's virtual pad as a Pro Controller, and the attached Joy-Cons in handheld. Detached Joy-Con, a real Pro Controller, a reconnect: **NOT TESTED** | G2 docs/switch.md:255-264, 278-281 |
| random button mashing, quitting from menus | **NOT TESTED** (all input is scripted pad scripts) | G2 docs/saves.md:93-94 |
| the native audio fixes | **CONSOLE** for the RHOD50 boss item (5 + 1 runs, see table 1 row 3). **NOT TESTED** on the console: PEGA30, the PEGA30 boss item, SPIR37, SPIR38 (the SMPD 0x4ac8 bank 0 / -1 path). On the PC PEGA30 prints 2 x `989 ERROR 20 0 0 0 0`, so a console run there should log `native error paths: N reports` with N > 0 and audio missing 0 / dropped 0. Reachable like the PC full check: a card copy, Load, then env.txt `GOW_WARP=<level>` (the hook is not behind a build flag, ext/PS2Recomp-irxfix ps2xRuntime/src/runner/gow2_overrides.cpp:1096-1146; NOT TESTED on the console) | G2 docs/iop-native.md:2138-2141, docs/fullcheck.md:209-212 |
| relaunch time | **CONSOLE**: title menu ~10 s after the account picker. The full HOME-close -> relaunch -> Load cycle was not timed | G2 docs/switch.md:285 |
| battery (handheld, for the user's own play) | **USER**: ~30-35 min on battery at the default clocks. Desk estimate 78-103 min: the gap is unexplained | G2 docs/performance.md:104-108, 158-162 |

### 3. Demo levels (GoW II)
| route | fps mean / worst 5 s (CONSOLE, handheld, irxfix) | notes | source |
|---|---|---|---|
| phase-1b fight (card hw_test.mcd) | 53.1 / 46.4, 46.9 / 43.8, 55.1 / 51.6. Install run: 50.0 | spread ~±4 fps run to run | G2 docs/performance.md:255-263, 237-240, 12 |
| RHOD50 Load (card st_RHOD50) | gameplay 54.5-56.8; the following in-engine sequence ~31 | stop before the sequence | G2 docs/performance.md:258-262 |
| New Game opening (title, scenes, intro movie, first fights) | not measured on irxfix. On update 3 (2026-11-09, much older build): scenes 39-49, fights 28-35 | the natural start for visitors | G2 docs/switch.md:283-293 |
| BOG80, PEGA50, ATLAS220, ZEUS10, PAL80 Loads | pictures correct on the console (check-mode build update_rz4, no fps) | visually varied, fps unknown | G2 docs/optimize-plan.md:296-301 |
All 180 PASS items of the PC suite are candidates only once they have been seen on the console (G2 docs/fullcheck.md:342).

---

### 4. GoW II long runs and heat (console, handheld on the charger, 2026-12-25, agent sw-cpu2ab)
All on update_irxfix (the installed default, run as the test package) at the runtime clocks 1785 / 460.8 / 1600,
profile "claude", test card copies only; after every session the default was read back by md5, env.txt removed and
both games' user saves read back unchanged against the protected backup. Details G2 docs/performance.md "Long runs
for the fair".
- **Part 1** (61 min, RHOD50 card copy, attacks + death screen -> continue): counts for **stability and reloads only**
  (no progressive fps drop, 15 death + continue loads fine, no errors). It does **not** count for the worst case (a
  light section: 58-60 fps vs 51-53 in the measured fights) nor for heat (update_irxfix has no temperature meter).
- **Part 2** (65 min, one game process, RHOD50 card copy): 90 s of play, then a menu reload, alternating pause menu
  -> Restart from last checkpoint and Quit Game -> title -> Load. 21 loads in 62 min: 5 quit + Load (15.1-15.6 s
  from the slot choice to gameplay, not growing), 5 checkpoint restarts and 10 death + continue (0.4-0.5 s each).
  Memory: the GPU image pool grew at the first two level loads, then stayed flat (62.9 -> 63.1 MB from 21 to 62 min);
  the GS texture count crept 1880 -> 1955 (+15-35 per quit + Load). fps in gameplay 54-58 from start to end; the
  ~30 fps windows are the known RHOD50 in-engine sequence (table 1 row 6), replayed after every Load. No errors, audio
  without gaps, picture correct. **Not covered: walking from one level into the next** (open, next item).
- **Walking from one level into the next: verified in one direction, once, with a test build (console r40,
  2026-12-26); the visitors' direction stays OPEN.** r40 (test package update_irxp1 with `GOW_PAD_P1_ONLY=1`, Rhodes
  card copy + test warp to RHOD16): the bot walked Kratos off the RHOD16 platform into the water and RHOD15's swim
  tutorial came up (CD burst at that moment), 56.8-58.8 fps, no errors; no way back found blind, and no more return
  attempts (manager 2026-12-26). Not the default build, not from a New Game, not the visitors' direction (G2
  docs/fullcheck.md "Console r38 / r39 / r40"). Earlier status (the first thing a visitor who
  plays well meets): Console tries failed to reach an exit: the card copies start in unplayable spots (st_RHOD15
  underwater shaft, r27; st_PEGA42 Kratos takes no input, r28) and the bot cannot win the New Game opening fight by
  mashing. Findings (2026-12-25, PC only, G2 docs/fullcheck.md "Level-to-level walking probe"): **no game-made save
  past the opening exists** anywhere (repo, archive, user-save backup: all cards are the opening debug save or
  cardlevel edits of it); start-locator cards leave Kratos without control (PCSX2 the same, so the card edit, not the
  port); **on PC a forced warp into RHOD16 followed by a real walk crossed into RHOD15** (both neighbours streamed in,
  59.5-60 fps, no errors after the warp). No invulnerability / weak-enemy test option exists (a test-only flag is
  ~20 lines + rebuilds, and would not get a blind bot through the opening's scripted parts). **Plan:** a person plays
  one real transition in the dock session with the user (New Game through the opening into the next level, watching
  the load, picture, sound and fps), and keeps that save for later console tests.
- **Heat** (test build update_irxpwr1 = update_irxfix + the power meter, `GOW_PWR_LOG=1` only; not installed): the
  New Game arena fight, kept going by checkpoint restarts (51-56 fps). 2-min trial: the log has SoC, board (PCB) and
  battery temperatures, charger state and clocks. Then 15 min (started warm, ~10 min after the trial): SoC 42.4 ->
  45.6 C, board 43.2 -> 46.6 C, battery 32.3 -> 33.4 C; charger "enough" throughout (battery 100 %, net battery
  current ~0: the charger carries the whole load); no clock drop (1785 / 460.8 / 1600 every minute). Board still
  rising ~0.12 C per minute after minute 7 (battery ~0.07 C per minute): on that slope the board reaches the 48 C
  limit at about minute 27, so the 60-min continuous run was **not started** (coordinator's rule). Applies to
  **handheld on the charger only**; docked (dock clocks, less airflow) is NOT TESTED and expected warmer.
- **Parts 1 and 2: probably not much above 48 C, if at all (still not measured).** They ran at the same clocks
  (1785 / 460.8 / 1600, handheld on the charger) for 61 and 65 min. update_irxfix has no meter, so no temperature
  was recorded. At equal load and room temperature the steady temperature does not depend on the starting one, and
  the cold hour r32 (same scene type and clocks, below) levelled off at a max board of 46.8 C, so the parts probably did
  not exceed 48 C by much. They passed for stability (no crash, hang, clock drop or fps decay), not as a temperature
  proof. The meter build has an automatic thermal stop for test runs (G2 docs/performance.md "Thermal stop"), so later
  long runs cannot pass the limit unseen.
- **Room temperature:** the r32 result holds for that night's room temperature, which was not measured. A warmer fair
  hall raises every value by about the same number of degrees: even +10 C stays far from the sleep thresholds, but
  the fan would spin faster. Docked play (GPU 768 MHz) is to be measured separately.
- **This console only.** The fair console is delidded with PTM (phase-change material) instead of thermal paste
  (user, 2026-12-25): every temperature here applies to it, not to a stock Switch. Estimates from stock values (tskin,
  SoC / board offsets, docs/switch-thermal-limits.md) are indicative only; our measurements count. PTM settles after
  heating past its phase change (45 C listed for PTM7950; sources and caveats in docs/switch-thermal-limits.md).
- **Thermal stop + launch check (2026-12-25):** the meter build update_irxpwr2 stops the game by itself at a ceiling
  (G2 docs/performance.md "Thermal stop"); first try r21 at 44 C did not fire (max board 43.9 C). Run r22 was invalid:
  the Homebrew menu took over GoW II's title id at launch (Atmosphere default: R held at launch opens hbmenu; no
  override_config.ini on the SD), the test keys launched the homebrew "90DNS Testing Utility" by mistake (it only
  tests DNS; that it changed no setting is NOT verified). The test launch check now needs GoW II's title menu on
  screen before any key and a per-run nonce in the log. **Fair relevance:** a visitor holding R while the operator
  starts a game gets the Homebrew menu instead; the operator should start the games with nothing held.
  Cause probe (10 launches, half with the bot pad re-attached right before, as in r22): 10 / 10 reached the title
  menu, no hbmenu: **cause not found** (G2 docs/performance.md "Launch probe lp1"); the title check stays.
  **Auto-stop proven (r23):** at a 44 C ceiling the arena fight stopped itself after 4 min (board 44.1 C three times),
  closed the save store and left through the normal exit; user saves unchanged.
  The save written before a stop loads in the next boot, byte-exact (r26: same data fingerprint, gameplay reached).
  **Cold hour (r32, 2026-12-25 night):** 60 min of continuous arena fighting from a cold console (board 39 C at boot,
  its idle floor on the charger): the board levels off from minute ~10-15 at 44-46 C, **max board 46.8 / SoC 45.6 /
  battery 33.7 C**, computed skin 40-43 C (fan at its lowest step), full clocks, fps mean 53 (5-s min 38), no stop,
  no hang. The earlier "rising toward 48 C" worry came from a warm start; from cold it stays ~1 C under 48. This
  console only, handheld on the charger; docked (less airflow) still unmeasured.
  **Console warp try (r33 / r34, 2026-12-26):** the test warp `GOW_WARP` used for the PC level-walk probe does nothing
  on the Switch builds (update_irxfix and update_irxpwr2: no warp, no `[gow2-warp]` log line), so the RHOD16 -> RHOD15
  walk could not be repeated on the console (G2 docs/fullcheck.md "Level-to-level walking probe"). Saves unchanged.
  Cause: the Switch builds compile from a runner snapshot older than the hook. Test package update_irxwarp1 (r36)
  warps on the console exactly as on PC (RHOD16 in 0.6 s, 56-59 fps, memory fine), but blind stick input on RHOD16's
  platform only turned Kratos, so no level was crossed by walking on the console.
- **GS texture slots (from the code, G2 ext gs_dk.cpp / gs_hw_backend.cpp):** the deko3d backend has **16384 image
  descriptor slots** (`kImageSlots`, slot 0 = a dummy texture), one per live GPU image (game textures, palettes,
  render targets). Released slots are reused once the GPU has finished with them. The GS texture cache bounds
  itself: above 6000 entries it evicts the ones unused for 3000 uses (each keeps up to 3 older contents), palettes are
  cleared above 4096, parked textures are capped at 48 MB (bytes only, no count cap). In use = `slots` - 1 -
  `free_slots` of `[gs-dk-img]` (`slots` is the never-used high-water mark; freed slots are reused only once it
  reaches 16384): r18 (G2 port/cpu2ab/r18_r17_A/run3/log.txt) hit the 16384 high-water at ~20 min and kept going on
  reused slots, in use 1280 (t=465 s) -> 1880 (t=1395) -> 1955 (t=3720); r32 (r32_h_T/run1) 1917 -> 2106 -> 2267 over
  the same hour: slow growth in both. If all 16384 were ever in use, `takeSlot` first waits for the GPU and retires
  released slots; if none comes free it logs `[gs-dk] out of image descriptor slots` and returns 0, and
  `writeDescriptor` then **overwrites slot 0's descriptor** (the 1x1 dummy) with the new image: every slot-less
  texture and every unbound sampler shows that image, and after it is freed, recycled image memory (**garbage
  textures until a restart**: slot 0 is never rewritten; no hang or crash; gow2-switch gs_dk.cpp:763-767). Not
  expected within a fair day at the measured creep, but a restart clears it (operator list).

## GoW 1 (G1), default update_dips40s + FAILGT

### 1. Open hangs, crashes, visible defects
| # | what | where / route | class | source |
|---|---|---|---|---|
| 1 | no crash, hang or frozen picture in the last full sweep (108 zones, 53 movies, 9 boss zones) | all zones by warp | CONSOLE (update_dips32, 2026-11-01) | G1 docs/switch-sweep.md:185-197 |
| 2 | low fps (mean < 50, min < 40) | ATHN06C 38.2 / 35.4, ATHN01D 43.4 / 38.0, PAND02B 46.5 / 38.6, fight on the ATHN01D deck 48.3 / 37.4 | CONSOLE | G1 docs/performance.md:1213-1228 |
| 3 | KIexster fixes kx1 (incl. crash-safe card writes `.tmp` + `.bak`) built as update_dips41 and in update_g1pb1, **not installed**; g1pb1 PC check 2026-12-26: cards compatible both ways with dips40s, a save killed in the middle is repaired by both (docs/frozen-source-audit.md last section) | saves | PC (unit check + card runs) | G1 docs/status.md:16-17, docs/performance.md:1739-1745, docs/saves.md:26-34 |
| 4 | user-deferred / skipped: top row 0, occasional Kratos tint (mostly timing), Cliffs camera | gameplay | user decision | G1 docs/status.md:32, docs/history/status-2026-10.md:607, 774-780 |
| 5 | movie dark last row: only at 2x render scale. The Switch renders at 1x | movies | not applicable on Switch | G1 docs/fmv.md:141-150, ext/PS2Recomp-g1pb ps2xRuntime/src/lib/ps2_switch_runtime.cpp:790 |
| 6 | "Kratos died after the warp" (33 items), ATHN01B FAIL | sweep artifacts: warp point / square walk | test, not the port | G1 docs/switch-sweep.md:191-197 |
| 7 | combat freeze (use-after-free in the enemy-meter HUD player) | contained by a heap guard | PC find, guard in the build | G1 docs/history/status-2026-10.md:842-845 |

### 2. Never tested on the real Switch (GoW 1)
| item | status | source |
|---|---|---|
| continuous play | **USER**: real playthrough on dips40s, "runs well", length not recorded. Scripted: longest single runs 455-470 s | coordinator relay 2026-12-25. G1 docs/history/status-2026-10.md:1053-1055 |
| sleep / resume | **NOT TESTED**. Auto-Sleep hit once during a 10-min movie (fixed: media-playback state) | G1 docs/fmv.md:303-313, docs/switch-sweep.md:257-261 |
| handheld ↔ dock switch | **NOT TESTED** | G1 docs/status.md:13 (handheld) |
| save + load per account | **CONSOLE**, load screen only (2026-11-06: 3 accounts listed their own saves, no save made). A save on dips40s: only the user's own (USER). kx1 crash-safe write: PC only | G1 docs/saves.md:60-62, docs/performance.md:1689-1691 |
| movies / FMV | **CONSOLE**: 67/67, then 53/53 story movies at 29.7-30 pictures/s with Italian dub (2026-10-26 / 11-01); SEMO01 on dips40s 30.0 | G1 docs/switch-sweep.md:189-190, 270-271, docs/performance.md:1687 |
| menus / options / language | **CONSOLE**: title (Italian), upgrade menu, load screen, Italian + English. Options screens and fr / de / es: checked, but no record says on the console (treat as PC). One console hang (it_it_nx on the legal screen, sw-icons2) was fixed before update_icons1 | G1 docs/settings.md:131-135, 216-231, 262-272 |
| controller | **CONSOLE**: handheld Joy-Cons and the bot pad. Detached Joy-Con, a real Pro Controller, a reconnect: **NOT TESTED** (bot-as-Pro "untested on the console") | G1 docs/switch.md:230-240 |
| button mashing, quitting | **NOT TESTED** | none |

### 3. Demo levels (GoW 1, CONSOLE, handheld)
| zone | fps min / mean | source |
|---|---|---|
| PAND04E | 59.2 / 59.8 | G1 docs/switch-sweep.md:200 |
| ATRET01B | 49.2-57.4 / 57.2-59.7 (dips40) | G1 docs/performance.md:1636 |
| PAND02I fight zone | 49.8 / 57.9 | G1 docs/switch-sweep.md:209 |
| ARENA27 (challenge zone) | 54.8 / 57.4 | G1 docs/switch-sweep.md:208 |
| ATHN08C (late level) | 56.4 / 59.1 | G1 docs/switch-sweep.md:206 |
| new-game opening (ATHN01x) | ATHN01D 39.8 / 42.8 on dips40s: playable but the weakest | G1 docs/performance.md:1695 |
Median of the zone means is 59.7 (G1 docs/switch-sweep.md:195-196). A demo save near a candidate zone is still needed:
the only saves are the user's own and the boss test cards (G1 docs/saves.md:56, docs/switch-sweep.md:68).

### 4. GoW 1 long runs (console, handheld on the charger, 2026-12-26, agent fair-long)
On the installed update_dips40s + FAILGT as it is (no exefs pushed, no env.txt written), profile "claude", on claude's
own card: a copy of Waffle565's card from the protected backup (md5 a69bacfb), put in `users/<claude uid>/` (claude's
folder had no card). Tooling `port/g1long/` (g1_sess.sh: lock, read-back before / after, tile / picker / title-id /
title-menu launch checks before any game key, play loop, log check; g1_verify.sh; g1_report.py). dips40s has **no
power / temperature meter** (nso_strings on the local package: no `switch-power`, `battery`, `SoC`, `pcb`; the meter
build update_irxpwr2 of GoW II shows them), so sessions are 20-30 min with cooling in between. **GoW 1 temperatures are NOT measured** (no meter in dips40s; no other source). Clocks from the session logs (`[switch] mode handheld; clocks`): CPU 1785, EMC 1331.2, GPU 307.2 MHz, below GoW II's cold hour r32 (1785 / 1600 / 460.8, board plateau max 46.8 C), so the heat should be no higher than r32's (ESTIMATE, not measured). The bot's left stick
cannot walk Kratos (section "Controller at the fair", stick masking), so the bot attacks and rolls (right stick) in place.

| session | time | content | fps per minute (mean / 5-s min) | GPU image pool | errors / hangs | read-back |
|---|---|---|---|---|---|---|
| g1l_s1 | 02:38-03:03, 25 min | Load slot 1 (ATHN02A, at a save beam, no enemies), attacks + rolls | 53.4-56.6 / >= 49.6 after the load (43.6 in the load); no drift (min 0: 53.4, min 25: 56.6) | 21 MB at boot, 48.8 MB / 1634 slots after the level load, creep to 49.9 MB / 1768 at the end | 1 known `no deko3d build of this shader` line (t=20); no stall, no hang | exefs, env.txt, users' cards of both games UNCHANGED; claude's card unchanged (no save) |
| g1l_s2 | 03:14 | stopped by its own tile check before any key (selection border detection too strict; fixed) | - | - | - | UNCHANGED |
| g1l_s3 | 03:22-03:48, 26 min | ~4 min calibration by hand, then attacks + rolls with 4 reloads (pause MINUS -> Abbandona partita -> Si -> title -> Carica -> slot 1, every 4 min, `port/g1long/reload.seq`); the first load put Kratos into an enemy fight | 51.6-59.8 / >= 49.2 after the first load (0 only in the boot / first load, t=30-75 s); no drift (min 26: 56.1) | grew in the first ~6 min (menus, loads, fight) to 104 MB / 3497 slots, then flat through the 4 reloads (+0.6 MB / +200 slots in the last 20 min) | 1 known shader-fallback line; no stall, no hang; reloads: ~56 s of key sequence each, the load itself a few seconds | UNCHANGED; claude's card unchanged |
| g1l_s4 | 04:07-04:32, 25 min | Load slot 1 (ATHN02A), then 5 reloads into slot 2 (ATHN03A, at a save beam, no enemies seen), every 4 min | 53.4-59.9 in play / >= 50 (59-60 in ATHN03A); no drift (min 25: 59.7) | used memory flat at ~102-104 MB after the 3rd reload; **live GS textures grow**: 1613 (t=255) -> ~2150 -> 3270 -> 4210 -> 5020 -> 5930 at the end (+~900 per reload into ATHN03A, slowly in between); descriptor slots 9566 high-water | each ATHN03A load: one ~30 s window at 0 fps (load screen, no flips); 1 known shader-fallback line; no stall in play, no hang | UNCHANGED; claude's card unchanged |
| g1l_s5 | 04:58-05:59, **61 min in one process** (from a cooled console) | Load slot 1, then **12 reloads** into slot 2 (ATHN03A) every ~5 min, attacks + rolls; a shot after every reload | 59.7-60.0 in ATHN03A to the end, 53-57 in ATHN02A; no drift (min 61: 59.7) | used memory ~105-110 MB from the 4th reload on. **Live GS textures** (slots - 1 - free): 1617 -> 2660 (reload 1) -> 3281 -> 3764 -> 4222 -> 4663 -> 5195 -> 5952 -> 6386 -> 6636 -> 7030 -> 7673 -> 8211 -> 8361 at the end: **no plateau at 6000**, growth slowing from ~+600 to ~+150-500 per reload; `parked=` 51 -> 6022 (19.9 MiB, 0 drops), the rest flat at ~2300 ("s5 check" below). The descriptor high-water mark reached **16384 (the limit) at t~3200 s**; from then on freed slots were reused (free list 8022-8172), `out of image descriptor slots` 0 times | each load ~30 s at 0 fps (load screen); 1 known shader-fallback line; no stall in play, no hang, no crash; picture correct after all 12 reloads | UNCHANGED; claude's card unchanged |

**Summary of the GoW 1 long runs (2026-12-26, ~2 h 17 min of play in 4 valid sessions, the longest 61 min continuous):** no crash, no hang, no stall in play, no fps drift (ATHN03A 59.7-60, ATHN02A 53-57 at the start and at the end of every session), 21 quit + Load reloads all fine (~30 s load screen each into ATHN03A), no save written, all user saves and the installed build read back unchanged after every session. **Open: the live GS texture count does not level off** (8361 after 61 min and 12 reloads, still growing ~150-500 per reload). At that rate it would reach the 16384-slot limit after roughly 25-50 more reloads (ESTIMATE, a few hours of this loop); at the limit new textures draw as a dummy (wrong textures, no crash, G2 section 4 above). A restart of the game clears it. Candidate mitigation under test: `GOW_GS_HW_TEXPARK_MB` in env.txt.
No pb1-defect sign (game heap / stack corruption) in any session; dips40s has no diagnostics for them.

Not covered: level transitions (the bot cannot walk); s1 had no fights, s3 had a fight and reloads. pb1-defect signs (game heap
corruption / exhaustion, stacks): dips40s has no diagnostics for them, so only a hang, crash or stall would show; none in s1.

**s4 texture growth, from the code (agent g1-texslots, 2026-12-26, PC, no build, no console).** Source: the dips40s
tree = "src-mlang before kx1", git record e91084c (branch gow1-switch, G2 ext/PS2Recomp; docs/frozen-source-audit.md);
kx1 / ntx (d0e99a9, 11e5db1) do not touch the code below. Files `ps2xRuntime/src/lib/gs/gpu/gs_dk.cpp` and
`gs_hw_backend.cpp` at e91084c.
- **Same design as GoW II** (gow2-switch has the same code, no extra bounds): texture map evicts above 6000 entries
  (hw:1540, 1680, 1730-1744), palettes cleared above 4096 (hw:1711-1716), parked textures LRU-bounded **by bytes only**,
  48 MB (`GOW_GS_HW_TEXPARK_MB`, hw:1846, 1878-1896), released slots go to a free list (dk:418-435, 647-666).
- **The log's `slots=` is the never-used high-water mark** (dk:172, 618-619, 1077-1080): freed slots are reused only
  after it reaches 16384, so 9566 is not live. Live = slots - 1 - free_slots - garbage: s4 end 9556 - 3626 = **5929**.
- **The growth is the park cache**: `[gs-hw-cpu] parked=` 51 -> 3665 in s4 (14.5 MB, the late ones ~1.7 KB each:
  small textures), flat at 83 (11 MB) in s3, flat at 51 in s1. Jumps of +300-450 come in the ~15 s right after each
  ATHN03A load, plus +50-130 steps in play. Each new (shape, byte hash) pair is a new entry (hw:1855-1876), so
  ATHN03A keeps producing small textures with new bytes; ATHN02A does not. **So it depends on the level's content,
  not on quit-to-title** (nothing is cleared on quit, death or level change; nothing needs to be: the same bytes
  dedupe). Death restarts and level transitions are NOT MEASURED; by the code they grow only where the area makes
  new small texture contents.
- **At 16384 live** (dk:610-645): wait for the GPU, retire, then `[gs-dk] out of image descriptor slots`, slot 0. No
  hang or crash, but `writeDescriptor` then **overwrites slot 0's descriptor** (the 1x1 dummy) with the new image, so
  every slot-less texture and every unbound sampler shows the last such image, and after it is freed, recycled image
  memory: **wrong / garbage textures until a restart** (slot 0 is never rewritten). GoW II is the same (gow2-switch
  gs_dk.cpp:763-767; GoW II item above corrected).
- **Reach (ESTIMATE):** the s4-rate figure written here first (~75-80 min from boot) is **wrong**: the growth slows.
  s5 (same loop, 61 min, 12 reloads) ended at 8361 in use, +150-500 per reload at the end (+~600 early). At ~300 per
  5-min reload the 8000 slots left last ~25 more reloads, **roughly 3 h from boot in this loop** (ESTIMATE); the
  48 MB byte cap would engage only at ~14 k more ~2 KB entries, after the slots run out. Unknown for other levels; a
  restart clears it (operator list: at every break, at least every 2 h).
- **s5 check: the growth IS the park cache (desk, logs only, agent fair-long2).** The handoff line "parked 0-1" in
  port/g1long/README.md was a misread (likely the `garbage=` field of `[gs-dk-img]`, 0-2 in s5). The s5 log
  (port/g1long/g1l_s5/log.txt, one `[gs-hw-cpu]` and one `[gs-dk-img]` line per 5-s window) says: `parked=` 51 (line
  2987) -> 651 (5397) -> 1192 (7394) -> 2125 (11423) -> 3644 (15461) -> 4522 (19488) -> 5874 (23514) -> **6022 /
  19.9 MiB** (last line 26030); `park_drops=0` in all 735 lines (the hits / adds / drops fields are per window,
  reset after each print, hw:1088-1090; `parked=` / `parked_mb=` are the live map size / bytes, hw:1089). In use
  (`[gs-dk] textures=`, = slots - 1 - free_slots, dk:1057-1060; e.g. line 25487 `textures=8361`) minus parked is
  **flat at ~2300**: 1627 / 2025 / 2148 / 2221 / 2297 / 2309 / 2336 / **2339** at the same windows. s4 the same:
  1588 -> 2268 while parked 52 -> 3668. So the 6000-entry texture map (hw:1540, 1680) is not what grows: its trim
  (`evictOld`, hw:1730-1744) **moves** entries unused for 3000 uses into the park cache (`park()`, hw:1855-1896),
  each keeping its GL texture = deko3d image + descriptor slot; the park cache is bounded only by bytes (48 MiB
  default, hw:1846-1850), and s5's 6022 entries are 19.9 MiB, so nothing was dropped. Who keeps the 8361 alive:
  ~6020 parked + ~2340 others (live texture map, palettes, render targets). **So TEXPARK applies.**
- **What `GOW_GS_HW_TEXPARK_MB=20` does to the s5 pattern (from the code + s5, ESTIMATE):** the cap acts only when
  parked bytes pass 20 MiB (hw:1878), then drops LRU entries down to 15 MiB in one go. s5 reached 19.9 MiB at 61 min,
  so **in the first ~60-65 min it changes nothing** (s5 is already the "with 20" baseline up to there); after that the
  in-use count saws between ~6 k (after a trim) and ~8.5 k (2340 + ~6100 parked at 20 MiB with ~2 KB entries), far
  under 16384 and the 14 000 criterion. A console check therefore needs a session of ~85-90 min (the first trim
  at ~65 min, then one regrowth) and a criterion "bounded" (in use <= ~9 k after the first trim, `park_drops` > 0,
  `parked_mb` <= 20) rather than "flat". In normal zones nothing changes either: fresh-boot zones park <= 15.7 MiB
  (sweep logs above), under the cap, so the code path is the same as without the line.
- **Fixes:** (a) no build: one line `GOW_GS_HW_TEXPARK_MB=<MB>` in `switch/gow/env.txt` (read at start,
  ps2_switch_runtime.cpp:765-766), bounds the park cache by bytes; the value is the recommendation below (20).
  (b) build: a count cap in `park()` + skip the descriptor write when `takeSlot` returns 0 ("Fix (b)" below).
- **PC check of fix (a)** (`port/g1long/pc_reload.sh`, exe port/g1pb/bin fb7f4891 = g1pb1 PC, park code equal to
  e91084c's; hidden desktop, every run `visible 0`, silent; logs `port/g1long/pc/<run>/log.txt.gz`): user's card copy,
  Load slot 2 at the same save beam, 6 reloads every 150 s (pause -> Quit -> Yes -> title -> Load -> slot 2; shots
  `pc/d48/reload1_montage.jpg`). **The PC does not reproduce the console growth**: default (d48) and 16 MB (p16)
  both stay at 255 parked / 2.3 MB for 19 min, every reload re-parks the same contents (park_adds = park_hits,
  ~0 decodes after each load; d48 319 / p16 325 decodes, 0 drops, both 57.6 flip/s on a shared PC). So the console's
  new contents per load are console-side (cause unknown: GS memory bytes differ per load there). The variable is
  read: 1 MB (p1) dropped 148 entries and held parked <= 0.8 MB with no extra decodes (303 vs 316 in cal1).
  The cap's cost cannot be measured on the PC (it never engages); from the console logs: normal zones park at most
  **15.7 MB** (boss_hydra1, port/switch/sweep/d17b_boss10), PAND02B 14.2 MB, s3 11 MB, all with <= 150 entries.
- **Recommendation for the console try: `GOW_GS_HW_TEXPARK_MB=20`.** Above every normal zone's peak, so no extra
  decodes in ordinary play (16 would trim in the boss zone / PAND02B at 14-16 MB: re-decodes of big textures, fps
  risk in the GS-thread-bound zones); low enough that s4-type junk stops at ~(20 - 2.4) MB / 1.7 KB = ~10.6 k entries
  + ~2.3 k other images = ~13 k in use, under 16384 (24 MB would allow ~15 k: too close). Bounded only by bytes: if
  the console's junk is smaller than 1.7 KB per entry it can still pass 16384, so the console run must watch it.
  Console check (s5): the s4 loop with the env line, read in use = slots - 1 - free_slots and `parked=` /
  `park_drops=`; pass = parked bytes flat at <= 20 MB with drops > 0, in use flat below ~13 k, fps as in s4; then
  ATHN06C / ATHN01D / PAND02B and a boss card for fps (drops there should stay 0). Restore env.txt as before.
- **Fix (b), build (not compiled; cost only):** the ~6 lines apply to e91084c as they are (`park()` hw:1855-1896, plus
  `if (t.slot)` before `dkImageDescriptorInitialize` in dk:639-645). e91084c alone **cannot be built**: the mirror
  holds 4 of the 6424 generated runner files (2.8 of 95 MB). Route: copy `/root/src-mlang` (137 MB; its 416 mirrored
  files equal 11e5db1 apart from line ends and two PC-only settings_menu files it lacks, checked 2026-12-26) and
  reverse `git diff e91084c 11e5db1` (10 files, kx1 + ntx; none in the generated runner) = dips40s, no pb1.
  **Reproducing a9bd347c is not assured:** the VU1 pregen set of dips40s is not recorded (10 sets in the D: archive
  `root-gow1-20261121.tar.gz`; t4 the likely one), and the build folder `/root/gow-switch-mlang` is gone, so it is a
  cold build. An equal exefs md5 with t4 would prove the source; a different one proves nothing (try t2 next, only
  the VU1 part rebuilds). Cost (ESTIMATE from docs/switch.md:25-27, switch-env-setup.md:72-74; no timing recorded
  for these builds): cold build ~40 min at -j14, **~2-2.5 h at the -j2 rule**, WSL RAM peak ~4-6 GB at -j2 (15 GB VM;
  -j14 OOM'd once), disk ~7 GB in WSL (tree 0.14 + build 4.7 + ELF ~1 GB + pregen; WSL root has 110 GB free; C: not
  returned until a VHDX compaction). The fixed build is then an incremental rebuild (minutes) + package; validation
  as above plus the dips40s console checks paired against the unfixed rebuild (not old numbers).
- **Why the console makes new contents and the PC does not (agent g1-texwhy, 2026-12-26, code + logs, no run).** The
  PC check above was **not the same runtime**: bin fb7f4891 is g1pb1-based, so it has **pb1** (runtime memory out of
  the game heap); dips40s does not. Leads, most likely first:
  1. **dips40s writes runtime data inside GoW 1's heap (0x35E3A8-0x1FF7FF8)**: interrupt / callback stacks below
     0x1FE8000 down to 0x1F00000 and the RPC / TLS / boot pools at 0x1F00000-0x1F31000 (docs/frozen-source-audit.md
     pb1 rows). Console s4 log line 35 `[stack] pilas de interrupciones por debajo de 0x1fe8000 (suelo 0x1f00000)`;
     PC d48 log `[stack] ... EE kernel area 0x14000-0x30000 + 0x62000-0x74000`. If ATHN03A's data reaches that high
     (ATHN02A's would not: s1 / s3 flat), every interrupt changes bytes the game later uploads, so the GS gets new
     texture bytes per load **and in play**: s4 has decodes and adds > hits between loads (w96-w120: 210 decodes,
     +169 parked), the PC has adds = hits and 0 decodes. If true it is the pb1 heap defect itself (wrong textures,
     possible hang), not only a slot leak. **Check on the PC, no console:** `BIN=bin_kl port/g1long/pc_reload.sh kl48
     6 150` (port/g1pb/bin_kl = gow-usa-kl, the dips40s-side PC exe; its log shows the same in-heap `[stack]` line,
     port/g1pb/zones_kl/20261223_122529/zone_slot1/log.txt): growth = confirmed. Console: the s4 loop on
     update_g1base (no pb1) against update_g1pb1 (both built, never run): g1pb1 flat = confirmed.
  2. **Amplifier, both builds:** the content hash covers every whole 256-byte block from TBP0 to TBP0 + span (TBW wide
     rows, neighbours included; gs_hw_backend.cpp e91084c hw:1502, 1531, 1627, 1669, 1809-1823), so a few changed bytes in a
     shared page re-key every small texture over it. Console check: `GOW_GS_HW_XFERWATCH=<block>` (page hash after
     each upload, hw:4445-4446, 4475-4483): the same upload with a different hash per load = source bytes differ (1).
  3. Console-only VU1 defaults (`GOW_VU1_HLE=1`, `GOW_VU1N_TRACES/DIRECT=1`, ps2_switch_runtime.cpp:811-816; the PC run
     sets none): matters only if VU1 output carries image transfers. Check: env.txt `GOW_VU1_HLE=0` in the s4 loop.
  4. Timing (IOP inline on the console, :808; PC IOP thread): placement could change neighbours, but the PC re-parks
     exactly over 6 reloads at varying speed, so unlikely. Check: `GOW_GS_HW_XFERRANGE=<lo>-<hi>` sequences per load.
  - Ruled out by the code: CLUT / palette (index textures are keyed without it, hw:1613-1634; palettes are their own
    cache), deko3d (hash and park read the CPU GS memory image; gs_dk.cpp never writes it), scale 1 vs 2, ntx,
    `GOW_GS_HW_FAILGT` (depth test only, hw:4149), endianness (both little-endian).
  - Fix lines (not made): (1) ship pb1 (update_g1pb1, after its console pairing); (2) hash only the texture's own
    rectangle / blocks.
- **PC runs for lead 1 (agent g1-texwhy, 2026-12-26, hidden desktop, `visible 0` both, silent; the s4-type loop
  `port/g1long/pc_reload.sh <run> 2 150` + `XENV="GOW_RAM_DUMP=g60;g140;g215;g290;g365;g440:<file>"`, logs
  `port/g1long/pc/kl_ram/`, `pc/pb_ram/`).**
  - **The bin_kl vs bin A/B is not possible:** port/g1pb/bin_kl (gow-usa-kl) has **no park cache and no
    `[gs-hw-cpu]` line** (the frozen-source audit's "differs only by ntx" does not hold for the GS backend), and it
    does not reach the Load on the PC: this run went into the title's attract play (`gameplay start at 21.06 s`,
    capture pc/kl_ram/gow_pad_test_8.png), as zones_kl failed before ("never reached gameplay", 0.5x speed). A valid
    PC A/B needs a **new PC build**: the bin tree (ext/PS2Recomp-g1pb 2d6a154) with pb1's two commits reverted
    (6b07b93 pools, 7feaeaa stacks). Not done (no build approved). bin (pb1) repeated d48: parked flat at 255 / 2.3 MB.
  - **The overlap is real (pb1 RAM dumps in ATHN03A, where the runtime does not touch 0x1F00000-0x1FF8000):** the game
    itself fills **all 232 pages of 0x1F00000-0x1FE8000** and up to the main stack 0x1FF8000 in all 6 dumps, with live
    pointers to it from the game's data (6302 pointer-like words into 0x1F00000-0x1F31000, 1273 into
    0x1FDC000-0x1FE8000, e.g. from 0x29E83C). What is there: **0x1F00000-0x1F31000 (dips40s' RPC / TLS / boot pools)
    = the game's menu UI script data** (strings `CheckForButtonPress`, `_level0/:SaveGameMenu_State`,
    `/SaveGameMenu/SaveQuestion`, `_level0/:MemoryCard_SelectState`, `LoadFailsafeYes` at 0x1F14711-0x1F165A8), the
    same in every dump; **0x1FDC000-0x1FE8000 (dips40s' first interrupt stacks, top 0x1FE8000)** = pixel-like data
    (repeated index bytes), and parts of 0x1F60000-0x1F98000 / 0x1FD8000 change across reloads (level data). So on
    dips40s each interrupt writes its stack frames into that game data, and each runtime RPC / TLS use writes into
    the menu data (or the game's data overwrites the runtime's packets). Assumes the console's heap layout equals the
    PC's (same game code, same heap bounds): not measured on the console. That these bytes reach the GS textures is
    still a deduction (lead 1); parked growth itself was not reproduced on the PC.
  - **Saves (the user's dips40s playthrough):** the save contents do **not** come from the overlap. The card's data
    pages (the loaded copy g1l_s4/claude_before.mcd) are found in RAM only at 0x2F0000-0x338000 (game .data / .bss)
    and 0x694000 (low heap), not above 0x1F00000. The risk is indirect: the overlap holds the **save / memory card menu
    script** and the runtime's RPC packets, so a corruption there could misbehave in the save menu or in an RPC call
    (worst case a hang or a failed save; a silently wrong save would need the game state itself, which lives
    elsewhere). Not seen: the user's dips40s saves load, ECC clean, card checks passed (section "Save safety"). The
    protected backup of the user's card stays the safety net; update_g1pb1 also adds the crash-safe card write (kx1).
  - **Console plan (needs the user's approval for any exefs change; no console action now):** (1) g1base (0cf08238,
    no pb1) and g1pb1 (f4ceb459) in pairs, same session order alternated, on claude's card copy: the s4 loop (5
    reloads into ATHN03A, 25 min each) reading `parked=` / `park_adds` vs `park_hits` / `tex_decodes` per reload and
    in use = slots - 1 - free_slots; pass for lead 1 = g1pb1 flat (adds = hits after the 1st load) while g1base grows
    like dips40s. (2) fps: the same loop + one fight zone (ATHN06C or ATHN01D) per build, paired means; GoW II saw
    lower fight fps with its gow2-ram (46 vs 51), so pb1 must show no fps loss beyond noise. (3) g1pb1 stacks: the
    highest `[rt-mem] invocation stack <n>` and no `[rt-mem] ERROR` / `exhausted` (limit 11; below 8 = fine). (4) One
    long g1pb1 session (>= 60 min, reloads + a fight + a save on claude's card, then a reload of that save). Restore
    the default and read back exefs / env.txt / cards after every run (console test hygiene).
- **PC A/B without pb1 (agent g1-nopb, 2026-12-26, PC only, no console).** Exe `port/g1pb/bin_nopb` (md5 c516fea7,
  not tracked; source record `port/g1pb/nopb/source.txt` + `source.diff`, build script `nopb/pcbuild_nopb.sh`) = bin's
  tree (ext/PS2Recomp-g1pb 2d6a154, clean, no tracked file newer than bin's exe, rebuilt bin md5 = fb7f4891) with
  `git revert --no-commit 7feaeaa 6b07b93` (not committed; the worktree was reset and bin's exe rebuilt after). One
  conflict: 66f983a (`GOW_RTMEM_SCAN`, a diagnostic inside 7feaeaa's guard function) had to go with it, so
  ps2_runtime.cpp = its 7feaeaa^ version + 2d6a154's change; the other 5 files = their pre-pb1 versions. Incremental
  MSVC build, 2 min, free RAM 11 GB. Run `BIN=bin_nopb XENV=GOW_GS_HW_STATS=1 pc_reload.sh nopb1 6 150` (the same
  card copy a69bacfb, Load slot 2 = ATHN03A, 6 reloads every 150 s, GOW_PERF_DIAG on, silent, hidden desktop,
  `visible 0`; logs `port/g1long/pc/nopb1/`), against bin's d48 (same script, same card; the only env difference is
  GOW_GS_HW_STATS, which only prints the `[gs-hw]` line).
  - MEASURED: bin_nopb's `[stack] pilas de interrupciones por debajo de 0x1fe8000 (suelo 0x1f31000)` = the stacks
    **inside the game heap** (bin: EE kernel area). Reload 1 went load screen -> save beam (shots
    `pc/nopb1/reload1_loading.png`, `reload1_after60s.png`). Parked per 150 s (= per reload), bin_nopb / bin:
    115 / 116 (first load), then **254 / 255 flat to the end** (20 min), 2.3 MB both, park_adds = park_hits in every
    5-s window (~113-117 each), 0 drops, cumulative decodes 819 / 820 with **0 new decodes after t~450 s** in both,
    live GS textures (`[gs-hw] textures=`, bin_nopb only) 240 flat from t~300 s. (The PC backend has no
    `[gs-dk] slots=` line; textures= is its in-use count.) bin_nopb 59.9 flip/s mean. No hang, no error line.
  - **Hypothesis not confirmed on the PC:** with the stacks and pools back in the game heap, the PC still re-parks the
    same contents every reload; parked does not grow. **Not proven false on the console.**
  - DEDUCED: so the game heap overlap alone does not make new texture bytes on the PC in this loop. Possible reasons
    (none checked): the PC's interrupt stack use is shallower or lands on game data that never reaches the GS; the
    console floor is 0x1f00000 (s4 log), the PC's 0x1f31000 (pools still at 0x1F00000-0x1F31000 here), so the console
    layout differs; or the console's new contents come from another console-only cause (leads 2-4 above: VU1 HLE
    defaults, IOP inline timing). Lead 1 drops to "possible, not shown"; the console A/B (g1base vs g1pb1, plan above)
    is the only test left for it.
  - NEVER SEEN: bin_nopb's heap corruption itself (no RAM dump in this run; `GOW_RAM_DUMP` would show whether
    0x1F31000-0x1FE8000 changes), any console run of a no-pb1 vs pb1 pair, parked growth on any PC exe.
- **TEXPARK=20 console run g1l_t1 (2026-12-26 12:49-14:20, agent fair-texpark, MEASURED).** env.txt b9e9aa2a backed up
  (D:\Claude Archive\GoW-Saves-Backup\GoW1\2026-12-26_1249_env_before_texpark), 28923c91 (= b9e9aa2a +
  `GOW_GS_HW_TEXPARK_MB=20`) installed + read back; ONE process, 82 min of stay (4901 s): the first load became a new
  game (ship, ~4 min: the title menu was still on "Nuova partita" when A was pressed), reloads 1-14 into slot 2
  (ATHN03A), 15-16 into slot 1 (ATHN02A, at the save beam, **no fight appeared**). Log `port/g1long/g1l_t1/log.txt`.
  - **The cap acts, but does not bound the count.** First `park_drops` at t=750 s (28 entries), then 49 at ~1900 s,
    511 at ~3500 s (588 total); `parked_mb` max 20.0, after each trim 14-16. But `parked=` (entries) kept growing:
    394 -> 1699 -> 3407 -> 4888 -> 6575 -> 6483 (after the 511-drop) -> 6937 -> 7352 -> 7762 at the end. Each trim
    frees ~5 MiB in few entries (the first: 28 entries = ~180 KiB each), so the LRU drop takes the big textures and
    the small new ones (~2-3 KiB) pile up as in s5. In use (slots - 1 - free) before each reload: 1681, 2459, 3268,
    4290, 5121, 5612, 5924, 6639, 7134, 7771, 8341, **8251 (after the 511-drop)**, 8711, **9128** (before reload 15),
    **10493 at the end** (ATHN02A, whose own live set is ~2700 vs ATHN03A's ~1770). Growth after the first trim
    ~+450 per reload, the s5 pace (s5: 8211 at reload 12 vs t1 8341). Descriptor high-water 16384 reached,
    `out of image descriptor slots` 0 times. **Criterion "in use <= ~9000 after the first trim": FAIL.**
  - fps: ATHN03A 59.7-59.9 per minute (min 58.4) to the end, = s5; ATHN02A after the trims (min 75-82, no fight)
    53.0-58.7 / >= 49.8, mean 56.8 (s5 same spot min 1-5: mean 55.3 / >= 50.0; s3 fight windows 51.6-59.8 /
    >= 49.2): not lower. Picture correct in every montage (menus, loads, ATHN03A, ATHN02A, the new-game ship);
    1 known shader-fallback line, no hang, no crash; claude's card unchanged (a69bacfb).
  - End rule applied: a criterion failed, so env.txt **b9e9aa2a restored** and read back (the 28923c91 copy backed up in
    `GoW1\2026-12-26_1421_env_texpark_before_restore`; a first put under the wrong name left a stray
    switch/gow/default_env.txt, deleted). Read-back after: g1_verify (gow_top.txt b9e9aa2a) + G2 save_verify
    (2026-12-26_1149) UNCHANGED. DEDUCED: a byte cap cannot bound this junk; fix (b) (a count cap in `park()`) is the
    route, or a smaller byte cap would only slow it.

---

## Fair console series (2026-12-26 afternoon, agent fair-series)
Short sessions (<= 20-30 min, console cooled between them), handheld on the charger, profile "claude" only. After
every session: GoW II default update_irxfix read back 61d8e6a8, no env.txt in switch/gow2, G2 save_verify + G1
g1_verify against the 2026-12-26_1149 manifests, G1 `g1_env_restore.sh --check` (env.txt b9e9aa2a, no extra name in
switch/gow).
- **Step 0, tooling (desk).** GoW 1 session script: the title menu shows one entry at a time; `port/g1long/menu_g1.py`
  names it (Carica / Nuova partita, 84 calibration shots, no overlap) and g1_sess.sh / reload.seq (`C` token) press A
  only after it names Carica (g1l_t1 had pressed A on Nuova partita). `port/g1long/g1_env_restore.sh` puts env.txt
  under the exact name and fails on any extra name in switch/gow (g1l_t1 had left default_env.txt). Details
  port/g1long/README.md.
- **1. GoW II audio levels (test package update_irxp1 as the session's temporary exefs, Rhodes card copy in claude's
  folder + `GOW_WARP`):** PEGA30 (r41) and SPIR37 (r42) ran ~4 min each with left-stick walking and attacks: no hang,
  no crash, IRX errors 0, audio missing 0 / dropped 0 after the boot window, PEGA30 `native error paths: 2 reports`
  (the expected native path) with the same 989 lines as on PC; fps PEGA30 56-58, SPIR37 53 dropping to ~44 (min 38.8)
  in a long crowd fight, clocks steady. SPIR38 (r43) then ran alone after cooling (the board had reached 47.6 C in
  r42, stop at 48): 5 min, no hang, native error paths 4, IRX 0, audio missing / dropped 0, fps 53 -> 43 (min 36.2) in
  the crowd fight, pcb max 46.6 C. **All four audio items have now run on the console without a hang or an audio
  error** (the PEGA30 boss fight itself not reached: the warp lands at the level's warp point). Details G2
  docs/fullcheck.md "Console audio levels r41 / r42". Read-back after each session: all OK (port/g1long/post_check.sh).
- **2. GoW II random visitor keys on the INSTALLED default (r44, 18 min, profile Claude):** 319 random actions
  (menus, title / Load / New Game twice, pause and Power Up menus, fights, mash bursts; never HOME / Capture). No hang,
  no crash, no error line, audio missing / dropped 0 after the boot window, fps 52-58 in gameplay (~31 in the opening's
  in-engine sequences, known). One quit to the title through the pause menu worked; one quit try and the end check did
  not reach the menu's last row (the bot's masked left stick; the tool now also uses the d-pad), but the game reacted to
  input to the last shot and closed normally. No temperature meter in the default build. Details G2 docs/fullcheck.md
  "Console random keys r44". Read-back after: all OK (post_check's one "EXTRA remoto" was an FTP retry message read as
  a name; listing re-read by hand = log / users / lang; parser fixed).
- **3. GoW II save / quit / reopen / load, 3 times, on the INSTALLED default (r46, claude's own per-account store
  users/<claude>/play.saves):** each cycle saved (Save complete), the game was closed and reopened, Load opened on the
  new save and reached gameplay, and the slot read back with the exact bytes written (same fnv) in all 3 cycles. No
  errors. The save menu was opened by the test hook `GOW_DEBUG_SAVE` (the same call a save altar makes; the bot cannot
  walk to an altar on the default build). A first try (r45) pressed one slot too far in the Load menu (it opens on the
  newest save): fixed, rerun. Afterwards claude's folder was emptied back to user.txt; the user's GoW II folder (no
  saves, only user.txt) and both games' user saves read back UNCHANGED. Details G2 docs/fullcheck.md "Console save /
  quit / reopen / load x3".
- **4. GoW 1 combat with deaths and restarts (g1f_d1, 17:43-18:14, installed dips40s + env.txt b9e9aa2a as they are,
  profile Claude, claude's card a69bacfb):** `NEWGAME=1 PASSIVE_EVERY=180 PASSIVE_SECS=75 STAY_SECS=1320
  RELOAD_SEQ=w1 RELOAD_EVERY=999999 bash port/g1long/g1_sess.sh g1f_d1`: "Nuova partita" confirmed on screen before A
  (menu_g1.py), default difficulty, then 22 min on the opening ship: attacks + rolls with 5 windows of 75 s without
  attacks. **16 deaths, each answered on the death screen with A = restart from the last checkpoint; every restart
  worked** (death_g1.py, shots death_k.jpg). No hang, no crash, 0 error-keyword lines; fps per minute 50-60 in the
  fights (worst 5-s window 44.4), 0 only in the boot / intro; GPU image pool 98.6 MB / 2332 slots at the end; picture
  correct in the shots. The random right-stick rolls sometimes moved the death-screen cursor to "Abbandona partita"
  (the confirm dialog then opened on "No"; A = No, back to the death screen): harmless here, but a visitor's stick can do
  the same. No save written (claude's card a69bacfb before and after); profile check ok. Read-back after: g1_verify
  OK, env.txt b9e9aa2a with no extra name, GoW II default 61d8e6a8 (post_check). GoW 1 temperatures not measured (no
  meter in dips40s). Not covered: deaths in later levels, the bot cannot walk.
- **State at the end of the series (18:20):** console idle at HOME, lock free; GoW II default 61d8e6a8, no env.txt in
  switch/gow2; GoW 1 exefs a9bd347c + env.txt b9e9aa2a untouched; all user saves of both games UNCHANGED against the
  2026-12-26_1149 manifests. Still open from this list: none of items 0-4; sleep / resume and HOME suspend tests and
  the dock items remain as before.

## Dock mode (both games, code + docs, no console)
| question | GoW II (irxfix tree `ext/PS2Recomp-irxfix`) | GoW 1 (dips40s tree, as carried in `ext/PS2Recomp-g1pb`) |
|---|---|---|
| tested docked on the console? | **NO**, handheld only by rule (G2 docs/switch.md:199-201) | **NO** (G1 docs/status.md:13) |
| reads the operation mode? | only for the GPU clock: `appletGetOperationMode` at start and in the 2 s keeper (ps2_switch_runtime.cpp:183, 213-214) | only to log it and for `GOW_GPU_MHZ=max` (ps2_switch_runtime.cpp:188-192) |
| output size | fixed 1280x720 swapchain in both modes (gs/gpu/gs_dk.cpp:55, 2384-2399). The system scales 720p to the TV | the same (gs/gpu/gs_dk.cpp:54, 1929) |
| render size | PS2 640x448 targets, `PS2X_GS_HW_SCALE=1` (ps2_switch_runtime.cpp:891-896). **Docked does not change it**, so no extra GPU cost | the same, `PS2X_GS_HW_SCALE=1` (:790) |
| aspect / borders | the frame is stretched to 16:9 over the whole screen, no borders (gs_dk.cpp:2425-2447). Whether GoW II's own widescreen mode is on is unverified (G2 docs/credits.md:23-24, docs/patches.md:20) | always 16:9 (G1 docs/settings.md:60) |
| audio over HDMI | SDL2 audio (ps2_audio_device.cpp:7). The system routes it: **NOT TESTED** | the same, NOT TESTED |
| dock change while running | the keeper follows the mode: GPU 460.8 <-> 768 (ps2_switch_runtime.cpp:181-188). No display re-init needed (fixed 720p) | the keeper re-applies only the wanted CPU clock. GPU / EMC stay at the system's rates, which the system changes itself (:158-172) |
| controllers | P1 any NpadStandard style (Pro, pair, single Joy-Con) + System styles + handheld (ps2_pad.cpp:57-64). No controller applet, no reconnect handling: a pad that comes back as P2 is ignored | P1 NpadStandard + handheld (ps2_pad.cpp:58). Same reconnect gap |
| clocks docked | CPU 1785 (above the 1020 stock), EMC 1600 (stock docked), GPU **768 = the docked stock top**, not 460.8 (ps2_switch_runtime.cpp:107-113, 132, 211-218) | CPU 1785. EMC / GPU left to the system: docked stock 1600 / 768 (ps2_switch_runtime.cpp:95-101, 190-192) |
| handheld unaffected? | yes: the 768 rate applies only when `docked` (gpuMaxHz, :132) | yes |

**ESTIMATE, GoW II fight fps at GPU 768 (docked).** At 1785 / 460.8 / 1600 the fight is limited jointly by the GPU
(busy 15.7 ms/f), the GS worker (16.2) and the GS thread (15.5, of which 1.4 is fence wait). The GPU steps scale with
the clock (G2 docs/performance.md:217-232). At 768 the GPU would be ~9.4 ms/f (15.7 x 460.8 / 768), so the GS worker
(~16-17 ms/f) becomes the limit. That gives **~55-60 fps mean, worst window ~48-52**, against 47-55 / 44-52 handheld.
The RHOD50 in-engine sequence stays at ~31 (GameThread-bound). No render-size change docked, so there is no extra
GPU cost.

**ESTIMATE, GoW 1 docked.** Its GPU work scales with the clock (G1 docs/performance.md:566-569). Handheld it runs at
the system's 307.2 / 1331.2 (G1 docs/performance.md:551-552); docked the system gives 768 / 1600. The GPU-bound views
(ATHN06C ~38) should rise towards the CPU / VU1 limit, probably 50-60. Zones already near 60 stay at 60.

**Thermals.** Measured only handheld: SoC up to 42.2 C, PCB 42.9 C in a fight (G2 docs/performance.md:151). Not
measured docked or over a long session. The power / temperature meter `GOW_PWR_LOG` exists only on ext gow2-pwr,
off by default and not in irxfix (G2 docs/performance.md:20-46).

**What a docked test needs.**
- The user puts the console in the dock with a TV (or a capture device) on HDMI.
- The tools are sysmodules over Wi-Fi: usb-botbase in `wifi` mode on TCP 6000 and sys-ftpd
  (G1 docs/switch.md:230-233, 249). They should work docked: **NOT TESTED**.
- pixelPeek screenshots read the game's frame, not the TV. Checking HDMI picture and audio needs eyes on the TV.
- The bot's virtual pad can hold P1 (risk above).

**Simulating docked without moving the console (code reading only, nothing installed).**
- **ReverseNX(-RT / -Tool) via SaltyNX: expected NOT to work. NOT TESTED.**
  - Those tools hook the official SDK's `nn::oe::GetOperationMode` / `GetPerformanceMode` inside the game's SDK
    module.
  - Our games are libnx builds with no nn::oe and no nnSdk. Each runtime asks for the mode only through libnx
    `appletGetOperationMode`: G2 ps2_switch_runtime.cpp:183, 213 and G1 (g1pb) :188. Neither runtime calls
    `appletGetPerformanceMode` (grep over both runtimes' src / include).
  - libnx answers from its own applet state, filled over IPC to am (libnx applet code, not in these repos: from
    knowledge, unverified here). A SaltyNX symbol hook has nothing to patch, and even a forced answer would change only
    the GPU clock choice (next point).
- **sys-clk**: sets clocks per title id from outside, so it would work on any process. But the GoW II keeper
  re-applies its own rates every 2 s (G2 :174-197), and so does GoW 1's for the CPU (G1 :158-172). The two would
  fight. Do not combine them.
- **Tesla overlays** draw over any app (not checked with ours). They add memory use while open.
- **env.txt instead.**
  - In both runtimes the only docked-specific code path is the GPU clock: output 1280x720 and render 640x448 never
    change with the mode (table above).
  - `GOW_GPU_MHZ=768` (any MHz value accepted, G2 :201-209, 217-219; G1 :176-184, 192) therefore runs the docked code
    path handheld: GPU 768, EMC 1600, CPU 1785. With the variable set, GoW II's `modeMax` is off and the keeper holds
    768 (G2 :218-219).
  - `GOW_GPU_MHZ=max` handheld gives only 460.8.
  - GoW 1 dips40s already has the variable (used with update_k11a on 2026-10-24, G1 docs/performance.md:561, and
    G1 docs/switch.md:343), so the installed exefs need no change. But it means writing the shared
    `sdmc:/switch/gow/env.txt` (see "Save safety"): back it up, add the line for that run only, restore the FAILGT
    default afterwards (G1 tools/switch/default_env.txt) and read its md5 back.
- **Testable this way:** fps at the docked GPU rate, GPU / worker ms per frame, memory and texture counts over a
  long session, the clock keeper.
  **Not testable (real dock only):** the HDMI picture and the system's 720p -> 1080p scaling, HDMI audio, a real dock
  ↔ handheld switch, controllers with the console in the dock, heat inside the dock (less airflow, and the dock's
  power profile).
- **Safety for GPU 768 handheld:**
  - Only on the charger, short runs (<= 10 min at first), temperature logged.
  - Stop above the highest values recorded so far: SoC 42.2 C / PCB 42.9 C in a fight, battery 29.6-30.1 C, all at
    the GPU's 460.8 handheld top (G2 docs/performance.md:150-151). Allow a few degrees of margin only after a first
    short run shows the trend.
  - No run at GPU 768 exists, so these limits are the only data.

**Docked test plan (proposal, not requested). ~3 h per game** (steps 1, 2 and 6 can first run handheld with
`GOW_GPU_MHZ=768` on the charger, as above; then confirm them in the real dock):
1. Clocks check (10 min): launch docked and read `[switch] mode docked; clocks ...`. Expect GPU 768 / EMC 1600 /
   CPU 1785 in GoW II, and the system's 768 / 1600 in GoW 1. Nothing above the docked stock GPU rate.
2. Temperature (needs a gow2-pwr-style meter build, or the Status Monitor overlay; the user decides). Watch SoC / PCB
   every 5 s for 20 min of fights. Stop if the SoC passes ~70 C (a common guideline, not measured here).
3. Picture and sound on the TV (15 min): 16:9 fill, sharpness, HDMI audio, a movie.
4. Dock -> handheld -> dock during gameplay (10 min): the keeper logs `gpu clock: mode changed` (GoW II), fps follows,
   no hang.
5. Controllers (15 min, user present): detached Joy-Con pair, a single Joy-Con, a Pro Controller, power one off and
   back on. Check the Controller screen shows the pad as P1.
6. Continuous play 1-2 h docked, people taking turns (user present). Every 10 min note fps, temperature and memory:
   `[gs-dk]` texture / image counts, so the GoW 1-style image-slot and memory-block limits are watched
   (G1 docs/history/status-2026-10.md:1048-1070).
7. Then the same 1 h handheld, to confirm that handheld did not change.

## Public play at the fair (proposal)
- **Fair profile.** Saves are per Switch account under the game's SD folder: GoW 1
  `sdmc:/switch/gow/users/<uid>/play.mcd`, GoW II `sdmc:/switch/gow2/users/<uid>/play.saves/`
  (G1 ps2_switch_runtime.cpp:668-740 in g1pb; G2 ext/PS2Recomp-irxfix ps2xRuntime/src/lib/ps2_switch_runtime.cpp:721-761;
  G1 docs/saves.md:6-9, G2 docs/saves.md:11-13).
  - A new local account "Fiera" gets its own folders.
  - Prepare its saves at the demo start points (copies only). Keep a PC backup and the md5, and restore it each
    evening.
  - Pick "Fiera" in the picker that the NACP shows at every start (G1 docs/saves.md:15-18).
  - Check: the log line `[switch] saves: ...` names the Fiera folder, and the user's own card md5 is the same
    before and after the fair.
- **Quick return to a fixed point.** HOME -> close -> relaunch -> Fiera -> title (~10 s measured for GoW II, G2
  docs/switch.md:285) -> Load. The whole cycle is NOT TESTED; ESTIMATE ~1-1.5 min.
- **After a hang.** The system's HOME still works over the game. Close and relaunch as above. The remote close
  without HOME exists only for the bot (G2 docs/switch.md:266-271).
- **Before doors open.** Turn off usb-botbase (sequence in "Controller at the fair"); sys-ftpd as the user decides.
  Keep the console on the dock's power (the battery note above).
- **Protect the user's own saves** (non-code, robust): before the fair download the user's card folders (GoW 1
  `switch/gow/users/<uid>/`, the old shared `switch/gow/play.mcd`, GoW II `switch/gow2/users/<uid>/`), md5 them,
  and take them off the SD; put them back after the fair and read the md5 back. A visitor who picks the user's profile
  then only gets an empty card (G1 docs/saves.md:20-23).

## Controller at the fair: one wired Pro Controller as player 1
The user plays with one Pro Controller, zip-tied to the table and wired to the dock by USB.

**What the pad code does (both runtimes, read only).**
- Configured once, on the first pad read: `padConfigureInput(1, ...)` + `padInitializeDefault` (G2
  ext/PS2Recomp-irxfix ps2xRuntime/src/lib/ps2_pad.cpp:56-66; G1 ext/PS2Recomp-g1pb ps2xRuntime/src/lib/ps2_pad.cpp:54-61;
  the dips40s source `/root/src-mlang` has the same two calls at :58-59). That supports only player 1 + handheld and
  reads `HidNpadIdType_No1` + `Handheld` (libnx 4.12 `switch/runtime/pad.h:77-79`). GoW II accepts every
  NpadStandard style plus the System styles; GoW 1 NpadStandard only. A Pro Controller is NpadStandard, fine in both.
- `padUpdate` runs on **every** pad read (G2 :67, G1 :62), so there is nothing to re-initialise. A pad that leaves
  player 1 gives no buttons and centred sticks; when a pad is player 1 again, the next read sees it. **No restart
  needed.**
- The game is never told the pad went away: the Switch path always reports a connected analog pad and returns true
  (G2 ps2_pad.cpp:44-49, 117-123; G1 the same block). So **the game does not pause on a disconnect**: it keeps
  running with Kratos standing still (enemies keep attacking). The operator pauses or reconnects.
- No controller-support applet, no HID applet, no `hidsys` call in either runtime (grep `ControllerSupport|hidLa|hidsys`
  over both ps2xRuntime trees: none). A pad that comes back as player 2 (because something else took player 1
  meanwhile) stays ignored until "Change Grip/Order" puts it back.
- Logs: GoW II prints `[pad-sw] p1_style=... p1_active=... handheld=... buttons=...` on every change (G2 :69-84), so
  a console log shows when player 1 drops and comes back. **GoW 1 logs nothing about the pad.**
- Sleep / HOME: neither runtime calls `appletSetFocusHandlingMode` (grep), so the default applies (suspend while
  HOME is open or the console sleeps, libnx `services/applet.h:75`). The render loop calls `appletMainLoop` every
  frame (G2 ps2_runtime.cpp:3364, G1 g1pb ps2_runtime.cpp:3225). After a resume the pad reads go on as before. The
  GoW II clock keeper re-applies its clocks within 2 s (G2 ps2_switch_runtime.cpp:174-197); GoW 1's re-applies the
  CPU clock (G1 g1pb ps2_switch_runtime.cpp:158-172).

**Wired Pro Controller, expected system behaviour (general Switch knowledge, CHECK on the console).**
- With "Pro Controller Wired Communication" on (System Settings > Controllers and Sensors) the Pro talks over the
  cable while it is in the dock's USB port and charges there.
- Cable out: the Pro, paired by the cable, should go on over Bluetooth and keep player 1. Cable back in: wired again.
- After sleep: wired should come back at once; wireless needs a button press (HOME wakes the console).

**To test on the console (both games, docked, Pro on the cable):** (1) Change Grip/Order shows only the Pro, as
player 1; (2) in game, menu and fight respond; (3) cable out for 10 s while playing, then back in: input stays or
returns without a restart, still player 1 on the Controller screen (GoW II: `[pad-sw]` lines); (4) the Pro switched
off by holding its sync button, then on again; (5) sleep (console power button) for 1 min, wake with the Pro's HOME,
resume: input, picture, audio, fps; (6) a paired Joy-Con pressed while the Pro is player 1: it must not take player 1;
(7) Pro off for a moment while a Joy-Con is pressed: does the Joy-Con take player 1? (expected: yes, then the Pro is
ignored until step 1 again); (8) **left stick walk, Joy-Cons detached**: the Pro as player 1 moves Kratos in all four
directions (GoW II and GoW 1); (9) **the same with the Joy-Cons attached to the console in the dock**: the Pro's left
stick must still move Kratos (in the dock the console has no handheld device, so the masking below should not apply;
if (9) fails, see operator item 2 below: one diagnostic try detached, then the in-game fix, the user decides).

**Operator checklist (every morning and after any reboot).**
1. usb-botbase off (sequence below), once before the fair.
2. **Joy-Cons attached to the console** (user 2026-12-26: detached ones would be forgotten and go flat), pending
   check (9) / point (a) of docs/tv-session-plan.md. If the Pro is masked with them attached: one try with them
   detached to find the cause, then back on; the preferred route is the in-game fix (first controller only, as
   update_irxp1's `GOW_PAD_P1_ONLY=1`); the user decides.
3. Console in the dock, TV on. System Settings > Controllers and Sensors > "Pro Controller Wired Communication" = On.
   System Settings > Sleep Mode > Auto-Sleep "while playing on TV" = Never (CHECK the menu wording on this firmware).
4. Pro Controller on the dock's USB port with a data-capable USB-C cable.
5. HOME > Controllers > Change Grip/Order: press L + R on the Pro. Its first LED lights = player 1. Press A to
   finish. The screen should show only the Pro.
6. Start the game, pick the "Fiera" profile with the Pro, move in the title menu: it responds.
7. Repeat 5-6 after every reboot, after the Pro was off, or whenever input stops.
8. **Close and reopen the game at every break, and at least every 3-4 h** (HOME > close, start it again, pick the
   profile): it clears the GPU image slots and the texture cache that grow slowly with every level load (section
   "GoW II long runs and heat"), and lets the console cool for a moment. **GoW 1: reopen it at every break, at least
   every 2 h** (its parked textures hold GPU image slots; s5 reached 8361 of 16384 in use after 61 min and 12 reloads,
   growth slowing; section "GoW 1 long runs", "s5 check").

**Turning the test bot off (usb-botbase, sysmodule `atmosphere/contents/430000000000000B/`, G1 docs/switch.md:230-240).**
Do it last, after the console tests (the test tools need the bot):
1. From the PC, with sys-ftpd running: back up the whole folder (`python -I tools/switch_ftp.py get ...` for
   `exefs.nsp`, `config.cfg`, `flags/`) into a local folder, md5 noted.
2. `python -I tools/switch_ftp.py ls atmosphere/contents/430000000000000B/flags`: **CHECK** that `boot2.flag` is there
   (the docs record it only for sys-ftpd, G1 docs/switch.md:253; the bot starts at boot, so a flag is expected).
3. `python -I tools/switch_ftp.py rm atmosphere/contents/430000000000000B/flags/boot2.flag`.
4. Tesla / overlays: no doc records nx-ovlloader or Tesla on this console. **CHECK**:
   `ls atmosphere/contents/420000000007E51A` (nx-ovlloader) and `ls switch/.overlays`. If present, back up and remove
   the nx-ovlloader `flags/boot2.flag` the same way (an overlay opens on a button combo over any game).
5. Reboot: hbmenu Quick Reboot through the bot (the last time it is available, G1 docs/switch.md:260-262), or by
   hand: hold POWER 3 s > Power Options > Restart. hekate autoboots Atmosphère in ~2 min.
6. **CHECK**: `python -I tools/switch_bot.py find` finds nothing on TCP 6000, and the Controller screen no longer
   shows the bot's white right Joy-Con (G2 docs/switch.md:255-258).
7. sys-ftpd adds no controller; keep it for log and save copies during the fair, or turn it off the same way
   (`420000000000000E/flags/boot2.flag`): the user decides.
8. After the fair: put `boot2.flag` back, reboot by hand (Quick Reboot needs the bot), run `switch_bot.py find` and,
   as before, `switch_bot.py pad pro` once per boot.

**Any controller as the active pad (short note, not planned; the games are not changed for the fair).** In
ps2_pad.cpp's Switch block (G2 :56-66, G1 :54-61): `padConfigureInput(8, ...)` plus one `PadState` per id (No1-No8 +
Handheld), the first id with a press edge becomes the active pad and keeps it until it disconnects; ~40-60 lines per
runtime. (`padInitializeAny`, libnx pad.h:68-70, would OR every pad's buttons together: two people at once would mix.)
Risks: two pads pressed together, single Joy-Cons need the horizontal hold, the bot's virtual pad would win the first
press during remote tests, dock / handheld changes the handheld id. Cost: one runtime TU + relink and a console
check per game. For GoW 1 it changes the installed build (the user decides), and `/root/src-mlang` is dips40s +
kx1 + ntx (G1 docs/status.md:18-19), so a change on top of exactly dips40s needs its own tree.

**Bot left stick masked on the console (GoW II r37, 2026-12-26; CONFIRMED by r38 / r39 the same day).** r38 (test
package update_irxp1 with `GOW_PAD_P1_ONLY=1`: the pad reads only player 1, handheld ignored) walked Kratos with the
bot's left stick in three directions; r39 (same package without the flag, handheld on) did not (G2 docs/fullcheck.md
"Bot left stick"). So the handheld Joy-Cons mask player 1's left stick; the dock checks (8) / (9) above cover the fair. In the GoW II New Game
arena the test bot's left stick (full deflection, 3-5 s holds) never moved Kratos, while its right stick (evade roll)
moved him every time (G2 docs/fullcheck.md "Console stick probe r37"). Likely cause, from the code only: the pad
(ps2_pad.cpp, both games) reads libnx `padGetStickPos` on handheld + player 1, and libnx `padUpdate` takes the
handheld stick first and uses player 1's only when the handheld stick reads exactly 0. So a slightly drifting left
Joy-Con masks any other controller's left stick (GoW 1's old note "usb-botbase setStick does not reach the game",
docs/switch-sweep.md:92, fits). **First check of the dock session: move Kratos with the Pro Controller.** If confirmed:
in handheld a drifting Joy-Con does not bother its owner, but a second controller would be masked; at the fair the
console stays docked with the Joy-Cons attached (operator item 2). A code fix only after the fair, unless the Pro Controller turns out
masked in the dock session (manager's decision 2026-12-26).

## HOME button: can the games keep a visitor in? (evaluation, no change)
**What can be done in code (libnx 4.12, installed in WSL).**
- `appletBeginBlockingHomeButton(s64)` blocks the short press (the home menu);
  `appletBeginBlockingHomeButtonShortAndLongPressed(s64)` blocks short and long presses (the long press opens the
  quick-settings overlay). Both "only available with AppletType_*Application", value 0 as official software uses
  (`switch/services/applet.h:1481-1505`). Our games are installed NSPs started from their home-menu tile, so they
  should be Applications: **CHECK** the result code on the console. While blocked the system sends the app a
  "short press detected" message instead.
- `appletSetFocusHandlingMode` (:2765-2769) only changes whether the app keeps running out of focus: it does not keep
  anyone in. `appletLockExit` (:702-708) only delays a requested exit (15 s), for clean-up: no protection.
- Not blockable by any of these: the console's POWER button (short = sleep, 3 s = Power Options: Restart / Off) and
  the Capture button (screenshots; `appletSetScreenShotPermission`, :724-727, can switch those off).
- Shape of a "fair mode" (off by default): env.txt `GOW_FAIR_MODE=1` read in `ps2_switch_runtime.cpp`; call the
  block at start and again from the 2 s clock keeper (both runtimes have one) in case the system drops it after a
  sleep (unknown: **CHECK**); an operator combo (e.g. L + R + ZL + ZR + MINUS held 5 s) read in ps2_pad.cpp calls the
  matching `appletEnd...` so the operator can still leave. ~30-50 lines per runtime, one runtime TU + relink, a
  console check. For GoW 1 it changes the installed build: the user decides.
- How robust: good against a casual press of HOME (short and long). Not against the POWER button, a 3 s POWER press
  -> Restart, or someone who knows the combo. **Risk**: if the game hangs with HOME blocked, the only way out is the
  POWER button (Restart, ~2 min to Atmosphère); with the default mode HOME would have closed it. A wrong call could
  also leave HOME blocked in the operator's own use: off by default, and the combo, are required.

**Non-code measures (recommended for the fair, no build change).**
- Cover the HOME and Capture buttons of the zip-tied Pro (a small rigid cap taped over them) and put the console
  and dock out of the visitors' reach (POWER button, Joy-Con rails, SD slot).
- Take the user's own saves off the SD for the fair ("Public play" above): nothing of the user's can then be lost.
- Keep the SD backed up (System Settings > System > Formatting Options can wipe the SD, Data Management can delete
  software): a full backup of `switch/gow`, `switch/gow2`, `atmosphere/contents/0100D0D0600A0000` /
  `0100D0D0600C0000` before the fair.
- Parental Controls (System Settings): a PIN restricts software by age rating and some settings; it does not block
  HOME, the home menu or the profiles. Low value here (CHECK what this firmware locks).
- No Tesla overlays for the fair (above). Atmosphère's hbmenu override (by default the Album, or holding R while
  starting a title, per `atmosphere/config/override_config.ini`, **CHECK** the console's file) would let a visitor
  reach homebrew such as Quick Reboot or DBI: setting the override off for the fair is the user's decision (it also
  removes hbmenu from the operator).
- A staffed stand: whoever minds the stand restarts the game (HOME > close > relaunch > Fiera, "Public play").

## 1080p output (estimate, no change)
**Now.** Both games render the PS2 frame at 640x448 (`PS2X_GS_HW_SCALE=1`: G2 ps2_switch_runtime.cpp:891-896, G1
g1pb :790) and present it onto a fixed 1280x720 RGBA8 swapchain of 3 images (G2 gs/gpu/gs_dk.cpp:54-55, 2378-2401;
G1 gs_dk.cpp:54, 1929) with one full-screen pass, **bilinear by default** (G2 ps2_switch_runtime.cpp:893-900, G1 g1pb
:789-796; the user's choice after the scaler bench, G1 docs/performance.md:1055-1067). Docked, the console's display
hardware scales the 720p picture to the HDMI output resolution (System Settings > TV Output > TV Resolution;
Automatic = 1080p on a 1080p TV). With TV Resolution = 720p the TV scales instead.

**Cost of a 1920x1080 swapchain (ESTIMATE).**
- Memory: 1920 x 1080 x 4 B = 8.3 MB per image against 3.7 MB, x3 = 24.9 MB against 11.1 MB: **+13.8 MB** GPU memory.
- GPU: the present pass is per output pixel, 2.07 against 0.92 Mpixel (x2.25). Measured at 720p, bilinear: 83-126 ms
  per 5 s in the GoW 1 fight handheld (G1 docs/performance.md:1067), ~0.4-0.5 ms per frame. At 1080p ~0.9-1.1 ms at
  the same clock, about +0.2-0.4 ms per frame docked at GPU 768 (the GPU time scales with the clock, G1
  docs/performance.md:566-568). Small next to the ~9-16 ms of draw work per frame. With the sharp scaler (bicubic +
  sharpen, 400-540 ms per 5 s at 720p, G1 docs/performance.md:1022-1025) it would be ~4-5 ms per frame at the handheld
  rate: not affordable.
- Bandwidth: writes 8.3 MB per frame instead of 3.7 (+0.28 GB/s at 60 fps) and the display reads the same again:
  ~+0.55 GB/s, ~2 % of the docked memory bus (LPDDR4 at 1600 MHz, ~25.6 GB/s peak, from knowledge).
- Code: `kScreenW / kScreenH` are constants; the handheld screen is 720p, so a fixed 1080p swapchain would be scaled
  down again in handheld (wasted work). The size must follow the operation mode, with a swapchain re-create on every
  dock change: ~30-60 lines per runtime and the riskiest part (a dock switch mid-game). GoW 1: installed build change.

**Visible benefit.** None in detail: the source has 448 lines either way (x2.41 to 1080). The only difference is
the scaling: one bilinear step 448 -> 1080 instead of two (448 -> 720 in the game, then 720 -> 1080 by the console or
the TV). Two bilinear steps are a little softer; with a good TV scaler the difference may not be visible.
**Verdict: the gain is only in the scaling filter. Not worth a build change for the fair.** Zero-code options to try
on the TV with the user: TV Resolution 1080p (the console scales) against 720p (the TV scales), keep the sharper one;
optionally `GOW_SCALER=sharp` in env.txt docked (bicubic + sharpen, already in both builds, about -3.4 fps in the
GoW 1 fight handheld, G1 docs/performance.md:1026-1034; less docked at GPU 768, ESTIMATE). env.txt applies handheld too,
so remove it afterwards.

## Save safety (GoW 1 user's playthrough)
dips40s keeps runtime stacks / pools inside the game heap over the game's save-menu script data; the save contents
themselves come from elsewhere (section 4, "PC runs for lead 1", agent g1-texwhy 2026-12-26).

The game itself writes only the picked account's card. The env.txt route (`GOW_MC0`) bypasses that
(G1 ps2_switch_runtime.cpp:670-672 in g1pb). Everything else under `sdmc:/switch/gow/` and the installed exefs is
shared by every profile.

Risky GoW 1 scripts (all in G1):
| file:line | what it writes |
|---|---|
| tools/switch_lib.sh:46-49 (`sw_push_update`) | overwrites `atmosphere/contents/0100D0D0600A0000/exefs/main` + `main.npdm` = the installed GoW 1 |
| tools/switch_lib.sh:33-45 (`sw_ready`) | closes whatever app is running (HOME, X, A): unsaved progress of a suspended game is lost |
| tools/switch_lib.sh:54-59 (`sw_pick_user`) | picks the profile by position (DRIGHT x4 = 5th, the local test user "claude", :51-53). Nothing checks the name: if profiles are added or reordered, it can pick the user's profile |
| tools/switch_bench.sh:23, 41, 46, 52 | pushes a bench exefs, puts its own env.txt (god mode, pad script), deletes env.txt, then restores the default |
| tools/switch_cycle.sh:19-20 | puts or deletes `switch/gow/env.txt` |
| tools/switch_default.sh:10-12 | overwrites the exefs with update_dips40s and env.txt with FAILGT. Harmless today, wrong if the user ever installs another build |
| tools/switch_sweep.py:383-408, 455, 635-636 | puts the pad script, env.txt and `boss.mcd`, restores env, removes the pad script and boss.mcd. Uses `GOW_MC0=boss.mcd`, so the player's card is untouched (:68) |
| tools/switch_lag/lag_run.sh:13, port/switch/tools_dips16/boot4.sh:13, port/switch/sweep/bossx3/isess.sh:8-16 | put / delete env.txt, put / get / delete boss.mcd |
| tools/switch_push_lang.sh:15-18 | overwrites `switch/gow/lang/` (the language overlays) |
| port/switch/tools_*/ (ab_*, prof*, check40.sh, lev1.sh), port/switch/logs/envs/sws_runs.sh | call the scripts above (grep `sw_push_update|switch_bench|switch_sweep|switch_default`) |
No script writes `users/<uid>/play.mcd` directly (grep `play.mcd|users/` over tools/ and port/).

GoW II scripts (G2 port/hw/console_hw.sh, the model for the G2 session scripts): every path is under `switch/gow2`
and `0100D0D0600C0000` (console_hw.sh:18-23, 37, 43-51, 145-151). Grep finds no G2 script that names
`0100D0D0600A0000` or `switch/gow/`. One indirect risk: console_hw.sh sources G1 tools/switch_lib.sh (:24), whose
`sw_launch` starts the **first home-menu tile** (switch_lib.sh:60-71). After the user played GoW 1, that tile is
GoW 1. The script then fails at the title check (switch_lib.sh:73, 81), but GoW 1 may be left running on the profile
the DRIGHT count picked.

**GoW 1 console tests on the installed build (user decision 2026-12-25).** GoW 1 tests run on the installed
update_dips40s + FAILGT exactly as it is; the separate test copy of the first pass (own title id, own SD folder, NSP
install) is **obsolete** and will not be built. Rules for every GoW 1 session:
- **Never push an exefs**: no `sw_push_update`, `tools/switch_bench.sh`, `tools/switch_default.sh` or a script that
  calls them (table above). The installed exefs is only read (md5), never written.
- **Profile "claude"** (the 5th user, `sw_pick_user` DRIGHT x4, G1 docs/switch.md:243-247). Before any input past the
  title, check the log: `[switch] account <uid> 'claude'` and `[switch] saves: .../users/<claude uid>/play.mcd`
  (G1 docs/saves.md:12-19). Abort otherwise. The claude uid is read from that log line or `user.txt`.
- **A copy of the user's save** in claude's folder: download the user's own card (`switch/gow/users/<user uid>/play.mcd`;
  the user names the profile, Waffle565's uid is in G1 docs/saves.md:57), md5 it, upload the copy as
  `switch/gow/users/<claude uid>/play.mcd` (claude's folder had no card, G1 docs/saves.md:58-61; if one exists now,
  back it up first). The user's own folder is never written.
- **env.txt only if really needed** (e.g. `GOW_DK_GPU_TIME=1` for a measurement, `GOW_GPU_MHZ=768` for step 7 of the
  test order). Otherwise it stays the FAILGT default (G1 tools/switch/default_env.txt). Never `GOW_MC0` pointing at a
  user card.
- **Backup + md5 read-back around every session**, before and after: `atmosphere/contents/0100D0D0600A0000/exefs/main`
  + `main.npdm` (main md5 a9bd347c, G1 docs/status.md:9-11), `switch/gow/env.txt`, the user's card, claude's card. Any
  mismatch on the exefs, env.txt or the user's card: stop and tell the user.
- The user's own game must be saved and closed first: `sw_ready` closes whatever runs (table above).
- `dips40s` has no `play.mcd.bak` (kx1's crash-safe write is in the not-installed dips41, G1 docs/saves.md:26-34):
  the session backup is the only copy.
- **Positive launch check before any game key** (after G2 run r22_t_T: the Homebrew menu took over the game's title
  id, so tile / picker / title-id checks passed; Atmosphere defaults, no override_config.ini on the SD: R held at
  launch opens hbmenu): `python tools/switch_titlecheck.py <shot>` must report the GoW 1 title menu (exit 0) on a
  shot taken after the picker, polled up to ~30 s; otherwise HOME-close and stop, no key. It correlates the logo's dark
  letter outlines (clip(90 - luminance) in the logo box) with tools/switch_titlecheck_gow1.jpg. Calibration, PC only,
  all 1457 GoW 1 console shots >= 640 px in port/: 279 title-menu shots 0.656-1.0, every other shot <= 0.213 (the
  "no save data" message on the same fire, then gameplay); GoW II title menu -0.048, hbmenu 0.035; threshold 0.45.
  Language independent (the logo box excludes the menu text). Also delete `switch/gow/log.txt` before the launch so
  a stale log cannot pass the account / save-path check (GoW II adds a per-run `GOW_RUN_NONCE` env line; for GoW 1
  that would mean an env.txt, which the rule above avoids, so the deleted log plays that role). Not yet wired into a
  GoW 1 session script (none exists for the long runs yet).
- GoW II sessions: start the title by its own tile, not `sw_launch`'s first tile (risk above), and the same backup
  of `switch/gow2/users/<user uid>/` when the user has GoW II saves.

## Console test order (agreed with the coordinator; dock / TV / controller items with the user, time to agree)
1. **Backup**: the list above for both games (exefs, env.txt, the user's cards, claude's cards), md5 read back.
2. **Game + profile launch check**: each game starts, the picker shows, "claude" is picked, the log names claude's
   card, the title menu responds. ~10 min per game.
3. **A/B at CPU 1785 to the end** of its plan (the runtime default clocks). The 1020 MHz (stock) A/B is deferred
   until after the fair.
4. **Long runs, 1-2 h continuous per game**, logging over time: memory (`[gs-dk]` texture / image counts and heap),
   temperatures (SoC / PCB / battery: needs a meter build or the Status Monitor overlay, the user decides; G2
   docs/performance.md:20-46, 150-151), fps per 5 s. Watch for drift: fps falling, counts growing.
5. **Robustness**: random buttons (mashing in menus and fights), sleep / resume, HOME suspend / resume, menus and
   options, quit to the title and from the home menu, save and load on claude's card.
6. **Progression**: GoW 1 from the save copy in claude's folder, playing on through real level transitions. Then
   GoW II from a New Game past the opening (no card), plus the untested audio items: PEGA30, the PEGA30 boss item,
   SPIR37, SPIR38 (card copy + Load + `GOW_WARP`, GoW II table 2; expect `native error paths` > 0 at PEGA30 and
   audio missing 0 / dropped 0).
7. **GPU 768 handheld**, short (<= 10 min at first), on the charger, temperatures logged: `GOW_GPU_MHZ=768` in
   env.txt (section "Simulating docked"), removed afterwards, md5 read back.
- **With the user, time to be agreed**: the dock / TV / HDMI audio items, the controller tests and the operator
  checklist ("Controller at the fair"), TV Resolution 1080p vs 720p ("1080p output"), the bot turned off last.

## Console time needed (ESTIMATE)
| block | GoW II | GoW 1 |
|---|---|---|
| 1-2 backup + launch check | ~20 min | ~20 min |
| 3 A/B at 1785 (what is left of its plan) | ~1 h | ~1 h |
| 4 continuous 1-2 h | ~2 h | ~2 h |
| 5 robustness (buttons, sleep / resume, menus, quit, save / load) | ~45 min | ~45 min |
| 6 progression (+ GoW II's 4 audio items, ~10 min each) | ~1.5 h | ~1 h |
| 7 GPU 768 handheld | ~20 min | ~20 min |
| total console without the user | **~6 h** | **~5.5 h** |
| with the user: dock, TV, controllers, operator checklist, bot off | ~1.5 h for both games together | |
Both games can share the long sessions (alternate them, as at the fair).

**Handoff (2026-12-26, fair-long):** tools, s5 baseline numbers and the queued TEXPARK=20 and GoW II update_irxp1 stick plans are in `port/g1long/README.md`.
