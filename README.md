# GitHub CI Templates

Reusable GitHub Actions CI for personal repositories, with a small caller
workflow that repository owners can customize.

## Onboard a repository

Copy [`templates/ci.yml`](templates/ci.yml) to `.github/workflows/ci.yml` in the
repository and copy
[`templates/CI-CUSTOMIZATION.md`](templates/CI-CUSTOMIZATION.md) to
`.github/CI-CUSTOMIZATION.md`. Also copy
[`templates/ci-metadata.yml`](templates/ci-metadata.yml) to
`.github/ci-metadata.yml`, replacing the owner/repository placeholders. The
guide is written for both maintainers and AI assistants: it documents
customization options, constraints, and rules against guessing
repository-specific commands. Edit the values under `jobs.ci.with`:

| Input | What to set |
| --- | --- |
| `runtime` | `none`, `python`, `node`, `go`, `dotnet`, `java`, or `custom` |
| `runtime-version` | Required for a selected runtime, for example `3.12`, `22`, or `1.24` |
| `setup-command` | Optional setup command; required for `custom` |
| `install-command` | Optional dependency installation command |
| `build-command` | Optional build command |
| `validation-command` | Required test, lint, or other meaningful repository check |

The reusable workflow checks whitespace in the current commit's first-parent
diff; replace or extend the starter's baseline validation command with checks
appropriate to the repository. The reusable workflow fails clearly if the
required validation command is missing or still contains `TODO`.

The reusable workflow grants only `contents: read`, passes no secrets, and
does not deploy. Keep secrets in the calling repository and never put secret
values in workflow inputs. Commands are executable code from the repository,
so review changes to the caller workflow like any other code.

The metadata file provides a stable AI lookup key and explicitly distinguishes
template onboarding from verified project coverage. Keep its status accurate;
do not label project validation as configured or verified until repository
checks have actually been added and run.

The template's `@v1.0.1` reference pins the reusable workflow version. Update
that reference deliberately when adopting a newer release.

## Release

Changes to `.github/workflows/reusable-ci.yml` should be tested through the
repository's own CI workflow and published as a new versioned tag before
updating callers. The workflow fetches full history so it can reliably check
the current commit's first-parent diff for whitespace errors.