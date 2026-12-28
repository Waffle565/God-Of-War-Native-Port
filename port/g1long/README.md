# port/g1long: GoW 1 console long runs (installed dips40s) + handoff

Agent fair-long, 2026-12-26. Results: docs/fair-readiness.md "4. GoW 1 long runs". GoW II stick probe: G2
docs/fullcheck.md "Console stick probe r37".

## Tools (run from anywhere; console tools go through G2 port/hw/redact_run.py; lock = G2 port/switch/console.lock)
- `g1_sess.sh <run>`: one session on the INSTALLED build (no exefs push, no env.txt write). Lock -> `g1_verify.sh`
  before -> claude's card (copy of Waffle565's backup card a69bacfb if claude's folder has none) -> refuses if any app
  runs -> deletes switch/gow/log.txt -> GoW 1 tile (`tile_g1.py`, retried: the selection border pulses) -> picker card 5
  = Claude (G2 shotcheck user) -> title id -> GoW 1 title menu (tools/switch_titlecheck.py) before any game key ->
  Carica + slot 1 -> stay (X/Y attacks, right-stick rolls, A; shot every 30 s; 4 identical shots = HANG) -> close ->
  log check (account Claude + claude's card path) -> `g1_verify.sh` after (always) -> lock released -> `g1_report.py`.
  Env: `STAY_SECS` (default 1500), `RELOAD_EVERY` (s) + `reload.seq` (or `RELOAD_SEQ`), `CAL_SECS` (pause after the
  load; drive with `g1_drive.sh <tokens>`, end with `touch cal.done`). `stop.req` ends the stay early.
  Example (s5): `RELOAD_EVERY=240 STAY_SECS=3600 nohup bash port/g1long/g1_sess.sh g1l_s6 > port/g1long/g1l_s6.out 2>&1 &`
- `menu_g1.py <shot> [carica|nuova]` (fair-series 2026-12-26, after g1l_t1 pressed A on "Nuova partita"): names the
  entry the title menu shows (white-text mask vs ref/menu_carica.png / ref/menu_nuova.png). Calibrated on all 84
  title-menu shots of g1l_s1-s5 / t1: 40 Carica (score >= 0.93, other <= 0.17), 44 Nuova partita (>= 0.94 / <= 0.17),
  0 unknown. g1_sess.sh's first Load and the reload token `C` (reload.seq: `T C A`) press A only after it names
  Carica (DDOWN on Nuova partita, DUP after two unclear shots, 7 tries, else no A).
- `g1_env_restore.sh [src] [md5]` / `--check`: puts env.txt under the EXACT name (src copied to a temp dir as
  env.txt; g1l_t1's put of default_env.txt left a stray switch/gow/default_env.txt), reads back the md5 and fails on
  any name in switch/gow other than env.txt, lang, log.txt, play.mcd, users. g1_sess.sh's end runs `--check`.
- `death_g1.py <shot>`: the death screen ("SEI MORTO", red title over black). Calibration: g1l_t1/stay_0192.jpg red
  0.215 / dark 1.2 = hit; all other 618 g1l_* shots no hit (closest: title fire red 0.5-0.6 but dark >= 56).
  g1_sess.sh `NEWGAME=1` (Nuova partita confirmed by menu_g1.py, default difficulty, the ship with enemies) and
  `PASSIVE_EVERY=<s> PASSIVE_SECS=<s>` (windows without attacks, shot every 5 s): a death screen -> A (restart from the
  last checkpoint), logged `DEATH k`, shot death_k.jpg; the 30-s stay shots are checked too.
- `reload.seq`: pause (MINUS) -> Abbandona partita -> Si -> title (T = title-menu check) -> Carica -> slot 2 (ATHN03A).
- `g1_verify.sh`: read-only md5 of GoW 1 exefs (a9bd347c / npdm a3143223), env.txt (b9e9aa2a), old play.mcd, the
  Waffle565 / piggy cards, GoW II user saves (manifests/ derived from D:\Claude Archive\GoW-Saves-Backup; the per-account manifests and the real
  account ids live in the gitignored manifests.local/ and ids.local.sh, docs/publishing.md). Exit 3 = stop.
- `g1_report.py <run dir>`: fps per minute, <20 fps windows, GPU image pool, error lines.
- Never edit g1_sess.sh while a session runs (bash reads it incrementally); keep the scripts LF.
- The bot's LEFT stick does not move Kratos on the console (handheld-first masking, NOT VERIFIED): no walking.

## s5 baseline (no TEXPARK; 61 min, 12 reloads into ATHN03A, run g1l_s5)
fps 59.7-60.0 in ATHN03A to the end; loads ~30 s; no errors beyond 1 shader-fallback line. In-use slots
(slots - 1 - free_slots) per reload: 1617, 2660, 3281, 3764, 4222, 4663, 5195, 5952, 6386, 6636, 7030, 7673, 8211,
8361 at the end: no plateau. High-water `slots=` reached 16384 at t~3200 s (free list reused after, 0 "out of image
descriptor slots"). `parked=` 51 -> 6022 (19.9 MiB), park_drops 0 in every window; in use minus parked flat at ~2300:
the growth is the park cache (the earlier "parked 0-1" here was a misread; docs/fair-readiness.md "s5 check").

## Queued 1: GOW_GS_HW_TEXPARK_MB=20 in GoW 1's switch/gow/env.txt (user approved via the manager)
- Add ONLY the line `GOW_GS_HW_TEXPARK_MB=20` to the existing env.txt (rest byte-identical; current md5 b9e9aa2a,
  content `GOW_GS_HW_FAILGT=1` + comments). Back up before and after into a NEW dated folder under
  D:\Claude Archive\GoW-Saves-Backup (never touch the existing ones), md5s recorded. g1_verify.sh's manifests/gow_top.txt
  then needs a variant with the new env.txt md5 for the test sessions (keep the old one for the restore check).
- Criteria (all must hold to leave it on): (i) value 20 (from console logs: normal zones peak 15.7 MB / 14.2 MB with
  <= 150 entries; GoW1 commit 453d945); (ii) s4/s5 reload loop into ATHN03A: in-use slots reach a plateau flat for
  >= 20 min, below 14000; track `parked=` and `park_drops=` ([gs-hw-cpu] lines); if entries are smaller than expected
  and the estimated plateau exceeds 14000, use 16 MB and also measure fps in PAND02B and the first boss zone;
  (iii) fps not lower beyond noise in ATHN06C and ATHN01D, >= 2 alternating with / without pairs (these zones need cards
  / warps not in this tooling: see docs/switch-sweep.md; claude's card only holds ATHN02A / ATHN03A);
  (iv) picture correct; (v) 60 min continuous without errors.
- Plan update (fair-long2, from the s5 log): with 20 MiB the cap first acts at ~65 min of the s5 loop (s5 ended at
  19.9 MiB), so the loop session must last ~85-90 min (hold <= 1.5 h) and "plateau" means bounded: in use <= ~9 k after
  the first trim, park_drops > 0, parked_mb <= 20. ATHN06C / ATHN01D route (proposal, not run): tools/switch_sweep.py
  `--levels --only ATHN06C,ATHN01D` (new game as claude + GOW_WARP, no card write, no GOW_MC0) with and without
  `--env GOW_GS_HW_TEXPARK_MB=20`, alternated, tools/switch_ab.py on the dirs; it needs a no-exefs-push restore
  (its end calls tools/switch_default.sh, which pushes the exefs) and the title checks before any bot key. By the
  code both arms are identical there (fresh zones park <= 15.7 MiB < 20, no drop): `park_drops=0` in both arms is the
  check, the fps pairs only confirm it.
- MANAGER DECISIONS (2026-12-26, via the coordinator): switch_sweep.py is NOT changed and never used for GoW 1; the
  code argument for ATHN06C / ATHN01D is accepted (no zone pairs). Criterion "bounded" approved: in use <= ~9000 after
  the first trim, park_drops > 0, parked <= 20 MiB, 85-90 min in ONE process. After the first trim also Load slot 1
  (ATHN02A) with the fight (s3-style) and compare fps with s3 / s5 (ATHN03A sits at a fixed ~60 fps and hides small
  drops). Any doubt about fps afterwards -> restore env.txt b9e9aa2a. Console order once the go comes: 1) GoW II
  update_irxp1 stick test + RHOD16 -> RHOD15, 2) TEXPARK=20.
- ATHN02A fight after the trim (coordinator 2026-12-26): reproduce s3's conditions = Load slot 1 (s3's slot-1
  sequence, the old reload.seq line without `DRIGHT w1`: `MINUS w1.5 S DDOWN DDOWN DDOWN w0.5 A w1.5 DUP w0.5 A w10 T
  DDOWN w1.5 S A w3 S A w6 S A w10 S`) as the first Load after the trim. g1_sess.sh now takes `RELOAD_SEQ2` +
  `RELOAD_SEQ2_FROM=<n>` (reloads n and later use it). Planned run (one process): `RELOAD_EVERY=240
  STAY_SECS=4900` (~82 min + ~8 min checks = the 1.5 h hold), slot-2 loop (reload.seq) for reloads 1-14 (s5 pace ~5 min each: 19.9 MiB at reload 12, first trim
  expected at reload 13-14), `RELOAD_SEQ2_FROM=15` = slot 1 for reloads 15-16 (~75 and ~80 min). If no fight appears,
  note it and compare fps with s3 / s5 at the same spot (ATHN02A save beam, s5 min 0-5: 53-57) without a fight; s3's
  fight windows are the fight reference. If the first trim has not come by reload 14 (log shows parked_mb < 20 at the
  end), the ATHN02A part does not count as "after the trim": note it.
- END OF THE TEXPARK RUN (coordinator 2026-12-26, user's approval): if ALL criteria pass (bounded: in use <= ~9000
  after the first trim, park_drops > 0, parked <= 20 MiB; fps in ATHN02A / ATHN03A not lower than s3 / s5 beyond
  noise; picture correct; no errors), KEEP env.txt = 28923c91 (read back) and make it the reference: gow_top.txt gets
  the texpark env.txt line (old one kept as gow_top_b9e9aa2a.txt). If ANY criterion fails or is doubtful: restore
  b9e9aa2a (tools/switch/default_env.txt) and read it back. Both versions backed up on D: either way; report which
  one is installed.
- Any failure: put back env.txt md5 b9e9aa2a (read back); the user decides; operator reopens GoW 1 at every break, at least every 2 h.
- No meter: cool ~15-20 min between sessions. Exefs and user cards untouched; profile Claude. User sleeps until 10.

## Queued 2: GoW II stick test on TEST package update_irxp1 (coordinator's brief)
G2 port/switch/out/update_irxp1, main md5 be76f513bd719bd89e521861a915f824 (ext gow2-irxwarp-p1 ef35a63 = irxwarp1 +
`GOW_PAD_P1_ONLY=1`: reads only pad No1, log `[pad-sw] GOW_PAD_P1_ONLY=1: P1 (No1) only, handheld ignored`). Plan (G2
docs/fullcheck.md "Bot left stick"): r37's probe in the New Game arena WITH the flag, then WITHOUT. Route: G2
port/cpu2ab/sess_walk.sh group wn with a new arm for update_irxp1 (+ XENV GOW_PAD_P1_ONLY=1), STAY walk_stay.sh; drive
with G2 port/cpu2ab/stickprobe.py (python-timed holds, shots during) and r37_wn_A/run1/restart_probe.sh (pause ->
checkpoint restart); a clean test spot = right-stick roll away from the mob first (probe8). If Kratos walks: warp
RHOD16 (`GOW_WARP=RHOD16 GOW_WARP_STAY=600`, Rhodes card, group w) and walk RHOD16 -> RHOD15 and back 3-4 times, max
20 min, `GOW_THERM_STOP_C=48` (48/48/38). Restore the G2 CURRENT_DEFAULT (update_comb12 a1b7785a since 2026-12-28 evening; fallback update_comb11d b6136cfe, older fallback update_irxfix 61d8e6a8) after every session, env.txt removed,
switch/gow2 = log/users/lang, both games' user saves read back (G2 port/cpu2ab/save_verify.sh).

## Handoff (fair-long2, 2026-12-26 ~12:50)
Done: GoW II stick test r38 / r39 / r40 (G2 docs/fullcheck.md), new reference backup + manifests 2026-12-26_1149
(G2 save_verify.sh defaults to them; a missing manifest blocks). Console idle at HOME, lock free, GoW II default
61d8e6a8, GoW 1 env.txt b9e9aa2a, all saves read back unchanged. NOT started: TEXPARK=20 (awaits the coordinator's go).
Run it as: back up switch/gow/env.txt to a new D:\Claude Archive\GoW-Saves-Backup\GoW1-env\<date>_before folder (double
md5), put port/g1long/texpark/env.txt (28923c91) and read it back, then
`G1_TOP=$PWD/port/g1long/manifests/gow_top_texpark.txt RELOAD_EVERY=240 STAY_SECS=4900 RELOAD_SEQ2="<slot-1 line above>"
RELOAD_SEQ2_FROM=15 nohup bash port/g1long/g1_sess.sh g1l_t1 > port/g1long/g1l_t1.out 2>&1 &` (export G1_TOP so
g1_sess's g1_verify calls see it), then apply the END rule above. Mistake to avoid: pass the exact backup timestamp
(bk folder names), never a guessed one.

## TEXPARK=20 run g1l_t1 (fair-texpark, 2026-12-26 from 12:49)
- 12:49 env.txt swap (lock held): before = b9e9aa2a (double md5) backed up to D:\Claude Archive\GoW-Saves-Backup\GoW1\
  2026-12-26_1249_env_before_texpark (env.txt + md5.txt + readback_after.txt), put texpark/env.txt, read back 28923c91.
- 12:49 g1l_t1 started (one process, the exact command of the handoff above; reload.seq = slot 2). Results below / in
  docs/fair-readiness.md. END rule: env.txt b9e9aa2a restored and read back BEFORE any decision; the manager decides.
- 14:16 stay done (4901 s, 16 reloads, no hang / crash); 14:20 session end, read-back AFTER (texpark manifest) OK.
- RESULT (details docs/fair-readiness.md "TEXPARK=20 console run g1l_t1"): trims came (first at t=750 s, 588 drops,
  parked_mb <= 20.0) but in use kept growing ~+450 per reload: 9128 before reload 15, 10493 at the end -> criterion
  "in use <= ~9000 after the first trim" FAILS. fps ATHN03A 59.7-59.9, ATHN02A (no fight) 53-58.7 / >= 49.8 = s3/s5;
  picture correct; 1 known shader-fallback line. First load hit "Nuova partita" (new game, ship, ~4 min).
- 14:21-14:23 env.txt b9e9aa2a RESTORED and read back (28923c91 backed up in GoW1\2026-12-26_1421_env_texpark_before_restore;
  a stray switch/gow/default_env.txt from a misnamed put was deleted). Read-back after: g1_verify (gow_top.txt) OK,
  G2 save_verify (2026-12-26_1149) OK, GoW II exefs main 61d8e6a8. Console idle, lock free. Awaiting the manager.
