package GitHubCiTemplatesProjectKerML {
    private import CiTemplateMetaModelKerML::*;

    doc /*
     * Project-level KerML instantiation for tymeblade/github-ci-templates.
     * Locks Phase 1 (GitHub-hosted only) and reserves Phase 2 (transparent
     * external/self-hosted parity) under strict behavioral invariants.
     */

    feature phase1GitHubHostedBackend : ExecutionBackend {
        feature :>> backendId = "github-hosted-phase1";
        feature :>> isGitHubHosted = true;
        feature :>> isActivePhase = true;
        feature :>> requiresPrivateRepoOnly = false;
        feature :>> ephemeralCleanWorkspace = true;
        feature :>> transparentRunsOnParity = true;
    }

    feature phase2TransparentExternalBackend : ExecutionBackend {
        feature :>> backendId = "external-parity-phase2-reserved";
        feature :>> isGitHubHosted = false;
        feature :>> isActivePhase = false;
        feature :>> requiresPrivateRepoOnly = true;
        feature :>> ephemeralCleanWorkspace = true;
        feature :>> transparentRunsOnParity = true;
    }

    feature cachePolicy : CachingPolicySpec {
        feature :>> restoreOnAllRefs = true;
        feature :>> saveOnlyOnMain = true;
        feature :>> repoFreeCapGb = 10;
    }

    feature cyclePolicy : CycleModeSpec {
        feature :>> primaryMode = "Autonomous Anti-Fragile Cycle";
        feature :>> derivedOptInMode = "Continuous Anti-Fragile Cycle (CAC)";
        feature :>> forbidsFailureMasking = true;
    }
}
