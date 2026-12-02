import json
import re
import subprocess
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
WORKFLOW = ROOT / ".github/workflows/update-nils-cli-formula.yml"


def job(name: str) -> str:
    workflow = WORKFLOW.read_text(encoding="utf-8")
    start = workflow.index(f"\n  {name}:\n") + 1
    following = re.search(r"\n  [A-Za-z0-9_-]+:\n", workflow[start:])
    return workflow[start : start + following.start()] if following else workflow[start:]


class NilsCliRecoveryWorkflowTests(unittest.TestCase):
    def test_manual_recovery_fails_before_checkout_when_revision_drifts(self) -> None:
        workflow = WORKFLOW.read_text(encoding="utf-8")

        self.assertIn("expected_workflow_sha:", workflow)
        guard = workflow.index("- name: Verify recovery workflow revision")
        checkout = workflow.index("- name: Checkout")
        self.assertLess(guard, checkout)
        self.assertIn("EXPECTED_WORKFLOW_SHA: ${{ inputs.expected_workflow_sha }}", workflow)
        self.assertIn('[[ "${EXPECTED_WORKFLOW_SHA}" =~ ^[0-9a-f]{40}$ ]]', workflow)
        self.assertIn('[[ "${GITHUB_SHA}" == "${EXPECTED_WORKFLOW_SHA}" ]]', workflow)

    def test_noop_formula_path_outputs_a_commit_sha_not_the_blob_sha(self) -> None:
        workflow = WORKFLOW.read_text(encoding="utf-8")

        self.assertIn("github.rest.repos.getCommit({", workflow)
        self.assertIn("const branchHead = branchCommit.sha;", workflow)
        self.assertIn("ref: branchHead,", workflow)
        self.assertIn("core.setOutput('commit_sha', branchHead);", workflow)
        self.assertNotIn("core.setOutput('commit_sha', data.sha);", workflow)

    def test_self_hosted_macos_is_only_a_fallback_or_an_explicit_choice(self) -> None:
        hosted = job("brew-test-macos")
        fallback = job("brew-test-macos-fallback")

        self.assertIn("runs-on: macos-latest", hosted)
        self.assertIn("if: inputs.macos_runner != 'self-hosted'", hosted)
        self.assertIn("runs-on: [self-hosted, macOS, ARM64, brew-test]", fallback)
        self.assertIn("!cancelled() && needs.prepare.result == 'success'", fallback)
        self.assertIn(
            "(inputs.macos_runner == 'self-hosted' || needs.brew-test-macos.result == 'cancelled')",
            fallback,
        )
        self.assertEqual(WORKFLOW.read_text(encoding="utf-8").count("self-hosted, macOS"), 1)

    def test_brew_test_jobs_cannot_write_the_repository(self) -> None:
        for name in ("brew-test-linux", "brew-test-macos", "brew-test-macos-fallback"):
            self.assertIn("permissions:\n      contents: read", job(name), name)
        shared = job("brew-test-linux")
        self.assertIn("persist-credentials: false", shared)
        for name in ("brew-test-macos", "brew-test-macos-fallback"):
            self.assertIn("steps: *brew_test_steps", job(name), name)

    def test_release_needs_linux_and_one_successful_macos_job(self) -> None:
        commit = job("commit")

        self.assertIn("needs.brew-test-linux.result == 'success'", commit)
        self.assertIn(
            "(needs.brew-test-macos.result == 'success' || needs.brew-test-macos-fallback.result == 'success')",
            commit,
        )
        self.assertIn("!cancelled() && needs.commit.result == 'success'", job("tap-release"))


def parse_workflow(path: Path) -> dict:
    # Psych is part of Ruby, which is available on the CI runner. YAML 1.1
    # resolves the unquoted GitHub Actions key "on" as true.
    source = """require 'yaml'; require 'json'
value = YAML.safe_load_file(ARGV[0], aliases: true)
value['on'] = value.delete(true) if value.key?(true)
puts JSON.generate(value)
"""
    return json.loads(subprocess.run(
        ["ruby", "-e", source, str(path)], check=True, capture_output=True, text=True
    ).stdout)


def hosted_selector(value, job: dict) -> bool:
    if isinstance(value, str):
        if value.lower() in {"ubuntu-latest", "macos-latest"}:
            return True
        if value == "${{ matrix.runner_os }}":
            matrix = job.get("strategy", {}).get("matrix", {})
            return (set(matrix) == {"runner_os"} and isinstance(matrix["runner_os"], list)
                    and bool(matrix["runner_os"])
                    and all(hosted_selector(item, {}) for item in matrix["runner_os"]))
    return False


class SelfHostedRunnerPolicyTests(unittest.TestCase):
    """A public repository's self-hosted runner must stay out of reach of pull requests."""

    def test_only_the_dispatch_only_update_workflow_selects_a_self_hosted_runner(self) -> None:
        fallback_seen = False
        for path in sorted(WORKFLOW.parent.glob("*.y*ml")):
            workflow = parse_workflow(path)
            jobs = workflow["jobs"]
            for name, job in jobs.items():
                with self.subTest(workflow=path.name, job=name):
                    if path.name == WORKFLOW.name and name == "brew-test-macos-fallback":
                        self.assertEqual([label.lower() for label in job["runs-on"]],
                                         ["self-hosted", "macos", "arm64", "brew-test"])
                        triggers = workflow["on"]
                        self.assertEqual(set(triggers), {"repository_dispatch", "workflow_dispatch"})
                        fallback_seen = True
                    elif path.name == "brew-test.yml" and name == "brew-test":
                        self.assertEqual(set(workflow["on"]), {"workflow_call"})
                        self.assertEqual(job.get("runs-on"), "${{ inputs.runner_os }}")
                    elif "uses" in job:
                        self.assertEqual(job["uses"], "./.github/workflows/brew-test.yml")
                        self.assertTrue(hosted_selector(job.get("with", {}).get("runner_os"), job))
                    else:
                        self.assertTrue(hosted_selector(job.get("runs-on"), job))
        self.assertTrue(fallback_seen)


if __name__ == "__main__":
    unittest.main()
