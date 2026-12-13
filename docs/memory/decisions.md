# Decisions

- 2026-12-12: One repository per board plus this shared library, pinned in each board as a git submodule at `lib/`. Reason: per-repo access control, clean per-board history and releases, and exact rebuilds of old boards.
- 2026-12-12: KiCad 10.0.8 pinned in `KICAD_VERSION` (changed from 10.0.9 because the official `kicad/kicad:10.0` image ships 10.0.8). The reusable CI workflow derives its container tag from that file, and the check script refuses any other version. Reason: one source of truth for the toolchain.
- 2026-12-12: The repository is public (owner's choice).
- 2026-12-12: Only datasheet-checked parts enter the library. Standard KiCad library parts are used from the stock libraries unless modified.
- 2026-12-12: Claude works only on `claude/<topic>` branches in separate worktrees and opens pull requests. The owner merges.
- 2026-12-12: Memory files live in `docs/memory/`, not `.claude/context/memory/`. Reason: the Claude session environment requires a manual approval for every write under `.claude/`, which interrupted the owner on each memory update.
- 2026-12-12: kicad_check.sh gained `--stage schematic|layout` (default layout). Schematic stage runs ERC and exports and prints DRC as NOT RUN. Layout stage adds a parity gate. Tested against teensy-daq (new schematic: schematic stage passes, layout stage fails on 199 missing footprints) and the teensy-daq skeleton (layout passes).
- 2026-12-13: KiCad pin moved to 10.0.9 (owner asked to fix CI). The official `kicad/kicad:10.0` image moved from 10.0.8 to 10.0.9, so the check refused every run with "kicad-cli is 10.0.9, but KICAD_VERSION pins 10.0.8". The PPA index and the image now agree on 10.0.9. Policy unchanged: the pin follows what the series image ships, one source of truth.
