# Status (current state, 2026-11-21)

GoW1 is **paused**: God of War II is the main focus (its own repo, `C:\Users\lovas\Claude\God Of War II`). This
file holds only the current state and what is open; the dated handoffs of every earlier session are kept unchanged in
[history/status-2026-10.md](history/status-2026-10.md) and [history/status-2026-11.md](history/status-2026-11.md).
Other docs that cite "status.md <date>" refer to those files.

## Nintendo Switch (the target)
- **Console default: `update_dips40s` + FAILGT** (`tools/switch/default_env.txt` as env.txt; exefs md5 a9bd347c, read
  back from the console 2026-11-06). `tools/switch_default.sh` restores it after every bench or sweep. It is
  dips40 + per-account saves (docs/saves.md). Rollback: `update_dips40` (exefs md5 be819616). Packages live in
  `port/switch/nsp/out/` (git-ignored); older rollbacks are archived (docs/storage.md).
- Measured (handheld, dips37c/dips40 checks): level min/mean ~42-57 / 49-60 fps, the GL-bound ATHN06C corridor
  ~38 fps, Hydra 1 min/mean ~49/53, movies 30.0 pictures/s, clean title boots. The current-default check records are
  port/switch/sweep/c40l_*, d17l_*, d17b_*, boot_dips40*, mov_dips40* and port/switch/logs/chk40, saves_test.
- Built, **not installed**: `update_dips41` = dips40s + port/switch/kx1.patch (7 fixes from KIexster's port; exefs
  md5 f51d683f; docs/performance.md "Fixes and optimizations from KIexster's port (kx1)").
- Applied to the WSL tree `/root/src-mlang`, **not built**: port/switch/ntx.patch (upscaled sprites sample the native
  texel: the movie dark row fix; docs/prior-work-web.md, docs/fmv.md). `/root/src-mlang` = dips40s + kx1 + ntx.
- Build environment: docs/switch-env-setup.md (WSL, devkitPro, deko3d); console remote control: docs/switch.md.

## PC (the oracle)
- Runtime: ext `gow-usa-kl` 66cb66c (`ext/PS2Recomp-kl`), build folder `ext/PS2Recomp-kl/out/build-pc`
  (RelWithDebInfo). The PC tools that expect `out/build-kl` (tools/zones.py, movies.py, perf_run.sh,
  pc_release/make_pc_folder.ps1) need that build configured first (docs/build-and-run.md, docs/storage.md).
- PC fps on the Olympus save ~37 (USA, 1080p window; docs/prior-work-web.md, docs/performance.md).

## Open
1. Console check of `update_dips41` (kx1), then KIexster's early GS FINISH (kx2).
2. Build and console-check ntx (/root/src-mlang) on top of dips41.
3. After GoW II: audit which of GoW II's native work applies back to GoW1.
4. Deferred by the user (2026-10-13): top row 0. Skipped: BT rumble, Kratos tint, Cliffs camera.

## How to resume
Read docs/README.md, then this file, then the last section of history/status-2026-11.md and the handoff at the end
of docs/performance.md. Storage (what is on C:, what is archived on D:): docs/storage.md.

## GoW II port-back (agent gow1-pb, 2026-12-23)
- Ported: c9f467b (runtime pools out of the game heap into the kernel area 0x30000-0x61000), gow2-ram (invocation
  stacks to 0x14000-0x30000 + 0x62000-0x74000, `[rt-mem]` guard, + `GOW_RTMEM_SCAN`), and an IRX census
  (`GOW_IRX_CENSUS=1`). GoW II's fail-soft has nothing to catch in GoW1 yet: its IRX code is compiled.
- Branches: ext gow1-pools / gow1-ram / gow1-irxcensus / gow1-pb, in `God Of War II/ext/PS2Recomp`, worktree
  `ext/PS2Recomp-g1pb`.
- Packages built, not run: `update_g1pb1` (md5 f4ceb459) and its A/B base `update_g1base` (0cf08238).
- Pending: the PC and console checks. Details and commands: docs/gow2-port-back.md section 7.
