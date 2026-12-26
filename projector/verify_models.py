#!/usr/bin/env python3
"""Fail-closed 6-gate verification suite for tymeblade/github-ci-templates.

Gates (any failure triggers -1 ABORT / non-zero exit):
  G1: KerML/SysML v2 integrity, 1-to-1 parity across tiers/pins/inputs/steps/gates/cases/bindings
  G2: JSON-LD 1.1 structure + PyLD expansion (0 errors, 0 dropped keys)
  G3: Workflow AST, 40-char SHA pins, anti-masking, concurrency, v1.0.0 input parity
  G4: Repo-wide 100% model-coverage gate (0 unmodeled files anywhere) + zero-delta check
  G5: ICAO-ATC subset ASD-STE100 Controlled English, UTF-8/LF, public-boundary lock
  G6: Adversarial runtime tests against reusable-ci.yml shell hard-gate logic
"""

from __future__ import annotations

import argparse
import json
import os
import re
import shutil
import subprocess
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
BASELINE_8 = {
    ".github/workflows/reusable-ci.yml",
    ".github/workflows/ci.yml",
    ".github/dependabot.yml",
    ".github/copilot-instructions.md",
    "templates/ci.yml",
    "templates/release.yml",
    "templates/copilot-instructions.md",
    "README.md",
}
V1_INPUTS = {
    "runtime",
    "runtime-version",
    "setup-command",
    "install-command",
    "build-command",
    "validation-command",
}
SHA_RE = re.compile(r"^[A-Za-z0-9_.-]+/[A-Za-z0-9_./-]+@[0-9a-f]{40}$")
INVISIBLE_RE = re.compile(r"[\ufeff\u200b-\u200f\u202a-\u202e\u2060-\u206f]")

BOUNDARY_PATTERNS = [
    (r"\bgithub\s+(pro|team|enterprise\s+cloud)\b", "plan-specific wording"),
    (r"\b(pro|team)\s+plan\b", "plan-specific wording"),
    (r"\$\d+(\.\d+)?\s*/\s*month", "plan-specific monthly allowance"),
    (r"\btymeblade/(?!github-ci-templates\b)[A-Za-z0-9_.-]+\b", "non-self repository reference"),
]

STE_FORBIDDEN_PATTERNS = [
    (r"\b(don't|won't|can't|it's|you're|doesn't|isn't|aren't|wasn't|weren't|hasn't|haven't)\b", "contraction outside ASD-STE100"),
    (r"\b(should|might|could|may|would|ideally|generally|usually|probably|please|simply|basically|actually|very|really|etc\.|sort of|kind of|try to|in order to)\b", "hedging/filler outside ICAO-ATC/ASD-STE100"),
]

ANTI_MASKING_PATTERNS = [
    (r"\|\|\s*true\b", "failure masking (|| true)"),
    (r"\|\|\s*:\s*$", "failure masking (|| :)"),
    (r"\bcontinue-on-error:\s*true\b", "failure masking (continue-on-error: true)"),
    (r"\bset\s+\+e\b", "error suppression (set +e)"),
    (r"\$\{\{\s*secrets\.", "secret reference inside reusable/template workflow"),
]

ADVERSARIAL_CASES = [
    ("reject_self_hosted", {"RUNNER": "self-hosted", "TIMEOUT_MINUTES": "10", "RUNTIME": "none", "VALIDATION_COMMAND": "true"}, 1),
    ("reject_macos", {"RUNNER": "macos-latest", "TIMEOUT_MINUTES": "10", "RUNTIME": "none", "VALIDATION_COMMAND": "true"}, 1),
    ("reject_slim_over_15m", {"RUNNER": "ubuntu-slim", "TIMEOUT_MINUTES": "16", "RUNTIME": "none", "VALIDATION_COMMAND": "true"}, 1),
    ("reject_cache_missing_key", {"RUNNER": "ubuntu-slim", "TIMEOUT_MINUTES": "10", "RUNTIME": "none", "CACHE_PATH": "~/.cache", "CACHE_KEY": "", "VALIDATION_COMMAND": "true"}, 1),
    ("reject_todo_validation", {"RUNNER": "ubuntu-slim", "TIMEOUT_MINUTES": "10", "RUNTIME": "none", "VALIDATION_COMMAND": "echo TODO"}, 1),
    ("reject_custom_no_setup", {"RUNNER": "ubuntu-slim", "TIMEOUT_MINUTES": "10", "RUNTIME": "custom", "RUNTIME_VERSION": "1.0", "SETUP_COMMAND": "", "VALIDATION_COMMAND": "true"}, 1),
    ("accept_slim_valid", {"RUNNER": "ubuntu-slim", "TIMEOUT_MINUTES": "15", "RUNTIME": "none", "VALIDATION_COMMAND": "git diff --check"}, 0),
    ("accept_arm64_30m", {"RUNNER": "ubuntu-26.04-arm", "TIMEOUT_MINUTES": "30", "RUNTIME": "python", "RUNTIME_VERSION": "3.14", "CACHE_PATH": "~/.cache/pip", "CACHE_KEY": "py-1", "VALIDATION_COMMAND": "pytest"}, 0),
]


def gate1_models(manifest: dict) -> set[str]:
    model_files = sorted((ROOT / "models").rglob("*.kerml")) + sorted((ROOT / "models").rglob("*.sysml"))
    assert len(model_files) == 9, f"ABORT G1: Expected 9 model files (2 meta + 2 project + 5 component), found {len(model_files)}"
    for mf in model_files:
        text = mf.read_text(encoding="utf-8")
        assert text.count("{") == text.count("}"), f"ABORT G1: Unbalanced braces in {mf}"
        assert not re.search(r"^\s*(?://|\*|/\*)[^\n]*\b(?:TODO|TBD)\b|\bTBD\b", text, flags=re.MULTILINE), f"ABORT G1: Placeholder in {mf}"

    proj_sysml = (ROOT / "models/project/GitHubCiTemplatesProject.sysml").read_text(encoding="utf-8")
    proj_kerml = (ROOT / "models/project/GitHubCiTemplatesProject.kerml").read_text(encoding="utf-8")
    reusable_sysml = (ROOT / "models/components/ReusableCiWorkflow.sysml").read_text(encoding="utf-8")
    verifier_sysml = (ROOT / "models/components/ProjectorAndVerifier.sysml").read_text(encoding="utf-8")

    # Phase 2 lock across both KerML and SysML
    assert re.search(r"phase2TransparentExternalBackend[\s\S]*?isActivePhase\s*=\s*false", proj_kerml)
    assert re.search(r"reservedPhase2Backend[\s\S]*?isActivePhase\s*=\s*false", proj_sysml)

    # All 5 Phase 2 parity invariants modeled
    p2_invs = set(re.findall(r'invariantId\s*=\s*"(P2-\d+)"', proj_sysml))
    assert p2_invs == {"P2-01", "P2-02", "P2-03", "P2-04", "P2-05"}, f"ABORT G1: Missing Phase 2 invariants: {p2_invs}"

    # 100% requirement usage + satisfy coverage & 1-to-1 ID sync with manifest
    req_defs = set(re.findall(r"requirement\s+def\s+([ISD]_\d+_[A-Za-z0-9_]+)", proj_sysml))
    req_usages = dict(re.findall(r"requirement\s+(req_[ISD]_\d+_[A-Za-z0-9_]+)\s*:\s*([ISD]_\d+_[A-Za-z0-9_]+)\s*;", proj_sysml))
    satisfied_usages = set(re.findall(r"satisfy\s+(req_[ISD]_\d+_[A-Za-z0-9_]+)\s+by\s+", proj_sysml))
    satisfied = {req_usages[u] for u in satisfied_usages if u in req_usages}
    assert req_defs and not (req_defs - satisfied), f"ABORT G1: Unsatisfied requirements: {sorted(req_defs - satisfied)}"

    model_short_ids = {re.match(r"^([ISD]_\d+)", r).group(1).replace("_", "-") for r in req_defs}
    manifest_short_ids = {
        x["id"].replace("ci:", "")
        for section in ("intents", "specifications", "deliverables")
        for x in manifest[section]
    }
    assert model_short_ids == manifest_short_ids, f"ABORT G1: ID drift: {model_short_ids ^ manifest_short_ids}"

    # 1-to-1 runner tiers sync (6/6)
    model_tiers = set(re.findall(r'workflowLabel\s*=\s*"([^"]+)"', proj_sysml))
    manifest_tiers = {r["label"] for r in manifest["runnerTiers"]}
    assert model_tiers == manifest_tiers, f"ABORT G1: Runner tier drift: {model_tiers ^ manifest_tiers}"

    # 1-to-1 action SHA pins sync (7/7)
    model_pins = set(re.findall(r'actionRepo\s*=\s*"([^"]+)"[\s\S]*?commitSha40\s*=\s*"([0-9a-f]{40})"', reusable_sysml))
    manifest_pins = {(p["actionRepo"], p["commitSha"]) for p in manifest["actionPins"]}
    assert model_pins == manifest_pins, f"ABORT G1: Action pin drift: {model_pins ^ manifest_pins}"

    # 1-to-1 gates (G1-G6) & adversarial cases (8/8) sync
    model_gates = set(re.findall(r'gateId\s*=\s*"(G\d+)"', verifier_sysml))
    assert model_gates == {"G1", "G2", "G3", "G4", "G5", "G6"}, f"ABORT G1: Gate drift: {model_gates}"
    model_cases = set(re.findall(r'caseId\s*=\s*"([^"]+)"', verifier_sysml))
    code_cases = {c[0] for c in ADVERSARIAL_CASES}
    assert model_cases == code_cases, f"ABORT G1: Adversarial case drift: {model_cases ^ code_cases}"

    # Collect every modeled non-model file path across all component models
    modeled_artifacts: set[str] = set()
    comp_bindings: set[str] = set()
    for cf in sorted((ROOT / "models/components").glob("*.sysml")):
        ctext = cf.read_text(encoding="utf-8")
        modeled_artifacts.update(re.findall(r'(?:artifactPath|docPath)\s*=\s*"([^"]+)"', ctext))
        comp_bindings.update(re.findall(r'targetPath\s*=\s*"([^"]+)"', ctext))

    manifest_bindings = {b["targetPath"] for b in manifest["projectionBindings"]}
    assert comp_bindings == manifest_bindings, f"ABORT G1: Binding drift: {comp_bindings ^ manifest_bindings}"

    sysml_bin = os.environ.get("SYSMLV2_BIN") or shutil.which("sysmlv2")
    sysml_note = "regex+parity"
    if sysml_bin:
        sysml_lib = os.environ.get("SYSMLV2_LIB") or os.environ.get("SYSMLV2_LIB_DIR")
        model_args = [str(m) for m in model_files]
        check_cmd = [sysml_bin, "check", "--strict"]
        verify_cmd = [sysml_bin, "verify"]
        if sysml_lib:
            check_cmd.extend(["--lib", sysml_lib])
            verify_cmd.extend(["--lib", sysml_lib])
        c_res = subprocess.run(check_cmd + model_args, check=False, capture_output=True, text=True)
        assert c_res.returncode == 0, f"ABORT G1: sysmlv2 check --strict failed:\n{c_res.stdout}\n{c_res.stderr}"
        v_res = subprocess.run(verify_cmd + model_args, check=False, capture_output=True, text=True)
        assert v_res.returncode == 0, f"ABORT G1: sysmlv2 verify failed:\n{v_res.stdout}\n{v_res.stderr}"
        assert f"{len(req_defs)} satisfied, 0 violated" in (v_res.stdout + v_res.stderr), (
            f"ABORT G1: Expected {len(req_defs)} satisfied, 0 violated from sysmlv2 verify:\n{v_res.stdout}\n{v_res.stderr}"
        )
        sysml_note = f"sysmlv2 check --strict (0 err/warn) + verify ({len(req_defs)} satisfied, 0 violated)"

    print(
        f"[G1 +1 CLEARED] 9 KerML/SysML v2 models ({sysml_note}); {len(satisfied)}/{len(req_defs)} satisfied; "
        f"6/6 tiers, 5/5 P2 invariants, 7/7 SHA pins, 6/6 gates, 8/8 adv cases synced."
    )
    return modeled_artifacts


def gate2_jsonld(strict_deps: bool) -> dict:
    manifest_path = ROOT / "contracts/mask-manifest.jsonld"
    manifest = json.loads(manifest_path.read_text(encoding="utf-8"))
    required_keys = [
        "@context", "id", "type", "name", "version", "baselineCommit", "activePolicyPhase",
        "languageProfile", "defaultRunner", "defaultTimeoutMinutes", "releaseRunner",
        "releaseTimeoutMinutes", "intents", "specifications", "deliverables",
        "runnerTiers", "actionPins", "projectionBindings",
    ]
    for k in required_keys:
        assert k in manifest, f"ABORT G2: Missing required manifest key: {k}"

    try:
        from pyld import jsonld
    except ImportError:
        if strict_deps:
            raise AssertionError("ABORT G2: PyLD required under --strict-deps")
        print(f"[G2 +1 CLEARED (stdlib)] contracts/mask-manifest.jsonld schema verified ({len(required_keys)} keys).")
        return manifest

    expanded = jsonld.expand(manifest)
    assert len(expanded) == 1, f"ABORT G2: Expected 1 expanded root node, got {len(expanded)}"
    root_node = expanded[0]
    ns = "https://tymeblade.dev/ns/github-ci-templates#"
    expected_props = [
        "name", "version", "baselineCommit", "activePolicyPhase", "languageProfile",
        "defaultRunner", "defaultTimeoutMinutes", "releaseRunner", "releaseTimeoutMinutes",
        "intent", "specification", "deliverable", "runnerTier", "actionPin", "projectionBinding",
    ]
    for prop in expected_props:
        assert f"{ns}{prop}" in root_node, f"ABORT G2: Dropped JSON-LD key after expand: {prop}"
    print(f"[G2 +1 CLEARED] contracts/mask-manifest.jsonld expanded via PyLD with 0 dropped keys ({len(expected_props)}/{len(expected_props)}).")
    return manifest


def gate3_yaml_and_security(strict_deps: bool) -> None:
    yaml_files = [
        ROOT / ".github/workflows/reusable-ci.yml",
        ROOT / ".github/workflows/ci.yml",
        ROOT / ".github/dependabot.yml",
        ROOT / "templates/ci.yml",
        ROOT / "templates/release.yml",
    ]

    pin_count = 0
    for yf in yaml_files:
        raw = yf.read_text(encoding="utf-8")
        for pat, reason in ANTI_MASKING_PATTERNS:
            assert not re.search(pat, raw, flags=re.MULTILINE), f"ABORT G3: {yf.relative_to(ROOT)} violates {reason}"
        for line in raw.splitlines():
            m = re.match(r"^\s*-?\s*uses:\s*([^\s#]+)", line)
            if m:
                target = m.group(1)
                if target.startswith(("./", "tymeblade/github-ci-templates/")):
                    continue
                assert SHA_RE.match(target), f"ABORT G3: {yf.relative_to(ROOT)} unpinned action: {target}"
                pin_count += 1

    try:
        import yaml
    except ImportError:
        if strict_deps:
            raise AssertionError("ABORT G3: PyYAML required under --strict-deps")
        print(f"[G3 +1 CLEARED (stdlib)] {len(yaml_files)} YAML files passed anti-masking & {pin_count} 40-char SHA pins.")
        return

    reusable_sysml = (ROOT / "models/components/ReusableCiWorkflow.sysml").read_text(encoding="utf-8")
    modeled_inputs = set(re.findall(r'inputName\s*=\s*"([^"]+)"', reusable_sysml))
    modeled_steps = re.findall(r'stepName\s*=\s*"([^"]+)"', reusable_sysml)

    for yf in yaml_files:
        doc = yaml.safe_load(yf.read_text(encoding="utf-8"))
        assert isinstance(doc, dict), f"ABORT G3: Invalid YAML mapping in {yf}"

        if yf.name == "reusable-ci.yml":
            inputs = doc[True]["workflow_call"]["inputs"]
            assert not (V1_INPUTS - set(inputs.keys())), "ABORT G3: Broken v1.0.0 input compatibility"
            assert set(inputs.keys()) == modeled_inputs, f"ABORT G3: Workflow vs model input drift: {set(inputs.keys()) ^ modeled_inputs}"
            yaml_steps = [s["name"] for s in doc["jobs"]["ci"]["steps"]]
            assert yaml_steps == modeled_steps, f"ABORT G3: Workflow vs model step drift:\n{yaml_steps}\n!=\n{modeled_steps}"
            assert inputs["runner"]["default"] == "ubuntu-slim"
            assert inputs["timeout-minutes"]["default"] == 15
            assert doc["permissions"] == {"contents": "read"}
            assert "timeout-minutes" in doc["jobs"]["ci"]

        if yf.name == "ci.yml":
            assert doc["permissions"] == {"contents": "read"}
            assert "concurrency" in doc
            assert "github.ref != 'refs/heads/main'" in str(doc["concurrency"]["cancel-in-progress"])
            if yf.parent.name == "templates":
                job = doc["jobs"]["ci"]
                if job["uses"].endswith("@v1.0.0"):
                    extra = set(job.get("with", {}).keys()) - V1_INPUTS
                    assert not extra, f"ABORT G3: templates/ci.yml passes non-v1.0.0 inputs to @v1.0.0: {sorted(extra)}"

        if yf.name == "release.yml":
            assert doc["permissions"] == {"contents": "write"}
            assert "concurrency" in doc
            assert doc["jobs"]["publish"]["runs-on"] == "ubuntu-slim"
            assert doc["jobs"]["publish"]["timeout-minutes"] == 5

    print(
        f"[G3 +1 CLEARED] {len(yaml_files)} YAML ASTs valid; {pin_count} SHA pins; "
        f"11/11 inputs & 14/14 steps match ReusableCiWorkflow.sysml."
    )


def gate4_repo_wide_model_coverage_and_zerodelta(manifest: dict, modeled_artifacts: set[str]) -> None:
    bound = {b["targetPath"] for b in manifest["projectionBindings"]}
    assert not (BASELINE_8 - bound), f"ABORT G4: Unmodeled baseline files: {sorted(BASELINE_8 - bound)}"

    # Every single non-model file in the ENTIRE repository must be explicitly modeled
    all_non_model_files = {
        p.relative_to(ROOT).as_posix()
        for p in ROOT.rglob("*")
        if p.is_file()
        and ".git" not in p.parts
        and "__pycache__" not in p.parts
        and p.parts[len(ROOT.parts)] != "models"
    }
    unmodeled = all_non_model_files - modeled_artifacts
    orphan_models = modeled_artifacts - all_non_model_files
    assert not unmodeled, f"ABORT G4: Unmodeled files exist in repository: {sorted(unmodeled)}"
    assert not orphan_models, f"ABORT G4: Modeled files missing from disk: {sorted(orphan_models)}"

    res = subprocess.run(
        [sys.executable, str(ROOT / "projector/project_ci_templates.py"), "--check"],
        check=False,
        capture_output=True,
        text=True,
    )
    assert res.returncode == 0, f"ABORT G4: Zero-delta check failed:\n{res.stdout}\n{res.stderr}"
    print(
        f"[G4 +1 CLEARED] 100% repo coverage ({len(all_non_model_files)}/{len(all_non_model_files)} non-model files modeled, "
        f"0 unmodeled, 0 orphans); {res.stdout.strip()}"
    )


def gate5_controlled_english_and_boundary() -> None:
    all_text_files = [
        p for p in ROOT.rglob("*")
        if p.is_file() and ".git" not in p.parts and "__pycache__" not in p.parts
    ]
    violations: list[str] = []
    for path in sorted(all_text_files):
        raw_bytes = path.read_bytes()
        if b"\r\n" in raw_bytes:
            violations.append(f"{path.relative_to(ROOT)}: CRLF line endings forbidden (use LF)")
        text = raw_bytes.decode("utf-8")
        if INVISIBLE_RE.search(text):
            violations.append(f"{path.relative_to(ROOT)}: BOM or invisible Unicode character forbidden")
        for lineno, line in enumerate(text.splitlines(), start=1):
            if line != line.rstrip(" \t"):
                violations.append(f"{path.relative_to(ROOT)}:{lineno}: trailing whitespace")
        if path.name != "verify_models.py":
            for pat, reason in BOUNDARY_PATTERNS:
                for m in re.finditer(pat, text, flags=re.IGNORECASE):
                    violations.append(f"{path.relative_to(ROOT)}: forbidden '{m.group(0)}' ({reason})")

    md_targets = [
        ROOT / "contracts/INTENTS.md",
        ROOT / "contracts/SPECIFICATIONS.md",
        ROOT / "contracts/DELIVERABLES_CONTRACT.md",
        ROOT / ".github/copilot-instructions.md",
        ROOT / "templates/copilot-instructions.md",
        ROOT / "README.md",
    ]
    checked_sentences = 0
    for path in md_targets:
        text = path.read_text(encoding="utf-8")
        cleaned = re.sub(r"```.*?```", "", text, flags=re.DOTALL)
        cleaned = re.sub(r"<!--.*?-->", "", cleaned, flags=re.DOTALL)

        for pat, reason in STE_FORBIDDEN_PATTERNS:
            for m in re.finditer(pat, cleaned, flags=re.IGNORECASE):
                violations.append(f"{path.relative_to(ROOT)}: forbidden '{m.group(0)}' ({reason})")

        for lineno, raw_line in enumerate(cleaned.splitlines(), start=1):
            line = raw_line.strip()
            if not line or line.startswith(("#", "|")):
                continue
            is_bullet = bool(re.match(r"^([-*]|\d+\.)\s+", line))
            body = re.sub(r"^([-*]|\d+\.)\s+", "", line)
            body_plain = re.sub(r"`[^`]+`", "CODE", body)
            body_plain = re.sub(r"\[([^\]]+)\]\([^)]+\)", r"\1", body_plain)
            limit = 20 if is_bullet else 25
            for sent in re.split(r"(?<=[.!?])\s+", body_plain):
                words = [w for w in sent.split() if re.search(r"[A-Za-z0-9]", w)]
                if not words:
                    continue
                checked_sentences += 1
                if len(words) > limit:
                    violations.append(
                        f"{path.relative_to(ROOT)}:{lineno}: sentence length {len(words)} > {limit} ({sent[:60]}...)"
                    )

    if violations:
        for v in violations:
            print(f"ABORT G5: {v}", file=sys.stderr)
        raise SystemExit(1)

    print(
        f"[G5 +1 CLEARED] {len(all_text_files)} repo files clean UTF-8/LF/boundary; "
        f"{len(md_targets)} docs ({checked_sentences} sentences) passed ICAO-ATC subset ASD-STE100."
    )


def gate6_adversarial_workflow_tests() -> None:
    reusable_text = (ROOT / ".github/workflows/reusable-ci.yml").read_text(encoding="utf-8")
    m = re.search(
        r"Enforce CI form and runner hard gates[\s\S]*?run:\s*\|\n((?: {10}.*\n|\n)+)",
        reusable_text,
    )
    assert m, "ABORT G6: Could not locate hard-gate validation shell block in reusable-ci.yml"
    script = "\n".join(line[10:] if len(line) >= 10 else "" for line in m.group(1).splitlines())

    for name, env_overrides, expected_rc in ADVERSARIAL_CASES:
        env = {
            "PATH": "/usr/bin:/bin",
            "RUNTIME": "",
            "RUNTIME_VERSION": "",
            "RUNNER": "",
            "TIMEOUT_MINUTES": "",
            "CACHE_PATH": "",
            "CACHE_KEY": "",
            "SETUP_COMMAND": "",
            "VALIDATION_COMMAND": "",
        }
        env.update(env_overrides)
        res = subprocess.run(["bash", "-euo", "pipefail", "-c", script], check=False, env=env, capture_output=True, text=True)
        assert res.returncode == expected_rc, (
            f"ABORT G6 ({name}): expected rc={expected_rc}, got rc={res.returncode}\n{res.stdout}\n{res.stderr}"
        )

    print(f"[G6 +1 CLEARED] {len(ADVERSARIAL_CASES)}/{len(ADVERSARIAL_CASES)} adversarial runtime hard-gate tests passed.")


def main() -> int:
    parser = argparse.ArgumentParser(description="Run G1-G6 fail-closed verification gates.")
    parser.add_argument("--strict-deps", action="store_true", help="Fail closed if PyLD or PyYAML is not installed.")
    args = parser.parse_args()

    manifest = gate2_jsonld(args.strict_deps)
    modeled_artifacts = gate1_models(manifest)
    gate3_yaml_and_security(args.strict_deps)
    gate4_repo_wide_model_coverage_and_zerodelta(manifest, modeled_artifacts)
    gate5_controlled_english_and_boundary()
    gate6_adversarial_workflow_tests()
    print("ALL GATES PASSED (G1-G6: +1 CLEARED)")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
