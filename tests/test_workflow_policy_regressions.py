import tempfile
import unittest
from pathlib import Path
from unittest.mock import patch

from tests import test_update_nils_cli_workflow as policy


class WorkflowPolicyRegressionTests(unittest.TestCase):
    def policy_passes(self, extra: str, update_suffix: str = "", trigger: str = "") -> bool:
        with tempfile.TemporaryDirectory() as directory:
            workflows = Path(directory)
            for path in policy.WORKFLOW.parent.glob("*.y*ml"):
                (workflows / path.name).write_text(path.read_text(encoding="utf-8"), encoding="utf-8")
            update = workflows / policy.WORKFLOW.name
            update_text = update.read_text(encoding="utf-8")
            if trigger:
                update_text = update_text.replace("\npermissions:", f"\n# comment\n  {trigger}\n\npermissions:", 1)
            update.write_text(update_text + update_suffix, encoding="utf-8")
            if extra:
                (workflows / "exposure.yml").write_text(extra, encoding="utf-8")
            with patch.object(policy, "WORKFLOW", update):
                result = unittest.TestResult()
                policy.SelfHostedRunnerPolicyTests(
                    "test_only_the_dispatch_only_update_workflow_selects_a_self_hosted_runner"
                ).run(result)
                return result.wasSuccessful()

    def test_unsafe_selectors_are_rejected(self):
        selectors = [
            "macOS", "[macOS, ARM64]", "Self-Hosted", "Brew-Test",
            '"\\u006dacOS"', "{labels: [macOS, ARM64]}", "{group: custom}",
            "{labels: macOS}", ">-\n      macOS", "${{ vars.RUNNER }}",
            "${{ format('{0}', 'macOS') }}", "${{ matrix.other }}",
            "${{ vars.RUNNER || 'ubuntu-latest' }} # comment",
        ]
        for selector in selectors:
            with self.subTest(selector=selector):
                self.assertFalse(self.policy_passes(f"on: pull_request\njobs:\n  test:\n    runs-on: {selector}\n"))
        for body in [
            '"runs-on": macOS',
            'runs-on: &runner macOS\n  second:\n    runs-on: *runner',
            'uses: ./.github/workflows/brew-test.yml\n    with:\n      runner_os: macOS',
            'uses: ./.github/workflows/brew-test.yml\n    with:\n      runner_os: ${{ vars.RUNNER }}',
            'uses: example/project/.github/workflows/test.yml@main',
            'runs-on: ${{ matrix.runner_os }}\n    strategy:\n      matrix:\n        runner_os: [ubuntu-latest, macOS]',
        ]:
            with self.subTest(body=body):
                self.assertFalse(self.policy_passes(f"on: pull_request\njobs:\n  test:\n    {body}\n"))
        self.assertFalse(self.policy_passes('on: pull_request\njobs: {test: {runs-on: macOS}}\n'))

    def test_untrusted_triggers_are_rejected_even_after_comments(self):
        for trigger in ['"pull_request_target":', 'pull_request :', 'issue_comment:']:
            with self.subTest(trigger=trigger):
                self.assertFalse(self.policy_passes("", trigger=trigger))

    def test_second_self_hosted_job_is_rejected(self):
        self.assertFalse(self.policy_passes('', '\n  second-runner:\n    runs-on: brew-test\n'))
