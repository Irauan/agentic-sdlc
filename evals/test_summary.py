import contextlib
import io
import json
import os
import tempfile
import unittest

import summary


def trace(*skills):
    """Judge evidence: a JSONL trace with one Skill tool_use per skill name."""
    lines = [json.dumps({"type": "system", "subtype": "init"})]
    for name in skills:
        lines.append(json.dumps({"type": "assistant", "message": {"content": [
            {"type": "text", "text": "ok"},
            {"type": "tool_use", "name": "Skill", "input": {"skill": name}}]}}))
    return "\n".join(lines)


def run(passed, graders, evidence=None):
    gs = [{"name": n, "passed": p} for n, p in graders.items()]
    if evidence is not None:
        gs.append({"name": "judge", "passed": passed, "evidence": evidence})
    return {"passed": passed, "costUsd": 0.1, "graders": gs}


def result(cases, cost=1.0):
    return {"costUsd": cost, "partial": False,
            "cases": [{"name": n, "arms": arms} for n, arms in cases.items()]}


class SkillsCalledTest(unittest.TestCase):
    def test_reads_skill_tool_uses_from_evidence(self):
        r = run(True, {}, trace("agentic-sdlc:backlog-intake"))
        self.assertEqual(summary.skills_called(r), ["agentic-sdlc:backlog-intake"])

    def test_ignores_lines_that_are_not_json(self):
        r = run(True, {}, "not json\n" + trace("agentic-sdlc:spec"))
        self.assertEqual(summary.skills_called(r), ["agentic-sdlc:spec"])


class WrongSkillTest(unittest.TestCase):
    def test_flags_other_skill_no_skill_and_no_evidence(self):
        plugin = {"reset": [
            run(True, {}, trace("agentic-sdlc:spec")),
            run(False, {}, trace("agentic-sdlc:backlog-intake")),
            run(False, {}, trace()),
            run(False, {"g": True}),
        ]}
        self.assertEqual(summary.wrong_skill(plugin, "spec"), [
            ("reset", 2, ["agentic-sdlc:backlog-intake"]),
            ("reset", 3, []),
            ("reset", 4, None),
        ])


class VacuousTest(unittest.TestCase):
    def test_flags_only_graders_that_pass_every_baseline_run(self):
        baseline = {
            "a": [run(False, {"no-write": True, "wrote-spec": False})] * 5,
            "b": [run(False, {"no-write": True, "wrote-spec": True})] * 5,
        }
        self.assertEqual(summary.vacuous(baseline), ["no-write"])


class ReportTest(unittest.TestCase):
    def test_both_arms_in_one_file(self):
        data = result({"reset": {
            "with": [run(True, {"g": True}, trace("agentic-sdlc:spec"))] * 4
                    + [run(False, {"g": False}, trace("agentic-sdlc:spec"))],
            "without": [run(False, {"g": False, "neg": True})] * 5,
        }}, cost=17.94)
        text = summary.report(data, skill="spec")
        self.assertIn("reset  4/5   0/5", text)
        self.assertIn("total  4/5   0/5", text)
        self.assertIn("g       4/5   0/5", text)
        self.assertIn("cost: $17.94", text)
        self.assertIn("not vacuous:\n  neg", text)
        self.assertNotIn("did not call", text)

    def test_wrong_skill_runs_are_grouped_per_case(self):
        data = result({"reset": {"with": [run(False, {}, trace())] * 2
                                 + [run(False, {}, trace("x:backlog-intake"))], "without": []}})
        text = summary.report(data, skill="spec")
        self.assertIn("  reset runs 1,2: no skill\n  reset runs 3: x:backlog-intake", text)

    def test_plugin_arm_only_uses_the_stored_baseline(self):
        current = result({"reset": {"with": [run(True, {"g": True}, trace("x:spec"))] * 5, "without": []}}, cost=9)
        baseline = result({"reset": {"with": [], "without": [run(False, {"g": False})] * 5}}, cost=8)
        text = summary.report(current, baseline, skill="spec")
        self.assertIn("reset  5/5   0/5", text)
        self.assertIn("baseline cost: $8.00", text)

    def test_cli_reads_utf8_json(self):
        data = result({"reset": {"with": [run(True, {"g": True}, trace("x:spec") + "\n\u221e")] * 5}})
        with tempfile.TemporaryDirectory() as tmp:
            path = os.path.join(tmp, "r.json")
            with open(path, "w", encoding="utf-8") as f:
                json.dump(data, f, ensure_ascii=False)
            out = io.StringIO()
            with contextlib.redirect_stdout(out):
                summary.main([path, "--skill", "spec"])
        self.assertIn("reset  5/5   -", out.getvalue())


if __name__ == "__main__":
    unittest.main()
