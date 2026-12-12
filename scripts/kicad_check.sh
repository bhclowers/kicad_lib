#!/usr/bin/env bash
# kicad_check.sh: run ERC, DRC and standard exports for one KiCad project.
#
# Usage: kicad_check.sh [--stage schematic|layout] PROJECT_DIR [OUT_DIR]
#
#   --stage      layout (default): ERC, DRC with schematic parity, exports.
#                schematic: ERC and exports only, for a board whose layout has
#                not started. DRC cannot pass before footprints are placed and
#                routed, so it is reported as NOT RUN, never as passed.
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

stage="layout"
if [[ "${1:-}" == "--stage" ]]; then
    [[ $# -ge 2 ]] || die "--stage needs a value: schematic or layout"
    stage="$2"
    shift 2
fi
case "$stage" in
    schematic|layout) ;;
    *) die "unknown stage '$stage' (expected schematic or layout)" ;;
esac

[[ $# -ge 1 && $# -le 2 ]] || die "usage: $0 [--stage schematic|layout] PROJECT_DIR [OUT_DIR]"

script_dir="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
version_file="${script_dir}/../KICAD_VERSION"
project_dir="$1"

[[ -d "$project_dir" ]] || die "project folder not found: $project_dir"
[[ -f "$version_file" ]] || die "pinned version file not found: $version_file"
command -v kicad-cli >/dev/null || die "kicad-cli is not on PATH"
command -v python3 >/dev/null || die "python3 is not on PATH (needed for the parity gate)"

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

echo "kicad_check: kicad-cli ${actual_version}, project ${stem}, stage ${stage}, output ${out_dir}"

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
not_run=()
if [[ "$stage" == "layout" ]]; then
    run_step "drc report" kicad-cli pcb drc --format json --severity-all \
        --schematic-parity -o "${out_dir}/drc_all.json" "$pcb"
    run_step "drc gate" kicad-cli pcb drc --format report --severity-error \
        --schematic-parity --exit-code-violations -o "${out_dir}/drc_errors.rpt" "$pcb"
    # KiCad reports schematic parity problems (for example a missing
    # footprint) as warnings, which the error-level gate above lets through.
    # Fail on any parity entry in the full report.
    run_step "parity gate" python3 -c '
import json, sys
d = json.load(open(sys.argv[1]))
issues = d.get("schematic_parity", [])
for v in issues[:20]:
    print("    " + v.get("type", "?") + ": " + v.get("description", ""))
if len(issues) > 20:
    print("    ... and %d more" % (len(issues) - 20))
sys.exit(1 if issues else 0)
' "${out_dir}/drc_all.json"
else
    echo "--- drc report, drc gate, parity gate"
    echo "    NOT RUN (stage schematic: no layout yet, DRC and parity are not checked)"
    not_run+=("drc report" "drc gate" "parity gate")
fi
run_step "schematic pdf" kicad-cli sch export pdf -o "${out_dir}/${stem}_schematic.pdf" "$sch"
run_step "bom csv" kicad-cli sch export bom -o "${out_dir}/${stem}_bom.csv" "$sch"
run_step "netlist" kicad-cli sch export netlist -o "${out_dir}/${stem}.net" "$sch"

echo "==="
if [[ ${#failed[@]} -eq 0 ]]; then
    if [[ ${#not_run[@]} -eq 0 ]]; then
        echo "kicad_check: all steps passed"
    else
        echo "kicad_check: all steps that ran passed; NOT RUN (stage ${stage}): ${not_run[*]}"
    fi
    exit 0
fi
echo "kicad_check: ${#failed[@]} step(s) failed: ${failed[*]}"
echo "kicad_check: see reports in ${out_dir}"
exit 1
