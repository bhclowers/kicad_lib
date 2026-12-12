# Issues

- 2026-12-12: The `kicad/kicad:10.0.9` Docker tag is assumed from the release number and has not been confirmed on Docker Hub. The first CI run will show whether it exists. If it does not, set the tag scheme in the workflow from the published tag list.
- 2026-12-12: No license file yet. The repository is public, so the owner should choose a license (for hardware design files, CERN-OHL-P/W/S or similar are common choices).
- 2026-12-12: `rules/` and `templates/` are placeholders. Fab rules must cite the fab's published capability page.
- 2026-12-12: The reusable workflow is only exercised through a board repository. It has not run on GitHub yet.
