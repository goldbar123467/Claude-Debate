# AI Debate Arena - Agent Configuration

> Multi-agent debate system where Claude instances debate via MCP Agent Mail with blind judging.

---

## Project Overview

This is an AI debate arena where:
- Two Claude debaters argue opposing positions
- Three Claude judges score blindly
- One Claude moderator coordinates everything
- All communication flows through MCP Agent Mail
- Full audit trail in SQLite for academic analysis

---

## Model Allocation (CRITICAL)

| Role | Model | Count | Purpose |
|------|-------|-------|---------|
| Moderator | `opus` | 1 | Coordination, timing, database |
| Debaters | `sonnet` | 2 | Pro and Con arguments |
| Judges | `sonnet` | 3 | Topic proposals, blind scoring |

**Rules:**
- Moderator is the ONLY Opus agent
- All debaters and judges use Sonnet
- Haiku is NOT used in this project

---

## Agent Registration (MANDATORY)

Every agent MUST register on startup:

```javascript
// 1. Ensure project
mcp__mcp-agent-mail__ensure_project({
  project_key: "/home/clark/debate-arena"
})

// 2. Register with role-specific name
mcp__mcp-agent-mail__register_agent({
  project_key: "/home/clark/debate-arena",
  name: "debate-{id}-{role}",  // e.g., debate-20240115-001-pro
  program: "claude-code",
  model: "sonnet",  // or "opus" for moderator
  task_description: "Role description"
})

// 3. Check inbox
mcp__mcp-agent-mail__fetch_inbox({
  project_key: "/home/clark/debate-arena",
  agent_name: "debate-{id}-{role}"
})
```

---

## Thread Conventions

| Thread ID Pattern | Purpose |
|-------------------|---------|
| `debate-{id}` | Main public debate thread |
| `debate-{id}-control` | Moderator commands |
| `debate-{id}-pro-private` | Pro debater workspace |
| `debate-{id}-con-private` | Con debater workspace |
| `debate-{id}-judge-{n}` | Individual judge private |
| `debate-{id}-scoring` | Score submission thread |

---

## Message Subject Prefixes

All messages MUST use these prefixes:

| Prefix | Used For |
|--------|----------|
| `[PHASE]` | Phase transitions (moderator) |
| `[TOPIC]` | Topic proposals (judges) |
| `[RESEARCH]` | Web search logging |
| `[OPENING]` | Opening statements |
| `[QUESTION]` | Cross-exam questions |
| `[ANSWER]` | Cross-exam answers |
| `[REBUTTAL]` | Rebuttal statements |
| `[CLOSING]` | Closing statements |
| `[SCORE]` | Judge score submissions |
| `[VERDICT]` | Final verdict |
| `[ACK]` | Acknowledgments |
| `[ERROR]` | Errors and violations |

---

## Debate Phases

| Phase | Duration | Key Actions |
|-------|----------|-------------|
| 0. Init | 30s | Spawn agents, create DB |
| 1. Topic | 2min | Judges propose topics |
| 2. Research | 2min | Debaters research (logged) |
| 3. Opening | 3min | Pro 90s, Con 90s |
| 4. Cross-Exam | 3min | 3 Q&A exchanges |
| 5. Rebuttal | 2min | Pro 60s, Con 60s |
| 6. Closing | 1min | Pro 30s, Con 30s |
| 7. Judging | 90s | Blind scoring (parallel) |
| 8. Verdict | 30s | Winner announced |

---

## Database Logging (CRITICAL)

ALL data must be logged to SQLite:

### Debate Rounds
```sql
INSERT INTO debate_rounds (debate_id, round_number, round_type, speaker, content_md)
VALUES (?, ?, ?, ?, ?);
```

### Research Queries
```sql
INSERT INTO research_queries (debate_id, agent, phase, query, tool_used)
VALUES (?, ?, ?, ?, ?);
```

### Judge Scores
```sql
INSERT INTO judge_scores (debate_id, judge, round_scores, category_scores, winner_vote, reasoning)
VALUES (?, ?, ?, ?, ?, ?);
```

### Audit Events
```sql
INSERT INTO audit_log (debate_id, event_type, agent, data, checksum)
VALUES (?, ?, ?, ?, ?);
```

---

## Scoring Categories

Judges score on 6 categories (see `rules/scoring-rubric.md`):

| Category | Weight | What to Evaluate |
|----------|--------|------------------|
| Evidence Quality | 20% | Source credibility, relevance |
| Logical Reasoning | 25% | Argument soundness, fallacies |
| Clash & Engagement | 20% | Addressing opponent directly |
| Communication | 15% | Clarity, organization |
| Cross-Examination | 10% | Question/answer quality |
| Time Use | 10% | Prioritization efficiency |

---

## Research Logging Protocol

**ALL web searches must be logged** via MCP Agent Mail:

```json
{
  "thread_id": "debate-{id}-{side}-private",
  "subject": "[RESEARCH] Query: search terms",
  "body": {
    "agent": "debate-001-pro",
    "phase": "research",
    "tool": "WebSearch",
    "query": "your search terms",
    "results_count": 5,
    "urls_opened": ["url1", "url2"]
  }
}
```

This ensures academic integrity and full audit trail.

---

## Blind Judging Rules

During Phase 7 (Judging):

1. **NO communication** between judges
2. Judges submit scores to `debate-{id}-scoring` thread
3. **Scores are final** - cannot be modified
4. Moderator collects all 3 scores before revealing
5. Each score includes SHA256 checksum

---

## Prompts Location

Read your role's prompt before starting:

- **Moderator**: `prompts/moderator.md`
- **Debater**: `prompts/debater.md`
- **Judge**: `prompts/judge.md`

---

## File Structure

```
~/debate-arena/
├── CLAUDE.md                  # This file
├── schema/
│   └── debate.sql             # Full database schema
├── rules/
│   ├── scoring-rubric.md      # Judge scoring criteria
│   ├── debate-rules.md        # Oxford format rules
│   └── agent-protocols.md     # MCP communication protocols
├── prompts/
│   ├── moderator.md           # Moderator system prompt
│   ├── debater.md             # Debater system prompt
│   └── judge.md               # Judge system prompt
├── scripts/
│   ├── setup-debate.sh        # One-time setup
│   ├── start-debate.sh        # Launch debate session
│   └── export-results.py      # Generate academic report
├── worktrees/
│   ├── debater-pro/           # Pro debater workspace
│   └── debater-con/           # Con debater workspace
└── debates/
    └── {id}/
        ├── debate.db          # SQLite database
        ├── transcript.md      # Human-readable transcript
        └── academic-report.md # Generated analysis
```

---

## Hard Rules (DO NOT)

1. **Never** skip agent registration
2. **Never** skip inbox check before starting work
3. **Never** communicate outside proper threads
4. **Never** (judges) see other judges' scores before submitting
5. **Never** (judges) modify scores after submission
6. **Never** skip logging research queries
7. **Never** skip database logging for rounds/scores
8. **Never** use `thread_id` without prefix

---

## Quick Start

```bash
# 1. Initial setup (once)
./scripts/setup-debate.sh

# 2. Start a new debate
./scripts/start-debate.sh "Topic-Name"

# 3. In each terminal, tell Claude its role:
#    Terminal 1: "You are moderator for debate {id}. Start."
#    Terminal 2: "You are debater-pro for debate {id}. Wait."
#    Terminal 3: "You are debater-con for debate {id}. Wait."

# 4. After completion, export results
./scripts/export-results.py debates/{id}/ --format academic
```

---

## MCP Agent Mail Server

- UI: http://127.0.0.1:8765/mail
- All debate communication routes through this server
- Messages are automatically mirrored to database
