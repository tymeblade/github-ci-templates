package ReusableCiWorkflowComponent {
    private import CiTemplateMetaModel::*;

    doc /*
     * Lossless Component Model (SysML v2) for .github/workflows/reusable-ci.yml.
     * Encodes workflow trigger, job config, all 11 inputs (with descriptions),
     * all 7 SHA-pinned actions, all 14 ordered steps (env, with, run), and
     * all 7 fail-closed shell hard-gate rules inside step02HardGates.
     */

    part reusableCiWorkflow : WorkflowArtifactDef {
        attribute :>> artifactPath = ".github/workflows/reusable-ci.yml";
        attribute :>> workflowName = "Reusable CI";
        attribute :>> permissionsScope = "contents: read";
        attribute :>> defaultRunnerLabel = "ubuntu-slim";
        attribute :>> defaultTimeoutMinutes = 15;
        attribute :>> usesPathsIgnore = false;
        attribute :>> inputCount = 11;
        attribute :>> v1InputCount = 6;
        attribute :>> stepCount = 14;
        attribute :>> shaPinCount = 7;

        part trigWorkflowCall : WorkflowTriggerDef subsets triggers {
            attribute :>> eventName = "workflow_call";
            attribute :>> branchesSpec = "";
            attribute :>> tagsSpec = "";
            attribute :>> pathsIgnoreSpec = "";
        }

        part jobCi : WorkflowJobDef subsets jobs {
            attribute :>> jobId = "ci";
            attribute :>> jobName = "Repository checks";
            attribute :>> usesWorkflowRef = "";
            attribute :>> runsOnExpr = "${{ inputs.runner }}";
            attribute :>> timeoutMinutesExpr = "${{ inputs.timeout-minutes }}";
            attribute :>> withArgsSpec = "";
        }

        // --- 6 Preserved v1.0.0 Inputs ---
        part inputRuntime : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "runtime";
            attribute :>> description = "Runtime to configure: none, python, node, go, dotnet, java, or custom.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "none";
            attribute :>> backwardCompatibleV1 = true;
        }
        part inputRuntimeVersion : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "runtime-version";
            attribute :>> description = "Runtime version. Required when runtime is not none.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "";
            attribute :>> backwardCompatibleV1 = true;
        }
        part inputSetupCommand : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "setup-command";
            attribute :>> description = "Optional repository-specific setup command.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "";
            attribute :>> backwardCompatibleV1 = true;
        }
        part inputInstallCommand : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "install-command";
            attribute :>> description = "Optional dependency installation command.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "";
            attribute :>> backwardCompatibleV1 = true;
        }
        part inputBuildCommand : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "build-command";
            attribute :>> description = "Optional build command.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "";
            attribute :>> backwardCompatibleV1 = true;
        }
        part inputValidationCommand : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "validation-command";
            attribute :>> description = "Required repository test, lint, or validation command.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = true;
            attribute :>> defaultValue = "";
            attribute :>> backwardCompatibleV1 = true;
        }

        // --- 5 Added Optimization Inputs ---
        part inputRunner : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "runner";
            attribute :>> description = "GitHub-hosted runner tier: ubuntu-slim (default, 15m cap, no Docker), ubuntu-26.04-arm, ubuntu-26.04, ubuntu-24.04-arm, ubuntu-24.04, or ubuntu-latest.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "ubuntu-slim";
            attribute :>> backwardCompatibleV1 = false;
        }
        part inputTimeoutMinutes : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "timeout-minutes";
            attribute :>> description = "Job timeout in minutes. Default 15. Must be <= 15 on ubuntu-slim.";
            attribute :>> inputType = "number";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "15";
            attribute :>> backwardCompatibleV1 = false;
        }
        part inputCachePath : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "cache-path";
            attribute :>> description = "Optional cache path. Restored on all refs. Saved only on main.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "";
            attribute :>> backwardCompatibleV1 = false;
        }
        part inputCacheKey : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "cache-key";
            attribute :>> description = "Cache key. Required when cache-path is non-empty.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "";
            attribute :>> backwardCompatibleV1 = false;
        }
        part inputCacheRestoreKeys : WorkflowInputDef subsets inputs {
            attribute :>> inputName = "cache-restore-keys";
            attribute :>> description = "Optional newline-delimited fallback restore-keys prefix.";
            attribute :>> inputType = "string";
            attribute :>> isRequired = false;
            attribute :>> defaultValue = "";
            attribute :>> backwardCompatibleV1 = false;
        }

        // --- All 7 SHA-Pinned External Actions ---
        part pinCheckout : ActionPinDef subsets actionPins {
            attribute :>> actionRepo = "actions/checkout";
            attribute :>> commitSha40 = "fbc6f3992d24b796d5a048ff273f7fcc4a7b6c09";
            attribute :>> versionComment = "v5";
        }
        part pinSetupPython : ActionPinDef subsets actionPins {
            attribute :>> actionRepo = "actions/setup-python";
            attribute :>> commitSha40 = "a26af69be951a213d495a4c3e4e4022e16d87065";
            attribute :>> versionComment = "v5";
        }
        part pinSetupNode : ActionPinDef subsets actionPins {
            attribute :>> actionRepo = "actions/setup-node";
            attribute :>> commitSha40 = "49933ea5288caeca8642d1e84afbd3f7d6820020";
            attribute :>> versionComment = "v4";
        }
        part pinSetupGo : ActionPinDef subsets actionPins {
            attribute :>> actionRepo = "actions/setup-go";
            attribute :>> commitSha40 = "40f1582b2485089dde7abd97c1529aa768e1baff";
            attribute :>> versionComment = "v5";
        }
        part pinSetupDotnet : ActionPinDef subsets actionPins {
            attribute :>> actionRepo = "actions/setup-dotnet";
            attribute :>> commitSha40 = "67a3573c9a986a3f9c594539f4ab511d57bb3ce9";
            attribute :>> versionComment = "v4";
        }
        part pinSetupJava : ActionPinDef subsets actionPins {
            attribute :>> actionRepo = "actions/setup-java";
            attribute :>> commitSha40 = "cf277c60eb25467037889841efdb72551f06f6c3";
            attribute :>> versionComment = "v4";
        }
        part pinCache : ActionPinDef subsets actionPins {
            attribute :>> actionRepo = "actions/cache";
            attribute :>> commitSha40 = "55cc8345863c7cc4c66a329aec7e433d2d1c52a9";
            attribute :>> versionComment = "v6.1.0";
        }

        // --- All 14 Ordered Job Steps (Lossless env, with, run, and hardGateRules) ---
        part step01Checkout : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 1;
            attribute :>> stepId = "";
            attribute :>> stepName = "Check out repository";
            attribute :>> conditionExpr = "always";
            attribute :>> usesActionRepo = "actions/checkout";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "";
            attribute :>> runCommand = "";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
            ref :>> actionPin = pinCheckout;
        }
        part step02HardGates : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 2;
            attribute :>> stepId = "";
            attribute :>> stepName = "Enforce CI form and runner hard gates";
            attribute :>> conditionExpr = "always";
            attribute :>> usesActionRepo = "shell";
            attribute :>> envSpec = "RUNTIME=${{ inputs.runtime }};RUNTIME_VERSION=${{ inputs.runtime-version }};RUNNER=${{ inputs.runner }};TIMEOUT_MINUTES=${{ inputs.timeout-minutes }};CACHE_PATH=${{ inputs.cache-path }};CACHE_KEY=${{ inputs.cache-key }};SETUP_COMMAND=${{ inputs.setup-command }};VALIDATION_COMMAND=${{ inputs.validation-command }}";
            attribute :>> withSpec = "";
            attribute :>> runCommand = "Evaluate hardGateRules 1..7 in order; abort exit 1 on first violation.";
            attribute :>> enforcesRunnerAllowlist = true;
            attribute :>> enforcesSlimTimeoutCap = true;
            attribute :>> savesCacheOnlyOnMain = false;

            part rule01RunnerAllowlist : HardGateRuleDef subsets hardGateRules {
                attribute :>> ruleOrder = 1;
                attribute :>> ruleId = "HG-01";
                attribute :>> conditionExpr = "RUNNER not in {ubuntu-slim, ubuntu-26.04-arm, ubuntu-26.04, ubuntu-24.04-arm, ubuntu-24.04, ubuntu-latest}";
                attribute :>> errorMessage = "::error::ABORT: Unapproved runner '$RUNNER'. Phase 1 allows: ubuntu-slim|ubuntu-26.04-arm|ubuntu-26.04|ubuntu-24.04-arm|ubuntu-24.04|ubuntu-latest.";
                attribute :>> exitCode = 1;
            }
            part rule02SlimTimeoutCap : HardGateRuleDef subsets hardGateRules {
                attribute :>> ruleOrder = 2;
                attribute :>> ruleId = "HG-02";
                attribute :>> conditionExpr = "RUNNER == 'ubuntu-slim' && TIMEOUT_MINUTES > 15";
                attribute :>> errorMessage = "::error::ABORT: timeout-minutes ($TIMEOUT_MINUTES) exceeds ubuntu-slim 15-minute hard cap.";
                attribute :>> exitCode = 1;
            }
            part rule03CacheKeyRequired : HardGateRuleDef subsets hardGateRules {
                attribute :>> ruleOrder = 3;
                attribute :>> ruleId = "HG-03";
                attribute :>> conditionExpr = "CACHE_PATH != '' && CACHE_KEY == ''";
                attribute :>> errorMessage = "::error::ABORT: Set cache-key when cache-path is non-empty.";
                attribute :>> exitCode = 1;
            }
            part rule04RuntimeAllowlist : HardGateRuleDef subsets hardGateRules {
                attribute :>> ruleOrder = 4;
                attribute :>> ruleId = "HG-04";
                attribute :>> conditionExpr = "RUNTIME not in {none, python, node, go, dotnet, java, custom}";
                attribute :>> errorMessage = "::error::ABORT: Unsupported runtime '$RUNTIME'.";
                attribute :>> exitCode = 1;
            }
            part rule05ValidationNonTodo : HardGateRuleDef subsets hardGateRules {
                attribute :>> ruleOrder = 5;
                attribute :>> ruleId = "HG-05";
                attribute :>> conditionExpr = "VALIDATION_COMMAND == '' || VALIDATION_COMMAND contains 'TODO'";
                attribute :>> errorMessage = "::error::ABORT: Set validation-command to a non-placeholder check.";
                attribute :>> exitCode = 1;
            }
            part rule06RuntimeVersionRequired : HardGateRuleDef subsets hardGateRules {
                attribute :>> ruleOrder = 6;
                attribute :>> ruleId = "HG-06";
                attribute :>> conditionExpr = "RUNTIME != 'none' && RUNTIME_VERSION == ''";
                attribute :>> errorMessage = "::error::ABORT: Set runtime-version when runtime is not none.";
                attribute :>> exitCode = 1;
            }
            part rule07CustomSetupRequired : HardGateRuleDef subsets hardGateRules {
                attribute :>> ruleOrder = 7;
                attribute :>> ruleId = "HG-07";
                attribute :>> conditionExpr = "RUNTIME == 'custom' && SETUP_COMMAND == ''";
                attribute :>> errorMessage = "::error::ABORT: Set setup-command when runtime is custom.";
                attribute :>> exitCode = 1;
            }
        }
        part step03Python : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 3;
            attribute :>> stepId = "";
            attribute :>> stepName = "Set up Python";
            attribute :>> conditionExpr = "inputs.runtime == 'python'";
            attribute :>> usesActionRepo = "actions/setup-python";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "python-version=${{ inputs.runtime-version }}";
            attribute :>> runCommand = "";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
            ref :>> actionPin = pinSetupPython;
        }
        part step04Node : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 4;
            attribute :>> stepId = "";
            attribute :>> stepName = "Set up Node.js";
            attribute :>> conditionExpr = "inputs.runtime == 'node'";
            attribute :>> usesActionRepo = "actions/setup-node";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "node-version=${{ inputs.runtime-version }}";
            attribute :>> runCommand = "";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
            ref :>> actionPin = pinSetupNode;
        }
        part step05Go : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 5;
            attribute :>> stepId = "";
            attribute :>> stepName = "Set up Go";
            attribute :>> conditionExpr = "inputs.runtime == 'go'";
            attribute :>> usesActionRepo = "actions/setup-go";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "go-version=${{ inputs.runtime-version }}";
            attribute :>> runCommand = "";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
            ref :>> actionPin = pinSetupGo;
        }
        part step06Dotnet : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 6;
            attribute :>> stepId = "";
            attribute :>> stepName = "Set up .NET";
            attribute :>> conditionExpr = "inputs.runtime == 'dotnet'";
            attribute :>> usesActionRepo = "actions/setup-dotnet";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "dotnet-version=${{ inputs.runtime-version }}";
            attribute :>> runCommand = "";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
            ref :>> actionPin = pinSetupDotnet;
        }
        part step07Java : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 7;
            attribute :>> stepId = "";
            attribute :>> stepName = "Set up Java";
            attribute :>> conditionExpr = "inputs.runtime == 'java'";
            attribute :>> usesActionRepo = "actions/setup-java";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "distribution=temurin;java-version=${{ inputs.runtime-version }}";
            attribute :>> runCommand = "";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
            ref :>> actionPin = pinSetupJava;
        }
        part step08RestoreCache : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 8;
            attribute :>> stepId = "cache-restore";
            attribute :>> stepName = "Restore cache (read-only on PRs)";
            attribute :>> conditionExpr = "inputs.cache-path != ''";
            attribute :>> usesActionRepo = "actions/cache/restore";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "path=${{ inputs.cache-path }};key=${{ inputs.cache-key }};restore-keys=${{ inputs.cache-restore-keys }}";
            attribute :>> runCommand = "";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
            ref :>> actionPin = pinCache;
        }
        part step09CustomSetup : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 9;
            attribute :>> stepId = "";
            attribute :>> stepName = "Run custom setup";
            attribute :>> conditionExpr = "inputs.setup-command != ''";
            attribute :>> usesActionRepo = "shell";
            attribute :>> envSpec = "CI_COMMAND=${{ inputs.setup-command }}";
            attribute :>> withSpec = "";
            attribute :>> runCommand = "bash -euo pipefail -c \"$CI_COMMAND\"";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
        }
        part step10Install : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 10;
            attribute :>> stepId = "";
            attribute :>> stepName = "Install dependencies";
            attribute :>> conditionExpr = "inputs.install-command != ''";
            attribute :>> usesActionRepo = "shell";
            attribute :>> envSpec = "CI_COMMAND=${{ inputs.install-command }}";
            attribute :>> withSpec = "";
            attribute :>> runCommand = "bash -euo pipefail -c \"$CI_COMMAND\"";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
        }
        part step11Whitespace : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 11;
            attribute :>> stepId = "";
            attribute :>> stepName = "Check patch whitespace";
            attribute :>> conditionExpr = "always";
            attribute :>> usesActionRepo = "shell";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "";
            attribute :>> runCommand = "git diff --check";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
        }
        part step12Build : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 12;
            attribute :>> stepId = "";
            attribute :>> stepName = "Build";
            attribute :>> conditionExpr = "inputs.build-command != ''";
            attribute :>> usesActionRepo = "shell";
            attribute :>> envSpec = "CI_COMMAND=${{ inputs.build-command }}";
            attribute :>> withSpec = "";
            attribute :>> runCommand = "bash -euo pipefail -c \"$CI_COMMAND\"";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
        }
        part step13Validate : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 13;
            attribute :>> stepId = "";
            attribute :>> stepName = "Test and validate";
            attribute :>> conditionExpr = "always";
            attribute :>> usesActionRepo = "shell";
            attribute :>> envSpec = "CI_COMMAND=${{ inputs.validation-command }}";
            attribute :>> withSpec = "";
            attribute :>> runCommand = "bash -euo pipefail -c \"$CI_COMMAND\"";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = false;
        }
        part step14SaveCache : WorkflowStepDef subsets steps {
            attribute :>> stepOrder = 14;
            attribute :>> stepId = "";
            attribute :>> stepName = "Save cache (main branch only)";
            attribute :>> conditionExpr = "inputs.cache-path != '' && github.ref == 'refs/heads/main' && steps.cache-restore.outputs.cache-hit != 'true'";
            attribute :>> usesActionRepo = "actions/cache/save";
            attribute :>> envSpec = "";
            attribute :>> withSpec = "path=${{ inputs.cache-path }};key=${{ inputs.cache-key }}";
            attribute :>> runCommand = "";
            attribute :>> enforcesRunnerAllowlist = false;
            attribute :>> enforcesSlimTimeoutCap = false;
            attribute :>> savesCacheOnlyOnMain = true;
            ref :>> actionPin = pinCache;
        }
    }

    part bindingReusableCi : ProjectionBindingDef {
        attribute :>> bindingId = "BindReusableCi";
        attribute :>> targetPath = ".github/workflows/reusable-ci.yml";
        attribute :>> sourceModelPath = "models/components/ReusableCiWorkflow.sysml";
        attribute :>> backProjectedFromSha = "8ab9c3c";
    }
}
