<!-- Projected from models/components/CopilotAndGovernanceDocs.sysml + contracts/mask-manifest.jsonld -->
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
