"""Find the model and effort pair for one stage from its eval cases.

The search follows docs/foundation/evals.md, "Model and effort". It is a thin
layer over `claude plugin eval`: the model is pinned with --model and the
effort with the CLAUDE_CODE_EFFORT_LEVEL environment variable.
"""

import json
import math
import os
import subprocess
from dataclasses import dataclass, field

MODELS = ["haiku", "sonnet", "opus", "fable"]
EFFORTS = ["low", "medium", "high", "xhigh", "max"]
# Where a stronger model starts when the search moves up to it (evals.md).
MODEL_START = {"haiku": "medium", "sonnet": "medium", "opus": "medium", "fable": "high"}

TARGET = 0.90
TOLERANCE = 0.05
RUNS = 5
CONFIDENCE = 0.95


@dataclass(frozen=True)
class Pair:
    model: str
    effort: str

    def __str__(self):
        return f"{self.model}:{self.effort}"

    @classmethod
    def parse(cls, text):
        model, _, effort = text.partition(":")
        if model not in MODELS or effort not in EFFORTS:
            raise ValueError(f"not a model:effort pair: {text!r}")
        return cls(model, effort)


@dataclass
class Measurement:
    pair: Pair
    passed: int
    trials: int
    cost: float
    raw: str = ""

    @property
    def rate(self):
        return self.passed / self.trials if self.trials else 0.0

    @property
    def cost_per_task(self):
        return self.cost / self.passed if self.passed else math.inf


@dataclass
class Step:
    measurement: Measurement
    verdict: str
    reason: str


@dataclass
class Result:
    steps: list = field(default_factory=list)
    chosen: Pair | None = None
    stop: str | None = None
    message: str = ""


def stronger(pair):
    """The next stronger model at its recommended start, or None after Fable."""
    i = MODELS.index(pair.model)
    if i + 1 == len(MODELS):
        return None
    model = MODELS[i + 1]
    return Pair(model, MODEL_START[model])


def effort_up(pair):
    i = EFFORTS.index(pair.effort)
    return Pair(pair.model, EFFORTS[i + 1]) if i + 1 < len(EFFORTS) else None


def step_down(pair):
    """One effort level down, or, below low, the next cheaper model at high."""
    i = EFFORTS.index(pair.effort)
    if i > 0:
        return Pair(pair.model, EFFORTS[i - 1])
    m = MODELS.index(pair.model)
    return Pair(MODELS[m - 1], "high") if m > 0 else None


def fisher_p(a_pass, a_n, b_pass, b_n):
    """Two-sided Fisher exact test on two success counts."""
    total_pass = a_pass + b_pass
    n = a_n + b_n

    def prob(k):
        return math.comb(a_n, k) * math.comb(b_n, total_pass - k) / math.comb(n, total_pass)

    lo, hi = max(0, total_pass - b_n), min(a_n, total_pass)
    observed = prob(a_pass)
    return min(1.0, sum(p for k in range(lo, hi + 1) if (p := prob(k)) <= observed * (1 + 1e-9)))


def confirmed(a, b):
    return fisher_p(a.passed, a.trials, b.passed, b.trials) < 1 - CONFIDENCE


def search(start, measure):
    """Walk the search from `start`; `measure(pair)` returns a Measurement."""
    result = Result()
    seen = {}

    def run(pair):
        if pair not in seen:
            seen[pair] = measure(pair)
        return seen[pair]

    def record(m, verdict, reason):
        result.steps.append(Step(m, verdict, reason))

    def stop(kind, message):
        result.stop, result.message = kind, message
        return result

    current = run(start)

    # Below the target: never go down.
    while current.rate < TARGET:
        up = effort_up(current.pair)
        if up is not None:
            record(current, "below", "below the target: one effort level up")
            higher = run(up)
            gain = higher.rate - current.rate
            if higher.rate >= TARGET and gain > TOLERANCE:
                if not confirmed(current, higher):
                    record(higher, "inconclusive", f"gains {gain:.0%} but the trials cannot confirm it")
                    return stop("inconclusive", f"{current.pair} vs {higher.pair}: rerun with more cases")
                current = higher
                break
            reason = "gains 5 points or less" if gain <= TOLERANCE else "still below the target"
            record(higher, "below" if higher.rate < TARGET else "dropped", f"{reason}: next stronger model")
            nxt = stronger(current.pair)
        else:
            record(current, "below", "below the target at the top effort: next stronger model")
            nxt = stronger(current.pair)
        if nxt is None:
            return stop("fable", "no Fable level reaches the target: the skill or the task needs work")
        current = run(nxt)

    # At or above the target: step down while the cheaper pair holds.
    while True:
        down = step_down(current.pair)
        if down is None:
            record(current, "kept", "no cheaper pair")
            break
        lower = run(down)
        drop = current.rate - lower.rate
        if lower.rate < TARGET:
            reason = "below the target"
        elif drop > TOLERANCE:
            if not confirmed(lower, current):
                record(current, "compared", "")
                record(lower, "inconclusive", f"drops {drop:.0%} but the trials cannot confirm it")
                return stop("inconclusive", f"{lower.pair} vs {current.pair}: rerun with more cases")
            reason = f"drops {drop:.0%}"
        elif lower.cost_per_task > current.cost_per_task:
            reason = "costs more per completed task"
        else:
            record(current, "passed", "a cheaper pair holds")
            current = lower
            continue
        record(current, "kept", "")
        record(lower, "dropped", reason)
        break

    result.chosen = current.pair
    return result


def eval_command(pair, plugin, selector, json_path, extra=()):
    cmd = ["claude", "plugin", "eval", plugin, "--model", pair.model, "--runs", str(RUNS),
           "--ablation", "none", "--trust-plugin", "--no-publish", "--json", json_path]
    cmd += selector
    cmd += list(extra)
    env = dict(os.environ, CLAUDE_CODE_EFFORT_LEVEL=pair.effort)
    return cmd, env


def read_eval(pair, json_path):
    """Count passed runs and total cost from a `claude plugin eval --json` file."""
    with open(json_path) as f:
        data = json.load(f)
    if data.get("partial"):
        raise RuntimeError(f"{pair}: eval stopped early ({data.get('partialReason')})")
    runs = [r for case in data["cases"] for r in case["arms"]["with"]]
    if not runs:
        raise RuntimeError(f"{pair}: no runs in {json_path}")
    passed = sum(1 for r in runs if r.get("passed"))
    return Measurement(pair, passed, len(runs), data.get("costUsd", 0.0), json_path)


def eval_measure(plugin, selector, out_dir, extra=()):
    """A `measure` callback that runs `claude plugin eval` for each pair."""

    def measure(pair):
        json_path = os.path.join(out_dir, f"{pair.model}-{pair.effort}.json")
        cmd, env = eval_command(pair, plugin, selector, json_path, extra)
        proc = subprocess.run(cmd, env=env)
        # Exit 1 only means a case scored below the threshold; the JSON says how many passed.
        if proc.returncode not in (0, 1) or not os.path.exists(json_path):
            raise RuntimeError(f"{pair}: claude plugin eval exited {proc.returncode}")
        return read_eval(pair, json_path)

    return measure


def parse_args(argv=None):
    import argparse

    parser = argparse.ArgumentParser(
        description="Find the model and effort pair for one stage from its eval cases.",
        epilog="Arguments after -- go to `claude plugin eval` as they are, such as --allow-tools.")
    parser.add_argument("--start", required=True, type=Pair.parse,
                        help="starting pair from docs/foundation/models.md, such as opus:medium")
    cases = parser.add_mutually_exclusive_group(required=True)
    cases.add_argument("--tag", help="run the cases with this tag: the stage's name")
    cases.add_argument("--case", help="run the cases whose name matches this glob")
    parser.add_argument("--plugin", default=".", help="plugin under test (default: .)")
    argv, extra = _split_extra(argv)
    args = parser.parse_args(argv)
    args.selector = ["--tag", args.tag] if args.tag else ["--case", args.case]
    args.extra = extra
    return args


def _split_extra(argv):
    import sys

    argv = list(sys.argv[1:] if argv is None else argv)
    if "--" in argv:
        i = argv.index("--")
        return argv[:i], argv[i + 1:]
    return argv, []


def total_cost(result):
    """Cost of every pair measured, counting a pair reused by the search once."""
    return sum({s.measurement.pair: s.measurement.cost for s in result.steps}.values())


def report(result):
    """The table of pairs tried, in search order, and the outcome."""
    rows = [("pair", "success", "passed", "cost", "per task", "verdict", "reason")]
    shown = set()
    for s in result.steps:
        m = s.measurement
        reason = s.reason + (" (measured earlier, not rerun)" if m.pair in shown else "")
        shown.add(m.pair)
        per_task = "-" if m.passed == 0 else f"${m.cost_per_task:.2f}"
        rows.append((str(m.pair), f"{m.rate:.0%}", f"{m.passed}/{m.trials}", f"${m.cost:.2f}",
                     per_task, s.verdict, reason.strip()))
    widths = [max(len(r[i]) for r in rows) for i in range(len(rows[0]))]
    lines = ["  ".join(c.ljust(w) for c, w in zip(r, widths)).rstrip() for r in rows]
    lines.append("")
    lines.append(f"Total cost: ${total_cost(result):.2f}")
    lines.append(f"Recommended pair: {result.chosen}" if result.chosen else f"Stopped: {result.message}")
    return "\n".join(lines)


def to_dict(result):
    return {
        "chosen": str(result.chosen) if result.chosen else None,
        "stop": result.stop,
        "message": result.message,
        "target": TARGET, "tolerance": TOLERANCE, "runs": RUNS,
        "totalCostUsd": total_cost(result),
        "steps": [{"pair": str(s.measurement.pair), "passed": s.measurement.passed,
                   "trials": s.measurement.trials, "successRate": s.measurement.rate,
                   "costUsd": s.measurement.cost,
                   "costPerCompletedTask": None if s.measurement.passed == 0 else s.measurement.cost_per_task,
                   "verdict": s.verdict, "reason": s.reason, "evalResult": s.measurement.raw}
                  for s in result.steps],
    }


def main(argv=None):
    import time

    args = parse_args(argv)
    out_dir = os.path.join(args.plugin, "evals", "results", "runner-" + time.strftime("%Y%m%dT%H%M%S"))
    os.makedirs(out_dir, exist_ok=True)
    result = search(args.start, eval_measure(args.plugin, args.selector, out_dir, args.extra))
    with open(os.path.join(out_dir, "search.json"), "w") as f:
        json.dump(to_dict(result), f, indent=2)
    print(report(result))
    print(f"Results: {out_dir}")
    return 0 if result.chosen else 3


if __name__ == "__main__":
    raise SystemExit(main())
