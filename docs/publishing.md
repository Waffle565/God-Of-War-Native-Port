# Publishing (GitHub)

What of this repo is public, where, and what is kept out.

## Where

- Public repo: https://github.com/Waffle565/God-Of-War-Native-Port (remote `native`).
- Branch `main` there = local `master` (push with `git push native master:main`). Also public since 2026-11-08:
  `runtime`, `runtime-menuclock`, `switch` (older side lines, not updated by the 2026-12-28 publish).
- GoW II has its own public repo: https://github.com/Waffle565/God-Of-War-II-Native-Port (see that repo's
  docs/publishing.md).
- Commit identity: Waffle565 <lovascodaniele@gmail.com> (the chosen public identity).

## Kept out, and why

| What | Why | How |
|---|---|---|
| Console address and FTP login (`port/switch/ftp_cred.txt`, `port/switch/bot_ip.txt`) | network credentials | never committed, ignored; tools read them locally |
| LAN addresses | home network | scrubbed from the whole history before the 2026-11-08 push (local branch `backup/master-pre-scrub` holds the old history, never pushed) |
| Switch account / profile folder ids (32 hex) | personal data of the console's accounts | written as `<uid>`; the 85 commits pushed on 2026-12-28 were filtered with git filter-repo `--replace-text` before the push (only those commits: the public history was not rewritten) |
| Game data: ISO / disc files, ELF / IRX extracts, disassembly of the disc modules, VU1 micro dumps, IOP modules, memory cards (`*.mcd`), save backups, account icons, boss cards, title icons | owned game content and personal saves | ignored (`.gitignore`), kept on the PC / `D:\Claude Archive\GoW-Archive` (storage.md) |
| Switch packages (`port/switch/nsp/romfs/`, `exefs/`, `out/`, `dist/`) | builds that contain or load game data | ignored |
| Captures (`*.gswb`) and run save stores (`port/**/store/`) | captured game frames / saves | ignored |

Screenshots and run montages of console / PC tests are part of the published history (game frames, no extracted
assets); new console screenshots under `port/switch/logs/` and `port/switch/sweep/` stay local.

## Known leftover in the public history

`docs/performance.md` on public `main` held three account folder ids unredacted from commit 8a1b465
(2026-11-06) to the old tip d795e34 (7 public commits; the push of 2026-12-28 replaced them with `<uid>`). Removing them needs a history rewrite of public `main` and a force push (plus a GitHub cache purge):
not done, it waits for the user's decision. The current `docs/performance.md` has `<uid>`.

## Audit before a push

Scan every blob and commit message to be pushed (`git rev-list --objects native/main..master`, gzip logs
included): LAN / console addresses, FTP login, tokens and keys, account ids, game-data paths and extensions, files
over 50 / 100 MB (GitHub's hard limit is 100 MB), e-mail addresses and home paths. The 2026-12-28 push was clean
after the filter.
