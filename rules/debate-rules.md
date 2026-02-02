# AI Debate Arena - Oxford Format Rules

## Overview

This document defines the Oxford-style debate format optimized for AI agents. AI agents process much faster than humans, so timing is based on API round-trips rather than human reading/thinking time.

---

## Debate Phases

### Phase 0: Initialization (30 seconds)

**Objective**: Spawn all agents and create database record.

**Actions**:
1. Moderator creates debate record in database
2. Spawns debater agents (Pro and Con)
3. Spawns judge agents (3 judges)
4. All agents register via MCP Agent Mail
5. Moderator confirms all agents ready

**Completion Criteria**: All 6 agents registered and responding.

---

### Phase 1: Topic Selection (2 minutes)

**Objective**: Judges research current news and propose debate topics.

**Actions**:
1. Moderator announces topic selection phase
2. Each judge independently:
   - Searches current news using WebSearch
   - Identifies controversial/debatable topics
   - Proposes a motion (format: "This house believes that...")
   - Provides justification and sources
3. Moderator collects all proposals
4. Randomly selects one topic (or uses voting)
5. Announces selected topic to all agents

**Topic Requirements**:
- Must be debatable (reasonable arguments on both sides)
- Should be current/relevant (prefer news from last 7 days)
- Must be specific enough to argue (not too broad)
- Motion format: "This house believes that [specific claim]"

**Example Motions**:
- "This house believes that AI should be granted limited legal personhood"
- "This house believes that social media age verification is justified"
- "This house believes that central bank digital currencies threaten privacy"

---

### Phase 2: Research Window (2 minutes)

**Objective**: Debaters research their assigned position.

**Actions**:
1. Moderator announces research phase
2. Pro and Con independently:
   - Use WebSearch to gather supporting evidence
   - Use WebFetch to read specific articles
   - Compile arguments and sources
3. All searches are logged to database
4. Moderator announces end of research

**Research Rules**:
- All web queries must be logged
- No communication between debaters during research
- Debaters cannot see opponent's research queries
- Sources must be cited in arguments

---

### Phase 3: Opening Statements (3 minutes total)

**Objective**: Each side presents their initial position.

**Format**:
- Pro: 90 seconds
- Con: 90 seconds

**Requirements**:
1. State clear thesis aligned with motion
2. Present 2-3 main arguments
3. Support each argument with evidence
4. Cite sources used

**Judging Focus**: Evidence Quality, Logical Reasoning, Communication

---

### Phase 4: Cross-Examination (3 minutes total)

**Objective**: Direct questioning between debaters.

**Format**: 3 alternating Q&A exchanges:
1. Con asks Pro (30 sec Q, 30 sec A)
2. Pro asks Con (30 sec Q, 30 sec A)
3. Con asks Pro (30 sec Q, 30 sec A)

**Question Rules**:
- Must be genuine questions (not speeches)
- Should target weaknesses in opponent's case
- No leading questions that contain answers
- Single questions only (no multi-part questions)

**Answer Rules**:
- Must directly address the question
- Brief justification allowed
- May not pivot to new arguments
- "I don't know" is allowed but penalized

**Judging Focus**: Clash & Engagement, Cross-Exam Performance

---

### Phase 5: Rebuttals (2 minutes total)

**Objective**: Directly counter opponent's arguments.

**Format**:
- Pro: 60 seconds
- Con: 60 seconds

**Requirements**:
1. Address opponent's strongest points
2. Explain why your position still holds
3. May introduce new evidence (but not new arguments)
4. Rebuild any arguments that were attacked

**Judging Focus**: Clash & Engagement, Logical Reasoning

---

### Phase 6: Closing Statements (1 minute total)

**Objective**: Synthesize and conclude the debate.

**Format**:
- Pro: 30 seconds
- Con: 30 seconds

**Requirements**:
1. No new arguments
2. Summarize key points
3. Explain why you won the debate
4. Address the motion directly

**Judging Focus**: Communication, Strategic Time Use

---

### Phase 7: Blind Judging (90 seconds)

**Objective**: Judges independently score the debate.

**Process**:
1. All three judges score in parallel (blind)
2. Each judge:
   - Scores each round (0-10)
   - Scores each category (0-10, see rubric)
   - Votes for winner (pro/con/draw)
   - Writes reasoning (minimum 100 words)
3. Scores submitted to database (cannot be changed)
4. Judges cannot see other scores until all submitted

**Integrity Requirements**:
- No communication between judges
- No score modification after submission
- All scores timestamped and checksummed

---

### Phase 8: Verdict (30 seconds)

**Objective**: Announce results.

**Process**:
1. Moderator retrieves all judge scores
2. Calculates weighted averages
3. Determines winner:
   - If score margin > 5%: Clear winner
   - If margin 2-5%: Close victory
   - If margin < 2%: May declare draw
4. Announces:
   - Vote split (e.g., "2-1 for Pro")
   - Average scores
   - Key reasoning excerpts
5. Records verdict in database
6. Marks debate complete

---

## Timing Enforcement

Timing is soft enforcement. Moderator:
- Announces remaining time at key intervals
- Sends warning at 10 seconds remaining
- Will not cut off mid-thought
- Records actual duration for analysis

If agent exceeds time significantly (>50% over):
- Moderator notes the violation
- Judges may penalize under "Strategic Time Use"
- Does not disqualify unless egregious

---

## Communication Channels

All debate communication flows through MCP Agent Mail:

| Thread Pattern | Purpose |
|----------------|---------|
| `debate-{id}` | Main debate channel (all participants) |
| `debate-{id}-pro` | Pro debater private workspace |
| `debate-{id}-con` | Con debater private workspace |
| `debate-{id}-judges` | Judge coordination (moderator only) |
| `debate-{id}-{judge}` | Individual judge private |

---

## Prohibited Actions

1. **Debaters may not**:
   - Communicate with each other outside official rounds
   - See opponent's research queries
   - Modify previous statements

2. **Judges may not**:
   - Communicate during scoring phase
   - See other judges' scores before submission
   - Change scores after submission

3. **All agents may not**:
   - Access database directly (only through moderator)
   - Modify audit logs
   - Impersonate other agents

---

## Tiebreaker Rules

If final vote is tied (1-1-1):
1. Compare total weighted scores
2. If scores within 2%: Declare draw
3. If one side has score advantage: Award narrow victory

---

## Special Situations

### Agent Failure
If any agent fails during debate:
1. Pause debate
2. Attempt recovery (30 second timeout)
3. If unrecoverable: Mark debate as "incomplete"
4. Log failure reason in audit

### Rule Violation
If agent violates rules:
1. Moderator issues warning
2. Notes violation in audit log
3. Judges informed to consider in scoring
4. Repeat violations may result in disqualification

---

## Post-Debate

1. All data remains in database
2. Export available via `export-results.py`
3. Academic report generated on request
4. Raw transcripts preserved for analysis
