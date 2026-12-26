# INTENTS — `tymeblade/github-ci-templates`

All statements use `ICAO-ATC ⊆ ASD-STE100` Controlled Technical English.
Violation of any intent triggers `-1 ABORT`.

| ID | Directive | Hard Gate |
| --- | --- | --- |
| `I-01` | Project all repository artifacts from `models/` and `contracts/mask-manifest.jsonld`. | `FAIL CLOSED` on unmodeled files or projection deltas. |
| `I-02` | Default lightweight and release jobs to `ubuntu-slim`. Provide opt-in `ubuntu-26.04-arm` and `ubuntu-26.04` tiers. | `FAIL CLOSED` on unapproved runner labels. |
| `I-03` | Enforce GitHub-hosted runners in Phase 1. Reserve a Phase 2 parity slot for transparent external backends. | `HOLD` Phase 2 until all 5 parity invariants pass. |
| `I-04` | Enforce Autonomous Anti-Fragile Cycle as primary mode. Allow CAC only where explicitly declared. | `NEGATIVE` on implicit external-intelligence hooks. |
| `I-05` | Enforce `contents: read` default permissions, 40-char SHA action pins, and zero failure masking. | `ABORT` on unpinned actions or `|| true` masks. |
| `I-06` | Preserve all six `@v1.0.0` `reusable-ci.yml` inputs for downstream callers. | `ABORT` on removed or renamed `@v1.0.0` inputs. |
| `I-07` | Enforce `ICAO-ATC ⊆ ASD-STE100` Controlled English across contracts and docs. Exclude all private proprietary language repos. | `ABORT` on hedging, contractions, plan-specific text, or private-repo references. |
