package ProjectorAndVerifierComponent {
    private import CiTemplateMetaModel::*;

    doc /*
     * Lossless Component Model (SysML v2) for projector/project_ci_templates.py
     * and projector/verify_models.py, composing all 8 projector target functions,
     * all 6 fail-closed gates (G1-G6) with check specs, and all 8 adversarial
     * runtime test cases with exact environment inputs and expected exit codes.
     */

    part projectorTool : ToolArtifactDef {
        attribute :>> artifactPath = "projector/project_ci_templates.py";
        attribute :>> runtimeLanguage = "python3-stdlib-projection";
        attribute :>> supportsCheckMode = true;
        attribute :>> supportsApplyMode = true;
        attribute :>> gateCount = 0;
        attribute :>> adversarialCaseCount = 0;
        attribute :>> projectionTargetCount = 8;

        part tgt01ReusableCi : ProjectorTargetDef subsets projectionTargets {
            attribute :>> targetOrder = 1;
            attribute :>> functionName = "project_reusable_ci";
            attribute :>> targetPath = ".github/workflows/reusable-ci.yml";
            attribute :>> sourceModelPath = "models/components/ReusableCiWorkflow.sysml";
            attribute :>> headerCommentKind = "yaml-hash";
        }
        part tgt02SelfTestCi : ProjectorTargetDef subsets projectionTargets {
            attribute :>> targetOrder = 2;
            attribute :>> functionName = "project_self_test_ci";
            attribute :>> targetPath = ".github/workflows/ci.yml";
            attribute :>> sourceModelPath = "models/components/CallerAndReleaseTemplates.sysml";
            attribute :>> headerCommentKind = "yaml-hash";
        }
        part tgt03Dependabot : ProjectorTargetDef subsets projectionTargets {
            attribute :>> targetOrder = 3;
            attribute :>> functionName = "project_dependabot";
            attribute :>> targetPath = ".github/dependabot.yml";
            attribute :>> sourceModelPath = "models/components/CallerAndReleaseTemplates.sysml";
            attribute :>> headerCommentKind = "yaml-hash";
        }
        part tgt04CallerCi : ProjectorTargetDef subsets projectionTargets {
            attribute :>> targetOrder = 4;
            attribute :>> functionName = "project_caller_template_ci";
            attribute :>> targetPath = "templates/ci.yml";
            attribute :>> sourceModelPath = "models/components/CallerAndReleaseTemplates.sysml";
            attribute :>> headerCommentKind = "yaml-hash";
        }
        part tgt05Release : ProjectorTargetDef subsets projectionTargets {
            attribute :>> targetOrder = 5;
            attribute :>> functionName = "project_release_template";
            attribute :>> targetPath = "templates/release.yml";
            attribute :>> sourceModelPath = "models/components/CallerAndReleaseTemplates.sysml";
            attribute :>> headerCommentKind = "yaml-hash";
        }
        part tgt06RepoCopilot : ProjectorTargetDef subsets projectionTargets {
            attribute :>> targetOrder = 6;
            attribute :>> functionName = "project_repo_copilot";
            attribute :>> targetPath = ".github/copilot-instructions.md";
            attribute :>> sourceModelPath = "models/components/CopilotAndGovernanceDocs.sysml";
            attribute :>> headerCommentKind = "html-comment";
        }
        part tgt07TemplateCopilot : ProjectorTargetDef subsets projectionTargets {
            attribute :>> targetOrder = 7;
            attribute :>> functionName = "project_template_copilot";
            attribute :>> targetPath = "templates/copilot-instructions.md";
            attribute :>> sourceModelPath = "models/components/CopilotAndGovernanceDocs.sysml";
            attribute :>> headerCommentKind = "html-comment";
        }
        part tgt08Readme : ProjectorTargetDef subsets projectionTargets {
            attribute :>> targetOrder = 8;
            attribute :>> functionName = "project_readme";
            attribute :>> targetPath = "README.md";
            attribute :>> sourceModelPath = "models/components/CopilotAndGovernanceDocs.sysml";
            attribute :>> headerCommentKind = "html-comment";
        }
    }

    part verifierTool : ToolArtifactDef {
        attribute :>> artifactPath = "projector/verify_models.py";
        attribute :>> runtimeLanguage = "python3-stdlib-plus-optional-pyld-pyyaml-sysmlv2";
        attribute :>> supportsCheckMode = true;
        attribute :>> supportsApplyMode = false;
        attribute :>> gateCount = 6;
        attribute :>> adversarialCaseCount = 8;
        attribute :>> projectionTargetCount = 0;

        // --- All 6 Fail-Closed Gates ---
        part gateG1 : VerificationGateDef subsets gates {
            attribute :>> gateId = "G1";
            attribute :>> gateName = "ModelIntegrityAndManifestSync";
            attribute :>> failClosed = true;
            attribute :>> checkSummary = "Verify 9 KerML/SysML v2 files, Phase 2 inactive lock, 5 P2 invariants, 26/26 requirement usage satisfy bindings, 1-to-1 sync with manifest, and run sysmlv2 check --strict + verify when installed.";
            attribute :>> enforcesShaPins = false;
            attribute :>> enforcesZeroUnmodeled = false;
            attribute :>> enforcesControlledEnglish = false;
        }
        part gateG2 : VerificationGateDef subsets gates {
            attribute :>> gateId = "G2";
            attribute :>> gateName = "JsonLdSchemaAndExpansion";
            attribute :>> failClosed = true;
            attribute :>> checkSummary = "Verify all 18 required manifest keys and expand contracts/mask-manifest.jsonld via PyLD with 0 dropped keys across all 15 namespace properties.";
            attribute :>> enforcesShaPins = false;
            attribute :>> enforcesZeroUnmodeled = false;
            attribute :>> enforcesControlledEnglish = false;
        }
        part gateG3 : VerificationGateDef subsets gates {
            attribute :>> gateId = "G3";
            attribute :>> gateName = "WorkflowAstShaPinningAntiMasking";
            attribute :>> failClosed = true;
            attribute :>> checkSummary = "Parse all 5 YAML files via PyYAML, reject failure masking (|| true, || :, continue-on-error: true, set +e, secrets.*), enforce 40-char SHA pins, v1.0.0 input parity, @v1.0.0 caller input guard, and 11/11 inputs + 14/14 steps parity with ReusableCiWorkflow.sysml.";
            attribute :>> enforcesShaPins = true;
            attribute :>> enforcesZeroUnmodeled = false;
            attribute :>> enforcesControlledEnglish = false;
        }
        part gateG4 : VerificationGateDef subsets gates {
            attribute :>> gateId = "G4";
            attribute :>> gateName = "ZeroUnmodeledFilesAndZeroDelta";
            attribute :>> failClosed = true;
            attribute :>> checkSummary = "Walk entire repo outside .git/__pycache__/models, require 0 unmodeled files and 0 orphan model paths, and execute project_ci_templates.py --check for 0-byte delta across all 8 projected files.";
            attribute :>> enforcesShaPins = false;
            attribute :>> enforcesZeroUnmodeled = true;
            attribute :>> enforcesControlledEnglish = false;
        }
        part gateG5 : VerificationGateDef subsets gates {
            attribute :>> gateId = "G5";
            attribute :>> gateName = "ControlledEnglishUtf8PublicBoundary";
            attribute :>> failClosed = true;
            attribute :>> checkSummary = "Verify UTF-8, LF-only, zero BOM/invisible chars, zero trailing whitespace, zero plan-specific wording, zero non-self tymeblade/* refs across all 23 files; enforce ICAO-ATC subset ASD-STE100 word caps (<=20 bullet, <=25 prose), zero contractions, zero hedging across all 6 markdown docs.";
            attribute :>> enforcesShaPins = false;
            attribute :>> enforcesZeroUnmodeled = false;
            attribute :>> enforcesControlledEnglish = true;
        }
        part gateG6 : VerificationGateDef subsets gates {
            attribute :>> gateId = "G6";
            attribute :>> gateName = "AdversarialRuntimeWorkflowTests";
            attribute :>> failClosed = true;
            attribute :>> checkSummary = "Extract step 2 bash script from .github/workflows/reusable-ci.yml and execute all 8 adversarial runtime test cases under bash -euo pipefail asserting exact exit codes.";
            attribute :>> enforcesShaPins = false;
            attribute :>> enforcesZeroUnmodeled = false;
            attribute :>> enforcesControlledEnglish = false;
        }

        // --- All 8 Adversarial Runtime Cases (Lossless Inputs & Expected Exit Codes) ---
        part adv01 : AdversarialCaseDef subsets adversarialCases {
            attribute :>> caseId = "reject_self_hosted";
            attribute :>> envInputsSpec = "RUNNER=self-hosted;TIMEOUT_MINUTES=10;RUNTIME=none;VALIDATION_COMMAND=true";
            attribute :>> expectedExitCode = 1;
        }
        part adv02 : AdversarialCaseDef subsets adversarialCases {
            attribute :>> caseId = "reject_macos";
            attribute :>> envInputsSpec = "RUNNER=macos-latest;TIMEOUT_MINUTES=10;RUNTIME=none;VALIDATION_COMMAND=true";
            attribute :>> expectedExitCode = 1;
        }
        part adv03 : AdversarialCaseDef subsets adversarialCases {
            attribute :>> caseId = "reject_slim_over_15m";
            attribute :>> envInputsSpec = "RUNNER=ubuntu-slim;TIMEOUT_MINUTES=16;RUNTIME=none;VALIDATION_COMMAND=true";
            attribute :>> expectedExitCode = 1;
        }
        part adv04 : AdversarialCaseDef subsets adversarialCases {
            attribute :>> caseId = "reject_cache_missing_key";
            attribute :>> envInputsSpec = "RUNNER=ubuntu-slim;TIMEOUT_MINUTES=10;RUNTIME=none;CACHE_PATH=~/.cache;CACHE_KEY=;VALIDATION_COMMAND=true";
            attribute :>> expectedExitCode = 1;
        }
        part adv05 : AdversarialCaseDef subsets adversarialCases {
            attribute :>> caseId = "reject_todo_validation";
            attribute :>> envInputsSpec = "RUNNER=ubuntu-slim;TIMEOUT_MINUTES=10;RUNTIME=none;VALIDATION_COMMAND=echo TODO";
            attribute :>> expectedExitCode = 1;
        }
        part adv06 : AdversarialCaseDef subsets adversarialCases {
            attribute :>> caseId = "reject_custom_no_setup";
            attribute :>> envInputsSpec = "RUNNER=ubuntu-slim;TIMEOUT_MINUTES=10;RUNTIME=custom;RUNTIME_VERSION=1.0;SETUP_COMMAND=;VALIDATION_COMMAND=true";
            attribute :>> expectedExitCode = 1;
        }
        part adv07 : AdversarialCaseDef subsets adversarialCases {
            attribute :>> caseId = "accept_slim_valid";
            attribute :>> envInputsSpec = "RUNNER=ubuntu-slim;TIMEOUT_MINUTES=15;RUNTIME=none;VALIDATION_COMMAND=git diff --check";
            attribute :>> expectedExitCode = 0;
        }
        part adv08 : AdversarialCaseDef subsets adversarialCases {
            attribute :>> caseId = "accept_arm64_30m";
            attribute :>> envInputsSpec = "RUNNER=ubuntu-26.04-arm;TIMEOUT_MINUTES=30;RUNTIME=python;RUNTIME_VERSION=3.14;CACHE_PATH=~/.cache/pip;CACHE_KEY=py-1;VALIDATION_COMMAND=pytest";
            attribute :>> expectedExitCode = 0;
        }
    }
}
