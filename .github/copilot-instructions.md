# Copilot instructions

## Repository purpose

This repository provides reusable GitHub-hosted CI building blocks. Treat the
workflows, their documented inputs, and their versioning policy as public
interfaces used by downstream repositories.

## Cycle model

- Preserve the consuming repository's explicitly documented cycle mode.
- Treat the Autonomous Anti-Fragile Cycle as the primary/default mode: routine
  cycle work must not depend on a human or other external intelligence. Outside
  intelligence may participate at cycle boundaries, but not in the routine
  cycle.
- In the Continuous Anti-Fragile Cycle (CAC) mode, an authorized external
  intelligence may participate inside the cycle only where the repository
  explicitly defines that interface. A biological human is not a default
  requirement.
- Preserve the logical CI → Adaptation → Growth → CI cycle. Its stages may run
  concurrently and asynchronously; keep state and feedback flowing in both
  directions rather than treating each stage as an isolated hand-off.
- Keep Inner Oversight (bounds and verification) active across the cycle and
  Outer Oversight focused on invariants, drift, and stressor-harvesting health.
  A failed invariant or validation must not be recorded as success.
- Treat anti-fragility as evidence of retained improvement from stressors, not
  merely recovery or logging. Preserve tests, measurements, reversible changes,
  and evidence-backed learning where the repository implements them.
- Do not claim an automated capability exists unless a workflow or GitHub
  feature actually implements it.

## GitHub-only execution

- Use GitHub Actions on GitHub-hosted runners. Do not introduce self-hosted
  runners, local execution requirements, external cloud hosting, or calls to
  external model APIs.
- Prefer native GitHub capabilities such as Actions, pull requests, issues,
  Dependabot, and Copilot code review. Do not hard-code model names or assume a
  model is available through Copilot; availability is controlled by GitHub and
  account or organization policy.
- Keep permissions least-privilege, default to read-only CI, and never pass
  secrets through workflow inputs or print them in logs.
- Pin third-party and GitHub-owned actions to full commit SHAs, with a version
  comment; rely on Dependabot to propose reviewed updates.
- Keep deployments opt-in and specific to a documented GitHub destination.
  Use protected GitHub Environments for production credentials or other
  irreversible actions.

## Workflow changes

- Preserve the reusable workflow's input contract and document breaking
  changes.
- Keep the caller workflow's validation meaningful for the consuming
  repository. Do not hide failures with `|| true`, broad catches, or success
  fallbacks.
- Run all checks on GitHub-hosted runners and keep artifacts within GitHub.
- Read the README and relevant workflow/template files before changing behavior.
  Update onboarding and versioning guidance when the public template changes.
