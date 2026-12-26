package CallerAndReleaseTemplatesComponent {
    private import CiTemplateMetaModel::*;

    doc /*
     * Lossless Component Model (SysML v2) for .github/workflows/ci.yml,
     * templates/ci.yml, templates/release.yml, and .github/dependabot.yml.
     * Encodes every trigger, concurrency rule, job, with-argument, and step.
     */

    part selfTestCi : WorkflowArtifactDef {
        attribute :>> artifactPath = ".github/workflows/ci.yml";
        attribute :>> workflowName = "CI";
        attribute :>> permissionsScope = "contents: read";
        attribute :>> defaultRunnerLabel = "ubuntu-slim";
        attribute :>> defaultTimeoutMinutes = 10;
        attribute :>> usesPathsIgnore = false;
        attribute :>> inputCount = 0;
        attribute :>> v1InputCount = 0;
        attribute :>> stepCount = 0;
        attribute :>> shaPinCount = 0;

        part trigPr : WorkflowTriggerDef subsets triggers {
            attribute :>> eventName = "pull_request";
            attribute :>> branchesSpec = "";
            attribute :>> tagsSpec = "";
            attribute :>> pathsIgnoreSpec = "";
        }
        part trigPushMain : WorkflowTriggerDef subsets triggers {
            attribute :>> eventName = "push";
            attribute :>> branchesSpec = "main";
            attribute :>> tagsSpec = "";
            attribute :>> pathsIgnoreSpec = "";
        }
        part trigDispatch : WorkflowTriggerDef subsets triggers {
            attribute :>> eventName = "workflow_dispatch";
            attribute :>> branchesSpec = "";
            attribute :>> tagsSpec = "";
            attribute :>> pathsIgnoreSpec = "";
        }
        part concSelfTest : ConcurrencyPolicyDef subsets concurrency {
            attribute :>> groupExpr = "ci-${{ github.workflow }}-${{ github.ref }}";
            attribute :>> cancelInProgressExpr = "${{ github.ref != 'refs/heads/main' }}";
        }
        part jobSelfTest : WorkflowJobDef subsets jobs {
            attribute :>> jobId = "self-test";
            attribute :>> jobName = "";
            attribute :>> usesWorkflowRef = "./.github/workflows/reusable-ci.yml";
            attribute :>> runsOnExpr = "";
            attribute :>> timeoutMinutesExpr = "";
            attribute :>> withArgsSpec = "runtime=none;runner=ubuntu-slim;timeout-minutes=10;validation-command=python3 projector/verify_models.py && python3 projector/project_ci_templates.py --check";
        }
    }

    part callerTemplateCi : WorkflowArtifactDef {
        attribute :>> artifactPath = "templates/ci.yml";
        attribute :>> workflowName = "CI";
        attribute :>> permissionsScope = "contents: read";
        attribute :>> defaultRunnerLabel = "ubuntu-slim";
        attribute :>> defaultTimeoutMinutes = 15;
        attribute :>> usesPathsIgnore = true;
        attribute :>> inputCount = 0;
        attribute :>> v1InputCount = 0;
        attribute :>> stepCount = 0;
        attribute :>> shaPinCount = 0;

        part trigPr : WorkflowTriggerDef subsets triggers {
            attribute :>> eventName = "pull_request";
            attribute :>> branchesSpec = "";
            attribute :>> tagsSpec = "";
            attribute :>> pathsIgnoreSpec = "**/*.md,docs/**,LICENSE";
        }
        part trigPushMain : WorkflowTriggerDef subsets triggers {
            attribute :>> eventName = "push";
            attribute :>> branchesSpec = "main";
            attribute :>> tagsSpec = "";
            attribute :>> pathsIgnoreSpec = "**/*.md,docs/**,LICENSE";
        }
        part trigDispatch : WorkflowTriggerDef subsets triggers {
            attribute :>> eventName = "workflow_dispatch";
            attribute :>> branchesSpec = "";
            attribute :>> tagsSpec = "";
            attribute :>> pathsIgnoreSpec = "";
        }
        part concCaller : ConcurrencyPolicyDef subsets concurrency {
            attribute :>> groupExpr = "ci-${{ github.workflow }}-${{ github.ref }}";
            attribute :>> cancelInProgressExpr = "${{ github.ref != 'refs/heads/main' }}";
        }
        part jobCaller : WorkflowJobDef subsets jobs {
            attribute :>> jobId = "ci";
            attribute :>> jobName = "";
            attribute :>> usesWorkflowRef = "tymeblade/github-ci-templates/.github/workflows/reusable-ci.yml@v1.0.0";
            attribute :>> runsOnExpr = "";
            attribute :>> timeoutMinutesExpr = "";
            attribute :>> withArgsSpec = "runtime=none;runtime-version='';setup-command='';install-command='';build-command='';validation-command='git diff --check';commented-post-v1=runner,timeout-minutes,cache-path,cache-key,cache-restore-keys";
        }
    }

    part releaseTemplate : WorkflowArtifactDef {
        attribute :>> artifactPath = "templates/release.yml";
        attribute :>> workflowName = "GitHub Release";
        attribute :>> permissionsScope = "contents: write";
        attribute :>> defaultRunnerLabel = "ubuntu-slim";
        attribute :>> defaultTimeoutMinutes = 5;
        attribute :>> usesPathsIgnore = false;
        attribute :>> inputCount = 0;
        attribute :>> v1InputCount = 0;
        attribute :>> stepCount = 1;
        attribute :>> shaPinCount = 0;

        part trigPushTags : WorkflowTriggerDef subsets triggers {
            attribute :>> eventName = "push";
            attribute :>> branchesSpec = "";
            attribute :>> tagsSpec = "v*";
            attribute :>> pathsIgnoreSpec = "";
        }
        part concRelease : ConcurrencyPolicyDef subsets concurrency {
            attribute :>> groupExpr = "release-${{ github.ref }}";
            attribute :>> cancelInProgressExpr = "false";
        }
        part jobPublish : WorkflowJobDef subsets jobs {
            attribute :>> jobId = "publish";
            attribute :>> jobName = "Publish source release";
            attribute :>> usesWorkflowRef = "";
            attribute :>> runsOnExpr = "ubuntu-slim";
            attribute :>> timeoutMinutesExpr = "5";
            attribute :>> withArgsSpec = "";
        }
        part step01CreateRelease : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 1;
            attribute :>> stepId = "";
            attribute :>> stepName = "Create GitHub release";
            attribute :>> conditionExpr = "always";
            attribute :>> usesActionRepo = "shell";
            attribute :>> envSpec = "GH_TOKEN=${{ github.token }};TAG=${{ github.ref_name }}";
            attribute :>> withSpec = "";
            attribute :>> runCommand = "gh release create \"$TAG\" --generate-notes --verify-tag";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
        }
    }

    part dependabotConfig : DependabotConfigDef {
        attribute :>> artifactPath = ".github/dependabot.yml";
        attribute :>> schemaVersion = 2;
        attribute :>> packageEcosystem = "github-actions";
        attribute :>> targetDirectory = "/";
        attribute :>> scheduleInterval = "weekly";
    }

    part bindingSelfTestCi : ProjectionBindingDef {
        attribute :>> bindingId = "BindSelfTestCi";
        attribute :>> targetPath = ".github/workflows/ci.yml";
        attribute :>> sourceModelPath = "models/components/CallerAndReleaseTemplates.sysml";
        attribute :>> backProjectedFromSha = "8ab9c3c";
    }
    part bindingDependabot : ProjectionBindingDef {
        attribute :>> bindingId = "BindDependabot";
        attribute :>> targetPath = ".github/dependabot.yml";
        attribute :>> sourceModelPath = "models/components/CallerAndReleaseTemplates.sysml";
        attribute :>> backProjectedFromSha = "8ab9c3c";
    }
    part bindingCallerTemplate : ProjectionBindingDef {
        attribute :>> bindingId = "BindCallerTemplate";
        attribute :>> targetPath = "templates/ci.yml";
        attribute :>> sourceModelPath = "models/components/CallerAndReleaseTemplates.sysml";
        attribute :>> backProjectedFromSha = "8ab9c3c";
    }
    part bindingReleaseTemplate : ProjectionBindingDef {
        attribute :>> bindingId = "BindReleaseTemplate";
        attribute :>> targetPath = "templates/release.yml";
        attribute :>> sourceModelPath = "models/components/CallerAndReleaseTemplates.sysml";
        attribute :>> backProjectedFromSha = "8ab9c3c";
    }
}
