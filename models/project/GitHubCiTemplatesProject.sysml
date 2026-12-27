package GitHubCiTemplatesProject {
    private import CiTemplateMetaModel::*;
    private import ReusableCiWorkflowComponent::*;
    private import CallerAndReleaseTemplatesComponent::*;
    private import CopilotAndGovernanceDocsComponent::*;
    private import ProjectorAndVerifierComponent::*;
    private import ContractsAndManifestComponent::*;

    doc /*
     * Complete Project Model (SysML v2) for tymeblade/github-ci-templates.
     * Models all 6 runner tiers linked to activeBackend, all 5 Phase 2 parity
     * invariants composed inside reservedPhase2Backend, executable requirement
     * constraints for every Intent (I-01..I-07), Specification (S-01..S-10),
     * and Deliverable (D-01..D-09), and valid SysML v2 satisfy bindings.
     */

    // --- Executable Intent Requirement Definitions ---
    requirement def I_01_ModelFirstSSOT {
        doc /* Project all repository artifacts deterministically from formal models. */
        subject tool : ToolArtifactDef;
        require constraint { tool.supportsCheckMode and tool.supportsApplyMode and tool.projectionTargetCount == 8 }
    }
    requirement def I_02_CostAwareTieredRunners {
        doc /* Default to ubuntu-slim with 15-minute cap; offer ubuntu-26.04-arm and ubuntu-26.04 tiers. */
        subject wf : WorkflowArtifactDef;
        require constraint { wf.defaultRunnerLabel == "ubuntu-slim" and wf.defaultTimeoutMinutes <= 15 }
    }
    requirement def I_03_Phase1HostedWithPhase2Parity {
        doc /* Hold Phase 2 external backend inactive until transparent runs-on parity and private-only bounds hold. */
        subject backend : ExecutionBackendDef;
        require constraint {
            not backend.isActivePhase and
            not backend.isGitHubHosted and
            backend.requiresPrivateRepoOnly and
            backend.ephemeralCleanWorkspace and
            backend.transparentRunsOnParity
        }
    }
    requirement def I_04_AutonomousPrimaryCacOptIn {
        doc /* Enforce Autonomous Anti-Fragile Cycle primary and explicit opt-in CAC. */
        subject docArtifact : GovernanceDocDef;
        require constraint {
            docArtifact.enforcesAutonomousPrimary and
            docArtifact.supportsCacOptIn and
            docArtifact.reservesPhase2ParitySlot
        }
    }
    requirement def I_05_LeastPrivilegeShaPinned {
        doc /* Enforce contents: read, 40-char SHA pins, and fail-closed verification. */
        subject gate : VerificationGateDef;
        require constraint { gate.failClosed and gate.enforcesShaPins }
    }
    requirement def I_06_BackwardCompatiblePublicContract {
        doc /* Preserve all six v1.0.0 reusable-ci.yml inputs without breaking callers. */
        subject wf : WorkflowArtifactDef;
        require constraint { wf.v1InputCount == 6 and wf.inputCount >= 6 }
    }
    requirement def I_07_ControlledEnglishAndPublicBoundary {
        doc /* Enforce ICAO-ATC subset ASD-STE100 word caps, fail-closed gating, and public-repo exclusion. */
        subject policy : NaturalLanguagePolicyDef;
        require constraint {
            policy.baseStandard == "ASD-STE100" and
            policy.maxProceduralWords <= 20 and
            policy.maxDescriptiveWords <= 25 and
            policy.failClosedOnViolation and
            policy.excludePrivateLanguageRepos
        }
    }

    // --- Executable Specification Requirement Definitions ---
    requirement def S_01_RunnerTierAllowlist {
        doc /* Fail closed on unapproved inputs.runner labels in step 2. */
        subject step : WorkflowStepDef;
        require constraint { step.stepOrder == 2 and step.enforcesRunnerAllowlist }
    }
    requirement def S_02_Phase2BackendParityInvariant {
        doc /* Hold Phase 2 backends inactive with all five parity invariants defined. */
        subject backend : ExecutionBackendDef;
        require constraint { not backend.isActivePhase and backend.parityInvariantCount == 5 }
    }
    requirement def S_03_ReusableCiInputContract {
        doc /* Preserve six v1.0.0 inputs and expose five optimization inputs (11 total). */
        subject wf : WorkflowArtifactDef;
        require constraint { wf.v1InputCount == 6 and wf.inputCount == 11 and wf.stepCount == 14 }
    }
    requirement def S_04_TimeoutAndSlimCapGuard {
        doc /* Abort if ubuntu-slim exceeds 15-minute hard cap. */
        subject step : WorkflowStepDef;
        require constraint { step.enforcesSlimTimeoutCap }
    }
    requirement def S_05_CacheCapProtection {
        doc /* Restore cache on all refs; save strictly on main branch. */
        subject step : WorkflowStepDef;
        require constraint { step.savesCacheOnlyOnMain and step.stepOrder == 14 }
    }
    requirement def S_06_TriggerConcurrencyPaths {
        doc /* Caller template uses paths-ignore and least-privilege contents: read. */
        subject wf : WorkflowArtifactDef;
        require constraint { wf.usesPathsIgnore and wf.permissionsScope == "contents: read" }
    }
    requirement def S_07_ShaPinningAndPermissions {
        doc /* Pin all 7 external actions to 40-char SHAs and enforce contents: read. */
        subject wf : WorkflowArtifactDef;
        require constraint { wf.shaPinCount == 7 and wf.permissionsScope == "contents: read" }
    }
    requirement def S_08_BackProjectionCompleteness {
        doc /* Enforce zero unmodeled files and zero projection drift via fail-closed gate G4. */
        subject gate : VerificationGateDef;
        require constraint { gate.failClosed and gate.enforcesZeroUnmodeled }
    }
    requirement def S_09_ZeroDeltaSelfTest {
        doc /* Run self-test CI on ubuntu-slim within 10-minute cap and contents: read. */
        subject wf : WorkflowArtifactDef;
        require constraint {
            wf.defaultRunnerLabel == "ubuntu-slim" and
            wf.defaultTimeoutMinutes <= 10 and
            wf.permissionsScope == "contents: read"
        }
    }
    requirement def S_10_ControlledEnglishHardGate {
        doc /* Fail closed on contractions, hedging, plan names, or non-self refs via gate G5. */
        subject gate : VerificationGateDef;
        require constraint { gate.failClosed and gate.enforcesControlledEnglish }
    }

    // --- Executable Deliverable Requirement Definitions ---
    requirement def D_01_MetaModelDeliverable {
        doc /* models/metamodel/CiTemplateMetaModel.{kerml,sysml} */
        subject m : ModelArtifactDef;
        require constraint { m.layerKind == "metamodel" and m.fileCount == 2 }
    }
    requirement def D_02_ProjectModelDeliverable {
        doc /* models/project/GitHubCiTemplatesProject.{kerml,sysml} */
        subject m : ModelArtifactDef;
        require constraint { m.layerKind == "project" and m.fileCount == 2 }
    }
    requirement def D_03_ComponentModelsDeliverable {
        doc /* models/components/*.sysml */
        subject m : ModelArtifactDef;
        require constraint { m.layerKind == "components" and m.fileCount == 5 }
    }
    requirement def D_04_ContractsAndManifestDeliverable {
        doc /* contracts/mask-manifest.jsonld */
        subject c : ContractArtifactDef;
        require constraint { c.formatKind == "json-ld-1.1" }
    }
    requirement def D_05_ReusableCiDeliverable {
        doc /* .github/workflows/reusable-ci.yml */
        subject wf : WorkflowArtifactDef;
        require constraint { wf.defaultRunnerLabel == "ubuntu-slim" and wf.stepCount == 14 }
    }
    requirement def D_06_CallerReleaseConfigDeliverable {
        doc /* templates/release.yml locked to ubuntu-slim and 5-minute timeout. */
        subject wf : WorkflowArtifactDef;
        require constraint { wf.defaultRunnerLabel == "ubuntu-slim" and wf.defaultTimeoutMinutes == 5 and wf.stepCount == 1 }
    }
    requirement def D_07_GovernanceDocsDeliverable {
        doc /* .github/copilot-instructions.md, templates/copilot-instructions.md, README.md */
        subject docArtifact : GovernanceDocDef;
        require constraint { docArtifact.activeRunnerPolicy == "phase1-github-hosted-only" }
    }
    requirement def D_08_ProjectorDeliverable {
        doc /* projector/project_ci_templates.py */
        subject tool : ToolArtifactDef;
        require constraint { tool.supportsCheckMode and tool.supportsApplyMode }
    }
    requirement def D_09_VerifierDeliverable {
        doc /* projector/verify_models.py enforcing 6 gates and 8 adversarial runtime cases. */
        subject tool : ToolArtifactDef;
        require constraint { tool.supportsCheckMode and tool.gateCount == 6 and tool.adversarialCaseCount == 8 }
    }

    // --- Model Layer Artifacts ---
    part metaModelDeliverable : ModelArtifactDef {
        attribute :>> artifactPath = "models/metamodel/CiTemplateMetaModel.{kerml,sysml}";
        attribute :>> layerKind = "metamodel";
        attribute :>> languageKind = "kerml+sysmlv2";
        attribute :>> fileCount = 2;
    }
    part projectModelDeliverable : ModelArtifactDef {
        attribute :>> artifactPath = "models/project/GitHubCiTemplatesProject.{kerml,sysml}";
        attribute :>> layerKind = "project";
        attribute :>> languageKind = "kerml+sysmlv2";
        attribute :>> fileCount = 2;
    }
    part componentModelsDeliverable : ModelArtifactDef {
        attribute :>> artifactPath = "models/components/*.sysml";
        attribute :>> layerKind = "components";
        attribute :>> languageKind = "sysmlv2";
        attribute :>> fileCount = 5;
    }

    // --- Active Policies ---
    part nlPolicy : NaturalLanguagePolicyDef {
        attribute :>> baseStandard = "ASD-STE100";
        attribute :>> additiveOverlay = "ICAO-Standard-ATC-English";
        attribute :>> maxProceduralWords = 20;
        attribute :>> maxDescriptiveWords = 25;
        attribute :>> failClosedOnViolation = true;
        attribute :>> excludePrivateLanguageRepos = true;
    }

    part activeBackend : ExecutionBackendDef {
        attribute :>> backendId = "github-hosted-phase1";
        attribute :>> isGitHubHosted = true;
        attribute :>> isActivePhase = true;
        attribute :>> requiresPrivateRepoOnly = false;
        attribute :>> ephemeralCleanWorkspace = true;
        attribute :>> transparentRunsOnParity = true;
        attribute :>> parityInvariantCount = 0;
    }

    part reservedPhase2Backend : ExecutionBackendDef {
        attribute :>> backendId = "external-parity-phase2-reserved";
        attribute :>> isGitHubHosted = false;
        attribute :>> isActivePhase = false;
        attribute :>> requiresPrivateRepoOnly = true;
        attribute :>> ephemeralCleanWorkspace = true;
        attribute :>> transparentRunsOnParity = true;
        attribute :>> parityInvariantCount = 5;

        // --- All 5 Phase 2 Backend Parity Invariants ---
        part p2Inv01 : ParityInvariantDef subsets parityInvariants {
            attribute :>> invariantId = "P2-01";
            attribute :>> ruleSummary = "Ephemeral clean workspace per job with zero retained state.";
            attribute :>> mandatoryForPhase2 = true;
        }
        part p2Inv02 : ParityInvariantDef subsets parityInvariants {
            attribute :>> invariantId = "P2-02";
            attribute :>> ruleSummary = "Selected solely via inputs.runner with zero workflow-step forks.";
            attribute :>> mandatoryForPhase2 = true;
        }
        part p2Inv03 : ParityInvariantDef subsets parityInvariants {
            attribute :>> invariantId = "P2-03";
            attribute :>> ruleSummary = "Identical bash -euo pipefail, exit codes, and GITHUB_* env vars.";
            attribute :>> mandatoryForPhase2 = true;
        }
        part p2Inv04 : ParityInvariantDef subsets parityInvariants {
            attribute :>> invariantId = "P2-04";
            attribute :>> ruleSummary = "Private repositories only; never attached to public repos.";
            attribute :>> mandatoryForPhase2 = true;
        }
        part p2Inv05 : ParityInvariantDef subsets parityInvariants {
            attribute :>> invariantId = "P2-05";
            attribute :>> ruleSummary = "Identical least-privilege token scope and zero secret leakage.";
            attribute :>> mandatoryForPhase2 = true;
        }
    }

    // --- All 6 Active Phase 1 Runner Tiers (Linked to activeBackend) ---
    part runnerSlim : RunnerTierDef {
        attribute :>> tierId = "slim";
        attribute :>> workflowLabel = "ubuntu-slim";
        attribute :>> architecture = "x64";
        attribute :>> vcpusPrivate = 1;
        attribute :>> ramGbPrivate = 5;
        attribute :>> hardTimeoutMinutes = 15;
        attribute :>> supportsDocker = false;
        ref :>> backend = activeBackend;
    }
    part runnerArm64Lts : RunnerTierDef {
        attribute :>> tierId = "arm64_lts";
        attribute :>> workflowLabel = "ubuntu-26.04-arm";
        attribute :>> architecture = "arm64";
        attribute :>> vcpusPrivate = 2;
        attribute :>> ramGbPrivate = 8;
        attribute :>> hardTimeoutMinutes = 360;
        attribute :>> supportsDocker = true;
        ref :>> backend = activeBackend;
    }
    part runnerX64Lts : RunnerTierDef {
        attribute :>> tierId = "x64_lts";
        attribute :>> workflowLabel = "ubuntu-26.04";
        attribute :>> architecture = "x64";
        attribute :>> vcpusPrivate = 2;
        attribute :>> ramGbPrivate = 8;
        attribute :>> hardTimeoutMinutes = 360;
        attribute :>> supportsDocker = true;
        ref :>> backend = activeBackend;
    }
    part runnerArm64Prev : RunnerTierDef {
        attribute :>> tierId = "arm64_prev";
        attribute :>> workflowLabel = "ubuntu-24.04-arm";
        attribute :>> architecture = "arm64";
        attribute :>> vcpusPrivate = 2;
        attribute :>> ramGbPrivate = 8;
        attribute :>> hardTimeoutMinutes = 360;
        attribute :>> supportsDocker = true;
        ref :>> backend = activeBackend;
    }
    part runnerX64Prev : RunnerTierDef {
        attribute :>> tierId = "x64_prev";
        attribute :>> workflowLabel = "ubuntu-24.04";
        attribute :>> architecture = "x64";
        attribute :>> vcpusPrivate = 2;
        attribute :>> ramGbPrivate = 8;
        attribute :>> hardTimeoutMinutes = 360;
        attribute :>> supportsDocker = true;
        ref :>> backend = activeBackend;
    }
    part runnerX64Latest : RunnerTierDef {
        attribute :>> tierId = "x64_latest";
        attribute :>> workflowLabel = "ubuntu-latest";
        attribute :>> architecture = "x64";
        attribute :>> vcpusPrivate = 2;
        attribute :>> ramGbPrivate = 8;
        attribute :>> hardTimeoutMinutes = 360;
        attribute :>> supportsDocker = true;
        ref :>> backend = activeBackend;
    }

    // --- Requirement Usages (Instantiated from Definitions) ---
    requirement req_I_01_ModelFirstSSOT : I_01_ModelFirstSSOT;
    requirement req_I_02_CostAwareTieredRunners : I_02_CostAwareTieredRunners;
    requirement req_I_03_Phase1HostedWithPhase2Parity : I_03_Phase1HostedWithPhase2Parity;
    requirement req_I_04_AutonomousPrimaryCacOptIn : I_04_AutonomousPrimaryCacOptIn;
    requirement req_I_05_LeastPrivilegeShaPinned : I_05_LeastPrivilegeShaPinned;
    requirement req_I_06_BackwardCompatiblePublicContract : I_06_BackwardCompatiblePublicContract;
    requirement req_I_07_ControlledEnglishAndPublicBoundary : I_07_ControlledEnglishAndPublicBoundary;

    requirement req_S_01_RunnerTierAllowlist : S_01_RunnerTierAllowlist;
    requirement req_S_02_Phase2BackendParityInvariant : S_02_Phase2BackendParityInvariant;
    requirement req_S_03_ReusableCiInputContract : S_03_ReusableCiInputContract;
    requirement req_S_04_TimeoutAndSlimCapGuard : S_04_TimeoutAndSlimCapGuard;
    requirement req_S_05_CacheCapProtection : S_05_CacheCapProtection;
    requirement req_S_06_TriggerConcurrencyPaths : S_06_TriggerConcurrencyPaths;
    requirement req_S_07_ShaPinningAndPermissions : S_07_ShaPinningAndPermissions;
    requirement req_S_08_BackProjectionCompleteness : S_08_BackProjectionCompleteness;
    requirement req_S_09_ZeroDeltaSelfTest : S_09_ZeroDeltaSelfTest;
    requirement req_S_10_ControlledEnglishHardGate : S_10_ControlledEnglishHardGate;

    requirement req_D_01_MetaModelDeliverable : D_01_MetaModelDeliverable;
    requirement req_D_02_ProjectModelDeliverable : D_02_ProjectModelDeliverable;
    requirement req_D_03_ComponentModelsDeliverable : D_03_ComponentModelsDeliverable;
    requirement req_D_04_ContractsAndManifestDeliverable : D_04_ContractsAndManifestDeliverable;
    requirement req_D_05_ReusableCiDeliverable : D_05_ReusableCiDeliverable;
    requirement req_D_06_CallerReleaseConfigDeliverable : D_06_CallerReleaseConfigDeliverable;
    requirement req_D_07_GovernanceDocsDeliverable : D_07_GovernanceDocsDeliverable;
    requirement req_D_08_ProjectorDeliverable : D_08_ProjectorDeliverable;
    requirement req_D_09_VerifierDeliverable : D_09_VerifierDeliverable;

    // --- Direct Component-Level Traceability Bindings (Valid OMG SysML v2 satisfy) ---
    satisfy req_I_01_ModelFirstSSOT by projectorTool;
    satisfy req_I_02_CostAwareTieredRunners by reusableCiWorkflow;
    satisfy req_I_03_Phase1HostedWithPhase2Parity by reservedPhase2Backend;
    satisfy req_I_04_AutonomousPrimaryCacOptIn by repoCopilotDoc;
    satisfy req_I_05_LeastPrivilegeShaPinned by verifierTool.gateG3;
    satisfy req_I_06_BackwardCompatiblePublicContract by reusableCiWorkflow;
    satisfy req_I_07_ControlledEnglishAndPublicBoundary by nlPolicy;

    satisfy req_S_01_RunnerTierAllowlist by reusableCiWorkflow.step02HardGates;
    satisfy req_S_02_Phase2BackendParityInvariant by reservedPhase2Backend;
    satisfy req_S_03_ReusableCiInputContract by reusableCiWorkflow;
    satisfy req_S_04_TimeoutAndSlimCapGuard by reusableCiWorkflow.step02HardGates;
    satisfy req_S_05_CacheCapProtection by reusableCiWorkflow.step14SaveCache;
    satisfy req_S_06_TriggerConcurrencyPaths by callerTemplateCi;
    satisfy req_S_07_ShaPinningAndPermissions by reusableCiWorkflow;
    satisfy req_S_08_BackProjectionCompleteness by verifierTool.gateG4;
    satisfy req_S_09_ZeroDeltaSelfTest by selfTestCi;
    satisfy req_S_10_ControlledEnglishHardGate by verifierTool.gateG5;

    satisfy req_D_01_MetaModelDeliverable by metaModelDeliverable;
    satisfy req_D_02_ProjectModelDeliverable by projectModelDeliverable;
    satisfy req_D_03_ComponentModelsDeliverable by componentModelsDeliverable;
    satisfy req_D_04_ContractsAndManifestDeliverable by maskManifest;
    satisfy req_D_05_ReusableCiDeliverable by reusableCiWorkflow;
    satisfy req_D_06_CallerReleaseConfigDeliverable by releaseTemplate;
    satisfy req_D_07_GovernanceDocsDeliverable by repoCopilotDoc;
    satisfy req_D_08_ProjectorDeliverable by projectorTool;
    satisfy req_D_09_VerifierDeliverable by verifierTool;
}
