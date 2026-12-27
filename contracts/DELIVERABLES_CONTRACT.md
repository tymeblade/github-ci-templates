# DELIVERABLES CONTRACT — `tymeblade/github-ci-templates`

Every deliverable binds to a formal model and passes Gates `G1`–`G6`.

## Model-to-Artifact Binding Matrix

| ID | Artifact Path | Classification | Source Model | Satisfies |
| --- | --- | --- | --- | --- |
| `D-01` | `models/metamodel/CiTemplateMetaModel.{kerml,sysml}` | Meta-Model (Mask) | Authoritative | `I-01`, `I-03`, `I-07` |
| `D-02` | `models/project/GitHubCiTemplatesProject.{kerml,sysml}` | Project Model (Mask) | Authoritative | `I-01`–`I-07`, `S-01`–`S-10` |
| `D-03` | `models/components/*.sysml` | Component Models (Mask) | Authoritative | `S-01`–`S-08` |
| `D-04` | `contracts/{INTENTS,SPECIFICATIONS,DELIVERABLES_CONTRACT}.md`, `contracts/mask-manifest.jsonld` | Contracts & Light Manifest | Authoritative | `I-01`, `I-06`, `I-07`, `S-08`, `S-10` |
| `D-05` | `.github/workflows/reusable-ci.yml` | Projected Workflow | `ReusableCiWorkflow.sysml` | `I-02`, `I-05`, `I-06`, `S-01`, `S-03`–`S-05`, `S-07` |
| `D-06` | `.github/workflows/ci.yml`, `templates/{ci,release}.yml`, `.github/dependabot.yml` | Projected Templates & Config | `CallerAndReleaseTemplates.sysml` | `I-02`, `I-05`, `S-04`, `S-06`, `S-07`, `S-09` |
| `D-07` | `.github/copilot-instructions.md`, `templates/copilot-instructions.md`, `README.md` | Projected Governance Docs | `CopilotAndGovernanceDocs.sysml` | `I-01`, `I-03`, `I-04`, `I-07`, `S-02`, `S-08`, `S-10` |
| `D-08` | `projector/project_ci_templates.py` | Downstream Projection Tool | `CiTemplateMetaModel.sysml` | `I-01`, `S-09` |
| `D-09` | `projector/verify_models.py` | Hard-Gate Verification Suite | `GitHubCiTemplatesProject.sysml` | `I-01`, `I-05`, `I-07`, `S-08`–`S-10` |

## Fail-Closed Acceptance Gates

| Gate | Check | Pass Criterion | Failure Action |
| --- | --- | --- | --- |
| `G1` | KerML/SysML v2 integrity, Phase 2 lock, 1-to-1 manifest sync | Balanced blocks, `100%` `satisfy`, `0` orphan IDs/bindings | `-1 ABORT` |
| `G2` | JSON-LD 1.1 schema & `pyld.jsonld.expand` | `0` errors, `0` dropped keys | `-1 ABORT` |
| `G3` | Workflow AST, SHA pins, anti-masking, concurrency, `@v1.0.0` parity | `100%` 40-char SHAs, `0` `|| true`/secret leaks, `6/6` inputs | `-1 ABORT` |
| `G4` | Repo-wide zero-unmodeled-file & zero-delta convergence | `0` unmodeled files, `8/8` back-projected, `0` byte deltas | `-1 ABORT` |
| `G5` | `ICAO-ATC ⊆ ASD-STE100`, UTF-8/LF, public-boundary lock | `0` contractions/hedging/BOM/CRLF/plan names/non-self repo refs | `-1 ABORT` |
| `G6` | Adversarial runtime tests on `reusable-ci.yml` shell gates | `8/8` positive and negative input cases match expected exit codes | `-1 ABORT` |
| `R1`–`R5` | Release stage-promotion gate | Owner authorization required before any tag or release | `0 HOLD` |
