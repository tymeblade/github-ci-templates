package ContractsAndManifestComponent {
    private import CiTemplateMetaModel::*;

    doc /*
     * Lossless Component Model (SysML v2) for contracts/ governance documents
     * and the machine-readable JSON-LD 1.1 mask manifest.
     */

    part intentsContract : ContractArtifactDef {
        attribute :>> artifactPath = "contracts/INTENTS.md";
        attribute :>> formatKind = "markdown-icao-atc-ste100";

        part sec01Intents : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 1;
            attribute :>> heading = "Project Intents (I-01 to I-07)";
            attribute :>> contentSpec = "Declare I-01 Model-First SSOT, I-02 Cost-Aware Tiered Runners, I-03 Phase 1 Hosted + Phase 2 Parity Hold, I-04 Autonomous Primary / CAC Opt-In, I-05 Least-Privilege SHA-Pinned, I-06 Backward-Compatible Public Contract, I-07 Controlled English and Public Boundary.";
        }
    }

    part specificationsContract : ContractArtifactDef {
        attribute :>> artifactPath = "contracts/SPECIFICATIONS.md";
        attribute :>> formatKind = "markdown-icao-atc-ste100";

        part sec01Specs : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 1;
            attribute :>> heading = "Specifications (S-01 to S-10)";
            attribute :>> contentSpec = "Declare S-01 Runner Tier Allowlist, S-02 Phase 2 Parity Invariants (P2-01..P2-05), S-03 Reusable CI Input Contract, S-04 Timeout and Slim Cap Guard, S-05 Cache Cap Protection, S-06 Trigger/Concurrency/Paths, S-07 SHA Pinning and Permissions, S-08 Back-Projection Completeness, S-09 Zero-Delta Self-Test, S-10 Controlled English Hard Gate.";
        }
    }

    part deliverablesContract : ContractArtifactDef {
        attribute :>> artifactPath = "contracts/DELIVERABLES_CONTRACT.md";
        attribute :>> formatKind = "markdown-icao-atc-ste100";

        part sec01Deliverables : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 1;
            attribute :>> heading = "Deliverables Contract (D-01 to D-09) and Release Gates (R1-R5)";
            attribute :>> contentSpec = "Declare D-01..D-09 acceptance matrix and R1-R5 fail-closed release hold gates.";
        }
    }

    part maskManifest : ContractArtifactDef {
        attribute :>> artifactPath = "contracts/mask-manifest.jsonld";
        attribute :>> formatKind = "json-ld-1.1";

        part sec01Schema : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 1;
            attribute :>> heading = "JSON-LD 1.1 Mask Manifest Schema";
            attribute :>> contentSpec = "Namespace https://tymeblade.dev/ns/github-ci-templates#; 18 required top-level keys (@context, id, type, name, version, baselineCommit, activePolicyPhase, languageProfile, defaultRunner, defaultTimeoutMinutes, releaseRunner, releaseTimeoutMinutes, intents, specifications, deliverables, runnerTiers, actionPins, projectionBindings).";
        }
    }
}
