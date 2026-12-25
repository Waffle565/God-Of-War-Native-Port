# Storage: what lives where, cleanup policy

The project folder (`C:\Users\lovas\Claude\God Of War`, SSD) holds only what current work needs. Material that may
be needed again but not soon lives on the slow HDD in **`D:\Claude Archive\GoW-Archive`** (same relative paths as in
the repo where possible). Nothing there is used by builds or runs; copy a thing back before using it.

## PROTECTED: `D:\Claude Archive\GoW-Saves-Backup\` (since 2026-12-25)
Read-only copies of the users' real Switch saves (GoW 1 `switch/gow/users/*`, the old shared `switch/gow/play.mcd`,
GoW II `switch/gow2/users/*`) and of GoW 1's installed exefs / env.txt / lang (`gow1-installed\`). One folder per game
and per copy time (`<game>\<YYYY-MM-DD_HHMM>\`, each with manifest.txt: path, size, remote mtime, md5, downloaded
twice and compared). **No cleanup, archive move, dedup or prune script (prune_elf.sh included) may touch, move or
delete anything below it**; only the user decides. Made by agent sw-cpu2ab (port/cpu2ab/save_backup.py in the GoW II
repo, LIST / RETR only over FTP).
Complete set (2026-12-25): GoW 1 users + old play.mcd `GoW1\2026-12-25_1259`, env.txt
`gow1-installed\2026-12-25_1310\switch_gow`, GoW 1 exefs `gow1-installed\2026-12-25_1223\exefs`, GoW II users
`GoW2\2026-12-25_1223`. lang/ (1.24 GB, regenerable from dist / nsp/out) is kept only as a LIST manifest
(`gow1-installed\2026-12-25_1310\switch_gow_lang_list`); `GoW1\2026-12-25_1223` and `*_INCOMPLETE_stopped` are
partial copies (no manifest). Slow path for a resetting sys-ftpd: port/cpu2ab/save_one.py (one file per connection).

## Policy
- **Useless** (regenerable build intermediates, superseded test packages, scratch): delete.
- **Maybe needed, not urgent**: move to `D:\Claude Archive\GoW-Archive`.
- **Game data** (disc images, extracted discs, the original archives): never delete, only move.
- **Unsure**: move, don't delete.
- Never touched by a cleanup: git-tracked files, `.git`, `ext/` sources, `docs/`, `tools/`, `port/switch/*.patch`,
  `port/switch/bench_env/`, `port/switch/env_setup.ps1`, the WSL distro, the console default package and its
  rollback (`tools/switch_default.sh` names the default), anything modified in the last few hours (a running agent).
- Bulky binary dumps (RAM dumps, traces, raw audio, frame captures) older than 2 days are deleted unless a doc names
  their path; then they are moved instead.

## Archive layout (`D:\Claude Archive\GoW-Archive`, reorganized 2026-11-21 by disk-d)
The archive root has a `README.md` that says what is where. Top level:

| Folder | What |
|---|---|
| `gamedata\gow1\` | GoW1 game data: the prototype archive, `iso\`, `iso-asia\`, `iso-jpn\`, `iso-kor\`, `proto\` (was `gamedata\ref\proto\`). The Asia / Japan / Korea zips and `disc-asia\`, `disc-jpn\`, `disc-kor\` were byte-identical copies of the ISOs and were deleted 2026-12-23 (disk-d2, below) |
| `gamedata\gow2\` | GoW II game data: `iso\` (was `gamedata\ref\gow2\`), `demo\` (was `gamedata\ref\gow2demo\`), all GoW II zips (was `gamedata\` + `gamedata\gow2-regions\`) |
| `gow1\` | everything GoW1 archived from the repo: `port\`, `ext\`, `repo\`, `scratchpad\`, `natiop-20261024\`, `natvu1-2026-10-24\`, `natvu1-2026-10-25\`, `MOVED_LIST_first_pass.txt` (all were at the archive root). Since 2026-12-23 (disk-d2) the natvu1 folders hold only scripts, logs and the 34 small `nat-vu1k\dumps` recordings: their large `.vifrec` files were byte-identical to `/root/nrs` in `wsl\gow1\root-gow1-recs-20261121.tar.gz` and were deleted |
| `gow2\port\` | GoW II run material (was `port\gow2\`, see the GoW II repo's docs/storage.md) |
| `cards\gow2\` | GoW II's distinct memory-card images by MD5 + `index.txt` (was `port\gow2\_cards\`) |
| `wsl\gow1\`, `wsl\gow2\` | tars of WSL `/root` trees (below) |

Identical files inside the archive are NTFS hard links of one copy (2026-11-21: 4.8 GB of duplicates, mostly generated
sources repeated across the `ext\PS2Recomp-kl-*` worktrees and identical card images across runs): every path still
exists, so the worktrees and run folders stay complete. **Path rule for older docs**: an archive path written before
2026-11-21 maps as `gamedata\X` -> `gamedata\gow1\X` (GoW1 data) or `gamedata\gow2\...` (GoW II data, above),
`port\gow2\_cards\` -> `cards\gow2\`, `port\gow2\...` -> `gow2\port\...`, `wsl\root-gow1-*` -> `wsl\gow1\`, any other
`<path>` -> `gow1\<path>`.

GoW1 material (paths relative to `gow1\` unless they start with `gamedata\` or `wsl\`):

| Path | What |
|---|---|
| `gamedata/gow1/*.7z` | The 2004-12-23 prototype archive. The Asia / Japan / Korea zips were deleted 2026-12-23 (disk-d2): each held one ISO with the CRC32 and size of the loose ISO in `iso-*`. |
| `gamedata/gow1/iso/` | The European redump ISO (`disc/` holds it extracted; docs/disc.md). |
| `gamedata/gow1/iso-asia/`, `iso-jpn/`, `iso-kor/` | Regional ISOs. |
| (deleted) `gamedata/gow1/disc-asia/`, `disc-jpn/`, `disc-kor/` | Regional discs extracted (docs/settings.md "Other regional discs"); deleted 2026-12-23 (disk-d2) after every file (both layers) and `.disc_layout` / `.disc_meta` matched the ISO. `disc-jpn/` is the Japanese dub source for `tools/lang_pack.py --ja` / `tools/pc_release/make_pc_folder.ps1`: recreate it in the repo root with `python -I tools/iso_extract.py "<archive>\gamedata\gow1\iso-jpn\God of War (Japan).iso" disc-jpn --layout` (same for asia / kor). |
| `gamedata/gow2/iso/`, `gamedata/gow2/demo/` | God of War II and its demo (ISO + extracted files), reference only. |
| `port/core1/`, `port/natpc/` | Native IOP / core 1 gate runs (2026-10-19..26) named in sound.md, memory-card.md, switch-deko3d.md: logs, traces, captures. `port/natiop`, `natiop2..9` (gate run folders, 11.6 GB) were deleted 2026-12-23 (disk-d2): output only, no script reads them, results are in sound.md / memory-card.md; `port/natiop*_gate.sh` reruns them. |
| `port/switch/logs/`, `port/switch/sweep/`, `port/switch/sweep_movlang/`, `port/switch/shots/` | Console logs, sweep reports and screenshots older than 2 days at cleanup time (git-tracked ones stay in the repo too). |
| `port/switch/nsp/out/` | `base_20261018_v0.nsp` (the full 10-18 NSP, needed as `REUSE_NSP` for a control-only package, docs/switch.md), old language pack `lang_nx/` (superseded by `lang_nx2/`), the former defaults `update_bugs1`, `update_mlangfog1`, `gow_icon_v65536.nsp`. No other console package is archived. |
| `port/switch/nsp/out/update_crash2d` | sw-crash2's diagnostic package (docs/game-internals.md, crash2_diag.patch). |
| `port/switch/sweep/*`, `port/switch/logs/*` (2026-11-08 pass) | A/B, bench, prof, boot, SEMO and crash runs from the dips4..dips39 / boss1..boss17 era, the full sweeps 20261030_1930 / 20261031_0203 / 20261101_1211, the boss RAM dumps (bossdump, bossx*), the env.txt variants (failgt/gpu/prof_env.txt). For partly tracked run folders only the untracked files were moved; the tracked ones stay in the repo. `port/switch/logs/clean2_plan.txt` lists every path. |
| `port/zones_spd*/`, `port/switch/sweep_dips/`, `port/pcsx2state/` | Old PC zone-speed runs (status.md 2026-10-22), an old dips sweep, the PCSX2 state dump (diagnostics.md). |
| `repo/`, `port/`, `scratchpad/`, `nat*/`, `switch/` | Earlier cleanup passes (2026-10-24/25): big run logs, VU1 work trees, old packages; `MOVED_LIST_first_pass.txt` lists them. |

| `ext/PS2Recomp-kl-*` (2026-11-08 pass, sw-clean3) | The side git worktrees of `ext/PS2Recomp` (natiop*, natvu1*, natpc, natspd, core1, dkdraw, iopthr, swdeko, swee*, swpresent, swstall, swvu1*, vu1cyc, vu1fast, vu1hle, vu1jr, vu1par, vu1split), moved whole (sources, untracked generated files, `out/vu1pregen`, any uncommitted edits). Their branches `agent/*` stay in `ext/PS2Recomp/.git`; the worktree entries were pruned. To use one again: `git -C ext/PS2Recomp worktree add ext/PS2Recomp-kl-<wt> agent/<branch>` (or copy the folder back and run `git worktree repair` in it). Scripts that name them (port/vu1jr, port/vu1fast, port/vu1cyc `hb.sh`/`build_pc.sh`, port/natiop*_gate.sh, tools/switch_stall/swb.sh) need the folder back first. 2026-12-23 (disk-d2): the 12 copies identical to their branch tip were deleted (natspd, natvu1d/e/f/h/i/k/m/q, swpresent, swstall, swvu1: `git worktree add` recreates them, generated files rerun); the 19 with uncommitted edits stay. 2026-12-24 (gow1-wtclean): 14 of the register_functions.cpp-only copies deleted too; left: natiop2, natvu1 (see below) and the 3 real-code copies natiop-pc, natpc, swee. |
| `gamedata/gow1/proto/` | `ref/proto` (the 2004-12-23 Hydra demo prototype extracted: ISO + files/), also in `gamedata/gow1/God of War (Dec 23, 2004 prototype).7z`. |
| `wsl/gow1/root-gow1-20261121.tar.gz` (+ `.list.txt`) | WSL GoW1 side trees (gow1-tidy pass below). |
| `wsl/gow1/root-gow1-recs-20261121.tar.gz` | WSL `/root/nrs` (the VU1 recordings `*.vifrec` + `nk/`, `nq/`, dumps named by native-render-study.md and `tools/vu1_nat/nca.sh` / `nc8.sh` / `ent.sh`), `/root/fight.rec`, `menu.rec`, `q_*.rec`, `ic*_*.rec` (vu1-gpu.md), `hle_menu.dump`, `ref_menu.dump`, and the October harness result texts `/root/vu1h/*.txt` (`nca_*` etc., performance.md). Untar in `/root` before running those tools. |
| `wsl/gow2/root-vrec-20261109.tar.gz` | WSL `/root/vrec` (8 VU1 recordings + replay logs of 2026-11-09, no doc names it; most likely GoW II). |

Kept in the repo: `ext/PS2Recomp` (the repository), `ext/PS2Recomp-kl` (gow-usa-kl), `ext/PS2Recomp-kl-switch`, and
`ext/PS2Recomp-kl-vu1gpu` + `ext/PS2Recomp-kl-vu1disp`: the Switch rebuild path after a lost distro syncs these two
(docs/switch-env-setup.md: env_sync of vu1gpu with vu1disp's `out/vu1pregen`, generated inputs live in them).

`dist/God of War (PC)/data` is a hard-link view of `disc-usa/` (as is `port/switch/nsp/romfs/disc-usa`): it costs no
extra space, so it stays.

## Deleted, not archived (2026-11-01 cleanup)
- PC CMake build trees (`out/build-*`, ~1.3-4.6 GB each) of the side worktrees `ext/PS2Recomp-kl-*` (all but
  `-switch`): regenerable with the build commands in build-and-run.md. Their sources and `out/vu1pregen/` stay. The
  main trees `ext/PS2Recomp-kl/out`, `ext/PS2Recomp-kl-switch/out`, `ext/PS2Recomp/out` were kept.
- Superseded console packages in `port/switch/nsp/out/` older than `update_dips25` (dips1-24, nv*, k*, spd*, swfix*,
  lang*, ...) and the `icontest*.nsp` test files: rebuildable from git history if ever needed.

## Deleted, not archived (2026-11-08 cleanup, sw-clean2; repo 52 -> 49 GB: 1.1 GB deleted, 1.6 GB archived)
- Superseded console packages in `port/switch/nsp/out/`: `update_boss1-9`, `update_boss11-17`, `update_dips25-39`
  (all but `update_dips37c`). Kept: the default `update_dips40s`, its rollbacks `update_dips40` and `update_dips37c`,
  the boss test packages `update_boss10` / `update_boss18`, `lang_nx2/`.
- Console runs not named by any doc and superseded by later ones (sweep/ab2_*, ab4_dips9, ab8_dips18, ab38*, boot_dips6/7,
  v_dips6, mov_dips13, prof_dips4, prof_dips16lr*, the bench/restore `.out` stubs, logs/bench_d30_diagfs*/zva0,
  logs/d17_restore, logs/prof_dips4_*, logs/tmpclose), Python `__pycache__/` folders, an empty stray file at the root.
- Kept in the repo: the current checks (sweep/c40l_*, d17l_*, d17b_*, boot/mov_dips40*, logs/chk40, saves_test,
  default_env, d18) and everything git-tracked.

## Deleted, not archived (2026-11-08 cleanup, sw-clean3; 11.2 GB deleted, 6.4 GB archived: worktrees 5.0, ref/proto 1.4)
- The PC CMake build trees `ext/PS2Recomp-kl/out/build-kl` (5.6 GB), `ext/PS2Recomp/out/build` (3.3 GB) and
  `ext/PS2Recomp-kl-switch/out/build-pc` (2.2 GB); no tracked file was inside. **The PC tools `tools/zones.py`,
  `tools/movies.py`, `tools/perf_run.sh` and `tools/pc_release/make_pc_folder.ps1` run `ps2EntryRunner.exe` from
  `ext/PS2Recomp-kl/out/build-kl/ps2xRuntime/Release`: rebuild build-kl first** (configure + build as in
  build-and-run.md, `-B out/build-kl`, then `--config Release`). The Switch build (WSL `/root/src-*`) does not use them.

## D: drive cleanup (2026-11-08, d-clean; D: free 43.5 -> 65.4 GB)
D: is cleaned too: useless material there is deleted, not kept. Deleted from `D:\Claude Archive\GoW-Archive`:
- `TO_DELETE\` (18.7 GB): the staging folder of the 2026-10-24/25 passes (VU1 scratch trees nat-vu1g..q, the
  contended natiop2 gate, natvu1m, a ps2EntryRunner copy, a 2.2 GB walk log). The archive has no `TO_DELETE\` any more;
  agents delete directly now.
- `repo\port\switch\nsp\out\update_*` (77 superseded console packages of the October k*/la*/par*/ee*/dk* era, 3.1 GB)
  and `port\switch\nsp\out\update_k10d`: rebuildable from git history, named by no doc.
- Empty run folders outside `ext\`.
- Kept: every game data file, the `ext\PS2Recomp-kl-*` worktrees (empty folders inside them included), the run
  folders. A size+hash scan found 2.05 GB of identical files, all generated sources repeated across the worktrees or
  identical memory-card images / screenshots inside separate runs; they stay (part of each worktree / run record).
- `D:\wsl-backup` holds one tar (`ubuntu-20261023.tar`, 9.6 GB, the newest): kept. Folders on D: outside the archive
  belong to the user and are never cleaned. `port/switch/logs/dclean_plan.txt` lists every path.

## 2026-11-21 cleanup (gow1-tidy) - plan, written before anything was moved
GoW1 is paused (GoW II is the main focus); this pass only touches GoW1 material. Untouched: the GoW II repo, the
WSL trees and ELFs of GoW II (`/root/src-gow2*`, `src-gpu*`, `src-ee3`, `src-clip`, `src-gstx`, `src-hw`, `*-switch-build`,
`elf_update_*.elf`, `vu1h`, `vrec`, `g2*`, `ee2-out-*`, `piper-train`, `.debug`), `tools/` (GoW II imports
switch_ftp.py / switch_bot.py / switch_mtp.py / switch_lib.sh from it), the credentials files, saves and memory cards.

Delete (regenerable or superseded, named by no current step):
- `ext/PS2Recomp/out/switch` (838 MB): the 2026-10-08 CMake/ninja Switch build of the old PAL tree; the Switch
  build is done in WSL now (switch-env-setup.md). `ext/PS2Recomp-kl/out/CMakeCache.dbg.bak`.
- `port/switch/nsp/out/update_boss10`, `update_boss18`: boss-test packages, their checks are recorded
  (port/switch/sweep/d17b_boss10 / d17b_boss18).
- WSL: `/root/elf_dips22.keep` (739 MB, the dips22 ELF; no default uses it any more), `/root/k10tl` (k10-era logs),
  `/root/nvd` (Oct 24 coverage / RAM dumps, named by no doc).

Archive to `D:\Claude Archive\GoW-Archive` (same relative paths):
- `port/switch/nsp/out/update_dips37c` (second rollback; `update_dips40` stays as the first one).
- `port/output/`, `port/output-kl/` (PAL generated code of 2026-10-09; the PAL tree ext/PS2Recomp is dormant; or
  regenerate with port/gow.toml / gow-kl.toml).
- `port/zones_spd.out`, `port/natiop3_shadow1.txt` (old PC run output), `port/switch/docs/switch.md` (a 2026-10-14
  draft, superseded by docs/switch.md).
- WSL: `wsl/root-gow1-20261121.tar.gz` = the GoW1 side trees `/root/src-head`, `src-nv1`, `src-nv2`, `src-vgk9`,
  `src-vgpu`, `src-boss`, `src-crash`, `src-crash2`, `src-icons`, `src-sws`, `src-h5`, `src-k9base`, `src-iop`,
  `natvu1x`, the `vu1pregen-*` sets and the patch originals `dips*-orig` / `bugs1-orig` (docs and some scripts name
  them; untar to `/root` before using one). Kept in WSL: `/root/src-mlang` (the GoW1 Switch tree = default + kx1 + ntx),
  `ntx-orig`, `saves-orig`, `dt`, `nsp-tools`.

Commit (useful, small, text; no private addresses inside, checked): `port/switch/nsp/make_update_to.sh`,
`port/natiop3_gate.sh`, `port/natiop4_gate.sh`, `port/vu1cyc|vu1disp|vu1fast|vu1jr/` (scripts of the archived
worktrees, storage.md above), `port/switch/gltest/`, `port/switch/fogenv/`, `port/switch/logs/clean2_plan.txt`,
the text results (txt/log/json/md) of the current-default checks `port/switch/logs/chk40`, `d18`, `saves_test` and
`port/switch/sweep/boot_dips40*`, `mov_dips40*`, `c40l_*`, `d17l_*`, `d17b_*`.

Keep in place, git-ignored (user data, game code or referenced by docs/scripts): `Account icons/` (user images),
`log switch/` (the user's console logs, tools/switch_log_summary.py), `port/switch/boss_cards/` (cards for
tools/switch_sweep.py), `port/switch/saves_backup/`, `port/switch/icons/`, `port/vu1_micro/` and `port/iop_mods/`
(dumped game code named by the VU1 / IOP docs), `port/switch/logs/default_env/` (written by tools/switch_default.sh),
and the screenshots (jpg/png) of console runs under `port/switch/sweep/` and `port/switch/logs/` (the result text is
committed; screenshots already tracked stay tracked).

Kept, not touched: the console packages `update_dips40s` (default), `update_dips40` (rollback), `update_dips41`
(kx1 candidate, not installed), `lang_nx2/`; all five ext worktrees (each has unmerged commits or edits, see above);
`ext/PS2Recomp-kl/out/build-pc` (the PC oracle build used by the PC tools); `disc/`, `disc-usa/`, `iso-usa/`, `ref/`,
`dist/` (game data / references / PC release).
Note: the WSL disk `ext4.vhdx` is not sparse, so space freed inside WSL is not returned to C: until the disk is
compacted (needs `wsl --shutdown`, i.e. no agent running; `Optimize-VHD` or `diskpart compact vdisk`).

Done as planned (2026-11-21). Free space before -> after: C: 104.6 -> 105.8 GB (+1.2 GB: ext/PS2Recomp/out/switch,
the two boss packages, the archived folders; other agents were writing meanwhile), D: 90.1 -> 89.6 GB (archive
+0.5 GB: `port/output`, `port/output-kl`, `update_dips37c`, `wsl/root-gow1-20261121.tar.gz` 205 MB with its file
list `root-gow1-20261121.list.txt`), WSL used 174.4 -> 171.6 GB (not returned to C:, see the vhdx note). Docs:
status.md split into docs/history/ (README.md "Rules"); docs/standby/ moved to docs/history/standby-2026-10-13/.

## disk-d pass (2026-11-21): WSL leftovers, VHDX, D: archive layout
WSL `/root` used 105 -> 81 GB. Archived first (gzip tars, listing checked against the source), then deleted:
`/root/nrs`, the `/root/*.rec` recordings, `hle_menu.dump` / `ref_menu.dump`, the October `vu1h/*.txt` results
(`wsl\gow1\root-gow1-recs-20261121.tar.gz`, 1.1 GB) and `/root/vrec` (`wsl\gow2\root-vrec-20261109.tar.gz`, 0.65 GB).
Deleted, named by no doc and regenerable or bulky dumps: `x_*` / `y_*` / `aq_*` dumps and outputs (7.2 GB), `hb_*`,
the generated VU1 block sets `vg_*` (0.65 GB; the generator in vu1-gpu.md / vu1-hle.md rebuilds them), `.debug` (perf
build-id cache), the `/root/vu1h` entries older than 2026-11-01 (harness binaries / objects / disassembly of the
dips/k-era, ~10 GB; rebuild with `tools/vu1_harness/build.sh` or `tools/vu1_nat/build.sh`; the 2026-11 entries stay),
and loose run output at `/root` top level (`st_*`, `fs_*`, `ha_*.log`, `ic_t*.out`, `icp_*.out`, `pf*`, `d_*_vg*.dump`,
`tlog.txt`, `g?.o`, `gdef.o`, `cov.txt`, build logs). Kept: every tree and ELF the two storage.md files list, small
scripts / patches / source copies at `/root` top level, the symlinks `/root/gowr`, `/root/natvu1w` (tools/vu1_nat).
Not ours, left alone: `/root/piper-train` (an Italian Piper TTS voice training, 8.7 GB, 2026-11-20) and its Python cache
`/root/.cache/uv` (5.8 GB).

`fstrim -av` ran inside WSL; the VHDX (`C:\Users\lovas\AppData\Local\wsl\{0e9e618b-9713-411e-97b8-f00308fbaa49}\ext4.vhdx`,
189.9 GB, not sparse) still has to be compacted from an elevated prompt (diskpart needs admin; Optimize-VHD is not
installed): `wsl --shutdown`, then `diskpart` with `select vdisk file="<that path>"`, `attach vdisk readonly`,
`compact vdisk`, `detach vdisk`.

D: archive: reorganized into the layout at the top of this file (`gamedata\gow1|gow2`, `gow1\`, `gow2\port\`,
`cards\gow2\`, `wsl\gow1|gow2`, root `README.md`); 105,419 duplicate files (MD5 equal, same size) replaced by hard links
of one copy (5.1 GB); two empty folders removed. D: free 80.5 -> 83.8 GB (after +1.75 GB of new WSL tars). Outside the
archive, left alone (the user's): `D:\Games\` (210 GB), `D:\3uTools9\` (3.3 GB), `D:\wsl-backup\ubuntu-20261023.tar`
(8.9 GB, the only WSL backup).

## disk-c2 pass (2026-11-28): C: at 53-60 GB free, WSL compaction script
Free before -> after (without compaction): C: ~58 -> 81 GB, D: 75 -> 69 GB. WSL ext4 used 102 -> 78 GB; the VHDX
(189.9 GB) is not compacted yet: the GoW II script `port/hw/wsl_compact.ps1` does it (busy check, optional safe
cleanup, `wsl --shutdown`, optional `--resize`, diskpart compact, `--set-sparse`), documented in the GoW II repo's
docs/wsl.md. It needs admin and stops WSL, so it is run by the user when no agent works; it should give back ~110 GB.
Proposed max size: `-MaxSize 200GB`.
- WSL, deleted: `/root/gpu13-switch-build` (17 GB, build tree of the merged gow2-gpu16 / gpu17 lineage; `src-gpu13`
  stays), `/root/vu1h/obj_*` (119 object dirs, 3.7 GB) + `*.dis` disassembly listings (1 GB) + sed temp files (the
  harness binaries stay), `/tmp` entries older than 2 days (old ELF copies, `.s`, `.rec`, `.bin` dumps; the Piper
  `*.onnx` voices kept), apt cache; then `fstrim`.
- WSL, kept (in use or named by scripts): `mile-switch-build` (default builder + meshcpu agent), `gpu20-switch-build`
  (status.md recipe), `gow2-iop-build` (tools/switch/build_iop_sw.sh), `gow2-switch-build`, `g2sw`, the four ELFs
  (sh24 default, sh20, gpu25b, mcpu1), `piper-train` + `.cache/uv` (the user's).
- Windows `%TEMP%`: everything older than 2 days deleted (10.7 GB) except `%TEMP%\claude`; there only session folders
  with no file newer than 7 days were removed (the current ones untouched); 17.2 GB in all.
- GoW II repo, archived to `D:\Claude Archive\GoW-Archive\gow2\port\...` (same relative paths, 6.0 GB, 309 entries):
  run output with no file newer than 2 days in `port/gen/shots` + `runs` (shared tee.sh output), `port/gpu17/runs` +
  `shots`, `port/cmp/runs` + `shots`. Untouched: `port/fullcheck`, `port/pcsx2cmp` (FC_* runs and the menucheck
  runners `bin_*`), `port/meshcpu`, `ext/PS2Recomp-gen`, `ext/PS2Recomp-cmp` (gow2-full, fullcheck's build), the
  console packages, cards, docs.

## disk-list phase 3 (2026-12-23, GoW II agent disk-list, manager-approved)
`ext/PS2Recomp-kl/out/build-pc` (GoW1 PC build of the default line, 3.4 GB, 2120 files; branch gow-usa-kl clean, no process
using it) moved to `D:\Claude Archive\GoW-Archive\gow1\ext\PS2Recomp-kl\out\build-pc` (per-file copy, md5 + size checked,
then deleted). Its runner exe is also in `port/g1pb/bin_kl`; `port/g1pb/pcrun_kl.sh` copies from build-pc, so copy the folder
back from D: before rerunning it. Also moved by that agent (phase 2): `port/switch/nsp/out/update_dips40`, `update_dips41` ->
`D:\...\gow1\port\switch\nsp\out\`. Details: the GoW II repo's docs/storage.md "disk-list phase 2 / 3".

## disk-d2 pass (2026-12-23, GoW II agent disk-d2, user-approved via the PC manager)
D: free 71.7 -> 147.8 GB (+76.1). Every check ran at low CPU / background I/O priority, one read at a time; before each
delete a process command-line check and a rename lock test. Deleted, all inside `D:\Claude Archive\GoW-Archive`:
- `gamedata\gow1\God of War (Asia).zip`, `(Japan).zip`, `- Yeonghonui Banyeokja (Korea).zip`: each holds one ISO whose
  central-directory CRC32 + size equal the loose ISO (Asia 535a8dbb, Japan deb57fa0, Korea 80b78078; md5 of the loose
  ISOs: af7b7563..., 44bcba5c..., 58585812...).
- `gamedata\gow1\disc-asia\`, `disc-jpn\`, `disc-kor\`: all 16 files (layer 0 by the ISO9660 table, PART2.PAK through the
  layer-1 descriptor as tools/iso_extract.py reads it) size + md5 equal to the ISO, and `.disc_layout` / `.disc_meta`
  regenerated by `iso_extract.write_layout` byte-equal. Recreate with `tools/iso_extract.py <iso> <dir> --layout`.
- `gow1\port\natiop`, `natiop2..9`, `natiop3_shadow1.txt` (11.6 GB of gate run output, mostly `mix.raw` captures): no
  script reads them (the gate scripts only write there), results are in sound.md / memory-card.md.
- 42 `.vifrec` files in `gow1\natvu1-2026-10-24\`, `natvu1-2026-10-25\` (2.8 GB), each md5-equal to a recording in
  `wsl\gow1\root-gow1-recs-20261121.tar.gz` (`nrs/`, `nrs/nk/`, `nrs/nq/`).
- `gow1\ext\PS2Recomp-kl-{natspd, natvu1d, natvu1e, natvu1f, natvu1h, natvu1i, natvu1k, natvu1m, natvu1q, swpresent,
  swstall, swvu1}`: tracked files equal to the tip of their `agent/*` branch (temporary index + `update-index --refresh`),
  no untracked non-ignored file; the ignored part was generated output (`out/`, iopn sources, shader gen).
Kept: `natiop-20261024\oracle1-core1-exe-trace` (57 MB, the first DBCMAN / MC2 oracle trace memory-card.md cites); the
34 small `nat-vu1k\dumps\*.vifrec` not in the tar and the natvu1 scripts / logs; the 19 archived worktrees with
uncommitted edits (`core1, dkdraw, iopthr, natiop, natiop2, natvu1, swdeko, swee4, swee5, swvu1b, vu1cyc, vu1fast,
vu1hle, vu1jr, vu1par, vu1split`: only `ps2xRuntime/src/runner/register_functions.cpp` modified, most likely
the generated registration list, natvu1 also an untracked `mc2_ecc_table.inc`; `natiop-pc` 8 files + `mc2_ecc_table.inc`, `natpc` 4 + `ps2_window_win.cpp`,
`swee` 28 files); `ext\PS2Recomp-kl\out\build-pc` (disk-list phase 3); `port\switch\nsp\out\base_20261018_v0.nsp`
(the installed title's program and the `REUSE_NSP`, manager decision); all ISOs, the prototype, `cards\`, `wsl-backup`.

## gow1-wtclean (2026-12-24, user-approved): register_functions.cpp-only worktree copies on D:

Under `D:\Claude Archive\GoW-Archive\gow1\ext\` (plain folders: their `ext/PS2Recomp` worktree entries were pruned in
2026-11, so no `git worktree remove`). Checked per copy, right before deleting, with `--git-dir=ext/PS2Recomp/.git`, the
copy as work tree and a temporary index read from its `agent/*` branch tip: the only modified tracked file is
`ps2xRuntime/src/runner/register_functions.cpp`, and its diff (122202 lines, all removals, every line of the form
`g_ps2RecompiledFunctionTable[N] = sub_...; // 0x...`) is the regenerated function table, identical in size in all 16; no
untracked non-ignored file; the ignored part is generated output (`ps2xRuntime/src/runner/*.cpp|h`, `ps2xIOP/src/native/iopn_*`,
`gs_dk_shaders_gen.cpp`, `out/` build logs, `vu1pregen*`/`gen*`, swdeko's 2026-10-19 zone-check run). Deleted (14, 0.44 GB):
`core1, dkdraw, iopthr, natiop, swdeko, swee4, swee5, swvu1b, vu1cyc, vu1fast, vu1hle, vu1jr, vu1par, vu1split`. To use one
again: `git -C ext/PS2Recomp worktree add ext/PS2Recomp-kl-<wt> agent/<branch>` (branches sw-core1, sw-dkdraw, sw-iopthr,
natiop, sw-deko3d, sw-ee4, sw-ee5, sw-vu1b, sw-vu1cyc, sw-vu1fast, sw-vu1-hle, sw-vu1jr, sw-vu1-par, sw-vu1split; all kept)
and rerun the generators. Kept: `natiop2` (its branch `agent/natiop2` has 11 commits in no other branch: safe in the kept
ref, but the check asked for none), `natvu1` (untracked `ps2xIOP/src/modules/mc2_ecc_table.inc`, byte-equal to the blob
committed in 501a45b, but still an untracked hand-written file); the 3 real-code copies `natiop-pc, natpc, swee` untouched.

## disk-c audit 2026-12-25 (read-only, PROPOSAL ONLY: nothing deleted or moved)
Why: C: free ~220 GB (PC manager, 24/12) -> 173-176 GB (25/12 07:xx). Measured during the running cpu2 GEN build
(`/root/src-cpu2g` + `cpu2g-switch-build` over `irxfix-ov` + the comb9 pair, inputs `g2sw/inputs-ee2`) with `du -sh` on named
folders at nice 19, `wsl df -h /`, and the VHDX allocated size via `GetCompressedFileSizeW`; the GoW1 repo and every path
below untouched. Growth found in the GoW folders since 24/12 ~09:15 (after the gow2-disk pass, GoW II docs/storage.md):

| Where | Growth | What |
|---|---|---|
| GoW II `ext/PS2Recomp-pwr/out/build` (created 24/12 18:37) | 7.4 GB | MSVC PC build of update_pwr1 |
| GoW II `ext/PS2Recomp-cpu2/out/build` (25/12 04:07) | 7.4 GB | MSVC PC build of the cpu2 line |
| GoW II `port/*` (files written since 24/12 09:15) | 4.8 GB | eenat captures, fc10 / fullcheck runs + cards, bins, tee shots |
| WSL VHDX allocated on C: | +3.2 GB | 97.7 GB (24/12, manager's dischi.md) -> 100.9 GB; ext4 used 70 -> 77 GB of 196 |
| GoW II other worktrees, `C:\Users\lovas\Claude\gow2-wt` | ~0.7 GB | small edits / build logs |
| (`ext/PS2Recomp-lot1/out/build`, 24/12 04:00) | (7.2 GB) | counts only if the "~220" figure predates 04:00 |

GoW share of the ~47 GB: **~23.5 GB** (up to ~30.7 with lot1). The GoW1 repo did not change since 23/12. The other ~17-24 GB
are outside the GoW folders (Windows `%TEMP%` and other projects not measured: a full scan was stopped to spare the build).
The VHDX holds ~24 GB of blocks freed inside ext4 but not returned (100.9 allocated vs 77 used); they come back only with
`wsl --shutdown` / compaction after the build chain ends (manager: up to ~28 GB, not urgent). Deletions inside WSL may likewise
not show on C: until then.

Candidates (sizes measured 25/12):

| Path | Size | Content / regenerable | Pending work | Class |
|---|---|---|---|---|
| GoW II `ext/PS2Recomp-lot1/out/build` | 7.2 GB | PC build of gsw/lot1 (branch clean, kept); exe copy in `port/gsl1/bin`; rebuild `port/gsl1/pcbuild.sh` (seeds from comb10) | lot 1 closed, not merged (gs-worker-lots.md) | **delete-safe** |
| GoW II `ext/PS2Recomp-pwr/out/build` | 7.4 GB | PC build of gow2-pwr (clean); exe in `port/pwr/bin`; tee_pwr1 121 shots nonzero 0; rebuild `port/pwr/seed.sh` + `pcbuild.sh` | none on PC; a pwr code fix would rebuild from seed | **delete-safe** |
| WSL `/root/cpu1-ov` + `/root/elf_update_cpu1.elf` | 1.2 + 0.8 GB | overlay upper of update_cpu1 (lower comb10-ov) + its ELF; package `port/switch/out/update_cpu1` stays | GOW_GS_DRAWCACHE is inside gow2-cpu2; cpu1 never run alone | **delete-safe** |
| WSL `/root/gsl1-ov` | 1.2 GB | overlay upper of update_gl1a (lot 1); `port/gsl1/build_sw.sh` recreates it | lot 1 closed | **delete-safe** |
| WSL `/tmp/eperf_dbg.log`, `/tmp/ccd1i7rO.s` | 1.26 + 0.24 GB | debug log of 24/12 10:52; gcc temp left by an interrupted build (24/12 13:06) | none | **delete-safe** |
| GoW II `port/switch/out/God of War II.nsp` | 8.1 GB | base NSP (11-09), installed title; `REUSE_NSP` input of control-only packages (switch.md); rebuild `port/switch/nsp/build_nsp.sh <prod.keys>` | only a new icon / name or reinstall | **move to D** (`gow2\port\switch\out\`) |
| GoW II `port/vu1rec` | 2.3 GB | VU1 recordings (11-11) | kept 23/12 with the suspended comb8 fullcheck | **move to D** if that fullcheck stays suspended |
| GoW II `port/comb4/runs` | 1.7 GB | comb4 run output (22/12) | same as above | **move to D** (same condition) |
| GoW II `port/fullcheck/bin_{c3,fix,fix3,fx,rc2,snd,comb8n}` | ~1.05 GB | runner exe copies of finished / merged lines (151 MB each) | `bin_comb8`, `bin_comb9`, `bin_eenat` stay (fullcheck / fc10) | **move to D** |
| WSL `/root/{een2,pwr,stg1}-ov` + their ELFs | 1.8+1.0, 1.2+0.8, 1.2+0.8 GB | overlay uppers (lower comb10-ov or comb9) + ELFs of update_een2 / pwr1 / stg1; packages stay | measurement lines (sw-clk3 stg1, pwr items #0/#1, een2 holds in fc10) | keep until the coordinator closes them, then delete (6.8 GB) |
| GoW II `port/eenat/cap` | 6.8 GB | EE-native capture files c10..c26 (cap.md; superseded ones already deleted) | EE native rewrite (active) | keep |
| GoW II `ext/PS2Recomp-comb10/out/build` | 7.4 GB | PC build of the rollback line | seed of `port/cpu2/seed.sh`, eenat, cpu1 | keep |
| GoW II `ext/PS2Recomp-cpu2/out/build`, WSL `cpu2g-ov`, `irxfix-ov`, `comb10-ov`, `comb9-switch-build` (16 GB), `src-comb9`, `g2sw/inputs-ee2`, ELFs irxfix / cpu2gen | - | running cpu2 GEN build and its lower layers / inputs; comb10 rollback base | cpu2 PGO chain | keep |
| Packages `port/switch/out/update_*` (38-42 MB each), `lang_eu3` | 0.4 + 0.66 GB | small | irxfix, comb10, cpu2* named keep | keep |
| GoW II `disc/`, `disc_eu/`; `port/switch/nsp/romfs` | 8.0 + 7.9 GB; 0 extra | game data; romfs files are hard links of `disc/` (link count 3) | builds | keep (game data: move only) |
| WSL `/root/.cache` | 7.8 GB | the user's (uv / piper) | - | keep |
| GoW1 `ext/PS2Recomp-g1pb/out`, `port/switch/nsp/out` | 3.8, 1.3 GB | g1pb PC build (23/12), GoW1 packages | GoW1 port-back later | keep |

Totals: **delete-safe 19.3 GB** (14.6 on NTFS, 4.7 inside WSL), **move to D 13.2 GB** (D: has ~133 GB free), later
6.8 GB more once the een2 / pwr / stg1 lines close. Not counted: the ~24 GB of untrimmed VHDX blocks (shutdown / compaction).

### Step 1 done (2026-12-25, manager-approved): the two PC build trees deleted
Deleted `ext/PS2Recomp-lot1/out/build` and `ext/PS2Recomp-pwr/out/build` (GoW II repo; the empty `out/` dirs stay).
Checked right before: (a) exe copies present, PE32+ x64 headers valid (MZ / PE, machine 0x8664), md5 equal to the tree's
`out/build/ps2xRuntime/RelWithDebInfo/ps2EntryRunner.exe`: `port/gsl1/bin` a89190b540c99746163c9703beff6948 (= its
`bin.md5`), `port/pwr/bin` d2cbb06217c26fcef2947eafef660437 (no recorded md5 file); no launch needed. (b) worktrees clean
(no tracked change, no untracked non-ignored file): `gsw/lot1` cbc6d54, `gow2-pwr` ad96bcc; branches kept. (c) no Windows
process (command line / exe path) and no WSL process or cwd uses them, rename lock test passed on both; only
`port/gsl1/pcbuild.sh`, `port/pwr/seed.sh` + `pcbuild.sh` name them (rebuild: rerun those). The WSL cpu2 GEN build was not
touched. C: free (df, GiB) 177.3 -> 191.7 (+14.4). Still open: the WSL leftovers and the D: moves (after the GEN build).

### Step 2 done (2026-12-25, after the cpu2 GEN + USE builds; manager-approved)
No build running (no WSL compiler, no overlay mounted under /root); before each delete no Windows process command line and
no WSL process cwd / fd named the path.
- **Deleted in WSL** (explicit paths, not via prune_elf): `/root/cpu1-ov` (1.2 GB), `/root/gsl1-ov` (1.2 GB),
  `/root/cpu2g-ov` (1.4 GB, the GEN overlay; `cpu2-ov` = USE is not layered on it), `/root/elf_update_cpu1.elf` (0.77 GB),
  `/root/elf_update_cpu2gen.elf` (0.77 GB), `/tmp/eperf_dbg.log` (1.2 GB), `/tmp/ccd1i7rO.s` (0.23 GB), plus the empty
  mount points `src-{cpu1,gsl1,cpu2g}` / `{cpu1,gsl1,cpu2g}-switch-build` (the build scripts `mkdir -p` them). Kept:
  `cpu2-ov`, `pgo-data`, `pgo-data-cpu2`, `elf_update_cpu2.elf`, `elf_update_irxfix.elf`, comb10-ov, irxfix-ov, the comb9
  pair, een2 / pwr / stg1 overlays + ELFs. WSL ext4 used 79 -> 72 GB.
- **Deleted on C:** GoW II `port/switch/out/update_cpu2gen` (40 MB, the GEN package; session done, profile merged into
  `/root/pgo-data-cpu2`).
- **Moved to `D:\Claude Archive\GoW-Archive\gow2\`** (same relative path; one at a time: `cp -a`, md5 of every file equal,
  then the original deleted; 0 mismatches in all):
  - `port/switch/out/God of War II.nsp` (8.1 GB, 1 file, 8 599 198 936 bytes): the base NSP. `REUSE_NSP` for a control-only
    package now points there (docs/switch.md, comment in `port/switch/nsp/build_nsp.sh`; its default OUT still writes a new
    build to port/switch/out).
  - `port/vu1rec`: the 13 recordings only (`*.rec`, `*.vifr`, `par_f1.mask`; 2.4 GB). `skip.pnach` (read by
    tools/texts/run_pc.sh, tools/gs/gstex_runs.sh, port/bin_vu1/sw2/run.sh), `par_f1.info` and the small scripts stay in
    port/vu1rec. `REC=` / `D=` in tools/vu1/harness/{gpos_run,natcheck,natkind}.sh and tools/vu1/pkt/{checkall,deps,paths,
    reccheck}.sh now point at `/mnt/d/Claude Archive/GoW-Archive/gow2/port/vu1rec`; `REC_SRC` in port/pgo/con3.sh and the
    comment in port/comb10/console_hw_c10.sh likewise.
  - `port/comb4/runs` (1.7 GB, 816 files). No script reads old runs (the comb4 / comb8 / comb10 checkers read the runs
    they write themselves, on C:).
  - `port/fullcheck/bin_{c3,fix,fix3,fx,rc2,snd,comb8n}` (1.05 GB, one exe each). Readers repointed to the D: copies:
    port/comb4/{fixchk,seq2,seq3,seq4}.sh, port/hw/ctee.sh, port/fullcheck/fxverify.sh, port/ram/seq2.sh (paths quoted:
    the archive path has spaces). port/c3/seq2.sh and port/comb8/pcq.sh re-create bin_c3 / bin_comb8n on C: themselves.
- Measured after: **C: free 204 GB** (190.8 after step 1), D: free 133 -> 120 GB, WSL 115 GB free of 196 (72 used), VHDX
  allocated 100.9 -> 98.7 GB. No `wsl --shutdown` / compaction (the ~26 GB of freed-but-held VHDX blocks stay until then).

### prune_elf.sh fixed (2026-12-25, manager order)
The old `tools/switch/prune_elf.sh` (GoW II repo) kept the newest 4 `/root/elf_*.elf` of ANY line and deleted the rest:
during the cpu2 GEN build it deleted GoW1's `elf_g1base.elf` and `elf_g1pb1.elf`. Now: it deletes only names the caller
lists (`prune_elf.sh [--execute] <tag|elf_file>...`), dry run by default (prints the list, deletes nothing), refuses GoW1
ELFs (`elf_g1*`, `elf_update_g1*`, `*gow1*`), the CURRENT_DEFAULT's ELF and every name in `PROTECT`, and with no names it
only lists /root/elf_*.elf. The ~20 build scripts that call it without names therefore delete nothing any more; a line
that wants its own old ELFs gone lists them with --execute.

### GoW1 g1base / g1pb1 ELFs (deleted by the old prune_elf, not rebuilt)
- What they were: the unstripped ELFs of the GoW1 port-back test packages `update_g1pb1` (ext gow1-pb 18a8f24 = pb1.patch)
  and `update_g1base` (its A/B base, same tree without pb1.patch), docs/gow2-port-back.md "Build". Kept "for symbols":
  to turn crash / profile addresses of those two packages into function names. Neither package was ever run on the
  console, and neither is the installed GoW1 default (update_dips40s), so no crash of the installed game needs them.
- The packages are intact in GoW1 `port/switch/nsp/out/update_g1pb1` (exefs main md5 f4ceb4598721deeea95a744f61549332) and
  `update_g1base` (0cf082381a2d6eea04005746bd56530e); the A/B queued in gow2-port-back.md needs only those.
- Saved: source = `/root/src-mlang` (still present) + `port/switch/pb1.patch` (in git, = gow1-pb 18a8f24), VU1 blocks
  `/root/vu1pregen-t4` from `D:\...\wsl\gow1\root-gow1-20261121.tar.gz`; all CMake options are in `port/g1pb/build_g1pb.sh`
  and `build_base.sh` (Release, devkitA64, -j1).
- Regenerate (only if a g1pb1 / g1base run crashes and needs symbols): `wsl -u root bash port/g1pb/build_g1pb.sh g1pb1`, then
  `build_base.sh`. Heavy: a full GoW1 Switch build at -j1 (4.7 GB tree, hours), so not done now. Check: the NSO header
  of each package holds the ELF's GNU build-id as ModuleId (g1pb1 66299943b0b2c6dcf0e284244f5b2bbb28d29b5c, g1base
  17d4137ba4440ef7d70bfc0c9fd51f558977f9db); a rebuilt ELF is the same binary when its `.note.gnu.build-id` equals that
  (the exefs md5 equal too). Same toolchain + same inputs should reproduce it, not verified.

## SD leftover moved to the PC (2026-12-25, GoW II agent sw-cpu2ab, coordinator order)
`sdmc:/switch/gow/prof_fight.txt` (28629 bytes, md5 dd4849feb5614a28a63d43c198bdfc9d, console mtime 2025-01-10: the
console clock is behind) is a GoW 1 VU1 block profile of a fight (`GOW_VU1N_BLOCKPROF` output, docs/vu1-gpu.md:805;
`python -I tools/vu1_hle/krank.py` reads it). Now in this repo at `port/swvu1/prof_fight_sd.txt`; size and md5 equal
to three separate downloads (one file per connection) before the SD copy was deleted (GoW II repo
port/cpu2ab/prof_del.sh; switch/gow listed after: log_prev.txt, log.txt, env.txt, lang, play.mcd, users).
