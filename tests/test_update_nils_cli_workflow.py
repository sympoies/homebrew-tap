import re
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


def selects_self_hosted(workflow: str) -> bool:
    """True if any runner selector names `self-hosted` or the runner's own label."""
    listing = False
    for line in workflow.splitlines():
        line = line.split("#", 1)[0].rstrip()
        if "self-hosted" in line:
            return True
        selector = re.match(r"\s*(?:runs-on|runner_os):\s*(.*)$", line)
        if selector:
            if "brew-test" in selector.group(1):
                return True
            listing = not selector.group(1)
        elif listing and re.match(r"\s*-\s*brew-test$", line):
            return True
        elif line and not line.lstrip().startswith("- "):
            listing = False
    return False


class SelfHostedRunnerPolicyTests(unittest.TestCase):
    """A public repository's self-hosted runner must stay out of reach of pull requests."""

    def test_only_the_dispatch_only_update_workflow_selects_a_self_hosted_runner(self) -> None:
        selecting = [
            path.name
            for path in sorted(WORKFLOW.parent.glob("*.y*ml"))
            if selects_self_hosted(path.read_text(encoding="utf-8"))
        ]
        self.assertEqual(selecting, [WORKFLOW.name])

        triggers = re.search(r"^on:\n((?:[ \t].*\n|\n)+)", WORKFLOW.read_text(encoding="utf-8"), re.M)
        self.assertEqual(
            set(re.findall(r"^  ([a-z_]+):", triggers.group(1), re.M)),
            {"repository_dispatch", "workflow_dispatch"},
        )


if __name__ == "__main__":
    unittest.main()
