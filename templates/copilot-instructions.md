# Copilot instructions

## Understand this repository

- Read the README, relevant docs, workflows, tests, and existing instructions
  before changing behavior.
- Follow the cycle mode declared by this repository. Do not infer or silently
  change its participation model.
- Treat repository-specific interfaces, safety bounds, and validation rules as
  authoritative over generic cycle descriptions.

## Cycle participation

- **Autonomous Anti-Fragile Cycle (primary/default):** routine cycle work runs
  without a human or external intelligence in the loop. Outside intelligence
  may participate at the cycle boundaries described by the repository.
- **Continuous Anti-Fragile Cycle (CAC):** an authorized external intelligence
  may participate directly in the cycle where the repository defines that
  integration. Human participation is optional, not a default runtime
  dependency.
- If the repository does not specify a mode, preserve autonomous operation and
  do not add an external participant by assumption.
- Preserve the logical CI → Adaptation → Growth → CI cycle. Stages may run
  concurrently and asynchronously; maintain bidirectional state and feedback
  rather than forcing isolated, sequential hand-offs.
- Keep Inner Oversight (bounds and verification) active across the cycle and
  Outer Oversight focused on invariants, drift, and stressor-harvesting health.
  Failed validation must not be recorded as success.
- Treat anti-fragility as measured, retained improvement from stressors, not
  just recovery or logging. Keep tests, evidence, reversible changes, and
  retained lessons connected where the repository implements them.
- Do not describe conceptual stages as implemented automation unless GitHub
  workflows or features actually run them.

## GitHub-only operation

- Run automation on GitHub Actions GitHub-hosted runners. Do not add local-runner
  requirements, self-hosted runners, external cloud hosting, or calls to
  external model APIs.
- Prefer native GitHub services, including Actions, pull requests, issues,
  repository artifacts, Dependabot, and Copilot features.
- Use only models and agent capabilities actually exposed by the repository's
  GitHub Copilot plan and policy. Do not hard-code provider or model names into
  workflows.
- Use least-privilege workflow permissions. Keep secrets out of prompts,
  artifacts, and logs. Do not suppress failed checks.
- Pin GitHub Actions to full commit SHAs and let Dependabot propose reviewed
  updates.
- Keep deployments opt-in and GitHub-destination-specific. Protect production
  credentials and irreversible operations with GitHub Environments and the
  repository's documented release policy.

## Context and validation

- Use this file together with the repository's README, docs, tests, and
  workflow configuration; it is guidance, not a substitute for project context.
- Preserve and extend meaningful tests and validation. A whitespace check alone
  is not a substitute for the repository's tests, lint, or model validation.
- Make changes that can be reviewed and reversed, and record lessons or
  validation results using the repository's established GitHub-based process.
