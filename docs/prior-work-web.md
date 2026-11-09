# Prior work: ps2-web-recomp (snuri00) checked against the God of War runtime

Source review of 2026-11-09, snuri00/ps2-web-recomp at 76554ba (the same commit as the GoW II review in
`God Of War II/docs/prior-work.md`). The project is MIT-licensed. It was cloned into a scratch folder and read only:
none of its scripts were run, no files were copied, and the clone was deleted afterwards. Its GitHub issues and PRs
(44 in total) were also read.

## Does it know God of War 1?
No. SCUS-97399, "God of War" without "II", and any GoW1 address appear nowhere in the code, the commit messages or the
issues. The runtime has no game-specific code at all. The only game it names is God of War II, and only in comments
and the README. Every fix it made is generic, so this review compares each generic fix with our runtime.

## Fixes compared with ours
Ranked by likely value for GoW1. "Ours" names the file in ext/PS2Recomp unless stated otherwise.

| # | Their fix (commit) | Our state | Value |
|---|---|---|---|
| 1 | **The branch VI delay applies only to conditional branches; JR and JALR read the current VI value** (18ad888, with a unit test). PCSX2 does the same: `_vuJR` in our `vu_pcsx2/VUops.cpp` reads the VI directly, and `mVUanalyzeJump` (`ref/pcsx2-src/pcsx2/x86/microVU_Analyze.inl:662`) has no `analyzeBranchVI`. | **Correction (2026-11-09): already the same in every tree we build.** This row was checked against the old PAL tree `ext/PS2Recomp` (branch gow-pal-port, upstream code), not the runtime we use: gow-usa-kl, gow1-switch / `/root/src-mlang`, and GoW II's gow2 / gow2-switch read the current VI in JR/JALR since KIexster's `ps2recomp-vu-jump.patch` (ext ce69fd7), with the flipped tests (`ps2xTest/src/ps2_vu1_tests.cpp` "JR reads the current VI target after IADDIU", "JALR reads ..."). Nothing to change. The original note, for the PAL tree: `ps2_vu1_lower.cpp` JR/JALR (0x24/0x25) use `readBranchVi`, so a JR right after an IADDIU/IADD/MTIR jumps to the old value. Upstream test `ps2xTest/src/ps2_vu1_tests.cpp:1056` asserts that behaviour. Our native generator (`tools/vu1/vu1n_gen.py`, op 0x24/0x25) already reads the current value. GoW1's microcode has the pattern: a scan of the 3400 dumps in `port/vu1_micro` finds 109 distinct sites, e.g. `IADDIU vi14,vi0,0x1C ; JALR vi15,vi14` in ~3000 programs, and `IADDIU vi1,vi0,2 ; JR vi1` at 0x1BA0. | Medium-low. Gameplay runs fully native (no interpreted blocks per `GOW_VU1N_DIAG`), so only fallback, undumped programs and exact-mode reference runs are affected; it is masked whenever the register already held the same value. A small fix: read `m_state.vi` in JR/JALR and flip the upstream test. Verify with `GOW_VU1_NATIVE_OFF=1` A/B. |
| 2 | **Upscaled sprites sample the native texel** when the texel step equals the pixel step and the format is direct (CT32/24/16, Z formats), even when bilinear is on (98d3626, `gs.wgsl`). Also: sprite coverage is decided at native pixel positions (2ac268e). | Not done. We clamp sprite UVs to the covered texel range (`aUVClamp`, fmv.md "Picture size and edges"), which does not stop blending with a texel inside that range. | **Done 2026-11-09** (`uNativeTexel` / `coverNative`, credits.md): the movie's last row went from 0.50 to 1.00 of the row above (fmv.md). Original assessment: low-medium, cosmetic. A likely cause of the **intro movie's darker last row**. The movie sprite is UV 0.5..480.5 over 480 lines, bilinear. At native resolution the GS samples each texel centre exactly. At an upscaled resolution, the lower sub-row of line 447 blends 50 % with the stream's black line 448. The present cuts the display at line 448, so the result shows as the last visible row. This is reasoning only, not measured. |
| 3 | The display shows one read circuit (`gs.cpp` ~1084: circuit 2 if enabled, else 1); there is no merge. Its crop follows DY and the video mode (fe11596, a75fcdd). | We merge both circuits as the hardware does. Circuit 1 sits one line lower, so row 0 blends with black (status.md "Top row"). | Low. This is a possible way to fix the **top row 0** (use one circuit, or copy row 1 into row 0), but it drops the game's two-circuit flicker blend. Cosmetic only. |
| 4 | EE->IOP SIF DMA moves whole quadwords (857356a). A size that is not a multiple of 16 also carries the rest of the last quadword. EzMIDI kept a ready flag in that tail. | Exact size in `Kernel/Stubs/SIF.cpp` `sceSifSetDma`. | Low. Our sound works, and no GoW1 case is known. Only worth a one-off trace of sizes with `size % 16 != 0`. |
| 5 | VIF reset keeps ROW and COL (4a6de44). | `ps2_memory.cpp` VIF1_FBRST RST memsets all of `vif1_regs`. | Low. Not checked whether GoW1 ever resets VIF1; the native render path does not use the VIF registers. |
| 6 | Clip flags are visible 4 cycles after CLIP, stalls counted (701d64b). FSSET applies after the upper instruction of its pair (b7371e8). FMOR/FSOR OR instead of an all-ones test (6ac2d11). An FMAC that targets VF00 still sets flags (430f3f0). | Present: stall-aware `m_cycle` flag pipeline; `queueFsset` (the paired upper does not write status); FSOR/FMOR in `ps2_vu1_lower.cpp` are ORs; no VF00 flag skip. The native blocks follow the same model (vu1-native-flags.md). | None. |
| 7 | VU0 macro arithmetic sets MAC/status (19de8d6); TOP/ITOP per unit (32dd7da); VU0 microprograms. | Not needed. The GoW1 generated code never reads `vu0_status`, `vu0_mac_flags` or `vu0_clip_flags` and has no VCALLMS (grep of port/output: 0 files). | None. |
| 8 | IPU fixes (daea929: tag ID on chain resume, an empty FIFO when starved) and SPU2 fixes (fe2a4ef, f3a550b, 02c30f3 ENDX, 8cb3a92 stopped IOP DMA, 59fa9ab voice IRQ). | Not applicable. Movies use native libmpeg2 without IPU registers (fmv.md), and sound is native at the LIBSD boundary (sound.md). | None. |
| 9 | NTSC HBLANK rate (9913c70); SetVSyncFlag writes once (8df8669); PATH3 held while MSKPATH3 masks (e615191); GS FINISH re-raised after acknowledgement (75ccb0b); SIF RPC send data copied per call (59c1342). | Present: the 15734 Hz timer clock is in `ps2_memory.cpp`; `EeScheduler.cpp` clears the flag address after one write; `ps2_vif1_interpreter.cpp` and `flushMaskedPath3Packets` handle MSKPATH3; kx1 `gs-irq-pendiente` re-queues FINISH; our RPCs run synchronously on the EE thread (iop-thread.md). | None. |
| 10 | Speed: AOT VU1, identical-microcode skip, per-format VIF unpack, GS upload batching and cache, vectorised ITOF/FTOI. | We already have equivalents or go further (performance.md, vu1-hle.md, NEON `itofv`/`ftoiv`, the specialised UNPACK loop). Their GoW II figure (60 fps) is for x86 and WebGPU, not for a Switch-class CPU. | None for boss fps. |

## The open GoW1 issues
- **Switch crash, JALR to 0 at 0x1D6D44** (game-internals.md "Node pool"): nothing in the project matches. Its only
  memory-corruption fixes are the delay slot at a unit boundary (our recompiler emits per function), a kernel
  writing stale stack locals each vblank (we write once), and stopped DMAs that complete later (IOP to SPU2; we have
  native sound). None fits a corrupted 0x24-byte node free list after a slow load.
- **Movie dark row**: fixed by row 2 (measured: the upscaled bilinear blend with stream line 448; fmv.md).
- **Top row 0**: see row 3. Their single-circuit display is the only alternative to our merge.
- **Fog**: our "bugged fog" was the deko3d descriptor ring (fixed, switch-deko3d.md). Their self-sampling copy
  (2b05e39) solves a different problem (parallel tiles in compute rasterisation).
- **Boss-fight fps**: nothing new (row 10). Their speed ideas are already in our port.

## Useful but not taken
- `scripts/test_vu_codegen.py` in their repo has small VU flag, branch and clip-timing cases, including the GoW II
  FCGET pattern and the JR/JALR case. These are good templates for `ps2xTest` cases if row 1 is fixed.
