"""Summarize a `claude plugin eval --json` file and flag what makes a run untrustworthy.

The method is docs/foundation/evals.md; the eval skill (.claude/skills/eval) runs it.
Prints, per case and arm, the passed runs out of the total; per grader and arm, the
pass count; the total cost. Then two checks:

- a grader that passes every baseline run (the `without` arm) may be vacuous: negative
  graders such as `max: 0`, `exists: false` or `not_contains` pass when the agent does
  nothing, so its author checks it really measures something;
- with --skill, a plugin-arm run that called another plugin skill, or none, did not
  test the skill under test.

With --baseline, the baseline arm comes from that file, so a plugin-arm-only run
(`--ablation none`) is compared with the stored baseline.
"""

import argparse
import json
import sys

WITH, WITHOUT = "with", "without"


def load(path):
    with open(path, encoding="utf-8") as f:
        return json.load(f)


def runs(data, arm):
    """{case name: [runs]} for one arm, leaving out cases that did not run it."""
    return {c["name"]: c["arms"][arm] for c in data["cases"] if c["arms"].get(arm)}


def skills_called(run):
    """Names of the skills a run invoked, read from the trace in its graders' evidence."""
    names = []
    for grader in run["graders"]:
        for line in (grader.get("evidence") or "").splitlines():
            try:
                event = json.loads(line)
            except ValueError:
                continue
            message = event.get("message") if isinstance(event, dict) else None
            content = message.get("content") if isinstance(message, dict) else None
            for block in content if isinstance(content, list) else []:
                if isinstance(block, dict) and block.get("type") == "tool_use" and block.get("name") == "Skill":
                    names.append(block.get("input", {}).get("skill", ""))
        if names:
            return names  # every grader with evidence carries the same trace
    return names


def has_evidence(run):
    return any(g.get("evidence") for g in run["graders"])


def grader_counts(arm_runs):
    """{grader name: [passed, total]} across every run of one arm."""
    counts = {}
    for case_runs in arm_runs.values():
        for run in case_runs:
            for g in run["graders"]:
                c = counts.setdefault(g["name"], [0, 0])
                c[0] += bool(g["passed"])
                c[1] += 1
    return counts


def vacuous(baseline):
    """Graders that pass every baseline run of every case they are in."""
    return sorted(name for name, (passed, total) in grader_counts(baseline).items() if total and passed == total)


def wrong_skill(plugin, skill):
    """[(case, run index, skills called)] for plugin-arm runs that did not call `skill`.

    A run without evidence (no judge grader) cannot be checked and is reported with None.
    """
    found = []
    for case, case_runs in plugin.items():
        for i, run in enumerate(case_runs, 1):
            if not has_evidence(run):
                found.append((case, i, None))
                continue
            called = skills_called(run)
            if not any(name.split(":")[-1] == skill for name in called):
                found.append((case, i, called))
    return found


def passed(case_runs):
    return sum(1 for r in case_runs if r["passed"])


def report(data, baseline_data=None, skill=None):
    plugin = runs(data, WITH)
    baseline = runs(baseline_data or data, WITHOUT)
    lines = []

    rows = [("case", "with", "without")]
    for case in sorted(set(plugin) | set(baseline)):
        cell = lambda arm: f"{passed(arm[case])}/{len(arm[case])}" if case in arm else "-"
        rows.append((case, cell(plugin), cell(baseline)))
    total = lambda arm: f"{sum(passed(r) for r in arm.values())}/{sum(len(r) for r in arm.values())}"
    rows.append(("total", total(plugin), total(baseline)))
    lines += table(rows)

    lines.append("")
    with_counts, without_counts = grader_counts(plugin), grader_counts(baseline)
    rows = [("grader", "with", "without")]
    for name in sorted(set(with_counts) | set(without_counts)):
        cell = lambda counts: f"{counts[name][0]}/{counts[name][1]}" if name in counts else "-"
        rows.append((name, cell(with_counts), cell(without_counts)))
    lines += table(rows)

    lines.append("")
    lines.append(f"cost: ${data['costUsd']:.2f}" + (" (partial run)" if data.get("partial") else ""))
    if baseline_data is not None:
        lines.append(f"baseline cost: ${baseline_data['costUsd']:.2f}")

    suspects = vacuous(baseline)
    if suspects:
        lines.append("")
        lines.append("Graders that pass every baseline run; check they are not vacuous:")
        lines += [f"  {name}" for name in suspects]

    if skill:
        found = wrong_skill(plugin, skill)
        if found:
            lines.append("")
            lines.append(f"Plugin-arm runs that did not call {skill}:")
            grouped = {}
            for case, i, called in found:
                what = "no evidence to check" if called is None else ", ".join(called) or "no skill"
                grouped.setdefault((case, what), []).append(str(i))
            for (case, what), indexes in grouped.items():
                lines.append(f"  {case} runs {','.join(indexes)}: {what}")
    return "\n".join(lines)


def table(rows):
    widths = [max(len(str(r[i])) for r in rows) for i in range(len(rows[0]))]
    return ["  ".join(str(c).ljust(w) for c, w in zip(r, widths)).rstrip() for r in rows]


def main(argv=None):
    parser = argparse.ArgumentParser(description="Summarize a `claude plugin eval --json` file.")
    parser.add_argument("json", help="the --json output of claude plugin eval")
    parser.add_argument("--baseline", help="a stored run whose `without` arm is the baseline")
    parser.add_argument("--skill", help="the skill under test; flags plugin-arm runs that did not call it")
    args = parser.parse_args(argv)
    baseline = load(args.baseline) if args.baseline else None
    print(report(load(args.json), baseline, args.skill))


if __name__ == "__main__":
    sys.exit(main())
