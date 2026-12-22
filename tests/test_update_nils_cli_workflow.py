import os
import re
import subprocess
import tempfile
import unittest
from pathlib import Path


ROOT = Path(__file__).resolve().parents[1]
WORKFLOW = ROOT / ".github/workflows/update-nils-cli-formula.yml"
META_STEP = "- name: Resolve release metadata"
EXPRESSION = re.compile(r"\$\{\{([^}]*)\}\}")


def render(expression_value: str, context: dict) -> str:
    """Render `${{ ... }}` expressions the way Actions renders a missing field."""
    def replace(match: re.Match) -> str:
        node = context
        for part in match.group(1).strip().split("."):
            node = node.get(part) if isinstance(node, dict) else None
        return "" if node is None else str(node)

    return EXPRESSION.sub(replace, expression_value)


def meta_step(workflow: str) -> tuple[dict[str, str], str]:
    """Return the env mapping and shell script of the release metadata step."""
    lines = workflow.splitlines()
    matches = [index for index, line in enumerate(lines) if line.strip() == META_STEP]
    if len(matches) != 1:
        raise AssertionError(f"expected exactly one {META_STEP!r} step, found {len(matches)}")

    start = matches[0]
    indent = len(lines[start]) - len(lines[start].lstrip())
    body: list[str] = []
    for line in lines[start + 1 :]:
        if not line.strip():
            continue
        if len(line) - len(line.lstrip()) <= indent:
            break
        body.append(line)

    env: dict[str, str] = {}
    script: list[str] = []
    section = None
    for line in body:
        stripped = line.strip()
        if stripped in {"env:", "run: |"}:
            section = "env" if stripped == "env:" else "run"
            continue
        if section == "env" and ":" in stripped:
            key, _, value = stripped.partition(":")
            env[key.strip()] = value.strip()
        elif section == "run":
            script.append(line)

    script_indent = min(len(line) - len(line.lstrip()) for line in script if line.strip())
    return env, "\n".join(line[script_indent:] for line in script)


def parse_outputs(lines: list[str]) -> dict[str, str]:
    outputs = {}
    for line in lines:
        key, _, value = line.partition("=")
        outputs[key] = value
    return outputs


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


class NilsCliPrepareMetadataTests(unittest.TestCase):
    def run_step(self, context: dict) -> tuple[subprocess.CompletedProcess[str], dict[str, str]]:
        env_block, script = meta_step(WORKFLOW.read_text(encoding="utf-8"))
        env = {key: render(value, context) for key, value in env_block.items()}
        with tempfile.TemporaryDirectory() as tmp:
            output = Path(tmp) / "github_output"
            output.write_text("", encoding="utf-8")
            result = subprocess.run(
                ["bash", "-c", script],
                env={**os.environ, **env, "GITHUB_OUTPUT": str(output)},
                capture_output=True,
                text=True,
                check=False,
            )
            raw = output.read_text(encoding="utf-8").splitlines()
        return result, parse_outputs(raw)

    def test_dispatch_tag_never_adds_or_shadows_a_step_output(self) -> None:
        result, outputs = self.run_step(
            {
                "github": {
                    "event_name": "repository_dispatch",
                    "event": {
                        "client_payload": {
                            "version": "v1.47.14",
                            "tag": "v1.47.14\ninjected_output=true",
                        }
                    },
                },
                "inputs": {},
            }
        )

        self.assertEqual(result.returncode, 0, result.stderr)
        self.assertNotIn("injected_output", outputs)
        self.assertEqual(outputs["version"], "1.47.14")

    def test_prepare_exports_validated_metadata_for_both_event_shapes(self) -> None:
        dispatch, dispatch_outputs = self.run_step(
            {
                "github": {
                    "event_name": "repository_dispatch",
                    "event": {"client_payload": {"version": "1.47.14", "tag": "v1.47.14"}},
                },
                "inputs": {},
            }
        )
        self.assertEqual(dispatch.returncode, 0, dispatch.stderr)
        self.assertEqual(
            dispatch_outputs, {"version": "1.47.14", "source_repo": "sympoies/nils-cli"}
        )

        manual, manual_outputs = self.run_step(
            {
                "github": {"event_name": "workflow_dispatch"},
                "inputs": {"version": "v1.47.14"},
            }
        )
        self.assertEqual(manual.returncode, 0, manual.stderr)
        self.assertEqual(
            manual_outputs, {"version": "1.47.14", "source_repo": "sympoies/nils-cli"}
        )

        rejected = (
            ("invalid version", {"version": "1.47"}),
            ("invalid source_repo", {"version": "1.47.14", "source_repo": "not a repo"}),
        )
        for label, payload in rejected:
            with self.subTest(label):
                result, outputs = self.run_step(
                    {
                        "github": {
                            "event_name": "repository_dispatch",
                            "event": {"client_payload": payload},
                        },
                        "inputs": {},
                    }
                )
                self.assertNotEqual(result.returncode, 0)
                self.assertEqual(outputs, {})


if __name__ == "__main__":
    unittest.main()
