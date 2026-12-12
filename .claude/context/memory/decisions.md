# Decisions

- 2026-12-12: One repository per board plus this shared library, pinned in each board as a git submodule at `lib/`. Reason: per-repo access control, clean per-board history and releases, and exact rebuilds of old boards.
- 2026-12-12: KiCad 10.0.9 pinned in `KICAD_VERSION`. The reusable CI workflow derives its container tag from that file, and the check script refuses any other version. Reason: one source of truth for the toolchain.
- 2026-12-12: The repository is public (owner's choice).
- 2026-12-12: Only datasheet-checked parts enter the library. Standard KiCad library parts are used from the stock libraries unless modified.
- 2026-12-12: Claude works only on `claude/<topic>` branches in separate worktrees and opens pull requests. The owner merges.
