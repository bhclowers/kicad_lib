# Engineering doctrine

## Memory protocol (read first)

Work in this repository assumes interruption. Anything not written down did not happen.

Before starting any task, read `.claude/context/memory/learnings.md`. After finishing (or when stopping partway), record new patterns in `learnings.md`, open problems in `issues.md`, and decisions with their reasons in `decisions.md`. These files live in the repository and change through pull requests like everything else.

## No hidden branches

Code and scripts fail loudly. Exception handlers name the exceptions they catch. There are no silent fallbacks: when an input is missing or a check cannot run, the tool refuses with a diagnostic that says what was expected and what was found, instead of degrading quietly. Every loop has a clear exit condition, and a `while` loop without one is not merged. A skipped step is reported as skipped.

## DRY

Each fact lives in one place. The KiCad version is pinned once, in `KICAD_VERSION`, and the CI workflow and the check script both read it. Shared parts, design blocks, rules and scripts live in this library and are pinned by each board through its submodule commit. A board repository does not keep private copies of library parts.

## Library content rules

A symbol or footprint enters this library only after its pin mapping and land pattern are checked against the manufacturer datasheet. Each part records the datasheet URL in its `Datasheet` field and the checked datasheet revision in its description. Parts from the standard KiCad libraries are not copied here unless they are modified. Changing `KICAD_VERSION` is its own pull request, with a check run on every board that uses the library.

## Code review

Every change reaches `main` through a pull request. The author describes what changed, why, and how it was checked (ERC/DRC output, rendered outputs looked at, scripts run). A reviewer reads the diff and the rendered outputs, not only the summary. Automated checks passing is necessary but not sufficient.

## Python style

Python follows PEP 8, with type hints on public functions and docstrings that state units for every physical quantity. Scripts are self-contained: dependencies are declared, inputs and outputs are explicit arguments, and results are reproducible from the repository contents alone.
