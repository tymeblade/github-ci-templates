<!-- Projected from models/components/CopilotAndGovernanceDocs.sysml + contracts/mask-manifest.jsonld -->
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
