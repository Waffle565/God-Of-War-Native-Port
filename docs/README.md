# God of War (PS2) → native port (PC, then Nintendo Switch)

These documents are the **single source of truth** for this project. Every session starts by reading them and
ends by updating them. Do not rely on chat history: if something was discovered, it belongs in one of these files.

Goal: static recompilation of God of War (PS2, PAL, SCES-53133) with PS2Recomp into a native executable, made playable
on PC first (debuggable), then built for Nintendo Switch homebrew (the user's Switch runs Atmosphère).
**Main achievement (user, 2026-10-11): after the PC port, the game must run on the Nintendo Switch.** Everything built
for PC has to stay portable to it: AArch64 (no x86-only intrinsics without a portable/sse2neon path), no Windows-only
APIs outside platform code, GPU features available in switch-mesa (the native GS uses GL 4.3 core shaders, dual-source
blending and texture barriers: to verify there), ~3 GB memory, and a CPU ~5-8x slower than the dev PC, so CPU-side speed
(EE, VU1, IOP) is a requirement. See [switch.md](switch.md).
Order: the Switch build itself (toolchain port to ext/PS2Recomp-kl, NRO, tests in Citron: `ref/citron/citron-cmd.exe`)
starts only after the PC port is complete.
The user wants the game **totally playable**; work continues until then. Game data is read from **extracted files**
(`disc/`), never from the ISO.

## Documents

| File | Contents |
|---|---|
| [status.md](status.md) | Where the port stands right now (console default, PC build), what is open, how to resume. **Read first.** |
| [fair-readiness.md](fair-readiness.md) | Fair of 2027-01-14 (GoW 1 + GoW II docked on a TV, visitors playing): open defects per game, what was never tested on the console, demo levels with console fps, dock mode (code + estimates), public-play and save-safety proposals, the wired Pro Controller as player 1 (operator checklist, test bot off, disconnect behaviour), HOME-button options, 1080p cost vs benefit, GoW 1 tests on the installed dips40s, the console test order and time. Desk review 2026-12-25 (two passes). |
| [fair-operator-sheet.md](fair-operator-sheet.md) | One page in Italian for the person at the fair stand: morning setup (Joy-Cons away, Pro Controller as player 1), starting each game (nothing held, what to do if the Homebrew menu appears), when and how to reopen GoW 1 / GoW II, what to do after a menu, "Abbandona partita", HOME, a disconnect, a black screen or a closed game; the fair profile. Untested console items marked "da provare" |
| [tv-session-plan.md](tv-session-plan.md) | Plan in Italian of the ~1.5 h session with the user and the TV (first docked runs): Pro Controller with the Joy-Cons attached, first minutes up to the first zone change, dock heat, HDMI / power unplugged, standby and resume, 720p vs 1080p; per point what the user does, what Claude reads, success, time |
| [frozen-source-audit.md](frozen-source-audit.md) | Audit (2026-12-26): the Switch build compiles the frozen WSL tree /root/src-mlang (not git); what the installed update_dips40s lacks, checked by strings in the package (kx1, ntx, pb1 pools / stacks, test options), and the candidate update_g1pb1 that has them; its code review and PC checks (card compatibility both ways, interrupted card write, 11-stack limit) |
| [switch-thermal-limits.md](switch-thermal-limits.md) | What the Switch firmware does as it heats up, with sources: tc fan tables and tskin formula, sleep rules (raw SoC / PCB 84 C, tskin 58 / 61 / 63 C), ts SoC shutdown limit, battery charge-rule temperature levels; what was not found (heat clock throttling); guidance for a test stop ceiling. Desk research 2026-12-25. |
| [history/](history/) | Dated session handoffs moved unchanged out of status.md (status-2026-10.md, status-2026-11.md) and the finished 2026-10-13 standby notes (standby-2026-10-13/). |
| [performance.md](performance.md) | Speed work toward 60 fps (PC and Switch): baseline, levers, measurements, per-package changes, the latest perf handoff. |
| [build-and-run.md](build-and-run.md) | Toolchain, recompile pipeline, build configurations and their cost, how to run, PC release folder, tools. |
| [diagnostics.md](diagnostics.md) | Debug env vars, trace tools and the debugging methods that worked. |
| [benchmark.md](benchmark.md) | Deterministic fight benchmark (`GOW_BENCH`): fixed frame step + seed + per-frame pad script, console runner, per-scene report. |
| [disc.md](disc.md) | Disc layout, extraction, `.disc_layout`/`.disc_meta`, `DiscSource`. |
| [elf-and-recompilation.md](elf-and-recompilation.md) | ELF facts, function discovery, analyzer pitfalls (the removed NOP patches). |
| [game-internals.md](game-internals.md) | God of War code knowledge: boot flow, addresses, heap, loaders, 989snd/SMPD protocol, waits. |
| [runtime-changes.md](runtime-changes.md) | Every change made to the EE runtime (ps2xRuntime) and recompiler, and why. |
| [iop-changes.md](iop-changes.md) | Every change made to the IOP emulator (ps2xIOP), and why. |
| [native-port.md](native-port.md) | Inventory of every emulated layer, its native replacement, measured cost and the order of work. |
| [vu1-native-flags.md](vu1-native-flags.md) | VU1 native blocks: MAC/clip flag latency across blocks, the character-shadow cull bug, the opt-in exact mode and its cost; dispatch, direct chaining and traces (why the merged block is the same state), opt-in JR / JALR chaining; VU1 speed on the Switch (console replay benchmark, what was measured, why parallel VU1 runs do not pay). |
| [vu1-hle.md](vu1-hle.md) | What the VU1 time is spent on (one microprogram, one vertex loop at seven addresses), the replay profiles (`GOW_VU1N_REPLAY_PROFILE`, `GOW_VU1N_BLOCKPROF`), the generator's two-block cycles / maddc / invariant operand views, console results (-10 % VU1, gameplay ~+15 %); fast variants without the exact float handling (range analysis + entry check, bit-exact); loops that read entry flags chained in their function (entry-timing memo with FDIV/EFU state), opt-in loop regions (measured slower); data-parallel vertex loops on a helper thread (`GOW_VU1_SPLIT`, bit-exact, off: does not pay on the console); dispatch: direct chaining between block functions and traces (likely paths as one native block, edge profile `port/vu1n_profile.txt`); JR / JALR exits (profiled targets, measured no gain) and the cheaper chain step (-2 %). |
| [native-render-study.md](native-render-study.md) | Study + migration plan: replace the recreated VU1 (VIF unpack, translated microprograms, GIF re-parse) with hand-written native rendering per module family; inventory by loop code and share, what the EE / GS stage still need, options (direct draws / GIF-equivalent records / hybrid), expected gains at default clocks, verification (oracle harness, bench signatures, pixel diff), order of programs and first step; progress: step 0 / 1 tooling (`GOW_EE_VUACC`, `GOW_VIF1_REC`, native VIF decoder + run classifier, harness tools/vu1_nat), results (no EE readback, decoder byte-exact, per-run fallback decided); native runs per entry (byte-exact), the runtime hookup `GOW_VU1_NATIVE_RUN` (=1 native, =m measure) with per-family counters, `GOW_BENCH_SHOT` bench screenshots; handoff on top. |
| [vu1-gpu.md](vu1-gpu.md) | Moving the dominant VU1 vertex program off the exact path: the program and its modules, where the cycles go (by block code), plain-float CPU kernels for the hot loops (`GOW_VU1_HLE`, bit-exact so far on the ship recording), tools (`tools/vu1_hle`), the GPU vertex path (measured on the console: kernels only 6.7 % of the fight's VU1 thread, dropped), the console-free compiler/FPCR/clock fixes (`update_fast1`); handoff on top. |
| [visual-audit.md](visual-audit.md) | Suspected rendering defects found in the zone captures (vs PCSX2), with the likely GS cause. |
| [fmv.md](fmv.md) | Movies: libmpeg2 decoder, how the game plays a movie, what is still open. |
| [sound.md](sound.md) | Native sound engine: the LIBSD API boundary, SoundEngine, what is mixed. |
| [iop-thread.md](iop-thread.md) | The IOP on its own host thread (`IopRun`): batch queue, sync points with take-back, deferred IOP effects on EE state, bounded lead, env switches, PC results and what to watch on the console. |
| [memory-card.md](memory-card.md) | PS2 memory card format and how the game reaches the card (for the native card service). |
| [publishing.md](publishing.md) | The public GitHub repos (GoW1: Waffle565/God-Of-War-Native-Port main = local master; GoW II: its own repo): what is kept out and why (console login, LAN addresses, account ids as `<uid>`, game data, packages, captures), the known leftover in the public history, the pre-push audit. |
| [saves.md](saves.md) | Switch saves: one memory card per Switch account (users/<uid>/play.mcd), how the account is chosen, the save slots inside the card, the one-time split of the old shared card (tools/mcd_slots.py). |
| [settings.md](settings.md) | Player settings: text/voice language from the European disc via disc overlays, the save wording (menu text format), Switch button icons (Flash sprites, _nx overlays), no subtitles in the game data, movies in other languages (dub files decoded by disc_source, the intro's text card re-encoded). |
| [status-map/](status-map/detail.md) | Status map shown on the GitHub page: edit `data.toml`, run `python tools/status_map.py`. Keep it in step with status.md. |
| [switch.md](switch.md) | Switch toolchain (WSL + devkitPro), Switch build changes, remote console testing (bot, WLAN FTP, MTP), open Switch issues. |
| [switch-deko3d.md](switch-deko3d.md) | Switch GS renderer on deko3d: GL table over deko3d, uam-prebuilt shaders, GPU present, console results; stream-buffer memblock reuse and CLUT loads without a flush (`GOW_GS_HW_CLUT_KEEP`); draw count, GS stage PACKED fast path (`GOW_GS_FASTPACK`), per-core budget and IOP thread variants on the console; core 1 budget: idle IOP batches deferred (`GOW_IOP_IDLE_DEFER`), import decode cache, what the IOP time is. |
| [switch-sweep.md](switch-sweep.md) | Console sweep (tools/switch_sweep.py): every movie, level (one warp per boot) and boss fight run on the Switch with scripted input; how items are judged (crash, hang, black/frozen, fps, game speed, errors), the boot options it uses, results of the runs. |
| [switch-env-setup.md](switch-env-setup.md) | Recreating the Switch cross-build environment (WSL Ubuntu + devkitPro, Cloudflare workaround, sync/build/package commands, compiler flags of the Switch build (no -fPIC on the static libraries, VU1 sources at -O3), backup with `wsl --export`); what the 2026-10-23 loss of the distro cost. |
| [storage.md](storage.md) | What is kept in the repo folder vs the HDD archive `D:\Claude Archive\GoW-Archive` (game archives, ISOs, regional discs, old runs/logs/packages) and the cleanup policy. |
| [credits.md](credits.md) | Code taken from other ports (KIexster/god-of-war-recomp): which of his patches, what they fix, where they went. |
| [prior-work-web.md](prior-work-web.md) | ps2-web-recomp (snuri00, GoW II in the browser) compared fix by fix with our runtime: what we lack, what applies to GoW1. |
| [gow2-port-back.md](gow2-port-back.md) | Audit (2026-11-28): which GoW II native work (GS exactness fixes, GS thread on the GPU, EE register locals, bit-exact VU1, packet path, GPU mesh families, console / PC locks) applies to GoW1, runtime divergence (gow1-switch is an ancestor of gow2-switch), effort / risk / benefit and the recommended order; section 7: what was ported (2026-12-23: runtime pools + invocation stacks moved out of the game heap into the EE kernel area with the `[rt-mem]` guard, the IRX code census `GOW_IRX_CENSUS`; GoW1's own kernel-area writes; the Switch test package and the queued PC / console checks). |
| [gemini-helper.md](gemini-helper.md) | Read-only helper agent (`agy`/Gemini) to offload log/dump analysis: when and how to call it. |

## Project layout

    God Of War/
      docs/                this documentation
      iso-usa/             the USA ISO (tools/zones.py, perf_run.sh); other ISOs are archived on D: (storage.md)
      disc/                all 16 disc files extracted + .disc_layout/.disc_meta + imgui.ini (runtime cwd)
      port/gow.toml        PAL recompiler config    port/functions.csv  function map (tools/find_functions.py)
      port/usa/            USA recompiler configs (recomp*.toml)   port/output-usa/  generated C++ (never edited)
      port/overrides-usa/  game-specific runtime code of the USA build (port/overrides/: the PAL one)
      port/switch/         Switch build: patches (*.patch on /root/src-mlang), nsp/ (packaging; nsp/out/ = console
                           packages), sweep/ + logs/ (console run records), boss_cards/, saves_backup/ (user saves)
      port/vu1*/, ...      scripts and records of earlier work trees (storage.md)
      disc-usa/            USA disc extracted + IOP_MOD/ + play.mcd, Mcd001.ps2 (copies of the user's card)
      ext/PS2Recomp-kl/    PS2Recomp worktree, branch gow-usa-kl (USA PC runtime); -switch, -vu1gpu, -vu1disp: the
                           Switch branches (switch-env-setup.md); ext/PS2Recomp/: the repository (old PAL tree)
      ref/                 reference material: pcsx2/, pcsx2-src/, citron/, other-recomp-git/ (KIexster), saves/
      tools/               project scripts (build-and-run.md); GoW II's scripts import switch_ftp/bot/mtp/lib from here
      dist/                PC release folder (data/ = hard links to disc-usa/)
      README.md            the GitHub page

## Rules for working on this project

- Update the relevant doc in the same step as a discovery or code change (fact, address, reason, how verified).
- Mark anything unverified as **unverified**. Remove or correct facts that turn out wrong.
- Prefer generic fixes in PS2Recomp (runtime/IOP/recompiler) over game hacks; game-specific code goes only in
  `port/overrides/god_of_war_overrides.cpp` and is documented in game-internals.md.
- Never run two builds of `out/build` at the same time (they corrupt each other; see build-and-run.md).
- status.md holds only the current state; when a session ends, its dated handoff goes into the newest
  history/status-YYYY-MM.md and status.md is updated to the new state.
