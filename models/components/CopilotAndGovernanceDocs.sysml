package CopilotAndGovernanceDocsComponent {
    private import CiTemplateMetaModel::*;

    doc /*
     * Lossless Component Model (SysML v2) for .github/copilot-instructions.md,
     * templates/copilot-instructions.md, and README.md.
     * Encodes every ordered document section so all governance docs regenerate faithfully.
     */

    part repoCopilotDoc : GovernanceDocDef {
        attribute :>> docPath = ".github/copilot-instructions.md";
        attribute :>> title = "COPILOT INSTRUCTIONS";
        attribute :>> enforcesAutonomousPrimary = true;
        attribute :>> supportsCacOptIn = true;
        attribute :>> activeRunnerPolicy = "phase1-github-hosted-only";
        attribute :>> reservesPhase2ParitySlot = true;

        part sec01ModelFirst : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 1;
            attribute :>> heading = "Model-First Gate";
            attribute :>> contentSpec = "models/ and contracts/mask-manifest.jsonld are SSOT; forbid hand-editing projected files; run project_ci_templates.py --apply and verify_models.py with 0 deltas.";
        }
        part sec02CyclePolicy : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 2;
            attribute :>> heading = "Cycle Policy";
            attribute :>> contentSpec = "Autonomous Anti-Fragile Cycle primary; CAC opt-in where explicitly declared; bidirectional CI/Adaptation/Growth; Inner/Outer Oversight; forbid recording failure as success.";
        }
        part sec03RunnerGate : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 3;
            attribute :>> heading = "Runner Execution Gate";
            attribute :>> contentSpec = "Phase 1 (+1 CLEARED) GitHub-hosted only: default ubuntu-slim, ubuntu-26.04-arm for 2-vCPU/Docker, ubuntu-26.04 for x86-only; Phase 2 (0 HOLD) requires 5-gate parity in SPECIFICATIONS.md.";
        }
        part sec04SecurityGates : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 4;
            attribute :>> heading = "Security and Contract Gates";
            attribute :>> contentSpec = "contents: read; zero secrets in inputs/logs; 40-char SHA pins; preserve 6 @v1.0.0 inputs; forbid || true and TODO; restore all refs, save main only; exclude private language repos.";
        }
    }

    part templateCopilotDoc : GovernanceDocDef {
        attribute :>> docPath = "templates/copilot-instructions.md";
        attribute :>> title = "COPILOT INSTRUCTIONS";
        attribute :>> enforcesAutonomousPrimary = true;
        attribute :>> supportsCacOptIn = true;
        attribute :>> activeRunnerPolicy = "phase1-github-hosted-only";
        attribute :>> reservesPhase2ParitySlot = true;

        part sec01RepoRules : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 1;
            attribute :>> heading = "Repository Rules";
            attribute :>> contentSpec = "Read README.md, models/, contracts/, and workflows first; treat formal models and safety bounds as authoritative; preserve cycle mode.";
        }
        part sec02CyclePolicy : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 2;
            attribute :>> heading = "Cycle Policy";
            attribute :>> contentSpec = "Autonomous Anti-Fragile Cycle primary; CAC strictly at declared interfaces; bidirectional feedback; Inner/Outer Oversight; no false success; no unbacked automation claims.";
        }
        part sec03RunnerGate : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 3;
            attribute :>> heading = "Runner Execution Gate";
            attribute :>> contentSpec = "Phase 1 (+1 CLEARED) GitHub-hosted only: default ubuntu-slim (15m cap, no Docker), ubuntu-26.04-arm for 2-vCPU/Docker, ubuntu-26.04 for x86-only; Phase 2 (0 HOLD) held until parity-cleared.";
        }
        part sec04SecurityGates : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 4;
            attribute :>> heading = "Security and Validation Gates";
            attribute :>> contentSpec = "contents: read; zero secrets in inputs/prompts/artifacts/logs; 40-char SHA pins; forbid || true; protect deployments with GitHub Environments; exclude private language repos.";
        }
    }

    part readmeDoc : GovernanceDocDef {
        attribute :>> docPath = "README.md";
        attribute :>> title = "GitHub CI/CD Templates";
        attribute :>> enforcesAutonomousPrimary = true;
        attribute :>> supportsCacOptIn = true;
        attribute :>> activeRunnerPolicy = "phase1-github-hosted-only";
        attribute :>> reservesPhase2ParitySlot = true;

        part sec01Hierarchy : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 1;
            attribute :>> heading = "Model-First Hierarchy";
            attribute :>> contentSpec = "5-row table mapping Meta-Model, Project Model, Component Models, Contracts & Mask, Projector & Verifier; forbid hand-editing; bash commands for --apply and verify_models.py.";
        }
        part sec02RunnerTiers : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 2;
            attribute :>> heading = "Runner Tiers (Phase 1 Active, Phase 2 Hold)";
            attribute :>> contentSpec = "3-row table for ubuntu-slim (default, 1 vCPU/5 GB/x64/no Docker/15 min), ubuntu-26.04-arm (2 vCPU/8 GB/arm64/Docker/360 min), ubuntu-26.04 (2 vCPU/8 GB/x64/Docker/360 min); Phase 2 0 HOLD note.";
        }
        part sec03Onboarding : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 3;
            attribute :>> heading = "Onboarding";
            attribute :>> contentSpec = "New repo Use this template; existing repo copy templates/ci.yml, templates/copilot-instructions.md, .github/dependabot.yml; optional templates/release.yml.";
        }
        part sec04Inputs : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 4;
            attribute :>> heading = "Reusable CI Inputs";
            attribute :>> contentSpec = "11-row table documenting all 11 reusable-ci.yml inputs, defaults, and hard-gate rules.";
        }
        part sec05Verification : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 5;
            attribute :>> heading = "Verification and Release Gate";
            attribute :>> contentSpec = "Run verify_models.py before merge; gates G1-G6 MUST return +1 CLEARED; hold SemVer tags until R1-R5 pass and owner authorizes release.";
        }
    }


    part agentsDoc : GovernanceDocDef {
        attribute :>> docPath = "AGENTS.md";
        attribute :>> title = "AGENTS.md";
        attribute :>> enforcesAutonomousPrimary = true;
        attribute :>> supportsCacOptIn = true;
        attribute :>> activeRunnerPolicy = "phase1-github-hosted-only";
        attribute :>> reservesPhase2ParitySlot = true;

        part sec01SignYourOwnWork : DocSectionDef subsets sections {
            attribute :>> sectionOrder = 1;
            attribute :>> heading = "Sign your own work";
            attribute :>> contentSpec = "Owner rule (2026-12-25, authored by claude in e70a296): whoever does the work signs commits, PRs, and comments as themselves, never as tymeblade; include Author, Agent, and Co-Authored-By trailers.";
        }
    }

    part bindingRepoCopilot : ProjectionBindingDef {
        attribute :>> bindingId = "BindRepoCopilot";
        attribute :>> targetPath = ".github/copilot-instructions.md";
        attribute :>> sourceModelPath = "models/components/CopilotAndGovernanceDocs.sysml";
        attribute :>> backProjectedFromSha = "8ab9c3c";
    }
    part bindingTemplateCopilot : ProjectionBindingDef {
        attribute :>> bindingId = "BindTemplateCopilot";
        attribute :>> targetPath = "templates/copilot-instructions.md";
        attribute :>> sourceModelPath = "models/components/CopilotAndGovernanceDocs.sysml";
        attribute :>> backProjectedFromSha = "8ab9c3c";
    }
    part bindingReadme : ProjectionBindingDef {
        attribute :>> bindingId = "BindReadme";
        attribute :>> targetPath = "README.md";
        attribute :>> sourceModelPath = "models/components/CopilotAndGovernanceDocs.sysml";
        attribute :>> backProjectedFromSha = "8ab9c3c";
    }
}
