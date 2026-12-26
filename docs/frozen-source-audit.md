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
  Correction (agent g1-texwhy, 2026-12-26): not for the GS backend: ext/PS2Recomp-kl 66cb66c `gs_hw_backend.cpp` has no
  park cache (no `parkKey`, no `[gs-hw-cpu]` line; port/g1pb/bin_kl the same), which e91084c has (docs/fair-readiness.md section 4).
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

## Review and PC checks of update_g1pb1 (agent g1pb-card, 2026-12-26; PC / desk only, no console)
Nothing was built: g1pb1 already exists, so the two build guards of the manager's step 0 stay **to do before the
next compile**: (a) GoW II Switch build stops when the frozen snapshot differs from its manifest, and
`gow2_overrides.cpp` differs from `port/overrides` other than the native-code include; (b) the GoW 1 Switch build
compiles from the gow1-switch git mirror and stops when `/root/src-mlang` differs from it.

### Code review: dips40s -> g1pb1 (kx1.patch, ntx.patch, pb1.patch)
- **Card write (kx1)**: the card format does not change: both builds keep the same raw 8 MB image and write the same
  bytes (`MemoryCard::write` / `eraseBlock`, flash AND / 0xFF semantics untouched; the native MC2_D service with its
  backup-block protocol is unchanged). New: whole-file writes go to `play.mcd.tmp` + rename (only when there is no
  complete file yet), and `play.mcd.bak` once per session before the first change (8 MB snapshot, detached thread).
  Page writes to an existing card stay in place, as in dips40s: the safety against a cut in the middle of a save is
  the game's own two-step write (new data file, then the index) plus MC2_D's backup-block recovery, both already in
  dips40s. Points, none blocking:
  - the `.bak` is rewritten at the next session's first write, so after an interrupted save the next session's
    `.bak` holds the interrupted card (which the game repairs, see the PC check); the older copy is gone then;
  - the remove-then-rename window (Switch rename does not replace) only exists when the card file is missing or
    shorter than 8 MB; a cut there leaves `play.mcd.tmp` and no `play.mcd` (nothing is read back from `.tmp`);
  - quitting with HOME while the `.bak` thread runs leaves a stale `.bak.tmp`; the old `.bak` stays whole.
- **GS interrupt (kx1)**: an edge that INTC 0 cannot take stays pending (as the real INTC); a FINISH still set 100 ms
  after its interrupt is queued again. IMR masking is respected. Prints `[gow-gs-irq]` (at most 20 lines): none
  in any PC run below. Small risk: a handler run again for a FINISH the game meant to leave set; KIexster's port
  runs it.
- **The five minor kx1 fixes**: SPU2 exponential envelope reaching 0 (arithmetic shift) and 64-bit master mix
  (overflow was undefined behaviour); sceCdStop completes at once (an IOP thread spun on it); MPEG demux stops at
  the program end code (a movie end that asked for data forever); SPR chain CHCR.STR cleared; stacks stop above
  the runtime pools (superseded by pb1). No save path; nothing that can wait forever.
- **ntx**: renderer only, and **inactive on the Switch default**: `nativeTexelFor` / `coverNative` need an internal
  scale > 1, the Switch sets `PS2X_GS_HW_SCALE=1` and default_env.txt does not change it (docs/fair-readiness.md
  row 5). Cost: one uniform per draw.
- **pb1**: runtime RPC / TLS / boot-mode pools 0x01F00000-0x01F31000 (GoW 1 heap) -> 0x30000-0x61000; invocation
  stacks -> kernel area; `[rt-mem]` guard; IRX census (off unless `GOW_IRX_CENSUS=1`; `censusResume` is updated on
  every IOP step even when off, negligible). No save path.
  - **The one new failure mode**: the kernel-area arenas hold **11** stacks of 16 KB (7 + 4); before pb1 there was
    room for ~58 (dips40s: 0x1F00000 up to the main stack bottom 0x1FE8000) or ~45 (kx1). A stack is made per (guest thread id, nesting depth) that ever takes an
    interrupt / callback and is never freed. Run out = `[rt-mem] ERROR: ... arenas exhausted` then
    `EE invocation stack space exhausted` (an exception: a crash, not a silent overlap). Seen: 2 stacks in every GoW
    1 load / save run, 3 with New Game + the intro movie; GoW II (same code, installed default irxfix: 7 `[rt-mem]`
    strings) uses 2-3. Long sessions with many level loads were not measured on GoW 1: in the console check, read
    the highest `[rt-mem] invocation stack <n>` of a long run (below 8 = fine).
  - GoW II measured lower fight fps with gow2-ram in 2 console pairs (46 vs 51) and left it undecided
    (God Of War II/docs/runtime-ram.md "Console"): pair g1pb1 against g1base on the console before making it the
    default.
- Verdict: nothing in the diff touches save data in a way that breaks compatibility, and nothing adds a wait that
  can last forever; the only new crash path is the 11-stack limit (not reached).

### PC checks (exe port/g1pb/bin, md5 fb7f4891 = gow1-pb 2d6a154 = g1pb1's source + pb2 diagnostic + two PC-only fixes)
Dips40s-side reader: the PC exe of ext gow-usa-kl 66cb66c (port/g1pb/bin_kl, Nov 9): its `memory_card.cpp` is
e91084c's (the dips40s card code, minus two error log lines) and its `dbcman.cpp` equals g1pb1's, so it writes the
same card bytes as dips40s. Scripts: `port/g1pb/cardrun.sh` (copy of a card, Load of slot 1, optional save at the
altar, optional kill in the card write; hidden desktop gow_hidden + outside watcher, silent, GoW II's PC lock, free
RAM >= 6 GB checked) and `port/g1pb/cardcheck.py` (md5, `.bak`, pending recovery markers, ECC of the save files,
slots). Card: a copy of the user's console card (written by dips40s) from the read-only backup
`D:\Claude Archive\GoW-Saves-Backup\GoW1\2026-12-25_1259`, md5 a69bacfb; copies deleted after the runs. Results in
`port/g1pb/card/<run>/check.txt` + `log.txt.gz`; every run `visible 0`, no `[rt-mem] ERROR`, no `[gow-gs-irq]`, no
`[SIO2]` error, no exception.

| Run | Exe | Input card | Result |
|---|---|---|---|
| c1_pb_user_save | g1pb1 | dips40s card | loads slot 1 (gameplay at 96.7 s), saves: 46 pages changed, slot 1 play time 2173 -> 2177 s, `.bak` = input md5, ECC clean |
| c2_kl_read_pb | dips40s-side | c1's card (g1pb1-written) | loads the save g1pb1 wrote (2177 s) and saves over it (2181 s), ECC clean |
| k2_pb_kill0 | g1pb1 | dips40s card | killed 0.6 s into the save: recovery markers set, 10 ECC errors in the save files, index still the old one, `.bak` = input |
| r1_pb_after_kill | g1pb1 | k2's card | loads (the game repairs the block), saves: markers clear, ECC clean, 2177 s; `.bak` = the interrupted card |
| r2_kl_after_kill | dips40s-side | k2's card | the same repair and save: markers clear, ECC clean, 2177 s |
| k1_pb_kill50 | g1pb1 | dips40s card | killed 1.7 s in: new data file written, index not switched yet, old save intact, no markers, ECC clean |
| k3_pb_kill3000 | g1pb1 | dips40s card | killed 3.7 s in: the save had completed (2177 s) |
| n1_pb_newgame | g1pb1 | reference card (not written) | New Game with the intro movie played (no skip) into the first level: 3 invocation stacks |

- **Card compatibility both ways: yes.** g1pb1 reads and writes a dips40s card; dips40s' card code reads and writes a
  g1pb1 card. A rollback to dips40s keeps the user's saves readable (the extra `.bak` / `.tmp` files are ignored).
- **Interrupted write: safe** at the three points hit. A process kill is not a power cut (the OS still writes what
  was flushed); on the Switch an app crash or HOME close behaves like the kill, a cut of the console's power was
  not tested.
- Not covered on the PC: the deko3d renderer, the console's VU1 pregen set, fps. The console check list of
  docs/gow2-port-back.md section 7 stays as it is, plus the highest invocation stack number of a long run.
