<!-- Projected from models/components/CopilotAndGovernanceDocs.sysml + contracts/mask-manifest.jsonld -->
# GitHub CI/CD Templates

Model-first reusable GitHub Actions workflows and repository templates.
All contracts and docs follow `ICAO-ATC ⊆ ASD-STE100`.

## Model-First Hierarchy

| Layer | Path |
| --- | --- |
| Meta-Model | `models/metamodel/CiTemplateMetaModel.{kerml,sysml}` |
| Project Model | `models/project/GitHubCiTemplatesProject.{kerml,sysml}` |
| Component Models | `models/components/*.sysml` |
| Contracts & Mask | `contracts/{INTENTS,SPECIFICATIONS,DELIVERABLES_CONTRACT}.md`, `contracts/mask-manifest.jsonld` |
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
| `runner` | `ubuntu-slim` | Phase 1 GitHub-hosted allowlist |
| `timeout-minutes` | `15` | Must be `<= 15` on `ubuntu-slim` |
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
