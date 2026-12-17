import contextlib
import io
import unittest.mock
import json
import os
import tempfile
import unittest

import runner
from runner import Measurement, Pair

TRIALS = 50  # 10 cases x 5 runs


def fake(rates, costs=None):
    """A measure callback from {"model:effort": rate}; records the pairs it ran."""
    calls = []

    def measure(pair):
        calls.append(str(pair))
        rate = rates[str(pair)]
        cost = (costs or {}).get(str(pair), 1.0 + runner.MODELS.index(pair.model) * 10
                                + runner.EFFORTS.index(pair.effort))
        return Measurement(pair, round(rate * TRIALS), TRIALS, cost)

    measure.calls = calls
    return measure


class SearchTest(unittest.TestCase):
    def test_example_from_evals_md(self):
        # Sonnet medium at 70%: skip Sonnet low, try Sonnet high; little gain, so Opus
        # medium, which passes. Opus low then drops, so Opus medium stays.
        m = fake({"sonnet:medium": .70, "sonnet:high": .74, "opus:medium": .94, "opus:low": .80})
        result = runner.search(Pair.parse("sonnet:medium"), m)
        self.assertEqual(str(result.chosen), "opus:medium")
        self.assertEqual(m.calls, ["sonnet:medium", "sonnet:high", "opus:medium", "opus:low"])
        self.assertIsNone(result.stop)

    def test_effort_up_that_confirms_a_real_gain_is_kept(self):
        m = fake({"sonnet:medium": .70, "sonnet:high": .96})
        result = runner.search(Pair.parse("sonnet:medium"), m)
        self.assertEqual(str(result.chosen), "sonnet:high")
        self.assertNotIn("opus:medium", m.calls)

    def test_gain_of_5_points_or_less_moves_to_next_model_even_at_target(self):
        m = fake({"sonnet:medium": .88, "sonnet:high": .92, "opus:medium": .96, "opus:low": .94})
        result = runner.search(Pair.parse("sonnet:medium"), m)
        # Stepping down from Opus low reaches Sonnet high again, already measured:
        # it holds and is cheaper, so it wins without a second run.
        self.assertEqual(str(result.chosen), "sonnet:high")
        self.assertEqual(m.calls, ["sonnet:medium", "sonnet:high", "opus:medium", "opus:low"])

    def test_at_target_steps_down_to_cheaper_model_at_high(self):
        m = fake({"opus:medium": .96, "opus:low": .94, "sonnet:high": .92, "sonnet:medium": .80})
        result = runner.search(Pair.parse("opus:medium"), m)
        self.assertEqual(str(result.chosen), "sonnet:high")
        self.assertEqual(m.calls, ["opus:medium", "opus:low", "sonnet:high", "sonnet:medium"])

    def test_step_down_stops_when_drop_exceeds_tolerance(self):
        m = fake({"opus:medium": 1.0, "opus:low": .90})
        # 50/50 vs 45/50 is not confirmed by the trials: inconclusive.
        result = runner.search(Pair.parse("opus:medium"), m)
        self.assertEqual(result.stop, "inconclusive")
        self.assertIsNone(result.chosen)

    def test_step_down_keeps_previous_when_a_confirmed_drop(self):
        m = fake({"opus:medium": 1.0, "opus:low": .80})
        result = runner.search(Pair.parse("opus:medium"), m)
        self.assertEqual(str(result.chosen), "opus:medium")
        self.assertEqual(result.steps[-1].verdict, "dropped")

    def test_step_down_keeps_previous_when_cheaper_pair_costs_more_per_task(self):
        m = fake({"opus:medium": .94, "opus:low": .92}, costs={"opus:medium": 10, "opus:low": 20})
        result = runner.search(Pair.parse("opus:medium"), m)
        self.assertEqual(str(result.chosen), "opus:medium")

    def test_haiku_low_is_the_floor(self):
        m = fake({"haiku:medium": .96, "haiku:low": .94})
        result = runner.search(Pair.parse("haiku:medium"), m)
        self.assertEqual(str(result.chosen), "haiku:low")
        self.assertEqual(m.calls, ["haiku:medium", "haiku:low"])

    def test_fable_steps_down_too(self):
        m = fake({"fable:high": .96, "fable:medium": .94, "fable:low": .80})
        result = runner.search(Pair.parse("fable:high"), m)
        self.assertEqual(str(result.chosen), "fable:medium")

    def test_no_fable_level_reaches_the_target(self):
        m = fake({"opus:medium": .50, "opus:high": .52, "fable:high": .60, "fable:xhigh": .62})
        result = runner.search(Pair.parse("opus:medium"), m)
        self.assertEqual(result.stop, "fable")
        self.assertIsNone(result.chosen)
        self.assertEqual(m.calls, ["opus:medium", "opus:high", "fable:high", "fable:xhigh"])

    def test_unconfirmed_gain_to_target_is_inconclusive(self):
        # 42/50 vs 46/50: 8 points, above the tolerance, but not confirmed.
        m = fake({"sonnet:medium": .84, "sonnet:high": .92})
        result = runner.search(Pair.parse("sonnet:medium"), m)
        self.assertEqual(result.stop, "inconclusive")


class FisherTest(unittest.TestCase):
    def test_known_values(self):
        self.assertAlmostEqual(runner.fisher_p(3, 4, 1, 4), 0.4857, places=3)
        self.assertEqual(runner.fisher_p(5, 5, 5, 5), 1.0)
        self.assertLess(runner.fisher_p(25, 50, 48, 50), 0.001)


class PairTest(unittest.TestCase):
    def test_parse_rejects_unknown(self):
        with self.assertRaises(ValueError):
            Pair.parse("gpt:high")


class EvalTest(unittest.TestCase):
    def write(self, data):
        f = tempfile.NamedTemporaryFile("w", suffix=".json", delete=False)
        json.dump(data, f)
        f.close()
        self.addCleanup(os.unlink, f.name)
        return f.name

    def test_command_pins_model_and_effort(self):
        cmd, env = runner.eval_command(Pair("sonnet", "high"), ".", ["--tag", "spec"], "o.json")
        self.assertEqual(cmd[cmd.index("--model") + 1], "sonnet")
        self.assertEqual(cmd[cmd.index("--runs") + 1], "5")
        self.assertIn("--tag", cmd)
        self.assertEqual(env["CLAUDE_CODE_EFFORT_LEVEL"], "high")

    def test_read_eval_counts_passed_runs_and_cost(self):
        path = self.write({"costUsd": 1.5, "cases": [
            {"arms": {"with": [{"passed": True}, {"passed": False}]}},
            {"arms": {"with": [{"passed": True}]}}]})
        m = runner.read_eval(Pair("opus", "low"), path)
        self.assertEqual((m.passed, m.trials, m.cost), (2, 3, 1.5))

    def test_read_eval_rejects_partial(self):
        path = self.write({"partial": True, "partialReason": "auth_failed", "cases": []})
        with self.assertRaises(RuntimeError):
            runner.read_eval(Pair("opus", "low"), path)


FAKE_CLAUDE = """#!/usr/bin/env python3
import json, os, sys
args = sys.argv[1:]
rates = json.loads(os.environ["EVAL_FAKE_RATES"])
pair = args[args.index("--model") + 1] + ":" + os.environ["CLAUDE_CODE_EFFORT_LEVEL"]
with open(os.environ["EVAL_FAKE_LOG"], "a") as log:
    log.write(" ".join(args) + "\\n")
passed = round(rates[pair] * 10)
runs = [{"passed": i < passed} for i in range(10)]
json.dump({"costUsd": 2.0, "cases": [{"arms": {"with": runs}}]}, open(args[args.index("--json") + 1], "w"))
sys.exit(0 if passed == 10 else 1)
"""


class OutputTest(unittest.TestCase):
    def search(self, rates, start):
        return runner.search(Pair.parse(start), fake(rates))

    def test_report_lists_every_pair_and_the_recommendation(self):
        result = self.search({"sonnet:medium": .88, "sonnet:high": .92, "opus:medium": .96,
                              "opus:low": .94}, "sonnet:medium")
        text = runner.report(result)
        for pair in ("sonnet:medium", "sonnet:high", "opus:medium", "opus:low"):
            self.assertIn(pair, text)
        self.assertIn("Recommended pair: sonnet:high", text)
        # Sonnet high appears twice in the table but is paid once.
        self.assertIn("Total cost: $68.00", text)

    def test_report_shows_the_stop(self):
        result = self.search({"opus:medium": .5, "opus:high": .5, "fable:high": .5, "fable:xhigh": .5},
                             "opus:medium")
        self.assertIn("Stopped: no Fable level reaches the target", runner.report(result))
        data = runner.to_dict(result)
        self.assertIsNone(data["chosen"])
        self.assertEqual(data["stop"], "fable")
        self.assertIsNone(data["steps"][0]["costPerCompletedTask"] if data["steps"][0]["passed"] == 0 else None)

    def test_to_dict_is_json(self):
        result = self.search({"haiku:medium": .96, "haiku:low": .94}, "haiku:medium")
        data = json.loads(json.dumps(runner.to_dict(result)))
        self.assertEqual(data["chosen"], "haiku:low")
        self.assertEqual([s["pair"] for s in data["steps"]], ["haiku:medium", "haiku:low"])


class CommandLineTest(unittest.TestCase):
    def test_parse_args(self):
        args = runner.parse_args(["--start", "opus:medium", "--tag", "spec", "--", "--allow-tools", "Write"])
        self.assertEqual(args.start, Pair("opus", "medium"))
        self.assertEqual(args.selector, ["--tag", "spec"])
        self.assertEqual(args.extra, ["--allow-tools", "Write"])

    def test_tag_and_case_are_exclusive_and_one_is_required(self):
        for argv in (["--start", "opus:medium"], ["--start", "opus:medium", "--tag", "a", "--case", "b"]):
            with self.assertRaises(SystemExit), open(os.devnull, "w") as null:
                with contextlib.redirect_stderr(null):
                    runner.parse_args(argv)

    def test_main_runs_the_search_through_claude_plugin_eval(self):
        tmp = tempfile.mkdtemp()
        self.addCleanup(__import__("shutil").rmtree, tmp)
        fake_claude = os.path.join(tmp, "claude")
        with open(fake_claude, "w") as f:
            f.write(FAKE_CLAUDE)
        os.chmod(fake_claude, 0o755)
        log = os.path.join(tmp, "log")
        env = {"PATH": tmp + os.pathsep + os.environ["PATH"], "EVAL_FAKE_LOG": log,
               "EVAL_FAKE_RATES": json.dumps({"opus:medium": 1.0, "opus:low": 0.5})}
        with unittest.mock.patch.dict(os.environ, env), \
                contextlib.redirect_stdout(io.StringIO()) as out:
            code = runner.main(["--start", "opus:medium", "--tag", "spec", "--plugin", tmp,
                                "--", "--allow-tools", "Write"])
        self.assertEqual(code, 0)
        self.assertIn("Recommended pair: opus:medium", out.getvalue())
        results = os.path.join(tmp, "evals", "results")
        run_dir = os.path.join(results, os.listdir(results)[0])
        self.assertEqual(sorted(os.listdir(run_dir)), ["opus-low.json", "opus-medium.json", "search.json"])
        calls = open(log).read().splitlines()
        self.assertEqual(len(calls), 2)
        self.assertTrue(all("--tag spec" in c and c.endswith("--allow-tools Write") for c in calls))


if __name__ == "__main__":
    unittest.main()
