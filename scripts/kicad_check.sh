#!/usr/bin/env bash
# kicad_check.sh: run ERC, DRC and standard exports for one KiCad project.
#
# Usage: kicad_check.sh PROJECT_DIR [OUT_DIR]
#
#   PROJECT_DIR  folder holding exactly one *.kicad_pro, with a matching
#                *.kicad_sch and *.kicad_pcb of the same stem.
#   OUT_DIR      where reports and exports go (default: out/<stem>).
#
# The KiCad version is pinned in ../KICAD_VERSION (next to this scripts/
# folder). The script refuses to run under any other kicad-cli version,
# because ERC/DRC results and file formats change between releases.
#
# Exit status: 0 only if every step passed. Each failing step is named in the
# summary. No step is skipped silently.

set -euo pipefail

die() {
    echo "kicad_check: ERROR: $*" >&2
    exit 2
}

[[ $# -ge 1 && $# -le 2 ]] || die "usage: $0 PROJECT_DIR [OUT_DIR]"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
version_file="${script_dir}/../KICAD_VERSION"
project_dir="$1"

[[ -d "$project_dir" ]] || die "project folder not found: $project_dir"
[[ -f "$version_file" ]] || die "pinned version file not found: $version_file"
command -v kicad-cli >/dev/null || die "kicad-cli is not on PATH"

expected_version="$(tr -d '[:space:]' < "$version_file")"
actual_version="$(kicad-cli version | head -n 1 | tr -d '[:space:]')"
if [[ "$actual_version" != "$expected_version" ]]; then
    die "kicad-cli is ${actual_version}, but KICAD_VERSION pins ${expected_version}"
fi

shopt -s nullglob
pro_files=("$project_dir"/*.kicad_pro)
shopt -u nullglob
[[ ${#pro_files[@]} -eq 1 ]] || die "expected exactly one .kicad_pro in $project_dir, found ${#pro_files[@]}"

stem="$(basename "${pro_files[0]}" .kicad_pro)"
sch="${project_dir}/${stem}.kicad_sch"
pcb="${project_dir}/${stem}.kicad_pcb"
[[ -f "$sch" ]] || die "schematic not found: $sch"
[[ -f "$pcb" ]] || die "board not found: $pcb"

out_dir="${2:-out/${stem}}"
mkdir -p "$out_dir"

echo "kicad_check: kicad-cli ${actual_version}, project ${stem}, output ${out_dir}"

failed=()

run_step() {
    # run_step NAME COMMAND...: run one step, record failure by name.
    local name="$1"
    shift
    echo "--- ${name}"
    if "$@"; then
        echo "    ok"
    else
        echo "    FAILED (exit $?)"
        failed+=("$name")
    fi
}

# Full reports first (all severities, for reading), then gating runs that
# exit nonzero on error-level violations.
run_step "erc report" kicad-cli sch erc --format json --severity-all \
    -o "${out_dir}/erc_all.json" "$sch"
run_step "erc gate" kicad-cli sch erc --format report --severity-error \
    --exit-code-violations -o "${out_dir}/erc_errors.rpt" "$sch"
run_step "drc report" kicad-cli pcb drc --format json --severity-all \
    --schematic-parity -o "${out_dir}/drc_all.json" "$pcb"
run_step "drc gate" kicad-cli pcb drc --format report --severity-error \
    --schematic-parity --exit-code-violations -o "${out_dir}/drc_errors.rpt" "$pcb"
run_step "schematic pdf" kicad-cli sch export pdf -o "${out_dir}/${stem}_schematic.pdf" "$sch"
run_step "bom csv" kicad-cli sch export bom -o "${out_dir}/${stem}_bom.csv" "$sch"
run_step "netlist" kicad-cli sch export netlist -o "${out_dir}/${stem}.net" "$sch"

echo "==="
if [[ ${#failed[@]} -eq 0 ]]; then
    echo "kicad_check: all steps passed"
    exit 0
fi
echo "kicad_check: ${#failed[@]} step(s) failed: ${failed[*]}"
echo "kicad_check: see reports in ${out_dir}"
exit 1
