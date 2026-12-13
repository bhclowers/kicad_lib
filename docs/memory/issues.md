# Issues

- 2026-12-12: First CI run (teensy-daq run 49000885262) showed `kicad/kicad:10.0.9` does not exist on Docker Hub. The workflow now uses the series tag (`10.0`) derived from `KICAD_VERSION`, and the check script still enforces the exact version. Consequence: when the `10.0` tag moves to a newer patch release, CI fails until `KICAD_VERSION` is bumped deliberately. The image digest is not pinned yet.
- 2026-12-12: Second CI run (teensy-daq, commit cbd5290): the official `kicad/kicad:10.0` image contains kicad-cli 10.0.8, while the KiCad 10 PPA (used in the sandbox) ships 10.0.9. The version guard refused with exit 2, as designed. Resolved: owner chose to pin 10.0.8 to match the official image.
- 2026-12-12: No license file yet. The repository is public, so the owner should choose a license (for hardware design files, CERN-OHL-P/W/S or similar are common choices).
- 2026-12-12: `rules/` and `templates/` are placeholders. Fab rules must cite the fab's published capability page.
- 2026-12-12: The reusable workflow is only exercised through a board repository. It has not run on GitHub yet.
- 2026-12-12: The parity gate uses python3. It exists in the sandbox; confirm it exists in the `kicad/kicad:10.0` container on the first CI run.
- 2026-12-13: CI failed on every teensy-daq branch after the `kicad/kicad:10.0` image moved to 10.0.9 while KICAD_VERSION pinned 10.0.8. Fixed by moving the pin to 10.0.9. Owner's desktop KiCad should be 10.0.9 to match.
