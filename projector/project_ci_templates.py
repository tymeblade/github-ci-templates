#!/usr/bin/env python3
"""Downstream platform-Python 3 stdlib projector for tymeblade/github-ci-templates.

Single Source of Truth: models/ (KerML/SysML v2) + contracts/mask-manifest.jsonld.
Edit models/ and contracts/mask-manifest.jsonld first, run `--apply`, then `--check`.
"""

from __future__ import annotations

import argparse
import json
import re
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
MANIFEST_PATH = ROOT / "contracts" / "mask-manifest.jsonld"


def load_sysml_ssot() -> dict:
    """Parse canonical runner tiers, action pins, and defaults directly from models/*.sysml."""
    proj_text = (ROOT / "models/project/GitHubCiTemplatesProject.sysml").read_text(encoding="utf-8")
    reusable_text = (ROOT / "models/components/ReusableCiWorkflow.sysml").read_text(encoding="utf-8")
    caller_text = (ROOT / "models/components/CallerAndReleaseTemplates.sysml").read_text(encoding="utf-8")

    tiers = re.findall(r'workflowLabel\s*=\s*"([^"]+)"', proj_text)
    pins = [
        {"actionRepo": repo, "commitSha": sha, "versionComment": ver}
        for repo, sha, ver in re.findall(
            r'actionRepo\s*=\s*"([^"]+)"[\s\S]*?commitSha40\s*=\s*"([0-9a-f]{40})"[\s\S]*?versionComment\s*=\s*"([^"]+)"',
            reusable_text,
        )
    ]
    def_runner = re.search(r'defaultRunnerLabel\s*=\s*"([^"]+)"', reusable_text).group(1)
    def_timeout = int(re.search(r'defaultTimeoutMinutes\s*=\s*(\d+)', reusable_text).group(1))
    rel_block = re.search(r'part\s+releaseTemplate\s*:[\s\S]*?\n    \}', caller_text).group(0)
    rel_runner = re.search(r'defaultRunnerLabel\s*=\s*"([^"]+)"', rel_block).group(1)
    rel_timeout = int(re.search(r'defaultTimeoutMinutes\s*=\s*(\d+)', rel_block).group(1))
    return {
        "runnerTierLabels": tiers,
        "actionPins": pins,
        "defaultRunner": def_runner,
        "defaultTimeoutMinutes": def_timeout,
        "releaseRunner": rel_runner,
        "releaseTimeoutMinutes": rel_timeout,
    }


def load_manifest() -> dict:
    manifest = json.loads(MANIFEST_PATH.read_text(encoding="utf-8"))
    sysml = load_sysml_ssot()
    assert [r["label"] for r in manifest["runnerTiers"]] == sysml["runnerTierLabels"], "SysML vs manifest runnerTiers drift"
    assert [{"actionRepo": p["actionRepo"], "commitSha": p["commitSha"], "versionComment": p["versionComment"]} for p in manifest["actionPins"]] == sysml["actionPins"], "SysML vs manifest actionPins drift"
    assert manifest["defaultRunner"] == sysml["defaultRunner"], "SysML vs manifest defaultRunner drift"
    assert manifest["defaultTimeoutMinutes"] == sysml["defaultTimeoutMinutes"], "SysML vs manifest defaultTimeoutMinutes drift"
    assert manifest["releaseRunner"] == sysml["releaseRunner"], "SysML vs manifest releaseRunner drift"
    assert manifest["releaseTimeoutMinutes"] == sysml["releaseTimeoutMinutes"], "SysML vs manifest releaseTimeoutMinutes drift"
    return manifest


def pin_ref(pins: dict[str, dict], repo: str, subpath: str = "") -> str:
    p = pins[repo]
    suffix = f"/{subpath}" if subpath else ""
    return f"{repo}{suffix}@{p['commitSha']} # {p['versionComment']}"


def render_reusable_ci(m: dict) -> str:
    pins = {p["actionRepo"]: p for p in m["actionPins"]}
    allowed_runners = "|".join(r["label"] for r in m["runnerTiers"])
    default_runner = m["defaultRunner"]
    default_timeout = m["defaultTimeoutMinutes"]

    return f"""# Projected from models/components/ReusableCiWorkflow.sysml + contracts/mask-manifest.jsonld
# Do not hand-edit. Update models/ and run projector/project_ci_templates.py --apply.
name: Reusable CI

on:
  workflow_call:
    inputs:
      runtime:
        description: "Runtime to configure: none, python, node, go, dotnet, java, or custom."
        required: false
        type: string
        default: none
      runtime-version:
        description: "Runtime version. Required when runtime is not none."
        required: false
        type: string
        default: ""
      runner:
        description: "GitHub-hosted runner tier: ubuntu-slim (default, 15m cap, no Docker), ubuntu-26.04-arm, ubuntu-26.04, ubuntu-24.04-arm, ubuntu-24.04, or ubuntu-latest."
        required: false
        type: string
        default: {default_runner}
      timeout-minutes:
        description: "Job timeout in minutes. Default {default_timeout}. Must be <= 15 on ubuntu-slim."
        required: false
        type: number
        default: {default_timeout}
      cache-path:
        description: "Optional cache path. Restored on all refs. Saved only on main."
        required: false
        type: string
        default: ""
      cache-key:
        description: "Cache key. Required when cache-path is non-empty."
        required: false
        type: string
        default: ""
      cache-restore-keys:
        description: "Optional newline-delimited fallback restore-keys prefix."
        required: false
        type: string
        default: ""
      setup-command:
        description: "Optional repository-specific setup command."
        required: false
        type: string
        default: ""
      install-command:
        description: "Optional dependency installation command."
        required: false
        type: string
        default: ""
      build-command:
        description: "Optional build command."
        required: false
        type: string
        default: ""
      validation-command:
        description: "Required repository test, lint, or validation command."
        required: true
        type: string

permissions:
  contents: read

jobs:
  ci:
    name: Repository checks
    runs-on: ${{{{ inputs.runner }}}}
    timeout-minutes: ${{{{ inputs.timeout-minutes }}}}
    steps:
      - name: Check out repository
        uses: {pin_ref(pins, "actions/checkout")}

      - name: Enforce CI form and runner hard gates
        env:
          RUNTIME: ${{{{ inputs.runtime }}}}
          RUNTIME_VERSION: ${{{{ inputs.runtime-version }}}}
          RUNNER: ${{{{ inputs.runner }}}}
          TIMEOUT_MINUTES: ${{{{ inputs.timeout-minutes }}}}
          CACHE_PATH: ${{{{ inputs.cache-path }}}}
          CACHE_KEY: ${{{{ inputs.cache-key }}}}
          SETUP_COMMAND: ${{{{ inputs.setup-command }}}}
          VALIDATION_COMMAND: ${{{{ inputs.validation-command }}}}
        run: |
          case "$RUNNER" in
            {allowed_runners}) ;;
            *)
              echo "::error::ABORT: Unapproved runner '$RUNNER'. Phase 1 allows: {allowed_runners}."
              exit 1
              ;;
          esac

          if [[ "$RUNNER" == "ubuntu-slim" && "$TIMEOUT_MINUTES" -gt 15 ]]; then
            echo "::error::ABORT: timeout-minutes ($TIMEOUT_MINUTES) exceeds ubuntu-slim 15-minute hard cap."
            exit 1
          fi

          if [[ -n "$CACHE_PATH" && -z "$CACHE_KEY" ]]; then
            echo "::error::ABORT: Set cache-key when cache-path is non-empty."
            exit 1
          fi

          case "$RUNTIME" in
            none|python|node|go|dotnet|java|custom) ;;
            *)
              echo "::error::ABORT: Unsupported runtime '$RUNTIME'."
              exit 1
              ;;
          esac

          if [[ -z "$VALIDATION_COMMAND" || "$VALIDATION_COMMAND" == *TODO* ]]; then
            echo "::error::ABORT: Set validation-command to a non-placeholder check."
            exit 1
          fi

          if [[ "$RUNTIME" != "none" && -z "$RUNTIME_VERSION" ]]; then
            echo "::error::ABORT: Set runtime-version when runtime is not none."
            exit 1
          fi

          if [[ "$RUNTIME" == "custom" && -z "$SETUP_COMMAND" ]]; then
            echo "::error::ABORT: Set setup-command when runtime is custom."
            exit 1
          fi

      - name: Set up Python
        if: inputs.runtime == 'python'
        uses: {pin_ref(pins, "actions/setup-python")}
        with:
          python-version: ${{{{ inputs.runtime-version }}}}

      - name: Set up Node.js
        if: inputs.runtime == 'node'
        uses: {pin_ref(pins, "actions/setup-node")}
        with:
          node-version: ${{{{ inputs.runtime-version }}}}

      - name: Set up Go
        if: inputs.runtime == 'go'
        uses: {pin_ref(pins, "actions/setup-go")}
        with:
          go-version: ${{{{ inputs.runtime-version }}}}

      - name: Set up .NET
        if: inputs.runtime == 'dotnet'
        uses: {pin_ref(pins, "actions/setup-dotnet")}
        with:
          dotnet-version: ${{{{ inputs.runtime-version }}}}

      - name: Set up Java
        if: inputs.runtime == 'java'
        uses: {pin_ref(pins, "actions/setup-java")}
        with:
          distribution: temurin
          java-version: ${{{{ inputs.runtime-version }}}}

      - name: Restore cache (read-only on PRs)
        id: cache-restore
        if: inputs.cache-path != ''
        uses: {pin_ref(pins, "actions/cache", "restore")}
        with:
          path: ${{{{ inputs.cache-path }}}}
          key: ${{{{ inputs.cache-key }}}}
          restore-keys: ${{{{ inputs.cache-restore-keys }}}}

      - name: Run custom setup
        if: inputs.setup-command != ''
        env:
          CI_COMMAND: ${{{{ inputs.setup-command }}}}
        run: bash -euo pipefail -c "$CI_COMMAND"

      - name: Install dependencies
        if: inputs.install-command != ''
        env:
          CI_COMMAND: ${{{{ inputs.install-command }}}}
        run: bash -euo pipefail -c "$CI_COMMAND"

      - name: Check patch whitespace
        run: git diff --check

      - name: Build
        if: inputs.build-command != ''
        env:
          CI_COMMAND: ${{{{ inputs.build-command }}}}
        run: bash -euo pipefail -c "$CI_COMMAND"

      - name: Test and validate
        env:
          CI_COMMAND: ${{{{ inputs.validation-command }}}}
        run: bash -euo pipefail -c "$CI_COMMAND"

      - name: Save cache (main branch only)
        if: inputs.cache-path != '' && github.ref == 'refs/heads/main' && steps.cache-restore.outputs.cache-hit != 'true'
        uses: {pin_ref(pins, "actions/cache", "save")}
        with:
          path: ${{{{ inputs.cache-path }}}}
          key: ${{{{ inputs.cache-key }}}}
"""


def render_self_test_ci(m: dict) -> str:
    return f"""# Projected from models/components/CallerAndReleaseTemplates.sysml + contracts/mask-manifest.jsonld
name: CI

on:
  pull_request:
  push:
    branches:
      - main
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: ci-${{{{ github.workflow }}}}-${{{{ github.ref }}}}
  cancel-in-progress: ${{{{ github.ref != 'refs/heads/main' }}}}

jobs:
  self-test:
    uses: ./.github/workflows/reusable-ci.yml
    with:
      runtime: none
      runner: {m["defaultRunner"]}
      timeout-minutes: 10
      validation-command: >-
        python3 projector/verify_models.py &&
        python3 projector/project_ci_templates.py --check
"""


def render_dependabot() -> str:
    return """# Projected from models/components/CallerAndReleaseTemplates.sysml + contracts/mask-manifest.jsonld
version: 2
updates:
  - package-ecosystem: github-actions
    directory: /
    schedule:
      interval: weekly
"""


def render_caller_template(m: dict) -> str:
    return f"""# Projected from models/components/CallerAndReleaseTemplates.sysml + contracts/mask-manifest.jsonld
name: CI

on:
  pull_request:
    paths-ignore:
      - "**/*.md"
      - "docs/**"
      - "LICENSE"
  push:
    branches:
      - main
    paths-ignore:
      - "**/*.md"
      - "docs/**"
      - "LICENSE"
  workflow_dispatch:

permissions:
  contents: read

concurrency:
  group: ci-${{{{ github.workflow }}}}-${{{{ github.ref }}}}
  cancel-in-progress: ${{{{ github.ref != 'refs/heads/main' }}}}

jobs:
  ci:
    uses: tymeblade/github-ci-templates/.github/workflows/reusable-ci.yml@v1.0.0
    with:
      # Select none, python, node, go, dotnet, java, or custom.
      runtime: none
      # Required when runtime is not none.
      runtime-version: ""
      # Enable runner/timeout/cache inputs after upgrading ref from @v1.0.0:
      # runner: {m["defaultRunner"]}
      # timeout-minutes: {m["defaultTimeoutMinutes"]}
      # cache-path: ""
      # cache-key: ""
      # cache-restore-keys: ""
      # Optional commands; custom runtime requires setup-command.
      setup-command: ""
      install-command: ""
      build-command: ""
      # Replace baseline command with repository tests, lint, or model verification.
      validation-command: git diff --check
"""


def render_release_template(m: dict) -> str:
    return f"""# Projected from models/components/CallerAndReleaseTemplates.sysml + contracts/mask-manifest.jsonld
name: GitHub Release

on:
  push:
    tags:
      - "v*"

permissions:
  contents: write

concurrency:
  group: release-${{{{ github.ref }}}}
  cancel-in-progress: false

jobs:
  publish:
    name: Publish source release
    runs-on: {m["releaseRunner"]}
    timeout-minutes: {m["releaseTimeoutMinutes"]}
    steps:
      - name: Create GitHub release
        env:
          GH_TOKEN: ${{{{ github.token }}}}
          TAG: ${{{{ github.ref_name }}}}
        run: gh release create "$TAG" --generate-notes --verify-tag
"""


def render_repo_copilot_instructions() -> str:
    return """<!-- Projected from models/components/CopilotAndGovernanceDocs.sysml + contracts/mask-manifest.jsonld -->
# COPILOT INSTRUCTIONS

Language profile: `ICAO-ATC ⊆ ASD-STE100`.
Any gate violation triggers `-1 ABORT`.

## Model-First Gate
- Treat `models/` and `contracts/mask-manifest.jsonld` as the Single Source of Truth.
- Do not hand-edit projected workflows, templates, or governance files directly.
- Edit `models/` and `contracts/mask-manifest.jsonld` first.
- Run `python3 projector/project_ci_templates.py --apply`.
- Run `python3 projector/verify_models.py` and confirm `0` deltas.

## Cycle Policy
- Preserve the consuming repository cycle mode.
- Enforce Autonomous Anti-Fragile Cycle as the primary default mode.
- Allow Continuous Anti-Fragile Cycle (CAC) strictly where explicitly declared.
- Maintain concurrent bidirectional flow across CI, Adaptation, and Growth.
- Keep Inner Oversight active on bounds and Outer Oversight active on invariants.
- Do not record failed validation as success.

## Runner Execution Gate
- **Phase 1 (`+1 CLEARED`):** Execute all jobs exclusively on GitHub-hosted runners.
- Default lightweight, release, and `runtime: none` jobs to `ubuntu-slim`.
- Select `ubuntu-26.04-arm` for 2-vCPU full-VM builds and Docker jobs.
- Select `ubuntu-26.04` only when x86-specific tooling is required.
- **Phase 2 (`0 HOLD`):** Do not enable self-hosted or third-party runners yet.
- Require full five-gate parity in `contracts/SPECIFICATIONS.md` before Phase 2 activation.

## Security and Contract Gates
- Lock CI jobs to `permissions: contents: read`.
- Pass zero secrets through workflow inputs or logs.
- Pin every external GitHub Action to a 40-character commit SHA.
- Preserve all six `@v1.0.0` `reusable-ci.yml` inputs.
- Forbid `|| true` failure masks and `TODO` placeholders.
- Restore caches on all refs; save caches strictly on `main`.
- Exclude all private or proprietary language repositories from this public repo.
"""


def render_template_copilot_instructions() -> str:
    return """<!-- Projected from models/components/CopilotAndGovernanceDocs.sysml + contracts/mask-manifest.jsonld -->
# COPILOT INSTRUCTIONS

Language profile: `ICAO-ATC ⊆ ASD-STE100`.
Any gate violation triggers `-1 ABORT`.

## Repository Rules
- Read `README.md`, `models/`, `contracts/`, and workflows before changing behavior.
- Treat formal models and safety bounds as authoritative over generic text.
- Preserve the repository cycle mode without silent changes.

## Cycle Policy
- **Autonomous Anti-Fragile Cycle (Primary):** Run routine work without external intelligence in the loop.
- **Continuous Anti-Fragile Cycle (CAC):** Permit authorized external intelligence strictly at declared interfaces.
- Maintain concurrent bidirectional feedback across CI, Adaptation, and Growth.
- Keep Inner Oversight active on bounds and Outer Oversight active on invariants.
- Do not record failed validation as success.
- Do not claim automated capability unless a workflow executes it.

## Runner Execution Gate
- **Phase 1 (`+1 CLEARED`):** Execute all workflows on GitHub-hosted runners.
- Default lightweight checks and releases to `ubuntu-slim` (15-minute cap, no Docker).
- Select `ubuntu-26.04-arm` for 2-vCPU full-VM builds and Docker jobs.
- Select `ubuntu-26.04` strictly for x86-only tooling.
- **Phase 2 (`0 HOLD`):** Do not add self-hosted or external runners until parity-cleared.

## Security and Validation Gates
- Lock CI workflows to `permissions: contents: read`.
- Keep secrets out of workflow inputs, prompts, artifacts, and logs.
- Pin every external GitHub Action to a 40-character commit SHA.
- Do not hide failures with `|| true` or fallback success codes.
- Protect deployments with GitHub Environments and explicit release policies.
- Exclude all private or proprietary language repositories from public templates.
"""


def render_readme(m: dict) -> str:
    return f"""<!-- Projected from models/components/CopilotAndGovernanceDocs.sysml + contracts/mask-manifest.jsonld -->
# GitHub CI/CD Templates

Model-first reusable GitHub Actions workflows and repository templates.
All contracts and docs follow `ICAO-ATC ⊆ ASD-STE100`.

## Model-First Hierarchy

| Layer | Path |
| --- | --- |
| Meta-Model | `models/metamodel/CiTemplateMetaModel.{{kerml,sysml}}` |
| Project Model | `models/project/GitHubCiTemplatesProject.{{kerml,sysml}}` |
| Component Models | `models/components/*.sysml` |
| Contracts & Mask | `contracts/{{INTENTS,SPECIFICATIONS,DELIVERABLES_CONTRACT}}.md`, `contracts/mask-manifest.jsonld` |
| Projector & Verifier | `projector/project_ci_templates.py`, `projector/verify_models.py` |

Do not hand-edit projected files directly.
Update `models/` and `contracts/mask-manifest.jsonld`, then run:

```bash
python3 projector/project_ci_templates.py --apply
python3 projector/verify_models.py
```

## Runner Tiers (Phase 1 Active, Phase 2 Hold)

| Runner Label | Specs | Docker | Cap | Use Case |
| --- | --- | --- | --- | --- |
| `ubuntu-slim` (default) | 1 vCPU, 5 GB RAM, x64 | `NEGATIVE` | 15 min | Lightweight checks, `runtime: none`, releases |
| `ubuntu-26.04-arm` | 2 vCPU, 8 GB RAM, arm64 | `AFFIRM` | 360 min | Standard 2-vCPU full-VM builds and Docker |
| `ubuntu-26.04` | 2 vCPU, 8 GB RAM, x64 | `AFFIRM` | 360 min | x86-specific toolchains only |

Phase 2 external or self-hosted backends remain in `0 HOLD`.
Activation requires full five-gate parity defined in `contracts/SPECIFICATIONS.md`.

## Onboarding

- New repository: select **Use this template**.
- Existing repository: copy `templates/ci.yml`, `templates/copilot-instructions.md`, and `.github/dependabot.yml`.
- Source releases: optionally copy `templates/release.yml` to `.github/workflows/release.yml`.

## Reusable CI Inputs

| Input | Default | Rule |
| --- | --- | --- |
| `runtime` | `none` | `none`, `python`, `node`, `go`, `dotnet`, `java`, `custom` |
| `runtime-version` | `""` | Required when `runtime != none` |
| `runner` | `{m["defaultRunner"]}` | Phase 1 GitHub-hosted allowlist |
| `timeout-minutes` | `{m["defaultTimeoutMinutes"]}` | Must be `<= 15` on `ubuntu-slim` |
| `cache-path` | `""` | Restored on all refs; saved strictly on `main` |
| `cache-key` | `""` | Required when `cache-path` is non-empty |
| `cache-restore-keys` | `""` | Optional fallback key prefixes |
| `setup-command` | `""` | Required when `runtime == custom` |
| `install-command` | `""` | Optional dependency install command |
| `build-command` | `""` | Optional build command |
| `validation-command` | *(required)* | Non-placeholder test, lint, or verification command |

## Verification and Release Gate

Run `python3 projector/verify_models.py` before every merge.
All gates `G1`–`G6` MUST return `+1 CLEARED`.
Hold all SemVer tags until `R1`–`R5` pass and the owner authorizes release.
"""


def build_projections(m: dict) -> dict[str, str]:
    return {
        ".github/workflows/reusable-ci.yml": render_reusable_ci(m),
        ".github/workflows/ci.yml": render_self_test_ci(m),
        ".github/dependabot.yml": render_dependabot(),
        "templates/ci.yml": render_caller_template(m),
        "templates/release.yml": render_release_template(m),
        ".github/copilot-instructions.md": render_repo_copilot_instructions(),
        "templates/copilot-instructions.md": render_template_copilot_instructions(),
        "README.md": render_readme(m),
    }


def main() -> int:
    parser = argparse.ArgumentParser(description="Project github-ci-templates artifacts from model mask.")
    mode = parser.add_mutually_exclusive_group(required=True)
    mode.add_argument("--apply", action="store_true", help="Write projected artifacts to disk.")
    mode.add_argument("--check", action="store_true", help="Verify zero byte-level deltas against disk.")
    args = parser.parse_args()

    manifest = load_manifest()
    projections = build_projections(manifest)

    bound_paths = {b["targetPath"] for b in manifest["projectionBindings"]}
    if set(projections.keys()) != bound_paths:
        print(f"ABORT: Projection set mismatch: {set(projections.keys()) ^ bound_paths}", file=sys.stderr)
        return 1

    deltas = []
    for rel_path, expected in sorted(projections.items()):
        target = ROOT / rel_path
        if args.apply:
            target.parent.mkdir(parents=True, exist_ok=True)
            target.write_text(expected, encoding="utf-8")
        else:
            if not target.exists():
                deltas.append(f"MISSING: {rel_path}")
            else:
                actual = target.read_text(encoding="utf-8")
                if actual != expected:
                    deltas.append(f"DELTA: {rel_path}")

    if args.check:
        if deltas:
            for d in deltas:
                print(d, file=sys.stderr)
            return 1
        print(f"ZERO-DELTA +1 CLEARED: {len(projections)}/{len(projections)} projected artifacts match mask.")
        return 0

    print(f"PROJECTED +1 CLEARED: {len(projections)}/{len(projections)} artifacts written from mask.")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
