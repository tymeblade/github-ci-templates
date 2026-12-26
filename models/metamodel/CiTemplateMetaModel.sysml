package CiTemplateMetaModel {
    private import ScalarValues::*;

    doc /*
     * Lossless SysML v2 Meta-Model for tymeblade/github-ci-templates.
     * Captures triggers, concurrency, jobs, inputs, SHA pins, ordered steps,
     * shell hard-gate rules, doc sections, projector targets, verification gates,
     * and adversarial cases so any compliant generator can reconstruct all files.
     */

    part def NaturalLanguagePolicyDef {
        attribute baseStandard : String;
        attribute additiveOverlay : String;
        attribute maxProceduralWords : Integer;
        attribute maxDescriptiveWords : Integer;
        attribute failClosedOnViolation : Boolean;
        attribute excludePrivateLanguageRepos : Boolean;
    }

    part def ParityInvariantDef {
        attribute invariantId : String;
        attribute ruleSummary : String;
        attribute mandatoryForPhase2 : Boolean;
    }

    part def ExecutionBackendDef {
        attribute backendId : String;
        attribute isGitHubHosted : Boolean;
        attribute isActivePhase : Boolean;
        attribute requiresPrivateRepoOnly : Boolean;
        attribute ephemeralCleanWorkspace : Boolean;
        attribute transparentRunsOnParity : Boolean;
        attribute parityInvariantCount : Integer;
        part parityInvariants : ParityInvariantDef[0..*];
    }

    part def RunnerTierDef {
        attribute tierId : String;
        attribute workflowLabel : String;
        attribute architecture : String;
        attribute vcpusPrivate : Integer;
        attribute ramGbPrivate : Integer;
        attribute hardTimeoutMinutes : Integer;
        attribute supportsDocker : Boolean;
        ref backend : ExecutionBackendDef;
    }

    part def WorkflowTriggerDef {
        attribute eventName : String;
        attribute branchesSpec : String;
        attribute tagsSpec : String;
        attribute pathsIgnoreSpec : String;
    }

    part def ConcurrencyPolicyDef {
        attribute groupExpr : String;
        attribute cancelInProgressExpr : String;
    }

    part def WorkflowJobDef {
        attribute jobId : String;
        attribute jobName : String;
        attribute usesWorkflowRef : String;
        attribute runsOnExpr : String;
        attribute timeoutMinutesExpr : String;
        attribute withArgsSpec : String;
    }

    part def WorkflowInputDef {
        attribute inputName : String;
        attribute description : String;
        attribute inputType : String;
        attribute isRequired : Boolean;
        attribute defaultValue : String;
        attribute backwardCompatibleV1 : Boolean;
    }

    part def ActionPinDef {
        attribute actionRepo : String;
        attribute commitSha40 : String;
        attribute versionComment : String;
    }

    part def HardGateRuleDef {
        attribute ruleOrder : Integer;
        attribute ruleId : String;
        attribute conditionExpr : String;
        attribute errorMessage : String;
        attribute exitCode : Integer;
    }

    part def WorkflowStepDef {
        attribute stepOrder : Integer;
        attribute stepId : String;
        attribute stepName : String;
        attribute conditionExpr : String;
        attribute usesActionRepo : String;
        attribute envSpec : String;
        attribute withSpec : String;
        attribute runCommand : String;
        attribute enforcesRunnerAllowlist : Boolean;
        attribute enforcesSlimTimeoutCap : Boolean;
        attribute savesCacheOnlyOnMain : Boolean;
        ref actionPin : ActionPinDef[0..1];
        part hardGateRules : HardGateRuleDef[0..*];
    }

    part def WorkflowArtifactDef {
        attribute artifactPath : String;
        attribute workflowName : String;
        attribute permissionsScope : String;
        attribute defaultRunnerLabel : String;
        attribute defaultTimeoutMinutes : Integer;
        attribute usesPathsIgnore : Boolean;
        attribute inputCount : Integer;
        attribute v1InputCount : Integer;
        attribute stepCount : Integer;
        attribute shaPinCount : Integer;
        part triggers : WorkflowTriggerDef[0..*];
        part concurrency : ConcurrencyPolicyDef[0..1];
        part jobs : WorkflowJobDef[0..*];
        part inputs : WorkflowInputDef[0..*];
        part actionPins : ActionPinDef[0..*];
        part steps : WorkflowStepDef[0..*];
    }

    part def DependabotConfigDef {
        attribute artifactPath : String;
        attribute schemaVersion : Integer;
        attribute packageEcosystem : String;
        attribute targetDirectory : String;
        attribute scheduleInterval : String;
    }

    part def DocSectionDef {
        attribute sectionOrder : Integer;
        attribute heading : String;
        attribute contentSpec : String;
    }

    part def GovernanceDocDef {
        attribute docPath : String;
        attribute title : String;
        attribute enforcesAutonomousPrimary : Boolean;
        attribute supportsCacOptIn : Boolean;
        attribute activeRunnerPolicy : String;
        attribute reservesPhase2ParitySlot : Boolean;
        part sections : DocSectionDef[0..*];
    }

    part def ContractArtifactDef {
        attribute artifactPath : String;
        attribute formatKind : String;
        part sections : DocSectionDef[0..*];
    }

    part def ModelArtifactDef {
        attribute artifactPath : String;
        attribute layerKind : String;
        attribute languageKind : String;
        attribute fileCount : Integer;
    }

    part def ProjectorTargetDef {
        attribute targetOrder : Integer;
        attribute functionName : String;
        attribute targetPath : String;
        attribute sourceModelPath : String;
        attribute headerCommentKind : String;
    }

    part def VerificationGateDef {
        attribute gateId : String;
        attribute gateName : String;
        attribute failClosed : Boolean;
        attribute checkSummary : String;
        attribute enforcesShaPins : Boolean;
        attribute enforcesZeroUnmodeled : Boolean;
        attribute enforcesControlledEnglish : Boolean;
    }

    part def AdversarialCaseDef {
        attribute caseId : String;
        attribute envInputsSpec : String;
        attribute expectedExitCode : Integer;
    }

    part def ToolArtifactDef {
        attribute artifactPath : String;
        attribute runtimeLanguage : String;
        attribute supportsCheckMode : Boolean;
        attribute supportsApplyMode : Boolean;
        attribute gateCount : Integer;
        attribute adversarialCaseCount : Integer;
        attribute projectionTargetCount : Integer;
        part projectionTargets : ProjectorTargetDef[0..*];
        part gates : VerificationGateDef[0..*];
        part adversarialCases : AdversarialCaseDef[0..*];
    }

    part def ProjectionBindingDef {
        attribute bindingId : String;
        attribute targetPath : String;
        attribute sourceModelPath : String;
        attribute backProjectedFromSha : String;
    }
}
