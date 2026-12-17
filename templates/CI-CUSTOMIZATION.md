# CI customization guide for maintainers and AI assistants

This document explains the supported customization surface for the starter
workflow at `.github/workflows/ci.yml`. It is operational guidance, not proof
that a repository's build, tests, deployment, or security controls are
configured. Confirm all repository-specific behavior from the repository
itself.

The companion `.github/ci-metadata.yml` is the machine-readable identity and
adoption record. Its `ai_lookup_key` identifies the repository's CI setup; it
does not attest that tests, security controls, or deployments are complete.
Keep `adoption.status` and `adoption.repository_validation` factual and update
them only when the documented evidence exists.

## Verified behavior of this template

- The caller runs for pull requests, pushes to `main`, and manual
  `workflow_dispatch`.
- The caller invokes
  `tymeblade/github-ci-templates/.github/workflows/reusable-ci.yml@v1.0.1`.
- The reusable workflow checks out the repository, optionally sets up one
  supported runtime, and optionally runs setup, dependency-install, and build
  commands.
- It always runs `git diff --check HEAD^1 HEAD` (whitespace check for the
  current commit's first-parent diff) and then the configured
  `validation-command`.
- The reusable workflow declares only `contents: read`. It does not request or
  pass secrets, write repository contents, publish artifacts, deploy, or
  configure branch protection.
- The default `validation-command: git diff --check HEAD^1 HEAD` checks patch
  whitespace only. It is not a substitute for tests, lint, compilation, or
  domain-specific validation.

These are facts about the referenced template version. If the caller changes
the reusable-workflow reference, verify the referenced file and version before
relying on this description.

## Customization form

Edit the `with` values in `.github/workflows/ci.yml`:

| Input | Purpose | Guidance |
| --- | --- | --- |
| `runtime` | Runtime setup | Use `none`, `python`, `node`, `go`, `dotnet`, `java`, or `custom`. Choose based on files and project documentation in this repository. |
| `runtime-version` | Runtime version | Required for a named runtime. Use a version supported by the project and its dependency files; do not guess. |
| `setup-command` | Extra setup | Optional shell command. Required for `custom`; state exactly why it is needed. |
| `install-command` | Dependency installation | Optional. Prefer the repository's existing lockfile and documented package-manager command. |
| `build-command` | Build or compile | Optional. Use the actual project command, if one exists. |
| `validation-command` | Tests, lint, or validation | Required. Configure at least one real, repeatable check appropriate to this repository. The whitespace check alone is not adequate ongoing validation. |

Use the smallest meaningful command set. If the repository is a specification,
documentation collection, or other non-code project, select validation that
actually applies (for example, an existing schema or link checker) rather than
adding an unrelated language runtime.

## Instructions for AI assistants

Before proposing or making a change:

1. Read this guide and the current workflow in the target repository.
2. Inspect the repository's manifests, lockfiles, scripts, tests, and setup
   documentation. Use those files as evidence for runtime versions and
   commands.
3. Distinguish observed facts from suggestions. Cite the file or existing
   command that supports each repository-specific choice.
4. If the evidence does not establish a safe command or version, do not invent
   one. Leave the field unchanged and ask the maintainer, or describe the
   uncertainty in the pull request.
5. After editing, validate YAML syntax and run relevant checks when feasible.
   Report exactly what ran and what could not be verified.

Do not claim that CI is comprehensive, secure, passing, or production-ready
just because this workflow exists or its placeholder check passes.

## What maintainers may customize

- Select a supported runtime and a repository-supported version.
- Add repository-specific setup, install, build, and validation commands.
- Add additional jobs or checks after reviewing their permissions, triggers,
  maintenance cost, and effects on pull requests.
- Update the reusable-workflow version intentionally after reviewing its
  changes and verifying compatibility.

## What this template does not do

- It does not deploy, release, publish packages, or modify repository settings.
- It does not create secrets, tokens, environments, branch protections, or
  required status checks.
- It does not enable CodeQL, dependency review, secret scanning, or other
  security products.
- It does not infer a project's real test/build command from the fact that a
  workflow run succeeded.

Add these capabilities only through a separately reviewed change with
appropriate repository-specific design and authorization.

## Must always do

- Keep `permissions` least-privilege. Add a permission only when a specific
  step needs it; explain the need in the pull request.
- Use repository evidence for commands, runtime versions, and dependency
  installation.
- Keep secrets out of workflow YAML, command-line arguments, logs, artifacts,
  and pull-request content. Use GitHub's protected secret/environment features
  only when a separately reviewed workflow genuinely requires them.
- Review every shell command and action executed by CI as executable code.
- Use pull requests for workflow changes and verify the resulting checks before
  merging.
- Be explicit about failed, skipped, unavailable, or unverified checks.

## Must never do

- Never invent package scripts, test paths, runtime versions, credentials,
  environment names, deployment targets, or security guarantees.
- Never print, commit, echo, or transmit secret values.
- Never run untrusted pull-request code with write permissions or secrets.
- Never use `pull_request_target` to check out and execute untrusted
  pull-request code.
- Never add deployment, release, publication, destructive, or external
  write-capable steps to this starter without a separate design and explicit
  maintainer approval.
- Never broaden `GITHUB_TOKEN` permissions to make a failing workflow
  convenient.
- Never replace or bypass existing repository checks without understanding
  their purpose and getting maintainer review.

## Should and should not

- **Should:** Prefer existing package managers, lockfiles, scripts, and
  documented local developer commands.
- **Should:** Keep CI deterministic, bounded with timeouts, and safe to rerun.
- **Should:** Pin third-party actions to full commit SHAs when practical and
  follow the repository's action-update policy.
- **Should not:** Add a dependency, service, cache, matrix, or third-party
  action unless it provides a needed check and its maintenance/security costs
  are understood.
- **Should not:** treat a green placeholder run as evidence that the actual
  application builds or tests correctly.
- **Should not:** suppress failures with `|| true`, broad `continue-on-error`,
  or success-shaped fallbacks.

## Shell command safety

The reusable workflow executes configured commands in Bash. Only put
maintainer-reviewed, repository-owned commands in these inputs. Do not build
commands from pull-request titles, branch names, issue text, commit messages,
or other untrusted input. Avoid downloading and executing remote scripts;
prefer reviewed, versioned dependencies and actions. A workflow with
`contents: read` can still execute arbitrary code on its runner, so read-only
permissions do not make an unsafe command harmless.

## Completion checklist

- [ ] `.github/ci-metadata.yml` identifies the correct owner/repository and
      uses the stable key format `urn:github-ci:OWNER/REPOSITORY`.
- [ ] Metadata does not claim project-specific checks are configured or
      verified until they have actually been added and run.
- [ ] Runtime and version are supported by repository evidence, or `none` is
      appropriate.
- [ ] Install/build commands match the repository's documented tooling.
- [ ] `validation-command` runs a real, relevant, repeatable check.
- [ ] No secrets or unnecessary permissions are introduced.
- [ ] The workflow parses and its pull-request run was inspected.
- [ ] The pull request states what was verified and what remains unverified.
