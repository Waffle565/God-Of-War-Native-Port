# Fair readiness (14 January 2027): GoW 1 and GoW II on the Switch

This is a desk review (agent fair-ready, 2026-12-25). It was read-only: no console use, no build, no game run. It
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
- GoW II: `update_irxfix`, main md5 61d8e6a8 (G2 docs/status.md:4).
- GoW 1: `update_dips40s` + FAILGT, exefs md5 a9bd347c (G1 docs/status.md:9-11).

## Summary (no spoilers: level codes only)

**Blockers for the fair, in order:**
1. **Neither game has ever run docked on the console.** Every console test was handheld, by rule (G2
   docs/switch.md:199-201, G1 docs/status.md:13). Docked play, the TV picture, HDMI audio and a dock↔handheld
   switch are all NOT TESTED (section "Dock mode").
2. **The test bot's virtual controller can take player 1.** Both games read only player 1 + handheld
   (G2 ps2_pad.cpp:57-64, G1 ps2_pad.cpp:58; G2 docs/switch.md:255-257). Docked there is no handheld input, so a
   visitor's controller that the system numbers as player 2 is ignored. Before the fair, usb-botbase must be
   switched off, or player 1 must be checked on the Controller screen.
3. **No continuous session longer than ~8 min**, no sleep/resume and no button-mashing test, in either game
   (section "Never tested").
4. **GoW 1: no console tests until a separate test copy exists.** The GoW 1 scripts overwrite the installed exefs and
   env.txt, and close whatever app is running (section "Save safety").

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
  - RHOD50 gameplay: 54.5-56.8 fps (G2 docs/performance.md:258-262). Its in-engine sequence that follows runs at
    ~31 fps, so stop before it.
- **GoW 1:** PAND04E 59.2 / 59.8 (G1 docs/switch-sweep.md:200), ATRET01B 49-57 min / 57-60 mean
  (G1 docs/performance.md:1636), the PAND02I and ARENA27 fight zones 50-55 / 57-58 (G1 docs/switch-sweep.md:208-209).
- **Avoid in GoW 1:** ATHN06C (~38), OLYMP02 (~43) and ATHN01D (~43-47), the lowest zones
  (G1 docs/performance.md:1217-1221).
- **Avoid in GoW II:** PEGA40 entered by any route other than its neighbours (G2 docs/fullcheck.md:200-205), and the
  DIFF items below.

**Console time (ESTIMATE, details at the end):**
- GoW II: ~6 h.
- GoW 1: ~6.5 h, plus ~3-4 h of desk work first for the separate test package.
- The user must be there for the dock, TV and controller items (~1.5 h of the total).

---

## GoW II (G2), default update_irxfix

### 1. Open hangs, crashes, visible defects
| # | what | where / route | class | source |
|---|---|---|---|---|
| 1 | CRASH on a forced warp into PEGA40 (JALR through a garbage vtable) | PEGA40 warped from the Rhodes or PEGA50 card. Warped from its neighbour PEGA42 it runs at 48-59 fps. The level is reached only from PEGA35 / PEGA42, so this is judged a test-hook artifact, not a port bug | PC | G2 docs/fullcheck.md:200-205, 356 |
| 2 | DIFF vs PCSX2: animation / camera / sea phase | ATLAS247, BOG225, ISLE15, RHOD15, the BOG225 boss item (QTE poses), and the RHOD50 boss item `boss:Zeus_Blade_of_Olympus` (opening-scene camera, mad ~10) | PC | G2 docs/fullcheck.md:342, 357, 115-117 |
| 3 | IRXCODE sites, now native in irxfix: SMPD 0x4ac8 bank 0 / -1 and the 0x5584 stream eviction | PEGA30 and its boss item, SPIR37, SPIR38, the RHOD50 boss item. On the Switch the old code lost the RPC result (sound lost, or a hang if the EE waits) | fixed on PC (4 PASS + 1 DIFF, IRX 0). **CONSOLE: these levels were never run** | G2 docs/fullcheck.md:353-360, docs/iop-native.md:2121-2142 |
| 4 | "STREAMER ERROR OUT OF BUFFERS" -> 0x67e4 returns **-2** (no free stream slot): the native eviction path | RHOD50 boss item (13-14 times in the slow IRX-code PC runs). The native runs never reach it, so the native eviction is **not oracle-checked**. At worst one sound stream does not start | PC. CONSOLE irxfix runs: audio missing 0 / dropped 0 (fight + RHOD50) | G2 docs/iop-native.md:2129-2146, docs/performance.md:284-286 |
| 5 | `[gs-hw] mesh program (stage family N) link failed ... too many instructions` | every comb10 PC log | PC only (NVIDIA GL). deko3d builds the stage | G2 docs/fullcheck.md:180-186, 362 |
| 6 | RHOD50 in-engine sequence ~31 fps (GameThread ~98 % busy) | RHOD50 Load, after ~16 windows of gameplay | CONSOLE | G2 docs/performance.md:241-244, 258-262 |
| 7 | Load of a save into a hang (SMPD 0x7958) | update_comb3 Load from the menu, fixed since | CONSOLE (fixed). The irxfix install run passed LOADCHK on RHOD50 | G2 docs/fullcheck.md:209-211, docs/status.md:82 |

None of the fixed items (the RHOD50 hang c9f467b, the sky blocks, the intro movie at 0.55x) is open
(G2 docs/fullcheck.md:148-170, docs/gs.md:133, docs/switch.md:377).

### 2. Never tested on the real Switch (GoW II)
| item | status | source |
|---|---|---|
| continuous 1-2 h play | **NOT TESTED**. Longest console runs: fight phase t 105-330 s and Rhodes LOAD_STAY 150 s (scripted) | G2 docs/performance.md:213-214, 239-242 |
| sleep / resume, HOME suspend + resume | **NOT TESTED**. The code: the 2 s keeper re-applies the clocks after HOME / sleep. No hook before sleep | G2 ps2_switch_runtime.cpp:107-109, 174-197; docs/performance.md:74-81 |
| handheld ↔ dock switch | **NOT TESTED**. All console tests handheld by rule | G2 docs/switch.md:199-201 |
| save + load | **CONSOLE on test card copies only** (2026-11-12: save into slot 2, read back on a fresh boot; Load slot 1 -> gameplay; 2026-11-15 full check: save, then load of the console save). **NOT TESTED** in a user profile: the users' folders held no GoW II saves | G2 docs/saves.md:83-92, docs/ee-native.md:176-178 |
| movies / FMV | **CONSOLE**: intro movie 29.7 pictures/s in sync (2026-11-09), Italian dub to the end (2026-11-15). Other movies: PC only (full check) | G2 docs/switch.md:377, docs/lang-audio.md:100-105, docs/fullcheck.md:188-199 |
| menus / options / language | **CONSOLE**: title menu, save / load menus, system Italian + GOW_TEXT=en (2026-11-15). Options menu: NOT TESTED. Other languages: PC only | G2 docs/lang-audio.md:100-108, docs/switch.md:285-293 |
| controller | **CONSOLE**: only the bot's virtual pad as a Pro Controller, and the attached Joy-Cons in handheld. Detached Joy-Con, a real Pro Controller, a reconnect: **NOT TESTED** | G2 docs/switch.md:255-264, 278-281 |
| random button mashing, quitting from menus | **NOT TESTED** (all input is scripted pad scripts) | G2 docs/saves.md:93-94 |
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

## GoW 1 (G1), default update_dips40s + FAILGT

### 1. Open hangs, crashes, visible defects
| # | what | where / route | class | source |
|---|---|---|---|---|
| 1 | no crash, hang or frozen picture in the last full sweep (108 zones, 53 movies, 9 boss zones) | all zones by warp | CONSOLE (update_dips32, 2026-11-01) | G1 docs/switch-sweep.md:185-197 |
| 2 | low fps (mean < 50, min < 40) | ATHN06C 38.2 / 35.4, ATHN01D 43.4 / 38.0, PAND02B 46.5 / 38.6, fight on the ATHN01D deck 48.3 / 37.4 | CONSOLE | G1 docs/performance.md:1213-1228 |
| 3 | KIexster fixes kx1 (incl. crash-safe card writes `.tmp` + `.bak`) built as update_dips41, **not installed** | saves | PC (unit check) | G1 docs/status.md:16-17, docs/performance.md:1739-1745, docs/saves.md:26-34 |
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

---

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
    `sdmc:/switch/gow/env.txt` (see "Save safety"). For GoW 1, do it only with the test copy, or by hand with the
    user, restoring the FAILGT line afterwards (G1 tools/switch/default_env.txt).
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
- **Before doors open.** Turn off usb-botbase (and sys-ftpd if not needed). Keep the console on the dock's power
  (the battery note above).

## Save safety (GoW 1 user's playthrough)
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

**Separate GoW 1 test copy (proposal, not implemented).** A new title id alone is not enough: the GoW 1 tree hardcodes
`sdmc:/switch/gow` (no `PS2X_SWITCH_APP_DIR` in g1pb's CMake / runtime).
- (a) Port G2's per-game paths (gow2-switch 36ac2a5, G1 docs/gow2-port-back.md:61). Build with
  `PS2X_SWITCH_APP_DIR=sdmc:/switch/gowtest`.
- (b) `TITLE=<unused id> APP_NAME="GoW1 TEST" port/switch/nsp/build_nsp.sh` (:13-17). One full NSP install; after
  that, code updates go only to that id's exefs.
- (c) One variable for GAME_TID and the SD folder in switch_lib.sh / switch_sweep.py / bench / cycle / default. Refuse
  `0100D0D0600A0000`.
- (d) `sw_pick_user` checks the logged `[switch] account ... '<nickname>'` and the picked card, and aborts unless
  both are the test user's.
- (e) The user's save goes in only as a copy, in `gowtest/users/<test uid>/`. Read the user's own card md5 before and
  after every session.
- For GoW II the same id check in sw_launch, to stop it starting GoW 1.

Until (a)-(c) exist: **no GoW 1 console tests.**

## Console time needed (ESTIMATE)
| block | GoW II | GoW 1 |
|---|---|---|
| prerequisite | none | test package (a)-(c): ~3-4 h desk + build, ~30 min console for the NSP install |
| demo path: load each candidate, play 15 min, restart cycle x3 | ~1 h | ~1 h |
| docked plan steps 1-5 (user present for 3-5) | ~1 h | ~1 h |
| continuous 2 h docked + 1 h handheld | ~3 h | ~3 h |
| save / load on the test profile with a copy, `.bak` check, sleep / resume, menus / options | ~45 min | ~45 min |
| total console | **~6 h** | **~6.5 h** (incl. the install) |
Both games can share the long sessions (alternate them, as at the fair): ~9-10 h of console in all, ~1.5 h of it
with the user handling the dock, TV and controllers.
