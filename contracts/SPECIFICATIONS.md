# SPECIFICATIONS — `tymeblade/github-ci-templates`

All specifications enforce hard fail-closed gates (`+1 CLEARED` / `0 HOLD` / `-1 ABORT`).

## S-01 — Runner Tier Allowlist (Phase 1 Active)

| Tier ID | Label | Arch | vCPU | RAM | Hard Cap | Docker | Gate Status |
| --- | --- | --- | --- | --- | --- | --- | --- |
| `slim` (default) | `ubuntu-slim` | `x64` | `1` | `5 GB` | `15 min` | `NEGATIVE` | `+1 CLEARED` |
| `arm64_lts` | `ubuntu-26.04-arm` | `arm64` | `2` | `8 GB` | `360 min` | `AFFIRM` | `+1 CLEARED` |
| `x64_lts` | `ubuntu-26.04` | `x64` | `2` | `8 GB` | `360 min` | `AFFIRM` | `+1 CLEARED` |
| `arm64_prev` | `ubuntu-24.04-arm` | `arm64` | `2` | `8 GB` | `360 min` | `AFFIRM` | `+1 CLEARED` |
| `x64_prev` | `ubuntu-24.04` | `x64` | `2` | `8 GB` | `360 min` | `AFFIRM` | `+1 CLEARED` |
| `x64_latest` | `ubuntu-latest` | `x64` | `2` | `8 GB` | `360 min` | `AFFIRM` | `+1 CLEARED` |

- `reusable-ci.yml` MUST reject any `inputs.runner` outside this allowlist with exit code `1`.

## S-02 — Phase 2 Transparent External Backend Parity Invariant (`0 HOLD`)
Any future external or self-hosted backend MUST pass all five gates before Phase 2 activation:
1. Provision a fresh ephemeral workspace per job with zero retained state.
2. Select the backend solely through `inputs.runner` with zero workflow-step forks.
3. Match GitHub-hosted `bash -euo pipefail`, exit codes, and `GITHUB_*` environment variables.
4. Restrict execution strictly to private repositories.
5. Enforce identical least-privilege token scopes and zero secret leakage.

## S-03 — Reusable CI Input Contract
- Preserve all six `@v1.0.0` inputs: `runtime`, `runtime-version`, `setup-command`, `install-command`, `build-command`, `validation-command`.
- Provide five optional inputs: `runner` (`ubuntu-slim`), `timeout-minutes` (`15`), `cache-path` (`""`), `cache-key` (`""`), `cache-restore-keys` (`""`).

## S-04 — Timeout & Slim-Cap Hard Gate
- Bind `timeout-minutes: ${{ inputs.timeout-minutes }}` in `reusable-ci.yml`.
- Abort immediately if `inputs.runner == 'ubuntu-slim'` and `inputs.timeout-minutes > 15`.
- Lock `templates/release.yml` to `runs-on: ubuntu-slim` and `timeout-minutes: 5`.

## S-05 — Cache-Cap Protection Gate
- Require non-empty `cache-key` when `cache-path` is non-empty.
- Restore caches on all refs using SHA-pinned `actions/cache/restore`.
- Save caches strictly when `github.ref == 'refs/heads/main'` and `cache-hit != 'true'`.

## S-06 — Trigger, Concurrency & Path-Filter Gate
- Trigger callers on `pull_request`, `push` (`branches: [main]`), and `workflow_dispatch`.
- Set `cancel-in-progress: ${{ github.ref != 'refs/heads/main' }}`.
- Include `paths-ignore` for `**/*.md`, `docs/**`, and `LICENSE` in `templates/ci.yml`.

## S-07 — Action SHA Pinning & Least-Privilege Gate
- Pin every external `uses:` action to a 40-character hexadecimal commit SHA.
- Lock CI workflows to `permissions: contents: read`.
- Lock `templates/release.yml` to `permissions: contents: write`.

## S-08 — Back-Projection Completeness Gate
- Model and bind all 8 baseline files from `main @ 8ab9c3c` in `models/components/*.sysml` and `contracts/mask-manifest.jsonld`.

## S-09 — Deterministic Zero-Delta Projection Gate
- Execute `python3 projector/verify_models.py` and `python3 projector/project_ci_templates.py --check` in `.github/workflows/ci.yml`.
- Fail CI on any byte-level delta between model output and repository files.

## S-10 — Controlled English & Public Boundary Exclusion Gate
- Write all contracts and projected docs strictly within `AllowedNL = L_ICAO-ATC ∩ L_ASD-STE100`.
- Enforce sentence ceilings: procedural bullets `<= 20` words, descriptive sentences `<= 25` words.
- Forbid contractions, vague modal hedging, billing-plan names, and private-repository references.
