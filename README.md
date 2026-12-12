# kicad_lib

Shared KiCad library for Clowers group boards: checked symbols and footprints, reusable design blocks, fab rule templates, and the check script and CI workflow used by every board repository.

## Layout

| Path | Contents |
|---|---|
| `KICAD_VERSION` | The one pinned KiCad release (currently 10.0.9). CI and the check script both read it. |
| `symbols/clowers.kicad_sym` | Symbols checked against datasheets. Empty for now. |
| `footprints/clowers.pretty/` | Footprints checked against datasheets. Empty for now. |
| `3dmodels/` | 3D models for the footprints above. |
| `blocks/` | Reusable design blocks (planned: protected analog input channel, TTL input, 5 V trigger output). |
| `rules/` | Fab design rule templates (`.kicad_dru`), each citing the fab's published capability page. |
| `templates/` | Board project template and title block. |
| `scripts/kicad_check.sh` | Runs ERC, DRC (with schematic parity), schematic PDF, BOM and netlist for one project. Refuses to run under a KiCad version other than `KICAD_VERSION`. |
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
bash lib/scripts/kicad_check.sh hw out
```

Requires `kicad-cli` matching `KICAD_VERSION` on `PATH`, or run it inside `kicad/kicad:<version>` with Docker.

See `ENGINEERING.md` for the rules that govern changes here.
