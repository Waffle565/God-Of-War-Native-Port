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
| Switch account / profile folder ids (32 hex) | personal data of the console's accounts | written as `<uid>`; replaced in the whole published history with git filter-repo `--replace-text` (2026-12-28, see below) |
| Game data: ISO / disc files, ELF / IRX extracts, disassembly of the disc modules, VU1 micro dumps, IOP modules, memory cards (`*.mcd`), save backups, account icons, boss cards, title icons | owned game content and personal saves | ignored (`.gitignore`), kept on the PC / `D:\Claude Archive\GoW-Archive` (storage.md) |
| Switch packages (`port/switch/nsp/romfs/`, `exefs/`, `out/`, `dist/`) | builds that contain or load game data | ignored |
| Captures (`*.gswb`) and run save stores (`port/**/store/`) | captured game frames / saves | ignored |

Screenshots and run montages of console / PC tests are part of the published history (game frames, no extracted
assets); new console screenshots under `port/switch/logs/` and `port/switch/sweep/` stay local.

## Account ids removed from the public history (2026-12-28)

`docs/saves.md` / `docs/performance.md` on public `main` held three account folder ids unredacted from commit
0ff6c75 (2026-11-06) to the old tip d795e34. On the user's decision the whole `master` history was filtered
(git filter-repo `--replace-text`, ids only, `<uid>`) and `main` force-pushed with a lease: old tip 47741c4,
new tip db548db (d795e34 became 396a123; commits before 0ff6c75 kept their ids). `runtime`,
`runtime-menuclock`, `switch` and the pull request refs never held the ids and were left as they were. Backups:
`D:\Claude Archive\GoW-Archive\git-bundles\gow1-pre-idscrub-2026-12-28.bundle` (and `-pre-publish-`). GitHub
keeps the old commits readable by their SHA until its garbage collection runs, so removing them for good takes a
GitHub Support request (sensitive data removal); the decision is the user's.

The WSL virtual network gateway address in `docs/switch.md` (not a LAN address) stays in the old public
history; newer versions write `<wsl-gateway-ip>`.

## Audit before a push

Scan every blob and commit message to be pushed (`git rev-list --objects native/main..master`, gzip logs
included): LAN / console addresses, FTP login, tokens and keys, account ids, game-data paths and extensions, files
over 50 / 100 MB (GitHub's hard limit is 100 MB), e-mail addresses and home paths. The 2026-12-28 push was clean
after the filter.
