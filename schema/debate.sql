-- AI Debate Arena Database Schema
-- Full SQLite schema for academic debate logging and analysis

PRAGMA foreign_keys = ON;
PRAGMA journal_mode = WAL;

-- ============================================
-- CORE TABLES
-- ============================================

-- Main debates table
CREATE TABLE IF NOT EXISTS debates (
    id TEXT PRIMARY KEY,
    topic TEXT NOT NULL,
    motion TEXT NOT NULL,
    status TEXT NOT NULL DEFAULT 'pending' CHECK (status IN ('pending', 'topic_selection', 'research', 'opening', 'cross_exam', 'rebuttal', 'closing', 'judging', 'verdict', 'completed', 'cancelled')),
    winner TEXT CHECK (winner IN ('pro', 'con', 'draw', NULL)),
    pro_agent TEXT,
    con_agent TEXT,
    moderator_agent TEXT,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    started_at DATETIME,
    completed_at DATETIME,
    total_duration_seconds INTEGER,
    metadata TEXT -- JSON for extensibility
);

-- Debate participants (debaters and judges)
CREATE TABLE IF NOT EXISTS participants (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT NOT NULL REFERENCES debates(id) ON DELETE CASCADE,
    agent_name TEXT NOT NULL,
    role TEXT NOT NULL CHECK (role IN ('moderator', 'pro', 'con', 'judge')),
    model TEXT NOT NULL,
    registered_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    UNIQUE(debate_id, agent_name)
);

-- ============================================
-- DEBATE CONTENT
-- ============================================

-- Individual debate rounds/phases
CREATE TABLE IF NOT EXISTS debate_rounds (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT NOT NULL REFERENCES debates(id) ON DELETE CASCADE,
    round_number INTEGER NOT NULL,
    round_type TEXT NOT NULL CHECK (round_type IN ('topic_proposal', 'opening_pro', 'opening_con', 'cross_exam_pro', 'cross_exam_con', 'rebuttal_pro', 'rebuttal_con', 'closing_pro', 'closing_con')),
    speaker TEXT NOT NULL,
    content_md TEXT NOT NULL,
    word_count INTEGER,
    started_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    ended_at DATETIME,
    duration_seconds INTEGER,
    checksum TEXT -- SHA256 of content for integrity
);

-- Cross-examination Q&A pairs
CREATE TABLE IF NOT EXISTS cross_exam_exchanges (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT NOT NULL REFERENCES debates(id) ON DELETE CASCADE,
    round_id INTEGER REFERENCES debate_rounds(id),
    questioner TEXT NOT NULL,
    respondent TEXT NOT NULL,
    question TEXT NOT NULL,
    answer TEXT NOT NULL,
    exchange_number INTEGER NOT NULL,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- RESEARCH TRACKING
-- ============================================

-- All web research queries logged
CREATE TABLE IF NOT EXISTS research_queries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT NOT NULL REFERENCES debates(id) ON DELETE CASCADE,
    agent TEXT NOT NULL,
    phase TEXT NOT NULL CHECK (phase IN ('topic_selection', 'research', 'cross_exam', 'rebuttal')),
    query TEXT NOT NULL,
    tool_used TEXT NOT NULL CHECK (tool_used IN ('WebSearch', 'WebFetch')),
    urls_visited TEXT, -- JSON array
    sources_used INTEGER DEFAULT 0,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Individual sources from research
CREATE TABLE IF NOT EXISTS research_sources (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    query_id INTEGER NOT NULL REFERENCES research_queries(id) ON DELETE CASCADE,
    url TEXT NOT NULL,
    title TEXT,
    domain TEXT,
    content_summary TEXT,
    reliability_score REAL CHECK (reliability_score BETWEEN 0 AND 1),
    cited_in_round INTEGER REFERENCES debate_rounds(id),
    fetched_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- JUDGING
-- ============================================

-- Topic proposals from judges
CREATE TABLE IF NOT EXISTS topic_proposals (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT NOT NULL REFERENCES debates(id) ON DELETE CASCADE,
    judge TEXT NOT NULL,
    proposed_topic TEXT NOT NULL,
    proposed_motion TEXT NOT NULL,
    justification TEXT,
    news_sources TEXT, -- JSON array of source URLs
    selected BOOLEAN DEFAULT FALSE,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- Blind judge scores (cannot see other judges)
CREATE TABLE IF NOT EXISTS judge_scores (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT NOT NULL REFERENCES debates(id) ON DELETE CASCADE,
    judge TEXT NOT NULL,
    -- Round-by-round scores (JSON: {"opening_pro": 8, "opening_con": 7, ...})
    round_scores TEXT NOT NULL,
    -- Category scores (JSON: {"evidence": {"pro": 8, "con": 7}, "logic": {...}, ...})
    category_scores TEXT NOT NULL,
    -- Overall winner vote
    winner_vote TEXT NOT NULL CHECK (winner_vote IN ('pro', 'con', 'draw')),
    -- Detailed reasoning
    reasoning TEXT NOT NULL,
    confidence_level REAL CHECK (confidence_level BETWEEN 0 AND 1),
    submitted_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    checksum TEXT, -- SHA256 for integrity
    UNIQUE(debate_id, judge)
);

-- Final aggregated verdict
CREATE TABLE IF NOT EXISTS verdicts (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT NOT NULL UNIQUE REFERENCES debates(id) ON DELETE CASCADE,
    winner TEXT NOT NULL CHECK (winner IN ('pro', 'con', 'draw')),
    pro_avg_score REAL NOT NULL,
    con_avg_score REAL NOT NULL,
    score_margin REAL NOT NULL,
    vote_split TEXT NOT NULL, -- e.g., "2-1" or "3-0" or "1-1-1"
    unanimous BOOLEAN NOT NULL,
    judge_agreement_rate REAL, -- How much judges agreed on categories
    moderator_summary TEXT,
    announced_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- AUDIT & INTEGRITY
-- ============================================

-- Full audit trail for academic integrity
CREATE TABLE IF NOT EXISTS audit_log (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT REFERENCES debates(id) ON DELETE SET NULL,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP,
    event_type TEXT NOT NULL,
    agent TEXT,
    data TEXT, -- JSON payload
    checksum TEXT NOT NULL, -- SHA256 of data for tamper detection
    previous_checksum TEXT -- Chain for integrity verification
);

-- MCP Agent Mail messages (mirror for completeness)
CREATE TABLE IF NOT EXISTS agent_messages (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    debate_id TEXT NOT NULL REFERENCES debates(id) ON DELETE CASCADE,
    message_id TEXT UNIQUE,
    thread_id TEXT NOT NULL,
    from_agent TEXT NOT NULL,
    to_agent TEXT,
    subject TEXT NOT NULL,
    body TEXT NOT NULL,
    timestamp DATETIME DEFAULT CURRENT_TIMESTAMP
);

-- ============================================
-- INDEXES
-- ============================================

CREATE INDEX IF NOT EXISTS idx_debates_status ON debates(status);
CREATE INDEX IF NOT EXISTS idx_debates_created ON debates(created_at);
CREATE INDEX IF NOT EXISTS idx_rounds_debate ON debate_rounds(debate_id);
CREATE INDEX IF NOT EXISTS idx_rounds_type ON debate_rounds(round_type);
CREATE INDEX IF NOT EXISTS idx_research_debate ON research_queries(debate_id);
CREATE INDEX IF NOT EXISTS idx_research_agent ON research_queries(agent);
CREATE INDEX IF NOT EXISTS idx_sources_query ON research_sources(query_id);
CREATE INDEX IF NOT EXISTS idx_scores_debate ON judge_scores(debate_id);
CREATE INDEX IF NOT EXISTS idx_audit_debate ON audit_log(debate_id);
CREATE INDEX IF NOT EXISTS idx_audit_timestamp ON audit_log(timestamp);
CREATE INDEX IF NOT EXISTS idx_messages_debate ON agent_messages(debate_id);
CREATE INDEX IF NOT EXISTS idx_messages_thread ON agent_messages(thread_id);

-- ============================================
-- TRIGGERS FOR AUDIT LOGGING
-- ============================================

-- Auto-log debate status changes
CREATE TRIGGER IF NOT EXISTS audit_debate_status_change
AFTER UPDATE OF status ON debates
BEGIN
    INSERT INTO audit_log (debate_id, event_type, agent, data, checksum)
    VALUES (
        NEW.id,
        'status_change',
        NEW.moderator_agent,
        json_object('old_status', OLD.status, 'new_status', NEW.status),
        hex(randomblob(32))
    );
END;

-- Auto-log new rounds
CREATE TRIGGER IF NOT EXISTS audit_new_round
AFTER INSERT ON debate_rounds
BEGIN
    INSERT INTO audit_log (debate_id, event_type, agent, data, checksum)
    VALUES (
        NEW.debate_id,
        'round_added',
        NEW.speaker,
        json_object('round_type', NEW.round_type, 'word_count', NEW.word_count),
        hex(randomblob(32))
    );
END;

-- Auto-log judge scores
CREATE TRIGGER IF NOT EXISTS audit_judge_score
AFTER INSERT ON judge_scores
BEGIN
    INSERT INTO audit_log (debate_id, event_type, agent, data, checksum)
    VALUES (
        NEW.debate_id,
        'score_submitted',
        NEW.judge,
        json_object('winner_vote', NEW.winner_vote, 'confidence', NEW.confidence_level),
        hex(randomblob(32))
    );
END;

-- Auto-calculate word count on round insert
CREATE TRIGGER IF NOT EXISTS calc_word_count
AFTER INSERT ON debate_rounds
WHEN NEW.word_count IS NULL
BEGIN
    UPDATE debate_rounds
    SET word_count = (
        SELECT length(NEW.content_md) - length(replace(NEW.content_md, ' ', '')) + 1
    )
    WHERE id = NEW.id;
END;

-- ============================================
-- VIEWS FOR ANALYSIS
-- ============================================

-- Debate summary view
CREATE VIEW IF NOT EXISTS debate_summary AS
SELECT
    d.id,
    d.topic,
    d.motion,
    d.status,
    d.winner,
    d.created_at,
    d.completed_at,
    d.total_duration_seconds,
    v.pro_avg_score,
    v.con_avg_score,
    v.vote_split,
    v.unanimous,
    (SELECT COUNT(*) FROM debate_rounds WHERE debate_id = d.id) as total_rounds,
    (SELECT COUNT(*) FROM research_queries WHERE debate_id = d.id) as total_searches,
    (SELECT COUNT(*) FROM research_sources rs
     JOIN research_queries rq ON rs.query_id = rq.id
     WHERE rq.debate_id = d.id) as total_sources
FROM debates d
LEFT JOIN verdicts v ON d.id = v.debate_id;

-- Research analysis view
CREATE VIEW IF NOT EXISTS research_analysis AS
SELECT
    rq.debate_id,
    rq.agent,
    rq.phase,
    COUNT(DISTINCT rq.id) as query_count,
    COUNT(DISTINCT rs.id) as source_count,
    AVG(rs.reliability_score) as avg_reliability,
    GROUP_CONCAT(DISTINCT rs.domain) as domains_used
FROM research_queries rq
LEFT JOIN research_sources rs ON rq.id = rs.query_id
GROUP BY rq.debate_id, rq.agent, rq.phase;

-- Judge agreement analysis
CREATE VIEW IF NOT EXISTS judge_agreement AS
SELECT
    debate_id,
    COUNT(*) as judge_count,
    SUM(CASE WHEN winner_vote = 'pro' THEN 1 ELSE 0 END) as pro_votes,
    SUM(CASE WHEN winner_vote = 'con' THEN 1 ELSE 0 END) as con_votes,
    SUM(CASE WHEN winner_vote = 'draw' THEN 1 ELSE 0 END) as draw_votes,
    AVG(confidence_level) as avg_confidence
FROM judge_scores
GROUP BY debate_id;
