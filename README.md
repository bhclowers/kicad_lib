# kicad_lib

Shared KiCad library for Clowers group boards: checked symbols and footprints, reusable design blocks, fab rule templates, and the check script and CI workflow used by every board repository.

## Layout

| Path | Contents |
|---|---|
| `KICAD_VERSION` | The one pinned KiCad release (currently 10.0.8). CI and the check script both read it. |
| `symbols/clowers.kicad_sym` | Symbols checked against datasheets. Empty for now. |
| `footprints/clowers.pretty/` | Footprints checked against datasheets. Empty for now. |
| `3dmodels/` | 3D models for the footprints above. |
| `blocks/` | Reusable design blocks (planned: protected analog input channel, TTL input, 5 V trigger output). |
| `rules/` | Fab design rule templates (`.kicad_dru`), each citing the fab's published capability page. |
| `templates/` | Board project template and title block. |
| `scripts/kicad_check.sh` | Runs ERC, DRC (with a schematic parity gate), schematic PDF, BOM and netlist for one project. `--stage schematic` runs ERC and exports only, for boards whose layout has not started, and reports DRC as NOT RUN. Refuses to run under a KiCad version other than `KICAD_VERSION`. |
| `.github/workflows/kicad-check.yml` | Reusable workflow that runs the check script in the official `kicad/kicad` container. |

## Using it from a board repository

Add this repository as a submodule at `lib/`, point the board's project-level `sym-lib-table` and `fp-lib-table` at `${KIPRJMOD}/../lib/...`, and call the reusable workflow:

```yaml
jobs:
  check:
    uses: bhclowers/kicad_lib/.github/workflows/kicad-check.yml@<tag-or-sha>
    with:
      project: hw
```

Pin both the submodule and the workflow reference to a tag or commit, never to a moving branch, so an old board can be rechecked exactly as it was built.

## Running the check locally

```bash
bash lib/scripts/kicad_check.sh hw out                      # full check
bash lib/scripts/kicad_check.sh --stage schematic hw out   # before layout starts
```

Requires `kicad-cli` matching `KICAD_VERSION` on `PATH`, or run it inside `kicad/kicad:<version>` with Docker.

See `ENGINEERING.md` for the rules that govern changes here.

## License

Licensed under the CERN Open Hardware Licence Version 2, Permissive (SPDX: `CERN-OHL-P-2.0`). The full text is in `LICENSE`. This covers the hardware design files, documentation, simulation scripts and other code in this repository. You may use, modify, share and make products from it, including commercially, provided the notices are kept and modified files say what was changed and when. It comes with no warranty, see section 5 of the licence.

Copyright 2026 Brian Clowers (GitHub: bhclowers).
