# Instructions for Claude in this repository

Follow `ENGINEERING.md`. Its memory protocol comes first: read `.claude/context/memory/learnings.md` before starting work, and update `learnings.md`, `issues.md` and `decisions.md` before finishing.

Work only on `claude/<topic>` branches in their own worktrees. Never commit to `main`. Open a pull request for review.

Run `scripts/kicad_check.sh` against at least one board that uses the library before proposing a change to scripts, rules or `KICAD_VERSION`.
