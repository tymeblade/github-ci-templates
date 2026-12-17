# GitHub CI/CD Templates

Reusable GitHub Actions workflows for GitHub-hosted CI, with a small caller
workflow that repository owners can customize. This repository is also a
GitHub template repository.

## Start or onboard a repository

For a new repository, choose **Use this template**. GitHub copies the files as
they exist at that time, including the Copilot instructions and Dependabot
configuration. Template use is a one-time copy: later changes here do not
automatically update repositories created from it.

For an existing repository, copy [`templates/ci.yml`](templates/ci.yml) to
`.github/workflows/ci.yml`, copy
[`templates/copilot-instructions.md`](templates/copilot-instructions.md) to
`.github/copilot-instructions.md`, and copy this repository's
`.github/dependabot.yml` to the same path in the consuming repository. If the
repository publishes versioned GitHub Releases, optionally copy
[`templates/release.yml`](templates/release.yml) to
`.github/workflows/release.yml`. These files provide a starting point; they do
not synchronize existing repositories.

Edit the values under `jobs.ci.with` in the caller workflow:

| Input | What to set |
| --- | --- |
| `runtime` | `none`, `python`, `node`, `go`, `dotnet`, `java`, or `custom` |
| `runtime-version` | Required for a selected runtime, for example `3.12`, `22`, or `1.24` |
| `setup-command` | Optional setup command; required for `custom` |
| `install-command` | Optional dependency installation command |
| `build-command` | Optional build command |
| `validation-command` | Required test, lint, or other meaningful repository check |

The reusable workflow always runs `git diff --check`, then runs the required
`validation-command`. The copied caller intentionally contains a `TODO`
placeholder and fails until it is replaced with real repository tests, lint,
model validation, or another meaningful check. This prevents a clean
whitespace check from being mistaken for a passing test suite. All jobs use
GitHub-hosted runners.

The reusable workflow grants only `contents: read`, passes no secrets, and
does not deploy. Keep secrets in the calling repository and never put secret
values in workflow inputs. Commands are executable code from the repository,
so review changes to the caller workflow like any other code.

## Copilot context and review

The Copilot instructions file gives coding agents reusable repository context,
including the autonomous cycle as the default and CAC as an explicit
external-intelligence-in-cycle mode. A consuming repository should document
which mode it uses and add its own domain-specific invariants and test commands.

Copilot code review is a GitHub feature, not a job in this reusable workflow.
For personal automatic reviews, enable **Automatic Copilot code review** in
profile picture → **Copilot settings** → **Code review**. Organization owners
can configure organization or enterprise policies and rulesets. Repository
owners should also check **Settings → Actions → General** to ensure Actions
and GitHub-hosted runners are allowed; organization or enterprise policies can
override repository settings. These account and repository settings are not
copied by using a template.

Fuller project-context gathering depends on GitHub-hosted runners being
available to the repository. The consuming account must have an eligible
Copilot plan and sufficient AI-credit/Actions usage; see GitHub's [Copilot
plans](https://docs.github.com/en/copilot/get-started/plans), [agentic code
review](https://docs.github.com/en/copilot/concepts/agents/code-review), and
[Actions billing](https://docs.github.com/en/billing/concepts/product-billing/github-actions).

## CI/CD boundary

This starter implements CI: build and validation checks for pushes and pull
requests. The optional release workflow publishes a source-only GitHub Release
when a `v*` tag is pushed; it does not build binaries or deploy an application.
Add other CD steps only when the consuming repository names a GitHub
destination and defines its release policy, required permissions, and rollback
behavior. Use GitHub-hosted runners and GitHub Environments; do not introduce
self-hosted infrastructure or external cloud hosting. Protect release tags
with repository rules when the release policy requires it.

## Updating reusable workflows

The caller pins the reusable workflow to `v1.0.1`, and the reusable workflow
pins each action to a full commit SHA. This keeps changes deliberate and
reviewable. The included Dependabot configuration checks GitHub Actions
references weekly and can propose version updates. Merge a proposed update
after reviewing the workflow's changelog and CI results. Existing consumers
must adopt updates; template changes are not pushed into them.

After publishing a reusable workflow version, dispatch **CI** on `main` to run
the `published-template` smoke job against that exact tagged workflow.

## Release

Changes to `.github/workflows/reusable-ci.yml` should pass the repository's CI
workflow, then be published under a new versioned tag before updating callers.
Confirm the tag resolves to the tested commit and that the caller template
references an existing tag. Keep the reusable workflow's permissions minimal
and its inputs backward-compatible where possible.
