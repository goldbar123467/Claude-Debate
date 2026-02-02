# AI Debate Arena - Agent Communication Protocols

## Overview

All agents in the debate arena communicate via MCP Agent Mail. This document defines the message formats, thread conventions, and coordination protocols.

---

## Agent Registration

Every agent MUST register on startup:

```javascript
// 1. Ensure project exists
mcp__mcp-agent-mail__ensure_project({
  project_key: "/home/clark/debate-arena"
})

// 2. Register agent
mcp__mcp-agent-mail__register_agent({
  project_key: "/home/clark/debate-arena",
  name: "debate-{id}-{role}",  // e.g., "debate-001-pro"
  program: "claude-code",
  model: "sonnet",  // or "opus" for moderator
  task_description: "Debate role description"
})

// 3. Fetch initial inbox
mcp__mcp-agent-mail__fetch_inbox({
  project_key: "/home/clark/debate-arena",
  agent_name: "debate-{id}-{role}"
})
```

---

## Thread Conventions

### Thread ID Format

| Pattern | Purpose | Participants |
|---------|---------|--------------|
| `debate-{id}` | Main debate thread | All agents |
| `debate-{id}-control` | Moderator commands | Moderator only |
| `debate-{id}-pro-private` | Pro research/prep | Pro only |
| `debate-{id}-con-private` | Con research/prep | Con only |
| `debate-{id}-judge-{n}` | Individual judge | Judge n only |
| `debate-{id}-scoring` | Score collection | Moderator + judges |

### Examples

```
debate-20240115-001
debate-20240115-001-control
debate-20240115-001-pro-private
debate-20240115-001-con-private
debate-20240115-001-judge-1
debate-20240115-001-judge-2
debate-20240115-001-judge-3
debate-20240115-001-scoring
```

---

## Message Subject Prefixes

All messages MUST use standard subject prefixes:

| Prefix | Meaning | Used By |
|--------|---------|---------|
| `[PHASE]` | Phase transition announcement | Moderator |
| `[TOPIC]` | Topic proposal or announcement | Judges, Moderator |
| `[RESEARCH]` | Research query logged | Debaters |
| `[OPENING]` | Opening statement | Debaters |
| `[QUESTION]` | Cross-exam question | Debaters |
| `[ANSWER]` | Cross-exam answer | Debaters |
| `[REBUTTAL]` | Rebuttal statement | Debaters |
| `[CLOSING]` | Closing statement | Debaters |
| `[SCORE]` | Score submission | Judges |
| `[VERDICT]` | Final verdict | Moderator |
| `[ERROR]` | Error or violation | Any |
| `[ACK]` | Acknowledgment | Any |

---

## Message Templates

### Phase Announcement (Moderator)

```json
{
  "thread_id": "debate-{id}",
  "subject": "[PHASE] Opening Statements",
  "body": {
    "phase": "opening",
    "phase_number": 3,
    "duration_seconds": 180,
    "instructions": "Pro delivers opening statement first (90s), then Con (90s)",
    "starts_at": "2024-01-15T14:30:00Z"
  }
}
```

### Topic Proposal (Judge)

```json
{
  "thread_id": "debate-{id}",
  "subject": "[TOPIC] Proposal: AI Regulation",
  "body": {
    "motion": "This house believes that AI systems should be required to disclose their training data",
    "justification": "Recent developments in AI transparency...",
    "sources": [
      {
        "url": "https://example.com/article",
        "title": "AI Transparency Report 2024",
        "relevance": "Establishes current policy landscape"
      }
    ],
    "debatability_score": 8
  }
}
```

### Opening Statement (Debater)

```json
{
  "thread_id": "debate-{id}",
  "subject": "[OPENING] Pro Opening Statement",
  "body": {
    "position": "pro",
    "content_md": "## Opening Argument\n\nWe stand firmly in support of the motion...",
    "main_arguments": [
      "Argument 1: Transparency enables accountability",
      "Argument 2: Public trust requires disclosure",
      "Argument 3: Precedent exists in other industries"
    ],
    "sources_cited": [
      {"id": 1, "url": "https://...", "claim": "..."}
    ],
    "word_count": 342,
    "duration_seconds": 87
  }
}
```

### Cross-Examination Question (Debater)

```json
{
  "thread_id": "debate-{id}",
  "subject": "[QUESTION] Cross-Exam Q1: Con to Pro",
  "body": {
    "questioner": "con",
    "respondent": "pro",
    "exchange_number": 1,
    "question": "You claimed transparency is essential for accountability. How do you reconcile this with trade secret protections that companies legitimately need?"
  }
}
```

### Cross-Examination Answer (Debater)

```json
{
  "thread_id": "debate-{id}",
  "subject": "[ANSWER] Cross-Exam A1: Pro Response",
  "body": {
    "respondent": "pro",
    "exchange_number": 1,
    "answer": "Trade secrets and transparency are not mutually exclusive. The proposal requires disclosure of training data categories and sources, not proprietary model architectures...",
    "duration_seconds": 28
  }
}
```

### Score Submission (Judge)

```json
{
  "thread_id": "debate-{id}-scoring",
  "subject": "[SCORE] Judge 1 Submission",
  "body": {
    "judge": "judge-1",
    "round_scores": {
      "opening_pro": 8,
      "opening_con": 7,
      "cross_exam_pro": 7,
      "cross_exam_con": 8,
      "rebuttal_pro": 8,
      "rebuttal_con": 7,
      "closing_pro": 8,
      "closing_con": 7
    },
    "category_scores": {
      "evidence": { "pro": 8, "con": 7 },
      "logic": { "pro": 8, "con": 7 },
      "clash": { "pro": 7, "con": 8 },
      "communication": { "pro": 8, "con": 7 },
      "cross_exam": { "pro": 7, "con": 8 },
      "time_use": { "pro": 8, "con": 7 }
    },
    "winner_vote": "pro",
    "confidence_level": 0.75,
    "reasoning": "Pro demonstrated stronger evidence quality throughout the debate, particularly in the opening statement where they cited three peer-reviewed sources compared to Con's single news article. While Con showed better engagement during cross-examination, Pro's logical framework was more coherent and their rebuttals more effectively addressed the core issues. The margin is narrow but Pro's consistent evidence advantage tips the balance.",
    "checksum": "sha256:..."
  }
}
```

### Verdict (Moderator)

```json
{
  "thread_id": "debate-{id}",
  "subject": "[VERDICT] Debate Complete - Pro Wins",
  "body": {
    "winner": "pro",
    "vote_split": "2-1",
    "scores": {
      "pro_average": 7.67,
      "con_average": 7.17,
      "margin": 0.5
    },
    "unanimous": false,
    "key_factors": [
      "Pro's evidence quality rated higher by all judges",
      "Con's cross-examination performance was strongest category",
      "Close margins in logic and communication"
    ],
    "duration_seconds": 892
  }
}
```

---

## Acknowledgment Protocol

Agents MUST acknowledge phase transitions:

```json
{
  "thread_id": "debate-{id}",
  "subject": "[ACK] Pro ready for opening",
  "body": {
    "agent": "debate-001-pro",
    "phase": "opening",
    "ready": true
  }
}
```

Moderator waits for ACKs before proceeding (timeout: 30 seconds).

---

## Error Handling

### Error Message Format

```json
{
  "thread_id": "debate-{id}",
  "subject": "[ERROR] Agent timeout",
  "body": {
    "error_type": "timeout",
    "agent": "debate-001-con",
    "phase": "rebuttal",
    "description": "Con agent did not respond within 90 seconds",
    "action_taken": "Extended deadline by 30 seconds"
  }
}
```

### Recovery Protocol

1. Moderator sends `[ERROR]` message
2. Affected agent has 30 seconds to respond
3. If recovered: Debate continues
4. If not: Debate marked "incomplete"

---

## Research Logging

All WebSearch/WebFetch calls MUST be logged:

```json
{
  "thread_id": "debate-{id}-pro-private",
  "subject": "[RESEARCH] Query: AI transparency regulations",
  "body": {
    "agent": "debate-001-pro",
    "phase": "research",
    "tool": "WebSearch",
    "query": "AI transparency regulations 2024",
    "results_count": 5,
    "urls_opened": [
      "https://example.com/ai-policy",
      "https://example.com/transparency-report"
    ],
    "notes": "Found relevant policy precedents"
  }
}
```

---

## Inbox Polling

Agents should poll inbox regularly during active phases:

```javascript
// Poll every 5-10 seconds during debate
const messages = await mcp__mcp-agent-mail__fetch_inbox({
  project_key: "/home/clark/debate-arena",
  agent_name: "debate-{id}-{role}"
})

// Process new messages
for (const msg of messages) {
  if (msg.subject.startsWith("[PHASE]")) {
    // Handle phase transition
  }
  // Mark as read
  await mcp__mcp-agent-mail__mark_message_read({
    project_key: "/home/clark/debate-arena",
    message_id: msg.id
  })
}
```

---

## Coordination Flow

```
┌──────────────┐     [PHASE] Init      ┌──────────────┐
│  MODERATOR   │ ─────────────────────▶│  ALL AGENTS  │
└──────────────┘                       └──────────────┘
       │                                      │
       │         [ACK] Ready                  │
       │◀─────────────────────────────────────│
       │                                      │
       │     [PHASE] Topic Selection          │
       │─────────────────────────────────────▶│
       │                                      │
       │     [TOPIC] Proposal                 │
       │◀─────────────────────────────────────│ (Judges)
       │                                      │
       │     [TOPIC] Selected                 │
       │─────────────────────────────────────▶│
       │                                      │
       │     [PHASE] Research                 │
       │─────────────────────────────────────▶│
       │                                      │
       │     [RESEARCH] Logged queries        │
       │◀─────────────────────────────────────│ (Debaters)
       │                                      │
       │        ... debate phases ...         │
       │                                      │
       │     [SCORE] Submissions              │
       │◀─────────────────────────────────────│ (Judges)
       │                                      │
       │     [VERDICT] Final                  │
       │─────────────────────────────────────▶│
       ▼                                      ▼
```

---

## Database Integration

All message content should be mirrored to SQLite:

```sql
INSERT INTO agent_messages
  (debate_id, message_id, thread_id, from_agent, to_agent, subject, body)
VALUES
  (?, ?, ?, ?, ?, ?, ?);
```

Moderator is responsible for ensuring database consistency.

---

## Security Notes

1. **No direct database access**: Only moderator writes to DB
2. **Checksums**: All scores and verdicts include SHA256 checksums
3. **Thread isolation**: Agents can only read authorized threads
4. **Audit trail**: All messages logged for academic integrity
