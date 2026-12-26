# Frozen source audit, GoW 1 (what the installed Switch default really contains)

Audit by agent frozen-audit, 2026-12-26, PC / WSL only (no console, no build; local package copies only). The GoW II
side (its Switch build takes the runner from a frozen snapshot, so the GOW_WARP test hook never reached the console) is
in `God Of War II/docs/frozen-source-audit.md`. This file answers the same question for GoW 1.

## Is there a frozen copy? Yes: the whole Switch source tree
- The GoW 1 Switch build (`tools/vu1_nat/dips_sb.sh <tag>`: ninja in `/root/gow-switch-mlang`, then
  `port/switch/nsp/make_update_to.sh`) compiles **`/root/src-mlang`**, a plain WSL tree (made 2026-10-24, **not a git
  repository**): runtime, IOP, recompiler, runner (gow_overrides.cpp, generated code) all in one copy, changed in
  place by the `port/switch/*.patch` files. No git branch or port/ folder is read at build time.
- Git mirrors made later (ext repo of GoW II, branch `gow1-switch`): e91084c = the tree on 2026-11-08 (before kx1),
  d0e99a9 = after kx1, 11e5db1 = + ntx. The tree today = dips40s + kx1 + ntx, so **the exact dips40s source exists
  only as "src-mlang before kx1"** (e91084c is the closest git record). The dips40s build folder and its VU1 pregen
  set are gone (docs/gow2-port-back.md section 7).
- The PC oracle (ext `gow-usa-kl` 66cb66c) differs from the Switch tree only by the PC ntx (docs/gow2-port-back.md
  section 1). There is no GoW 1 PC full check, so nothing was validated on code the console lacks in that sense.
- The repo copy `port/overrides-usa/gow_overrides.cpp` (bf28691, 2026-11-02) is ahead of the Switch tree's
  `runner/gow_overrides.cpp` by test options only (CR/LF-normalised diff, 175 vs 11 lines): GOW_TELEPORT (476e174 /
  946fabc), GOW_PAD_LIVE (15aa273), boss items (26d0cb4), GOW_GOD_MODE at the right offsets +0x190 / +0x194 (eebba78 /
  bf28691; the Switch tree still writes +0x198, which never worked). The boss test packages were built separately.

## What the installed default (update_dips40s, exefs md5 a9bd347c) lacks
Checked in the local package copy `port/switch/nsp/out/update_dips40s/.../exefs/main` with
`python -I "God Of War II/tools/switch/nso_strings.py" <main> ...` (LZ4-decompressed .rodata), against the built,
not-installed packages:

| String (from) | dips40s | g1base (0cf08238) | g1pb1 (f4ceb459) |
|---|---|---|---|
| `%s/play.mcd`, `[switch] saves: %s (%s)` (saves.patch: per-account cards) | 1, 1 | 1, 1 | - |
| `[SIO2] could not write the memory card backup ` (kx1 memcard-segura) | 0 | 1 | - |
| `CSR.FINISH still set` (kx1 gs-irq-pendiente) | 0 | 1 | 1 |
| `uNativeTexel` (ntx) | 0 | 6 | 6 |
| `[rpc-fallback]`, `[rt-mem]` (pb1: gow1-pools, gow1-ram) | 0, 0 | 0, 0 | 1, 7 |
| `[gow-teleport]`, `GOW_PAD_LIVE` (test options) | 0, 0 | 0, 0 | - |

| Missing piece | Date / commit | What it does | Hang / crash / visible? | Fair |
|---|---|---|---|---|
| kx1 (port/switch/kx1.patch; in update_dips41 f51d683f, g1base, g1pb1) | 2026-11-08, GoW1 c11cc5e, gow1-switch d0e99a9 | 7 fixes from KIexster's port: pending GS interrupt + FINISH re-queue after 100 ms; crash-safe memory card write (.tmp + rename, .bak once per session); SPU2 envelope reaching 0 + 64-bit mix; sceCdStop; MPEG program end not consumed; SPR chain CHCR.STR; interrupt stacks above the runtime pools (docs/performance.md "kx1") | GS IRQ re-queue: guards against a stall (not seen on our console runs); card write: save safety on a power cut / crash; the rest correctness | **yes** (save safety with visitors, docs/fair-readiness.md row 3) |
| ntx (port/switch/ntx.patch; in g1base, g1pb1) | 2026-11-09, gow1-switch 11e5db1 | upscaled sprites sample their native texel: the movie dark row | visible (a dark row in movies) | minor |
| pb1 (port/switch/pb1.patch; only in g1pb1) | 2026-12-23, gow1-pools 6b07b93, gow1-ram 7feaeaa, gow1-irxcensus ea14392 | runtime RPC / TLS / boot-mode pools out of the game heap (GoW1's heap is 0x35E3A8-0x1FF7FF8, the same defect that hung GoW II's RHOD50 / Zeus fights), invocation stacks into the kernel area with a canary guard; IRX census (diagnostic) | possible heap corruption -> hang / crash; **not seen** on GoW 1 runs, unverified at run time | yes if it bites; unknown |
| test options (teleport, pad live, god mode offsets) | 2026-11-01/02 | console test aids | none (test only) | no |

## Candidate (described only: no package or default changed)
Everything above that matters is already in **update_g1pb1** (exefs f4ceb459 = `/root/src-mlang` + pb1.patch =
dips40s + saves + kx1 + ntx + pools + stacks + census; ELF `/root/elf_g1pb1.elf`). It has never run on the console or
the PC. Before the fair it would need: title boots, SEMO01 + a level-ending movie, one save in a test account with the
card + `.bak` md5, the dips40s sweep levels and a boss card, paired against update_g1base (not against old dips40s
numbers: the VU1 pregen set differs), then the GoW1 default rule. A smaller step is update_dips41 (kx1 only).

## For later (not implemented)
The GoW 1 Switch build should be made from a git commit (the gow1-switch mirror) and stop when `/root/src-mlang`
differs from it, so the installed source can always be named exactly.
