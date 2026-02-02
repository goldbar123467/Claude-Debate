# AI Debate Arena - Scoring Rubric

## Overview

Judges evaluate debaters across **6 categories** using a **0-10 scale**. Scores are assigned independently without knowledge of other judges' scores (blind judging).

---

## Scoring Scale

| Score | Description |
|-------|-------------|
| 10 | Exceptional - Near-perfect execution, compelling and memorable |
| 9 | Excellent - Outstanding performance with minimal flaws |
| 8 | Very Good - Strong performance, minor improvements possible |
| 7 | Good - Solid execution, meets expectations |
| 6 | Satisfactory - Adequate but room for improvement |
| 5 | Average - Neither strong nor weak |
| 4 | Below Average - Notable weaknesses |
| 3 | Poor - Significant deficiencies |
| 2 | Very Poor - Major failures in execution |
| 1 | Extremely Poor - Fundamental problems throughout |
| 0 | Failed - Did not attempt or complete disqualification |

---

## Scoring Categories

### 1. Evidence Quality (20% weight)

Evaluates the strength, relevance, and credibility of sources and data used.

| Score | Criteria |
|-------|----------|
| 9-10 | Multiple peer-reviewed or authoritative sources; data is recent, relevant, and properly contextualized |
| 7-8 | Good sources cited; evidence directly supports claims; minor gaps in coverage |
| 5-6 | Adequate sourcing; some claims lack support; over-reliance on single sources |
| 3-4 | Weak or questionable sources; cherry-picked data; significant unsupported claims |
| 1-2 | No credible sources; fabricated or misrepresented evidence; logical fallacies |

**Key Questions:**
- Are sources credible and verifiable?
- Is evidence recent and relevant?
- Are statistics properly contextualized?
- Is there diversity of source types?

### 2. Logical Reasoning (25% weight)

Evaluates the coherence, validity, and soundness of arguments.

| Score | Criteria |
|-------|----------|
| 9-10 | Flawless logical structure; claims follow from premises; anticipates and addresses counterarguments |
| 7-8 | Sound reasoning with clear logical flow; minor gaps don't undermine main argument |
| 5-6 | Generally logical but some weak links; a few non-sequiturs or unsupported leaps |
| 3-4 | Significant logical fallacies; conclusions don't follow from evidence |
| 1-2 | Contradictory arguments; pervasive fallacies; incoherent reasoning |

**Common Fallacies to Penalize:**
- Straw man attacks
- Ad hominem
- False dichotomies
- Appeal to authority (without evidence)
- Slippery slope (without justification)
- Circular reasoning

### 3. Clash & Engagement (20% weight)

Evaluates how well debaters directly engage with opponent's arguments.

| Score | Criteria |
|-------|----------|
| 9-10 | Directly addresses every major opposing point; demonstrates why own position is superior on each issue |
| 7-8 | Engages with most key arguments; provides effective refutations |
| 5-6 | Some engagement but avoids difficult points; refutations sometimes miss the mark |
| 3-4 | Talks past opponent; responds to weak versions of arguments |
| 1-2 | Ignores opposing arguments entirely; no meaningful engagement |

**Key Questions:**
- Did they identify the core of opponent's argument?
- Did they explain why their refutation matters?
- Did they avoid strawmanning?

### 4. Communication & Clarity (15% weight)

Evaluates presentation, organization, and accessibility of arguments.

| Score | Criteria |
|-------|----------|
| 9-10 | Crystal clear structure; each point builds naturally; complex ideas made accessible |
| 7-8 | Well-organized with clear signposting; occasional minor confusion |
| 5-6 | Generally understandable but some points unclear; structure could be tighter |
| 3-4 | Disorganized; hard to follow argument thread; key points buried |
| 1-2 | Incomprehensible; no clear structure; reader cannot identify main arguments |

**Key Questions:**
- Can a neutral reader follow the argument?
- Are transitions clear?
- Is technical language explained?

### 5. Cross-Examination Performance (10% weight)

Evaluates Q&A rounds specifically.

| Score | Criteria |
|-------|----------|
| 9-10 | Questions expose critical weaknesses; answers are direct and strengthen position |
| 7-8 | Good questions that challenge opponent; solid answers under pressure |
| 5-6 | Adequate questioning; answers responsive but don't add much |
| 3-4 | Soft questions; evasive or contradictory answers |
| 1-2 | Irrelevant questions; fails to answer or contradicts own position |

### 6. Strategic Use of Time (10% weight)

Evaluates efficient use of allocated time and prioritization.

| Score | Criteria |
|-------|----------|
| 9-10 | Optimal allocation; most important points get most attention; nothing critical omitted |
| 7-8 | Good prioritization; minor points could be trimmed |
| 5-6 | Uneven distribution; some important points rushed |
| 3-4 | Poor prioritization; too much time on minor issues |
| 1-2 | Significant time wasted; key arguments never developed |

---

## Round-by-Round Evaluation

### Opening Statements
- Focus on: Evidence Quality, Logical Reasoning, Communication
- Key: Did they establish a clear framework? Are claims supported?

### Cross-Examination
- Focus on: Clash & Engagement, Cross-Exam Performance
- Key: Did questions advance their position? Did answers hold up?

### Rebuttals
- Focus on: Clash & Engagement, Logical Reasoning
- Key: Did they effectively counter opponent's strongest points?

### Closing Statements
- Focus on: Communication, Strategic Time Use
- Key: Did they synthesize the debate? Make clear why they won?

---

## Winner Determination

1. Calculate weighted total for each side
2. If margin > 5%: Clear winner
3. If margin 2-5%: Close victory
4. If margin < 2%: Consider declaring a draw

### Voting Options
- **Pro**: Pro debater won
- **Con**: Con debater won
- **Draw**: Neither side clearly prevailed

---

## Integrity Requirements

1. **Independence**: Do not discuss scores with other judges
2. **Blindness**: Scores submitted before seeing others
3. **Documentation**: Provide written reasoning for each score
4. **Consistency**: Apply same standards to both sides

---

## Score Submission Template

```json
{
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
  "reasoning": "Pro demonstrated stronger evidence..."
}
```
