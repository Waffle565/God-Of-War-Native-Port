# GoW II native work: what applies back to GoW1, and in what order

Read-only audit (2026-11-28). Nothing was built, run or changed in either repo; the only test was a dry-run patch apply
of a few GoW II commits onto copies of GoW1's files in a scratch folder. Sources: GoW II docs (README, status,
gpu-mesh, native-render, vu1, gs-gpu, switch, profile, pcsx2-compare, ee-native, history/status-2026-11.md up to the
gpu-spr2 handoff of 2026-11-28), GoW1 docs (status, native-render-study, performance, native-port, visual-audit) and
read-only git commands on `God Of War II/ext/PS2Recomp` (which also holds GoW1's `gow1-switch` and `gow1-usa-kl`
branches). Commit ids below are in that repo unless they say "GoW1 ext".

## 1. Short answer

- **GoW1's runtimes are already ancestors of GoW II's.** `gow1-switch` (the mirror of GoW1's WSL tree
  `/root/src-mlang`, dips40s + kx1) forked from `gow2-switch` at d0e99a9 (2026-11-09). Since then gow1-switch has one
  commit (11e5db1, ntx), and its content is in gow2-switch too as bfd503c. `gow1-usa-kl` (7d15a2a) is an ancestor of
  gow2-switch. GoW1's PC head (GoW1 ext `gow-usa-kl` 66cb66c, the PC ntx) is the only GoW1 commit that is not in it.
- **gow2-switch is 623 commits ahead**: 338 files, +139.7 k / -39.5 k lines. Of that, about 70 k is GoW II's generated
  `runner/register_functions.cpp` and about 35 k is generated deko3d shaders (`gs/gpu/dk_work`). About 37 k lines are
  hand-written runtime code: VU 22.1 k in 30 files, GS backend + deko3d 7.9 k, `include/runtime/gs` 1.7 k, lib 4.6 k,
  IOP native 27.9 k (mostly GoW II's own IRX modules). Commits by area: GS 217, VU 223, include/gs 57, IOP 107,
  recompiler 6.
- **Cherry-picking onto GoW1's tree does not scale.** A dry-run apply of the small GS / VU1 fixes onto gow1-switch's
  files: the anti-blur 545fa18 (3 / 3 hunks) and the EE pacing cc219c9 (2 / 2) apply. ZFRAME 89e0318 (3 of 8 hunks
  fail), RTNATIVEPT 1c89334, SELFMINMAX fa427c8 (4 of 5), mipmap a238fbd (2 of 2), RT compression 5b5b9ce (3 of 10),
  Z rounding 5959401 (6 of 8) and the AArch64 VU1 fix 1fa9e4c all fail. `gs_hw_backend.cpp` alone changed by 5.7 k
  lines, and the VU1 work sits in 20 layered "packet path" steps.
- **Recommendation: move GoW1 onto the GoW II runtime** (a GoW1 branch off gow2-switch, or off gow2-sh /
  gow2-spr2 once those are merged), with GoW1's game files put back. Then turn the GoW II features on one at a time,
  each behind its existing env switch, and measure each one on GoW1. gow2-switch was built to be GoW1-neutral:
  GoW II's switch.md "Why a separate tree" lists the shared-code changes, and GoW II asks for a GoW1 console regression
  (sweep + boss cards) before any merge back.

## 2. Recommended order

| # | Step | Effort | Risk | Expected benefit |
|---|---|---|---|---|
| 0 | Console / PC locks and the redacting wrapper in GoW1's console scripts (same lock files as GoW II) | S | none | No collisions with GoW II agents on the one console and the one PC (sys-ftpd takes one connection) |
| 1 | GoW1 on the gow2-switch base, new features off. Prove there is no regression (PC zones + `GOW_BENCH` signatures, console sweep + boss cards) | M-L | medium | Unlocks every item below. kx1 comes along: it is in gow1-switch, not yet console-checked on GoW1 as dips41 |
| 2 | GS exactness / display fixes on the base: anti-blur, ZFRAME, RTNATIVEPT, SELFMINMAX, Z rounding, mipmap (merge a238fbd + 527fbea first), RT compression | S each (they ride on step 1) | low | Sharper output (GoW1 uses the same DBY 1 "Soften" merge), correct glow energy, depth clears / mip levels if GoW1 uses them. GPU: compression +0.5-0.8 fps gameplay in GoW II. Needs a PCSX2 check on GoW1 |
| 3 | GS thread on the GPU: raw vertices, pulled runs, run ring, packed runs, CLUT path | S-M (game-agnostic, on by default in the base) | low-medium | GoW1's GL-thread-bound zones (ATHN06C ~38 fps, ARENA14). GoW II: GSThread -20..-29 % in fights |
| 4 | EE: register locals + direct calls (regenerate GoW1's output), EE pace steps 64 | M | medium (check mode exists) | GoW II: GameThread -1.4 ms/f. GoW1's core 1 (EE + IOP) was at 4.6-4.75 s per 5 s at 54 fps: the next limit toward 60 |
| 5 | VU1: the bit-exact native blocks (gow2-vu1b) and GoW1 recordings with `GOW_VU1N_RECORD_EXACT`; family mask 0x3F vs GoW1's 0x23 on the A57 | M | medium (could be slower) | Fixes hidden by GoW1's 2e-4 tolerance check. Possibly cheaper 6df5c750 / 93febeec / 39f38df4 runs (GoW II: 0.55x for 6df5c750) |
| 6 | VU1 packet path (`GOW_VU1PKT`, native VIF parse + typed decoders + in-place chains) on GoW1, with `GOW_VU1PKT_FALLBACK=1` and a GoW1 decline census | L | medium-high | Removes the ~75 % "emulation around the vertex math" of GoW1's VU1 thread (GoW1 native-render-study.md s.1), the limit in GoW1's VU1-bound zones |
| 7 | GPU mesh families (`GOW_GPU_MESH`, Switch mask 0x3FFF35) on GoW1 | L-XL | high | Shared code keys (section 4). GoW II fights went from ~44 to ~46-50 fps over the mesh milestones. GoW1 fights are GPU-bound, so measure the GPU time first |
| 8 | Tooling for GoW1: tee / CHECK / VCHK / KEYCHK / VSTATE / RAWCHECK, pktcheck, PCSX2 draw-level compare | comes with steps 3-7 (+M for the PCSX2 scripts) | none | The only way steps 6-7 stay exact on GoW1's own routes |

Effort: S = under one agent session, M = 1-3, L = 4-10, XL = more than 10. "Benefit" is GoW II's measured result
unless it is marked as an estimate. No GoW1 number in this file was measured for this audit.

Why this order:
- Steps 0-3 are almost free once the base exists, and they are game-agnostic (GS stage / backend / deko3d).
- Step 4 is generic recompiler work with its own oracle (`GOW_EE_NATIVE=2` check glue).
- Steps 5-7 depend on each other: the mesh families hook into the packet path's typed decoders
  (`ps2_vu1_pkt_mesh*.inl`), and the packet path's families are the bit-exact ones. They also carry the most
  GoW1-specific risk: code GoW II never saw, GPU-bound fights.

## 3. Item by item

### Runtime base
| GoW II item | Where | GoW1 today | Applicable | Notes |
|---|---|---|---|---|
| gow2-switch as a superset of gow1-switch | merge f8b7395. Per-game Switch paths 36ac2a5 (`PS2X_SWITCH_APP_DIR` / `PS2X_SWITCH_DISC_ELF`; empty = GoW1 defaults, checked identical code) | `/root/src-mlang` = gow1-switch + ntx | yes | 15d57fe removed GoW1's `runner/gow_overrides.cpp` (3 078 lines) and replaced `register_functions.cpp` with GoW II's. A GoW1 build must put back GoW1's runner files (from gow1-switch / GoW1 port/overrides-usa) and its own generated VU1 code (vu1n_generado / vu1_generado) |
| Shared-code changes that touch GoW1 | GoW II switch.md "Why a separate tree": COP0 Count on the guest clock (7735a50), SetupThread argv, native VU1 exactness, IOP override gating on GoW1's module hash (15d57fe), ioman host files, GS shuffle texel centres / 2x RT sampling (36ac2a5) | old behaviour | must be regression-checked | Each is meant to be GoW1-neutral; none was run on GoW1 |
| IOP native (989snd / SMPD / LIBSD) | gow2-iop, fa50046 / b0bc546 | GoW1 natiop2 (its origin) | GoW1 already has it | GoW II ported GoW1's code with remapped offsets. Nothing to bring back except the kx1 mixer fixes (199ee9b), which GoW1 has in kx1 |

### GS renderer: exactness and display (all in `gs_hw_backend.cpp`, PC and Switch)
| Item | GoW II commit / doc | GoW1 today | Applicable / effort / benefit |
|---|---|---|---|
| Anti-blur display (`GOW_DISPLAY_ANTIBLUR`, default 1) | 545fa18 + 24ceed4, native-render.md s.26; console default since update_sh24 | Has the PS2 merge: GoW1 native-port.md says "both circuits on, ALP 0x80, circuit 1 one line lower (DBY 1) = the menu Soften merge" | **Yes, and the patch applies cleanly to gow1-switch.** No shader change, one draw less per present. Possibly related to GoW1 visual-audit #1, the top-row edge band (unverified). The rule ignores the game's Soften setting, as PCSX2 does: decide whether to honour it |
| ZFRAME: Z-format FRAME draws become depth writes (`GOW_GS_HW_ZFRAME`) | 89e0318, pcsx2-compare.md item 1 (Rhodes hall hidden by a dropped depth clear) | `skippedPsm` drop present (6 hits in GoW1's backend, no `submitDepthWrite`) | Yes on the base. Whether GoW1 issues such clears is unknown: grep `skippedPsm` counts in a GoW1 run |
| RTNATIVEPT: GS sample point + GS integer lerps on render-target reads | 1c89334, pcsx2-compare.md item 4 (glow haze: title mad 9.6 -> 3.9) | ntx (`uNativeTexel` for upscaled sprites, GoW1 ext 66cb66c / gow1-switch 11e5db1) is the first half | Yes. The same engine glow chain (downsample -> 64x64 ping-pong -> additive) very likely runs in GoW1 (unverified). Shader change: regenerate the deko3d table |
| Self MAX / MINI = raw copy (`GOW_VU1_SELFMINMAX`) | fa427c8, vu1.md "GoW1's hand-written families" (menu brazier fires) | `g_vuHwMinMax` false by default (gow1-switch ps2_vu1_upper.cpp:36); GoW1's npart already copies raw (ps2_vu1_nat_part.inl:28), so GoW1's family path is right | Small: matters only on paths without the family (exact engine, compiled programs). Comes with the base |
| Z -> depth round-to-nearest in every path (`gsZUnit`) | 5959401, gpu-mesh.md s.20 | n/a | Needed only together with raw vertices / mesh (steps 3 / 7): it keeps the raw stages, the mesh and the CPU paths equal |
| Mipmap level choice (`GOW_GS_HW_MIP`) | a238fbd + 527fbea on gow2-cmp5, **not in gow2-switch yet** | no mipmapping (TEX1 gives only the filter) | Yes. Rare draws (Pega50 light-shaft dust in GoW II). Run GoW II's `port/cmp5/mipscan.py` on GoW1 GS dumps to see if GoW1 uses MXL > 0 |
| Two-pass batch split on forced flushes | 6ceb010 / 651d89a / cb405e4 (in gow2-switch via c013dc2), gpu-mesh.md s.25 | n/a | Mesh-path fix only (step 7) |
| Display registers / VBlank latch, edge fixes | GoW1's own (3873093, ntx) | GoW1 | Already shared |

### GS thread on the GPU (`gs-gpu.md`, game-agnostic, Switch defaults on)
| Item | GoW II | GoW1 | Notes |
|---|---|---|---|
| Raw-vertex batches `GOW_GS_HW_RAWVTX` | gow2-gpu11/14; console RAWCHECK 0 bad over 103.6 M vertices | none (0 hits) | GoW1's ATHN06C / ARENA14 are GS-GL-thread bound (GoW1 performance.md sw-dips11) |
| Pulled runs `GOW_GS_HW_PULL`, run ring `GOW_GS_HW_RING`, base-instance segments, packed runs | gow2-gpu20 / gpu25 (update_gpu25b): fight GSThread 8.7-9.1 vs 11.0-11.8 ms/f (-22 %) | none | Same |
| CLUT loads without flush | GoW1's own `GOW_GS_HW_CLUT_KEEP` (in both) | GoW1 | Shared already |
| RT compression `GOW_DK_COMPRESS` (clear-on-allocate rule) | 5b5b9ce, gpu-mesh.md s.21: gameplay 53.8 -> 54.5 fps, fights within noise | swapchain only (gs_dk.cpp:1914) | Helps GoW1's GPU-bound fights a little |
| Barrier runs (`GOW_GS_HW_SELFRUN`), deko3d queue scratch sizing, CRS (`GOW_DK_CRS`) | gpu18 / gpu-dk, native-render.md s.28 | none | Needed for exactness / the mesh stages on deko3d |
| GS worker frame gap: `GOW_EE_PACE_STEPS` 64 | cc219c9 (+ later default 64), gpu-mesh.md s.17: lead sleeps 1.27 -> 0.5 ms/f | none (EeScheduler) | **Applies cleanly to gow1-switch.** Generic. GoW1 open item kx2 (KIexster's early FINISH): GoW II's s.17 explains why an earlier FINISH alone does not help (the flip syncs with the stage anyway) |
| In-place / streamed VIF1 chains `GOW_CHAIN_INPLACE`, `GOW_CHAIN_INPLACE_STREAM` | gow2-ee3, ee-native.md; d85fdab | copy of every chain (memmove ~1.4 ms/f in GoW II) | Needs the GS worker without a VU1 thread (ee-native.md). GoW1's thread layout must match: check |

### EE / recompiler
| Item | GoW II | GoW1 | Notes |
|---|---|---|---|
| Register locals (`register_locals = true`, dirty-only write-back, `register_locals_gpr_only`) | 82f0b6b / 4e5d48b / 8ce8845 / d06b48f, ee-native.md: GameThread -1.17..-1.41 ms/f, 473 k checked calls 0 mismatches | none | Generic recompiler work: regenerate port/output-usa, then check-glue for the hottest 60 and drop the functions that lose (GoW II skipped 7 that lost) |
| Direct calls (`direct_calls = true`) | aa3bed7: dispatch 1.21 -> 1.00 ms/f | none | Same. The override bit set must cover GoW1's replaceFunction slots |
| Hand-written hot EE functions, `GOW_EE_NATIVE=2` check mode | ee-native.md | GoW1 has its own native layers (native-port.md) | The method and the check mode apply. The functions are game code: GoW1 needs its own profile |

### VU1 (CPU)
| Item | GoW II | GoW1 | Notes |
|---|---|---|---|
| Native blocks bit-exact (fixes 1-4: MAX / MINI denormals, MADD / MSUB underflow + cancellation via `maddc` / `maddExact`, ADD / SUB / MUL MAC flags via `fcar`) | gow2-vu1b 74ec166, vu1.md "Exactness check" | tolerance check `GOW_VU1N_VERIFY` 2e-4. vu1.md: "all pre-existing in GoW1's backend and hidden there by the tolerance check" | Yes: same generator (`vu1n_gen.py`) and backend. Cost: extra tests per FMAC. Measure GoW1's VU1 thread before / after |
| AArch64: exact paths in `double` instead of the software quad `long double`; `FastOps::maddOne`; Switch family mask 0x3F | 1fa9e4c, vu1.md "Families on the Switch" | GoW1 Switch mask 0x23: GoW1's bench found 6df5c750 / 93febeec / 39f38df4 slower than the blocks on the A57 (natvu1, 80bc8a2) | GoW1's blocks do not have gow2-vu1b's exact paths, so the quad cost may not exist there. maddOne (skin28 w-lane cancellations) does apply. Re-measure 0x23 vs 0x3F on the base |
| Bit-exact recording + replay (`GOW_VU1N_RECORD_EXACT`, `GOW_VU1N_REPLAY_FAMS`, `_LIVEIN`, aarch64 harness `tools/vu1/harness`) | vu1.md | GoW1 has 40 natcheck recordings and tools/vu1_harness (the harness's origin) | Make GoW1 recordings with `_EXACT=1` on the base; they are the oracle for steps 5-7 |
| kCullClip deferred range checks | GoW1 sw-dips17 patch, taken into GoW II c74f51b | GoW1 (harness-checked; GoW1 performance.md sw-kcc) | Already shared |
| CULLSKIP / STRIPSKIP (interval proofs skip clip passes) | gpu-sh17 77d0157..b0e2ef9, default 1 | none | PC -8..-14 % per call, console no measurable gain. Comes with the packet path |
| Packet path `GOW_VU1PKT`: native VIF1 parse into the carried state, typed decoders for kinds 2 / 3 / 11 / 12 + clip path, every other run through `runFamily` | vu1.md "Native packet path 1-20", "Optimization 1-10" | per-MSCAL families + native blocks on the VIF interpreter (native-render-study.md) | See section 4. **A declined run is skipped by default** (`[vu1pkt] run declined`); `GOW_VU1PKT_FALLBACK=1` sends it to the old path. GoW1 must run with the fallback until a census shows 0 declines on all 108 sweep zones |
| Second run executor on core 3, two VU1 workers, SoA kernels, set-up memo | vu1.md / gpu-mesh.md s.23 | GoW1's `GOW_VU1_SPLIT` (off) | Measured no gain in GoW II: do not port |

### GPU mesh path (`gpu-mesh.md`, `native-render.md`)
| Item | GoW II | Applicable to GoW1 |
|---|---|---|
| Framework: static vertex pools keyed by raw input (AES-round keys, key table across segments, expired-key rehome), per-frame slot constants in a CPU-written storage ring, one mesh command per kick, per-family vertex stages, `meshToCpu` fallback | gpu-mesh.md s.12-16, s.24; native-render.md s.3-14 | Game-agnostic in code. It depends on the mesh data being static REF blocks (GoW II: 99.9 % of vertex-stream bytes, gpu-mesh.md s.6). The same engine makes this likely for GoW1 (unverified: run the phase-0 census on GoW1) |
| Families (bit = family number; Switch default mask 0x3FFF35): 0 Skin (kind 5, 39f38df4); 8 unlit (kind 2, 3d0d1206); 9 / 10 UnlitAb / PosAb (kinds 15 / 16); 11 wind (kinds 13 / 14); 12 kind 2's position / Q; 13 strip-clip kind 6 (Skin28 6df5c750 + unlit11); 14 kind 33 (loopAd23); 15 kind 7 (b66a3e7a, texDivLoop); 16 particles (kind 255, a34398dc = GoW1's npart); 17 F46 (0f4641dd); 18 3ee4 (3ee45362, GoW II only); 19 kind 18 (Lit model); 20 loop 66bf (66bfcb8d); 21 loop 541e (541e797b); Lit (93febeec), Skin28 and kind 28 sit in families 2 / 4 / 5 (exact bit per family not traced, see gs_mesh.h) | native-render.md s.11-26, gs_mesh_kinds.h | Mostly the same code: see section 4 |
| Tee / checks (`GOW_GPU_MESH_TEE`, `_CHECK`, `_KEYCHK`, `_VSTATE`, `_VCHK=1/3/4`, `SETCHK`, RAWCPU, menucheck) | port/cmp/checks.sh, port/sh18/checks.sh | Must run on GoW1 routes (its fight bench, menu, Olympus, Hydra). GoW II's menu bug (item 3) showed that checks on fight routes alone miss faults |

### Tooling (GoW II `port/hw/`, `docs/switch.md` "Privacy" / "Console lock")
| Tool | What | GoW1 today | Effort |
|---|---|---|---|
| `console_lock.sh` (`lock_take` / `lock_release`, atomic noclobber create of `port/switch/console.lock` in the GoW II repo) | one console session at a time | **none**: GoW1's switch_bench / sweep / default scripts take no lock, so they can collide with a GoW II run | S. GoW1 scripts should take *the same* lock file |
| `pc_lock.sh` (`port/hw/pc_run.lock`, also checks that no ps2EntryRunner.exe is running, removes stale locks) | one game instance per PC | none | S, same lock file |
| `redact_run.py` | runs switch_ftp / mtp / bot / ftp_tree with stdout / stderr redacted (console IP, FTP login) | GoW1 tools print errors such as `FTP <host>:<port> failed` | S |
| `ftp_tree.py` | gettree / rmtree / tree over FTP (imports GoW1's tools/switch_ftp.py) | switch_ftp.py only | S (copy it) |
| `console_hw.sh` (phases, `ACCEPT` lines, md5 read-back, default restore, `BURST_AT`) | console runs | GoW1 `switch_default.sh` / `switch_sweep.py` / `switch_bench.sh` cover the same ground | Take ideas only |
| PCSX2 compare (`port/pcsx2cmp/compare.py`, `port/cmp/` seqcmp.py, gsdump.py, gsreplay.py, `GOW_GS_HW_TRACETBP`, `GOW_GS_HW_RTDUMPFBP`, card start-position edits) | draw-level diff against PCSX2 GS dumps | GoW1 visual-audit.md (screenshots only), tools/gsdump_*.py | M. This is how GoW II found ZFRAME / glow / mipmap; GoW1's own visual-audit items are still open |
| `prune_elf.sh`, ramguard / `build_bg.sh` (nice 19, stop the build while free RAM < 4 GB) | disk / RAM hygiene while the user uses the PC | partly (GoW1 storage.md) | S |

## 4. VU1 programs: how much of GoW II's per-kind work fits GoW1

- **Same main program.** GoW II vu1.md "Captures": GoW1's fixed-code version `405870c1` is in 880 of GoW II's 989 images,
  and GoW1's `a20bd049` in 6 more. GoW II adds `a34398dc`, which is GoW1's particle program `npart` with six words
  changed (vu1.md "Native VU1 2"), and the movie program `d501c4d9`. 99 of GoW II's 247 module contents are
  byte-identical to GoW1's; 84 % of the (pc, pair) words occur in GoW1. GoW1 has 322 distinct module contents across
  its captures.
- **Shared code keys** (in both docs): 3d0d1206, 7ab32108 (unlit), 93febeec (lit), 39f38df4 (skin), 6df5c750 (skin28),
  9ffe612e (kind 12, colDiv), b66a3e7a (kind 7), c79fec55 (kind 10), 0f4641dd (F46), fb1e98cc, and the loops 66bf / 541e.
  GoW1's hand-written families are the base of all of GoW II's; GoW II's `nmisc::kEntries` extends GoW1's list
  (ad23e1a7, 3ee45362 / 5d7679c3 are GoW II only).
- **GoW1-heavy code that GoW II has no GPU family for**: the "kind21" bucket of GoW1's VU1-bound zones. Examples:
  PAND02B's f38d6d26 (`loopF38d`, 1 630 ms per 5 s, the top family there), fbde7722 (`loopFbde`), and 2565a5fa,
  85b9642a, 7137d413, 0d759bbc, 8449e8a0, df8474b4, 67347f0d (GoW1 performance.md sw-dips11). On the packet path these
  run through `runFamily` (CPU, GoW1's own code). On the mesh path they stay CPU batches until families are added.
- **GoW1's VU1-bound zones** (dips32 sweep: OLYMP02, ATHN01D, PAND02B, ATHN06B, ATHN03D, ATRET01B, ATHN04C) are led by
  93febeec / 39f38df4 / 7ab32108 / 3d0d1206 / the particle program. Those are all GoW II mesh families (Lit, Skin,
  unlit, 16), so steps 6-7 aim at the right code.
- **Caution, GPU**: GoW1's fights were GPU-bound (performance.md sw-dips7..10; "the GPU never waits" only in the
  VU1-bound zones). GoW II's design estimate adds ~1 ms/f of GPU for the mesh stages (gpu-mesh.md s.1: 15.2 -> ~16).
  On GoW1, measure `GOW_DK_GPU_TIME` per fight before turning on families; turn on families per zone class, not all at
  once.

## 5. How to verify each step on GoW1 (what exists)
- Base (step 1): GoW1's `GOW_BENCH` deterministic fight bench (signatures + `GOW_BENCH_SHOT`), PC zones
  (tools/zones.py), the console sweep (tools/switch_sweep.py, 108 zones) and the boss cards; ACCEPT-style log lines for
  GoW1's own natives (card, IOP) as GoW II's coordinator rule does for its overrides.
- GS (steps 2-3): `GOW_GS_HW_RAWCHECK=4` on the console; PCSX2 draw-level compare on the zones in visual-audit.md.
- EE (step 4): `GOW_EE_NATIVE=2` check glue, 0 mismatches.
- VU1 (steps 5-7): new GoW1 recordings with `GOW_VU1N_RECORD_EXACT=1`, `GOW_VU1N_REPLAY_FAMS=3f` on x86 + aarch64, pktcheck
  / reccheck with 0 declines, then the mesh checks + tee on GoW1's fight bench and menu.

## 6. Unverified / to check first
- Whether GoW1 issues Z-format FRAME clears, mipmapped draws (MXL > 0) or the same glow chain: answer with GS dumps of
  a few zones before claiming visual gains.
- Whether GoW1's thread layout allows in-place VIF1 chains (GoW II: "with the GS worker and no VU1 thread").
- The exact family bit of Lit / Skin28 / kind 28 (2 / 4 / 5): not traced here.
- Whether the gow2-vu1b exact paths make GoW1's native blocks slower on the A57.
- GoW1-only module contents (322 vs 247; about 220 not in GoW II) and how many of their runs the packet path would
  decline.

## 7. Ported (2026-12-23, agent gow1-pb): runtime RAM fixes + IRX census
Branches in the ext repo that holds gow1-switch (`God Of War II/ext/PS2Recomp`), worktree
`ext/PS2Recomp-g1pb` (GoW1 repo, git-ignored). All off gow1-switch 11e5db1 (= `/root/src-mlang`: the seven touched files
were checked md5-identical). Full diff for the WSL tree: `port/switch/pb1.patch` (gow1-switch..gow1-pb).

| Branch / commit | GoW II source | What | GoW1 adaptation |
|---|---|---|---|
| `gow1-pools` 6b07b93 | c9f467b (RHOD50 / Zeus hang) | RPC packet / dummy RPC server / TLS / boot-mode pools from 0x01F00000-0x01F31000 to the EE kernel area 0x30000-0x61000; `[rpc-fallback]` (first 8 unhandled-call copies) and `GOW_EEW_WATCH=<lo>:<hi>` diagnostics | Same defect in GoW1: its game heap is 0x35E3A8-0x1FF7FF8 (game-internals.md), so the pools were heap. The old PAL tree's `GuestReservedLayout` (runtime-changes.md) had fixed this, the USA / Switch tree had lost it. Code unchanged from c9f467b, GoW1 comment added |
| `gow1-ram` 7feaeaa | 0c0c031 + 318391f (gow2-ram) | Interrupt / callback (EE invocation) stacks from below the main stack to the kernel arenas 0x14000-0x30000 + 0x62000-0x74000 (16 KB each, 7 + 4); `[rt-mem]` map at the first check, canary in each stack's lowest 64 bytes checked every 16 vsyncs (`GOW_RTMEM_CHECK=0` skips), non-empty range reported and skipped, arenas exhausted = explicit error | GoW1's stacks grew down from 0x1FF8000 into its heap. Same ranges as GoW II (keeps the later move to the GoW II runtime a no-op). ps2xTest's callback-stack check now expects the kernel area (GoW II left it stale) |
| `gow1-irxcensus` ea14392 | dd78ee5's fail-soft (`irxReachedAt`) + the fullcheck IRXCODE judge | `GOW_IRX_CENSUS=1` (also on with `PS2X_IOP_NATIVE_STATS=1`): `[irx-census] new entry <module>+<off> jal=<0/1> from <caller>`, `new import <module>+<function> <lib>:<ordinal>`, `new interpreted <where> from <caller>` once per key, `[irx-census] table` (cumulative, top 400) every 60 s | **The fail-soft itself does not apply to GoW1 yet.** GoW1's IOP runs 989snd / SMPD / dbcman / ds2u_d / sio2 / mc2_d as IRX code compiled ahead of time (`ps2xIOP/src/native/iopn_*.cpp`), native C++ only for LIBSD, mc2_d page I/O and sio2 (`iop_native_overrides.cpp`), and the interpreter for anything without a compiled form. There is no `PS2X_IOP_NO_IRX` build, so reaching IRX code never stops a call (GoW II's hang); it just runs. GoW1 gets the fail-soft with the GoW II runtime. The census is the GoW1 equivalent of the IRXCODE judge: the list of IRX functions still to transcribe |
| `gow1-pb` 18a8f24 | - | merge of the three (the Switch test package) | - |

### GoW1's own kernel-area use (static scan of SCUS_973.99, capstone)
- The SDK init copies kernel patches with the `Copy` syscall (0x5A; the runtime's `Copy` memcpys into RAM):
  0x2A4B88 -> 0x80074000 (0x7A8 bytes, call 0x299610), 0x2A5350 -> 0x80076000 (0x740, 0x2997a0),
  0x2A5A90 -> 0x00082000 (0x28, 0x2997b8), 0x2A5B20 -> 0x80075000 (0x330, 0x29a9b0; the same blob as GoW II's 0x75000
  patch). The three callers 0x2995c8 / 0x299748 / 0x29a970 are each called once from 0x2994xx (SDK init).
  So GoW1 writes 0x74000-0x747A8, 0x75000-0x75330, 0x76000-0x76740 and 0x82000-0x82028.
- No game store uses `$zero` as base, and no `lui 0x8000-0x8007` is followed by a store through that register
  (the 166 such `lui`s are sign-bit masks).
- Runtime-owned: probe words 0x2F0 / 0x2F8, syscall table mirror 0x11D80-0x12180 (SetSyscall, syscall 0x74), pools
  0x30000-0x61000, stacks 0x14000-0x30000 + 0x62000-0x74000, private heap 0xA0000-0xFF000 (gow_overrides.cpp).
  Free of GoW1's writes; the second arena ends where GoW1's first patch begins (a stack writes only below its top).
- **Unverified at run time**: no GoW1 RAM dump was taken (PC runs paused). The PC check below confirms it.

### Build (WSL, -j1)
- Tree `/root/src-g1pb` = `/root/src-mlang` + pb1.patch, build `/root/gow-switch-g1pb`, script `port/g1pb/build_g1pb.sh <tag>`.
- VU1 blocks: `/root/vu1pregen-t4`, extracted from `D:\Claude Archive\GoW-Archive\wsl\gow1\root-gow1-20261121.tar.gz`.
  No GoW1 pregen set was left in WSL, and the dips40s build folder is gone. t4 is the default generator since k10e, and
  the nv1 / nv2 / k11d console builds used it. Which set the dips40s build used is **not recorded**; the archived
  natvu1 worktree has t2. So compare fps against dips40s in paired runs, not against old numbers.
- Result: built clean (0 errors; the 24 warnings are old ones, none in the touched files).
  - **`update_g1pb1`**: ext gow1-pb 18a8f24 = pb1.patch, exefs `main` md5 f4ceb459, ELF `/root/elf_g1pb1.elf`.
  - **`update_g1base`**: the A/B base, the same tree and blocks without pb1.patch (dips40s + kx1 + ntx), md5 0cf08238,
    ELF `/root/elf_g1base.elf`, script `port/g1pb/build_base.sh`.
  - Both packages are in `port/switch/nsp/out/` (git-ignored). Neither was run.
  - Build copies removed after the build (`/root/src-g1pb`, `/root/gow-switch-g1pb` 4.7 GB, `/root/vu1pregen-t4`).
    The two ELFs stay for symbols.
- Added after the package: gow1-ram 66f983a, `GOW_RTMEM_SCAN=<n>[,<n>...]`. At those guard checks (one per 16 vsyncs) it
  logs the non-zero 4 KB pages of 0x0-0x100000 as runs, so GoW1's real kernel-area use can be checked without a RAM
  dump tool. gow1-pb 15decde, `port/switch/pb2.patch`. It is in the PC build below, not in update_g1pb1.

### Queued checks (not run: PC game runs paused, console booked by GoW II)
**PC** (one run at a time, minimized, GoW II's lock `God Of War II/port/hw/pc_lock.sh`; GoW1 has none):
1. Build a PC exe of gow1-pb. Copy the generated inputs from WSL into the worktree (they are git-ignored), then configure
   and build:
   `wsl -u root -e sh -c "cd /root/src-mlang && tar cf - ps2xRuntime/src/runner ps2xIOP/src/native ps2xRuntime/src/lib/gs/gpu/gs_dk_shaders_gen.cpp" | tar xf - -C ext/PS2Recomp-g1pb --skip-old-files`
   Then `git -C ext/PS2Recomp-g1pb status --short` must show no tracked change.
   Configure with the options of `ext/PS2Recomp-kl/out/build-pc/CMakeCache.txt` (logs OFF, `PS2X_VU1_MICROCODE_DIR`,
   `PS2X_VU1_GENERATOR_SOURCE`; docs/build-and-run.md "New PC build folder"):
   `cmake -S ext/PS2Recomp-g1pb -B ext/PS2Recomp-g1pb/out/build-pc -G "Visual Studio 18 2026" -A x64 ...` and
   `cmake --build ext/PS2Recomp-g1pb/out/build-pc --config RelWithDebInfo --target ps2EntryRunner -- /m:1`.
2. From `disc-usa/`, with `GOW_AUDIO_OUT=0 GOW_PC_NOPAD=1 GOW_IRX_CENSUS=1 GOW_RTMEM_SCAN=40,225,900`, run
   `ext/PS2Recomp-g1pb/out/build-pc/ps2xRuntime/RelWithDebInfo/ps2EntryRunner.exe <abs>/disc-usa/SCUS_973.99`:
   - title, menu, Load of the Olympus save, ~2 min of gameplay;
   - then `python -I tools/zones.py --secs 200` pointed at this exe, or the same runs by hand.
3. Judge each run:
   - the `[rt-mem]` map is printed;
   - `[rt-mem] invocation stack n: 0x2c000-...` (kernel area);
   - there is no `[rt-mem] ERROR`;
   - the `[rt-mem] scan` runs lie only in 0x00000-0x01000, 0x11000-0x13000, the stacks, 0x30000-0x61000,
     0x74000-0x77000, 0x82000-0x83000 and 0xA0000-0xFF000. **Anything else is a GoW1 write: move the ranges before
     shipping**;
   - no `[rpc-fallback]` that the base does not have;
   - save / load and the movies behave as on gow-usa-kl;
   - the `[irx-census] table` gives the IRX function list (section 7, "Open").

**Console** (handheld; take the console lock; restore the default after: `tools/switch_default.sh`):
1. `python -I tools/switch_sweep.py --levels --only ATHN01D,PAND02B,ATHN06C,ATRET01B --package update_g1pb1`, the same
   with `--package update_g1base`, interleaved, 2-3 rounds. Judge the fps of g1pb1 against g1base, not against dips40s
   (the VU1 blocks may differ).
2. Boss items (`--boss --only <Hydra, Ares...>`) and the movies (`--movies --only SEMO01`) with update_g1pb1.
3. Title boot + Load from the main menu (the GoW II hang class: the game state must leave "Loading").
4. In every log: the `[rt-mem]` map and stacks at 0x2c000.., no `[rt-mem] ERROR`.
5. One census run, `--env GOW_IRX_CENSUS=1` (log cost only), to get the console's IRX entry list.
6. If g1pb1 is no worse than g1base: make it the default (`tools/switch/default_env.txt` unchanged), with update_dips40s
   as the rollback.

### PC check (gow2-pcq3, 2026-12-23): PASS
- **Build**: `port/g1pb/pcbuild.sh` BUILD_OK after two PC-only ext commits on gow1-pb: bed2c7a (`ps2_vu1_nat_part.inl`
  `lane<C>`: `_MSC_VER` fallback `_mm_cvtss_f32(_mm_shuffle_ps(x, x, _MM_SHUFFLE(C, C, C, C)))` as GoW II; the GCC side
  is the old GNU vector subscript) and 2d6a154 (`GOW_WINDOW_BACKGROUND=1` on the PC runner, as GoW II: window hidden +
  unfocused, then SW_SHOWMINNOACTIVE; GoW1's trees had no such option, so a run started from bash took the focus).
  Exe md5 fb7f4891 (port/g1pb/bin, git-ignored).
- **Run**: `port/g1pb/pcdiag.sh bin diag2 340` (zones.py slot 1's env + pad script by hand, Load of the first save of
  ref/saves/Mcd002.ps2, walks, captures at fixed seconds; `GOW_IRX_CENSUS=1 GOW_RTMEM_SCAN=40,225,900`, silent, under
  GoW II's PC lock). Gameplay start 95.6 s (diag1: 96.6 s), Kratos in a torch-lit hall, drawn correctly.
  - `[rt-mem]` map printed; invocation stacks 1 / 2 at 0x2c000-0x30000 / 0x28000-0x2c000 (kernel area); **no
    `[rt-mem] ERROR`**; no `[rpc-fallback]`.
  - scans 40 / 225 / 900 (~11 s / 1 min / 4 min) identical: 7 pages 00000-01000, 12000-13000, 28000-29000, 2c000-2d000,
    40000-41000, 75000-76000, a0000-a1000: **all inside the listed ranges** (syscall mirror, the two stacks, pools,
    0x74000-0x77000, private heap): no GoW1 write in the moved ranges.
- **IRX census** (5 tables, the last `keys=495` at ~5 min; lists `port/g1pb/census_g1pb.txt` = the last table, top 400
  by count, and `census_g1pb_new.txt` = every new key in first-seen order). New keys by module (entry / import):
  989nomid 62 / 193, smpd_iop 17 / 128, dbcman 12 / 19, sio2d 10 / 9, mc2_d 2 / 19, sio2man 2 / 12, libsd 2 / 3,
  ds2u_d 1 / 4; no interpreted entries. As expected: every 989snd / SMPD path still runs IRX code (top: 989nomid+0x13258
  libsd:10 880 k calls, intrman:17/18 294 k each; 989nomid+0x108d0 libsd:6 207 k; smpd_iop+0xcc sysclib:29 186 k;
  dbcman+0xa4 intrman / thsemap / sifman 167 k, entry dbcman+0x2f4 167 k from the host, dbcman+0x428 165 k from
  mc2_d+0x1e2c). Most-used imports overall: intrman:17 / 18 (49 sites each), thsemap:6 / 8 / 4, libsd:5, thbase.
- Not checked on the PC: save / load and movies against gow-usa-kl. `tools/zones.py` slot 1 did not reach gameplay in
  200 s on this exe **and on the base exe ext/PS2Recomp-kl build-pc (Nov 9)** (port/g1pb/pcrun.sh / pcrun_kl.sh,
  `never reached gameplay`, kl at game speed 0.50 with two other PC runs going): a harness / load issue of that tool
  on a busy PC, not gow1-pb (the same script by hand reached gameplay twice).

### Open
- **IRX census list: produced on the PC (above, gow2-pcq3)**. By construction it will show every
  989snd / SMPD path, because GoW1 transcribed none of them to native C++ (only LIBSD / mc2_d / sio2). GoW II's native
  989snd / SMPD (iop-native.md, iop_native_snd989*.cpp, iop_native_smpd.cpp) is the source for those transcriptions once
  GoW1 is on the GoW II runtime: GoW II ported GoW1's natiop2 with remapped offsets.
- The fail-soft (GoW II dd78ee5) arrives with the GoW II runtime. Before turning on `PS2X_IOP_IRX=OFF` for GoW1, the
  census must show zero IRX entries in 989snd / SMPD.
