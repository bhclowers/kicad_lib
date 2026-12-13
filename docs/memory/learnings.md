# Learnings

- 2026-12-12: `kicad-cli` 10.0.9 runs headless in the cloud sandbox when installed from the KiCad 10 PPA with `--no-install-recommends` (about 168 MB, plus about 400 MB for symbol and footprint libraries). No GUI or 3D models are needed for ERC, DRC or exports.
- 2026-12-12: `kicad-cli sch upgrade` cannot convert a KiCad 5 legacy `.sch`. Wires and labels load but symbol bodies from the legacy cache library are lost. A legacy schematic needs one open and save in the KiCad 10 GUI.
- 2026-12-12: `kicad-cli pcb upgrade` converts KiCad 5 boards to the KiCad 10 format (zone fills converted best effort).
- 2026-12-12: Empty but valid KiCad 10 files can be made by writing a minimal older-format S-expression and running `kicad-cli sym|sch|pcb upgrade --force`. Format versions seen: symbol lib 20251024, schematic 20260306, board 20260206.
- 2026-12-12: KiCad 10 `kicad-cli` ERC and DRC both support `--format json|report`, `--severity-*` and `--exit-code-violations`. DRC also supports `--schematic-parity` and `--refill-zones`.
- 2026-12-12: The official `kicad/kicad` image has series tags such as `10.0` but no `10.0.9` patch tag. On 2026-12-12 the `10.0` tag held kicad-cli 10.0.8 while the KiCad 10 PPA index held 10.0.9.
- 2026-12-12: The PPA pool still serves superseded packages by direct URL (e.g. `pool/main/k/kicad/kicad_10.0.8~ubuntu24.04.1_amd64.deb`) after the index moves on. A direct download is not covered by apt's signed-index verification, so record its SHA-256.
- 2026-12-12: Writes under `.claude/` in a Claude cloud session each trigger an approval prompt that chat permission cannot waive.
- 2026-12-12: KiCad DRC reports schematic parity problems (missing footprints) as warnings, so `--severity-error --exit-code-violations` passed a board with 199 missing footprints. The check script now has a separate parity gate that fails on any `schematic_parity` entry.
- 2026-12-13: The `kicad/kicad:10.0` series tag moves with each patch release (10.0.8 to 10.0.9 between 2026-12-12 and 2026-12-13), so a patch pin breaks CI on every release until the pin follows. Expect this after each KiCad 10.0.x release; the guard's refusal message names both versions. Docker Hub is outside the sandbox network allowlist, so image tags cannot be listed from here.
