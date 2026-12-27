package CiTemplateMetaModelKerML {
    doc /*
     * Lossless Meta-Model (KerML) for tymeblade/github-ci-templates.
     * Enforces image = projector(mask, light), ICAO-ATC subset ASD-STE100,
     * and full Gemma 4 Unified regenerability of all 14 non-model files.
     */

    classifier NaturalLanguagePolicySpec {
        feature baseStandard : ScalarValues::String;
        feature additiveOverlay : ScalarValues::String;
        feature maxProceduralWords : ScalarValues::Integer;
        feature maxDescriptiveWords : ScalarValues::Integer;
        feature failClosedOnViolation : ScalarValues::Boolean;
        feature excludePrivateLanguageRepos : ScalarValues::Boolean;
    }

    classifier ParityInvariantSpec {
        feature invariantId : ScalarValues::String;
        feature ruleSummary : ScalarValues::String;
        feature mandatoryForPhase2 : ScalarValues::Boolean;
    }

    classifier ExecutionBackend {
        feature backendId : ScalarValues::String;
        feature isGitHubHosted : ScalarValues::Boolean;
        feature isActivePhase : ScalarValues::Boolean;
        feature requiresPrivateRepoOnly : ScalarValues::Boolean;
        feature ephemeralCleanWorkspace : ScalarValues::Boolean;
        feature transparentRunsOnParity : ScalarValues::Boolean;
        feature parityInvariants : ParityInvariantSpec[0..*];
    }

    classifier RunnerTier {
        feature tierId : ScalarValues::String;
        feature workflowLabel : ScalarValues::String;
        feature architecture : ScalarValues::String;
        feature vcpusPrivate : ScalarValues::Integer;
        feature ramGbPrivate : ScalarValues::Integer;
        feature hardTimeoutMinutes : ScalarValues::Integer;
        feature supportsDocker : ScalarValues::Boolean;
        feature backend : ExecutionBackend;
    }

    classifier WorkflowTriggerSpec {
        feature eventName : ScalarValues::String;
        feature branchesSpec : ScalarValues::String;
        feature tagsSpec : ScalarValues::String;
        feature pathsIgnoreSpec : ScalarValues::String;
    }

    classifier ConcurrencyPolicySpec {
        feature groupExpr : ScalarValues::String;
        feature cancelInProgressExpr : ScalarValues::String;
    }

    classifier WorkflowJobSpec {
        feature jobId : ScalarValues::String;
        feature jobName : ScalarValues::String;
        feature usesWorkflowRef : ScalarValues::String;
        feature runsOnExpr : ScalarValues::String;
        feature timeoutMinutesExpr : ScalarValues::String;
        feature withArgsSpec : ScalarValues::String;
    }

    classifier WorkflowInputSpec {
        feature inputName : ScalarValues::String;
        feature description : ScalarValues::String;
        feature inputType : ScalarValues::String;
        feature required : ScalarValues::Boolean;
        feature defaultValue : ScalarValues::String;
        feature backwardCompatibleV1 : ScalarValues::Boolean;
    }

    classifier ActionPinSpec {
        feature actionRepo : ScalarValues::String;
        feature commitSha40 : ScalarValues::String;
        feature versionComment : ScalarValues::String;
    }

    classifier HardGateRuleSpec {
        feature ruleOrder : ScalarValues::Integer;
        feature ruleId : ScalarValues::String;
        feature conditionExpr : ScalarValues::String;
        feature errorMessage : ScalarValues::String;
        feature exitCode : ScalarValues::Integer;
    }

    classifier WorkflowStepSpec {
        feature stepOrder : ScalarValues::Integer;
        feature stepId : ScalarValues::String;
        feature stepName : ScalarValues::String;
        feature conditionExpr : ScalarValues::String;
        feature usesActionRepo : ScalarValues::String;
        feature envSpec : ScalarValues::String;
        feature withSpec : ScalarValues::String;
        feature runCommand : ScalarValues::String;
        feature actionPin : ActionPinSpec[0..1];
        feature hardGateRules : HardGateRuleSpec[0..*];
    }

    classifier DependabotPolicySpec {
        feature schemaVersion : ScalarValues::Integer;
        feature packageEcosystem : ScalarValues::String;
        feature targetDirectory : ScalarValues::String;
        feature scheduleInterval : ScalarValues::String;
    }

    classifier CachingPolicySpec {
        feature restoreOnAllRefs : ScalarValues::Boolean;
        feature saveOnlyOnMain : ScalarValues::Boolean;
        feature repoFreeCapGb : ScalarValues::Integer;
    }

    classifier CycleModeSpec {
        feature primaryMode : ScalarValues::String;
        feature derivedOptInMode : ScalarValues::String;
        feature forbidsFailureMasking : ScalarValues::Boolean;
    }

    classifier DocSectionSpec {
        feature sectionOrder : ScalarValues::Integer;
        feature heading : ScalarValues::String;
        feature contentSpec : ScalarValues::String;
    }

    classifier ProjectorTargetSpec {
        feature targetOrder : ScalarValues::Integer;
        feature functionName : ScalarValues::String;
        feature targetPath : ScalarValues::String;
        feature sourceModelPath : ScalarValues::String;
        feature headerCommentKind : ScalarValues::String;
    }

    classifier AdversarialCaseSpec {
        feature caseId : ScalarValues::String;
        feature envInputsSpec : ScalarValues::String;
        feature expectedExitCode : ScalarValues::Integer;
    }

    classifier VerificationGateSpec {
        feature gateId : ScalarValues::String;
        feature gateName : ScalarValues::String;
        feature failClosed : ScalarValues::Boolean;
        feature checkSummary : ScalarValues::String;
        feature adversarialCases : AdversarialCaseSpec[0..*];
    }

    classifier ContractArtifactSpec {
        feature artifactPath : ScalarValues::String;
        feature formatKind : ScalarValues::String;
        feature sections : DocSectionSpec[0..*];
    }

    classifier ModelArtifactSpec {
        feature artifactPath : ScalarValues::String;
        feature layerKind : ScalarValues::String;
        feature languageKind : ScalarValues::String;
        feature fileCount : ScalarValues::Integer;
    }

    classifier ProjectionBindingSpec {
        feature bindingId : ScalarValues::String;
        feature targetPath : ScalarValues::String;
        feature sourceModelPath : ScalarValues::String;
        feature backProjectedFromSha : ScalarValues::String;
    }
}
