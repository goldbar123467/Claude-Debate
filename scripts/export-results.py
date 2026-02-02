#!/usr/bin/env python3
"""
AI Debate Arena - Export Results Script
Generates academic reports from debate database.
"""

import argparse
import json
import sqlite3
from datetime import datetime
from pathlib import Path
from typing import Any


def connect_db(debate_dir: Path) -> sqlite3.Connection:
    """Connect to debate database."""
    db_path = debate_dir / "debate.db"
    if not db_path.exists():
        raise FileNotFoundError(f"Database not found: {db_path}")

    conn = sqlite3.connect(db_path)
    conn.row_factory = sqlite3.Row
    return conn


def get_debate_info(conn: sqlite3.Connection) -> dict:
    """Get basic debate information."""
    cursor = conn.execute("""
        SELECT * FROM debate_summary LIMIT 1
    """)
    row = cursor.fetchone()
    if row:
        return dict(row)

    # Fallback if view doesn't work
    cursor = conn.execute("SELECT * FROM debates LIMIT 1")
    row = cursor.fetchone()
    return dict(row) if row else {}


def get_participants(conn: sqlite3.Connection, debate_id: str) -> list[dict]:
    """Get all debate participants."""
    cursor = conn.execute("""
        SELECT * FROM participants WHERE debate_id = ?
    """, (debate_id,))
    return [dict(row) for row in cursor.fetchall()]


def get_rounds(conn: sqlite3.Connection, debate_id: str) -> list[dict]:
    """Get all debate rounds."""
    cursor = conn.execute("""
        SELECT * FROM debate_rounds
        WHERE debate_id = ?
        ORDER BY round_number
    """, (debate_id,))
    return [dict(row) for row in cursor.fetchall()]


def get_cross_exam(conn: sqlite3.Connection, debate_id: str) -> list[dict]:
    """Get cross-examination exchanges."""
    cursor = conn.execute("""
        SELECT * FROM cross_exam_exchanges
        WHERE debate_id = ?
        ORDER BY exchange_number
    """, (debate_id,))
    return [dict(row) for row in cursor.fetchall()]


def get_research(conn: sqlite3.Connection, debate_id: str) -> list[dict]:
    """Get research queries and sources."""
    cursor = conn.execute("""
        SELECT
            rq.*,
            COUNT(rs.id) as source_count,
            AVG(rs.reliability_score) as avg_reliability
        FROM research_queries rq
        LEFT JOIN research_sources rs ON rq.id = rs.query_id
        WHERE rq.debate_id = ?
        GROUP BY rq.id
        ORDER BY rq.timestamp
    """, (debate_id,))
    return [dict(row) for row in cursor.fetchall()]


def get_judge_scores(conn: sqlite3.Connection, debate_id: str) -> list[dict]:
    """Get all judge scores."""
    cursor = conn.execute("""
        SELECT * FROM judge_scores WHERE debate_id = ?
    """, (debate_id,))
    return [dict(row) for row in cursor.fetchall()]


def get_verdict(conn: sqlite3.Connection, debate_id: str) -> dict | None:
    """Get final verdict."""
    cursor = conn.execute("""
        SELECT * FROM verdicts WHERE debate_id = ?
    """, (debate_id,))
    row = cursor.fetchone()
    return dict(row) if row else None


def get_audit_log(conn: sqlite3.Connection, debate_id: str) -> list[dict]:
    """Get audit log entries."""
    cursor = conn.execute("""
        SELECT * FROM audit_log
        WHERE debate_id = ?
        ORDER BY timestamp
    """, (debate_id,))
    return [dict(row) for row in cursor.fetchall()]


def format_duration(seconds: int | None) -> str:
    """Format seconds as human-readable duration."""
    if seconds is None:
        return "N/A"
    minutes, secs = divmod(seconds, 60)
    if minutes > 0:
        return f"{minutes}m {secs}s"
    return f"{secs}s"


def generate_markdown_report(data: dict) -> str:
    """Generate academic markdown report."""
    debate = data["debate"]
    rounds = data["rounds"]
    scores = data["scores"]
    verdict = data["verdict"]
    research = data["research"]

    report = []

    # Header
    report.append("# AI Debate Arena - Academic Report\n")
    report.append(f"**Generated**: {datetime.now().isoformat()}\n")
    report.append("---\n")

    # Debate Overview
    report.append("## Debate Overview\n")
    report.append(f"| Field | Value |")
    report.append(f"|-------|-------|")
    report.append(f"| **Debate ID** | `{debate.get('id', 'N/A')}` |")
    report.append(f"| **Topic** | {debate.get('topic', 'N/A')} |")
    report.append(f"| **Motion** | {debate.get('motion', 'N/A')} |")
    report.append(f"| **Status** | {debate.get('status', 'N/A')} |")
    report.append(f"| **Winner** | {debate.get('winner', 'N/A')} |")
    report.append(f"| **Created** | {debate.get('created_at', 'N/A')} |")
    report.append(f"| **Completed** | {debate.get('completed_at', 'N/A')} |")
    report.append(f"| **Duration** | {format_duration(debate.get('total_duration_seconds'))} |")
    report.append("")

    # Participants
    if data.get("participants"):
        report.append("## Participants\n")
        report.append("| Role | Agent | Model |")
        report.append("|------|-------|-------|")
        for p in data["participants"]:
            report.append(f"| {p['role']} | `{p['agent_name']}` | {p['model']} |")
        report.append("")

    # Transcript
    report.append("## Debate Transcript\n")

    for round_data in rounds:
        round_type = round_data.get("round_type", "").replace("_", " ").title()
        speaker = round_data.get("speaker", "Unknown")
        content = round_data.get("content_md", "")
        word_count = round_data.get("word_count", 0)
        duration = format_duration(round_data.get("duration_seconds"))

        report.append(f"### {round_type} ({speaker})\n")
        report.append(f"*Word count: {word_count} | Duration: {duration}*\n")
        report.append(content)
        report.append("")

    # Cross-Examination
    if data.get("cross_exam"):
        report.append("## Cross-Examination Exchanges\n")
        for ex in data["cross_exam"]:
            report.append(f"### Exchange {ex['exchange_number']}\n")
            report.append(f"**{ex['questioner']}**: {ex['question']}\n")
            report.append(f"**{ex['respondent']}**: {ex['answer']}\n")
        report.append("")

    # Research Analysis
    report.append("## Research Analysis\n")

    if research:
        pro_queries = [r for r in research if r.get("agent", "").endswith("pro")]
        con_queries = [r for r in research if r.get("agent", "").endswith("con")]

        report.append("### Query Statistics\n")
        report.append("| Side | Queries | Sources | Avg Reliability |")
        report.append("|------|---------|---------|-----------------|")

        pro_sources = sum(r.get("source_count", 0) for r in pro_queries)
        con_sources = sum(r.get("source_count", 0) for r in con_queries)

        pro_rel = [r.get("avg_reliability") for r in pro_queries if r.get("avg_reliability")]
        con_rel = [r.get("avg_reliability") for r in con_queries if r.get("avg_reliability")]

        pro_avg_rel = sum(pro_rel) / len(pro_rel) if pro_rel else 0
        con_avg_rel = sum(con_rel) / len(con_rel) if con_rel else 0

        report.append(f"| Pro | {len(pro_queries)} | {pro_sources} | {pro_avg_rel:.2f} |")
        report.append(f"| Con | {len(con_queries)} | {con_sources} | {con_avg_rel:.2f} |")
        report.append("")

        report.append("### Research Queries\n")
        for r in research:
            agent = r.get("agent", "Unknown")
            query = r.get("query", "")
            phase = r.get("phase", "")
            report.append(f"- **{agent}** ({phase}): `{query}`")
        report.append("")
    else:
        report.append("*No research data recorded*\n")

    # Judge Scores
    report.append("## Judge Scores\n")

    if scores:
        # Category scores table
        report.append("### Category Scores\n")
        report.append("| Category | Weight | Pro Avg | Con Avg | Advantage |")
        report.append("|----------|--------|---------|---------|-----------|")

        categories = [
            ("evidence", "Evidence", 0.20),
            ("logic", "Logic", 0.25),
            ("clash", "Clash", 0.20),
            ("communication", "Communication", 0.15),
            ("cross_exam", "Cross-Exam", 0.10),
            ("time_use", "Time Use", 0.10),
        ]

        for cat_key, cat_name, weight in categories:
            pro_scores_cat = []
            con_scores_cat = []

            for score in scores:
                cat_scores = json.loads(score.get("category_scores", "{}"))
                if cat_key in cat_scores:
                    pro_scores_cat.append(cat_scores[cat_key].get("pro", 0))
                    con_scores_cat.append(cat_scores[cat_key].get("con", 0))

            pro_avg = sum(pro_scores_cat) / len(pro_scores_cat) if pro_scores_cat else 0
            con_avg = sum(con_scores_cat) / len(con_scores_cat) if con_scores_cat else 0

            advantage = "Pro" if pro_avg > con_avg else ("Con" if con_avg > pro_avg else "Tie")

            report.append(f"| {cat_name} | {weight:.0%} | {pro_avg:.1f} | {con_avg:.1f} | {advantage} |")

        report.append("")

        # Individual judge votes
        report.append("### Individual Judge Votes\n")
        for score in scores:
            judge = score.get("judge", "Unknown")
            vote = score.get("winner_vote", "N/A")
            confidence = score.get("confidence_level", 0)
            reasoning = score.get("reasoning", "")

            report.append(f"#### {judge}\n")
            report.append(f"**Vote**: {vote.upper()} (Confidence: {confidence:.0%})\n")
            report.append(f"**Reasoning**: {reasoning}\n")

    else:
        report.append("*No judge scores recorded*\n")

    # Verdict
    report.append("## Final Verdict\n")

    if verdict:
        report.append(f"| Field | Value |")
        report.append(f"|-------|-------|")
        report.append(f"| **Winner** | {verdict.get('winner', 'N/A').upper()} |")
        report.append(f"| **Vote Split** | {verdict.get('vote_split', 'N/A')} |")
        report.append(f"| **Pro Average** | {verdict.get('pro_avg_score', 0):.2f} |")
        report.append(f"| **Con Average** | {verdict.get('con_avg_score', 0):.2f} |")
        report.append(f"| **Score Margin** | {verdict.get('score_margin', 0):.2f} |")
        report.append(f"| **Unanimous** | {'Yes' if verdict.get('unanimous') else 'No'} |")
        report.append("")

        if verdict.get("moderator_summary"):
            report.append("### Moderator Summary\n")
            report.append(verdict["moderator_summary"])
            report.append("")
    else:
        report.append("*No verdict recorded*\n")

    # Audit Trail
    if data.get("audit"):
        report.append("## Audit Trail\n")
        report.append("| Timestamp | Event | Agent | Data |")
        report.append("|-----------|-------|-------|------|")
        for entry in data["audit"][:50]:  # Limit to 50 entries
            ts = entry.get("timestamp", "")
            event = entry.get("event_type", "")
            agent = entry.get("agent", "")
            audit_data = entry.get("data", "")
            if len(audit_data) > 50:
                audit_data = audit_data[:50] + "..."
            report.append(f"| {ts} | {event} | {agent} | `{audit_data}` |")
        report.append("")

    # Footer
    report.append("---\n")
    report.append("*Report generated by AI Debate Arena Export Tool*\n")

    return "\n".join(report)


def generate_json_export(data: dict) -> str:
    """Generate JSON export for programmatic analysis."""
    # Convert to JSON-serializable format
    def serialize(obj):
        if isinstance(obj, datetime):
            return obj.isoformat()
        return obj

    return json.dumps(data, indent=2, default=serialize)


def export_debate(debate_dir: Path, output_format: str = "academic") -> None:
    """Export debate results in specified format."""
    conn = connect_db(debate_dir)

    try:
        # Get all debate data
        debate_info = get_debate_info(conn)
        debate_id = debate_info.get("id", "unknown")

        data = {
            "debate": debate_info,
            "participants": get_participants(conn, debate_id),
            "rounds": get_rounds(conn, debate_id),
            "cross_exam": get_cross_exam(conn, debate_id),
            "research": get_research(conn, debate_id),
            "scores": get_judge_scores(conn, debate_id),
            "verdict": get_verdict(conn, debate_id),
            "audit": get_audit_log(conn, debate_id),
        }

        # Generate output
        if output_format == "academic":
            output = generate_markdown_report(data)
            output_file = debate_dir / "academic-report.md"
        elif output_format == "json":
            output = generate_json_export(data)
            output_file = debate_dir / "export.json"
        else:
            raise ValueError(f"Unknown format: {output_format}")

        # Write output
        output_file.write_text(output)
        print(f"Exported to: {output_file}")

    finally:
        conn.close()


def main():
    parser = argparse.ArgumentParser(
        description="Export AI Debate Arena results"
    )
    parser.add_argument(
        "debate_dir",
        type=Path,
        help="Path to debate directory (e.g., debates/20240115-123456-topic)"
    )
    parser.add_argument(
        "--format", "-f",
        choices=["academic", "json"],
        default="academic",
        help="Output format (default: academic)"
    )
    parser.add_argument(
        "--output", "-o",
        type=Path,
        help="Override output file path"
    )

    args = parser.parse_args()

    # Resolve debate directory
    debate_dir = args.debate_dir.resolve()
    if not debate_dir.exists():
        # Try relative to debates directory
        arena_dir = Path.home() / "debate-arena"
        debate_dir = arena_dir / "debates" / args.debate_dir.name

    if not debate_dir.exists():
        print(f"Error: Debate directory not found: {args.debate_dir}")
        return 1

    export_debate(debate_dir, args.format)
    return 0


if __name__ == "__main__":
    exit(main())
