#!/usr/bin/env python3
"""Convert autoplay JSON results into Markdown reports.

Usage:
    python3 tools/autoplay/reports/report_formatter.py tools/autoplay/results/
    python3 tools/autoplay/reports/report_formatter.py tools/autoplay/results/heuristic_results.json
    python3 tools/autoplay/reports/report_formatter.py tools/autoplay/results/ --aggregate > report.md
"""

import json
import sys
from pathlib import Path
from datetime import datetime

TOWER_NAMES = [
    "Halogen Lamp", "Disinfectant Sprayer", "Centrifuge", "Microscope Laser",
    "Bunsen Burner", "UV-C Sterilizer", "Cryo Chamber", "Autoclave",
    "Sonic Disruptor", "Electroporation Array", "Photocatalytic Oxidizer",
    "Chemical Fume Hood", "Laser Scalpel", "Containment Drone",
    "Plasma Torch", "Solar Cell Array", "Halide Reactor",
    "Prion Deconstructor", "Nanite Swarm", "Tether Pylon",
]

SEVERITY_NAMES = ["CRITICAL", "HIGH", "MEDIUM", "LOW", "INFO"]
CATEGORY_NAMES = [
    "LOGIC", "STATE_CORRUPTION", "EDGE_CASE", "BALANCE",
    "PERFORMANCE", "SCENE_FLOW", "SAVE_LOAD", "ACHIEVEMENT", "AUDIO", "LOCALE",
]


def load_json(path: Path) -> dict:
    with open(path) as f:
        return json.load(f)


def format_heuristic(data: dict) -> str:
    results = data.get("results", [])
    if not results:
        return "No heuristic results.\n"

    lines = ["## Heuristic Bot Results\n"]
    wins = sum(1 for r in results if r["won"])
    total_stars = sum(r["stars"] for r in results if r["won"])
    lines.append(f"**{wins}/{len(results)}** levels won, **{total_stars}** total stars\n")

    # Summary table
    lines.append("| Level | Result | Stars | Gold | Lives | Frames | Bugs |")
    lines.append("|------:|:------:|:-----:|-----:|------:|-------:|-----:|")
    for r in results:
        status = f"{r['stars']}★" if r["won"] else "LOST"
        bugs = len(r.get("bugs", []))
        lines.append(f"| {r['level']} | {status} | {r['stars']} | "
                      f"{r['gold_left']} | {r['lives_left']} | {r['frames']} | {bugs} |")

    # Difficulty curve (ASCII)
    lines.append("\n### Difficulty Curve\n```")
    for r in results:
        bar_char = "█" if r["won"] else "░"
        bar_len = r["stars"] * 10 if r["won"] else 0
        status = f"{r['stars']}★" if r["won"] else "LOST"
        lines.append(f"L{r['level']:>3}: {bar_char * bar_len:<30} {status}")
    lines.append("```\n")

    # Tower usage
    tower_counts: dict[int, int] = {}
    for r in results:
        metrics = r.get("metrics", {})
        for p in metrics.get("tower_placements", []):
            tt = p.get("type", 0)
            tower_counts[tt] = tower_counts.get(tt, 0) + 1

    if tower_counts:
        total_placements = sum(tower_counts.values())
        lines.append("### Tower Usage\n")
        lines.append("| Tower | Count | Usage % |")
        lines.append("|:------|------:|--------:|")
        for tt in sorted(tower_counts, key=lambda t: -tower_counts[t]):
            name = TOWER_NAMES[tt] if tt < len(TOWER_NAMES) else f"Type {tt}"
            pct = tower_counts[tt] / total_placements * 100
            lines.append(f"| {name} | {tower_counts[tt]} | {pct:.0f}% |")
        lines.append("")

    # Economy warnings
    easy = [r["level"] for r in results if r["won"] and r["gold_left"] > 500]
    hard = [r["level"] for r in results if not r["won"]]
    if easy or hard:
        lines.append("### Economy Warnings\n")
        if easy:
            lines.append(f"- **Too easy** (>500 gold surplus): {', '.join(map(str, easy))}")
        if hard:
            lines.append(f"- **Too hard** (lost): {', '.join(map(str, hard))}")
        lines.append("")

    return "\n".join(lines)


def format_qa(data: dict) -> str:
    lines = ["## QA Test Results\n"]
    bugs = data.get("bugs", [])

    lines.append(f"- Edge cases: **{data.get('edge_cases', 0)}** bugs")
    lines.append(f"- Save/load: **{data.get('save_load', 0)}** bugs")
    lines.append(f"- Achievements: **{data.get('achievements', 0)}** bugs")
    lines.append(f"- Audio: **{data.get('audio', 0)}** bugs")
    lines.append(f"- Locale: **{data.get('locale', 0)}** bugs")
    lines.append(f"- Scene flow: **{data.get('scene_flow', 0)}** bugs")
    lines.append(f"- **Total: {data.get('total_bugs', 0)} bugs**")
    lines.append(f"- DB: {data.get('bug_summary', 'N/A')}\n")

    if bugs:
        lines.append("### Bug Details\n")
        for bug in bugs:
            sev = bug.get("severity_name", SEVERITY_NAMES[bug.get("severity", 4)])
            cat = bug.get("category_name", CATEGORY_NAMES[bug.get("category", 0)])
            lines.append(f"#### [{sev}] {bug.get('title', 'Untitled')}")
            lines.append(f"- **Category:** {cat}")
            if bug.get("context"):
                ctx = bug["context"]
                lines.append(f"- **Location:** Level {ctx.get('level', '?')}, "
                              f"Wave {ctx.get('wave', '?')}, Frame {ctx.get('frame', '?')}")
            if bug.get("reproduction"):
                lines.append(f"- **Reproduction:** {bug['reproduction']}")
            if bug.get("source_file"):
                lines.append(f"- **Source:** `{bug['source_file']}`")
            if bug.get("fix_hint"):
                lines.append(f"- **Fix hint:** {bug['fix_hint']}")
            fixable = "Yes" if bug.get("auto_fixable") else "No"
            lines.append(f"- **Auto-fixable:** {fixable}")
            lines.append("")

    return "\n".join(lines)


def format_bugs_db(path: Path) -> str:
    if not path.exists():
        return ""
    data = load_json(path)
    bugs = data.get("bugs", {})
    if not bugs:
        return ""

    lines = ["## Bug Database Summary\n"]
    open_bugs = [b for b in bugs.values() if b.get("status", "open") == "open"]
    fixed = [b for b in bugs.values() if b.get("status") == "fixed"]
    critical = [b for b in open_bugs if b.get("severity", 99) <= 1]

    lines.append(f"- Total: **{len(bugs)}**")
    lines.append(f"- Open: **{len(open_bugs)}** ({len(critical)} critical)")
    lines.append(f"- Fixed: **{len(fixed)}**\n")

    if open_bugs:
        lines.append("### Open Bugs\n")
        lines.append("| Severity | Category | Title |")
        lines.append("|:---------|:---------|:------|")
        for b in sorted(open_bugs, key=lambda x: x.get("severity", 99)):
            sev = b.get("severity_name", SEVERITY_NAMES[min(b.get("severity", 4), 4)])
            cat = b.get("category_name", "?")
            lines.append(f"| {sev} | {cat} | {b.get('title', '?')} |")
        lines.append("")

    return "\n".join(lines)


def format_report(results_dir: Path) -> str:
    now = datetime.now().strftime("%Y-%m-%d %H:%M")
    lines = [f"# NanoLab TD — QA Report ({now})\n"]

    # Heuristic results
    heuristic_path = results_dir / "heuristic_results.json"
    if heuristic_path.exists():
        lines.append(format_heuristic(load_json(heuristic_path)))

    # QA results
    qa_path = results_dir / "qa_latest.json"
    if qa_path.exists():
        lines.append(format_qa(load_json(qa_path)))

    # Bug DB
    bugs_path = results_dir.parent / "bugs.json"
    if bugs_path.exists():
        lines.append(format_bugs_db(bugs_path))

    lines.append("---\n*Generated by autoplay report_formatter.py*\n")
    return "\n".join(lines)


def format_single(path: Path) -> str:
    data = load_json(path)
    if "mode" in data and data["mode"] == "heuristic":
        return format_heuristic(data)
    elif "total_bugs" in data:
        return format_qa(data)
    else:
        return json.dumps(data, indent=2)


def main():
    if len(sys.argv) < 2:
        print(__doc__)
        sys.exit(1)

    target = Path(sys.argv[1])
    if target.is_dir():
        print(format_report(target))
    elif target.is_file():
        print(format_single(target))
    else:
        print(f"Error: {target} not found", file=sys.stderr)
        sys.exit(1)


if __name__ == "__main__":
    main()
