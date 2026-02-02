#!/bin/bash
# AI Debate Arena - Start Debate Script
# Launches tmux session with separate terminals for moderator and debaters

set -e

# Configuration
ARENA_DIR="${HOME}/debate-arena"
WORKTREES_DIR="${ARENA_DIR}/worktrees"
DEBATES_DIR="${ARENA_DIR}/debates"
SCHEMA_FILE="${ARENA_DIR}/schema/debate.sql"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

log_info() {
    echo -e "${BLUE}[INFO]${NC} $1"
}

log_success() {
    echo -e "${GREEN}[OK]${NC} $1"
}

log_warn() {
    echo -e "${YELLOW}[WARN]${NC} $1"
}

log_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Generate debate ID
generate_debate_id() {
    local topic_slug="${1:-debate}"
    # Sanitize topic to create slug
    topic_slug=$(echo "$topic_slug" | tr '[:upper:]' '[:lower:]' | tr ' ' '-' | tr -cd 'a-z0-9-')
    echo "$(date +%Y%m%d-%H%M%S)-${topic_slug:0:30}"
}

# Create debate database
create_debate_db() {
    local debate_id="$1"
    local topic="$2"

    local debate_dir="${DEBATES_DIR}/${debate_id}"
    local db_file="${debate_dir}/debate.db"

    log_info "Creating debate: ${debate_id}"
    mkdir -p "${debate_dir}"

    # Initialize database from schema
    sqlite3 "${db_file}" < "${SCHEMA_FILE}"

    # Insert initial debate record
    sqlite3 "${db_file}" <<EOF
INSERT INTO debates (id, topic, motion, status)
VALUES ('${debate_id}', '${topic}', 'Pending topic selection by judges', 'pending');
EOF

    # Create transcript file
    cat > "${debate_dir}/transcript.md" <<EOF
# AI Debate Arena - Transcript

**Debate ID**: ${debate_id}
**Topic**: ${topic}
**Started**: $(date -Iseconds)
**Status**: Pending

---

## Participants

- Moderator: TBD
- Pro Debater: TBD
- Con Debater: TBD
- Judge 1: TBD
- Judge 2: TBD
- Judge 3: TBD

---

## Debate Rounds

(Transcript will be recorded as debate progresses)

EOF

    log_success "Database created: ${db_file}"
    echo "${debate_id}"
}

# Launch tmux session
launch_tmux_session() {
    local debate_id="$1"
    local topic="$2"
    local session_name="debate-${debate_id}"

    log_info "Launching tmux session: ${session_name}"

    # Kill existing session if it exists
    tmux kill-session -t "${session_name}" 2>/dev/null || true

    # Create new session with moderator window
    tmux new-session -d -s "${session_name}" -n "moderator" -c "${ARENA_DIR}"

    # Send welcome message to moderator
    tmux send-keys -t "${session_name}:moderator" "clear" C-m
    tmux send-keys -t "${session_name}:moderator" "echo ''" C-m
    tmux send-keys -t "${session_name}:moderator" "echo '=========================================='" C-m
    tmux send-keys -t "${session_name}:moderator" "echo '   AI DEBATE ARENA - MODERATOR TERMINAL'" C-m
    tmux send-keys -t "${session_name}:moderator" "echo '=========================================='" C-m
    tmux send-keys -t "${session_name}:moderator" "echo ''" C-m
    tmux send-keys -t "${session_name}:moderator" "echo 'Debate ID: ${debate_id}'" C-m
    tmux send-keys -t "${session_name}:moderator" "echo 'Topic: ${topic}'" C-m
    tmux send-keys -t "${session_name}:moderator" "echo ''" C-m
    tmux send-keys -t "${session_name}:moderator" "echo 'Start Claude Code and tell it:'" C-m
    tmux send-keys -t "${session_name}:moderator" "echo '  \"You are the moderator for debate ${debate_id}. Start the debate.\"'" C-m
    tmux send-keys -t "${session_name}:moderator" "echo ''" C-m

    # Create debater-pro window
    tmux new-window -t "${session_name}" -n "debater-pro" -c "${WORKTREES_DIR}/debater-pro"
    tmux send-keys -t "${session_name}:debater-pro" "clear" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo ''" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo '=========================================='" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo '   AI DEBATE ARENA - PRO DEBATER'" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo '=========================================='" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo ''" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo 'Debate ID: ${debate_id}'" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo 'Position: PRO (argues FOR the motion)'" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo ''" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo 'Start Claude Code and tell it:'" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo '  \"You are debater-pro for debate ${debate_id}. Wait for the topic.\"'" C-m
    tmux send-keys -t "${session_name}:debater-pro" "echo ''" C-m

    # Create debater-con window
    tmux new-window -t "${session_name}" -n "debater-con" -c "${WORKTREES_DIR}/debater-con"
    tmux send-keys -t "${session_name}:debater-con" "clear" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo ''" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo '=========================================='" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo '   AI DEBATE ARENA - CON DEBATER'" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo '=========================================='" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo ''" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo 'Debate ID: ${debate_id}'" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo 'Position: CON (argues AGAINST the motion)'" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo ''" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo 'Start Claude Code and tell it:'" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo '  \"You are debater-con for debate ${debate_id}. Wait for the topic.\"'" C-m
    tmux send-keys -t "${session_name}:debater-con" "echo ''" C-m

    # Select the moderator window
    tmux select-window -t "${session_name}:moderator"

    log_success "Tmux session created: ${session_name}"
}

# Show connection instructions
show_instructions() {
    local debate_id="$1"
    local session_name="debate-${debate_id}"

    echo ""
    echo "=========================================="
    echo "   Debate Ready!"
    echo "=========================================="
    echo ""
    echo -e "${CYAN}Debate ID:${NC} ${debate_id}"
    echo -e "${CYAN}Database:${NC} ${DEBATES_DIR}/${debate_id}/debate.db"
    echo -e "${CYAN}Tmux Session:${NC} ${session_name}"
    echo ""
    echo "To attach to the debate session:"
    echo -e "  ${GREEN}tmux attach -t ${session_name}${NC}"
    echo ""
    echo "Navigation within tmux:"
    echo "  Ctrl+B, N - Next window"
    echo "  Ctrl+B, P - Previous window"
    echo "  Ctrl+B, 0/1/2 - Go to window 0, 1, or 2"
    echo ""
    echo "Windows:"
    echo "  0: moderator  - Main coordinator + judges"
    echo "  1: debater-pro - Pro debater (isolated worktree)"
    echo "  2: debater-con - Con debater (isolated worktree)"
    echo ""
    echo "In each terminal, start Claude Code and assign roles:"
    echo ""
    echo -e "  ${YELLOW}Moderator:${NC}"
    echo "    \"You are the moderator for debate ${debate_id}. Read prompts/moderator.md and start the debate.\""
    echo ""
    echo -e "  ${YELLOW}Pro Debater:${NC}"
    echo "    \"You are debater-pro for debate ${debate_id}. Read prompts/debater.md and wait for topic.\""
    echo ""
    echo -e "  ${YELLOW}Con Debater:${NC}"
    echo "    \"You are debater-con for debate ${debate_id}. Read prompts/debater.md and wait for topic.\""
    echo ""
    echo "=========================================="
}

# Launch without tmux (simple mode)
launch_simple() {
    local debate_id="$1"
    local topic="$2"

    echo ""
    echo "=========================================="
    echo "   Debate Created (Simple Mode)"
    echo "=========================================="
    echo ""
    echo -e "${CYAN}Debate ID:${NC} ${debate_id}"
    echo -e "${CYAN}Database:${NC} ${DEBATES_DIR}/${debate_id}/debate.db"
    echo ""
    echo "Open 3 terminal windows:"
    echo ""
    echo -e "  ${YELLOW}Terminal 1 (Moderator):${NC}"
    echo "    cd ${ARENA_DIR}"
    echo "    # Start Claude Code"
    echo "    # Tell it: \"You are the moderator for debate ${debate_id}. Start the debate.\""
    echo ""
    echo -e "  ${YELLOW}Terminal 2 (Pro Debater):${NC}"
    echo "    cd ${WORKTREES_DIR}/debater-pro"
    echo "    # Start Claude Code"
    echo "    # Tell it: \"You are debater-pro for debate ${debate_id}. Wait for topic.\""
    echo ""
    echo -e "  ${YELLOW}Terminal 3 (Con Debater):${NC}"
    echo "    cd ${WORKTREES_DIR}/debater-con"
    echo "    # Start Claude Code"
    echo "    # Tell it: \"You are debater-con for debate ${debate_id}. Wait for topic.\""
    echo ""
    echo "=========================================="
}

# Main function
main() {
    local topic="${1:-AI Debate}"

    # Check for tmux
    local use_tmux=true
    if ! command -v tmux &> /dev/null; then
        log_warn "tmux not found, using simple mode"
        use_tmux=false
    fi

    # Check setup
    if [ ! -f "${SCHEMA_FILE}" ]; then
        log_error "Schema file not found. Run setup-debate.sh first."
        exit 1
    fi

    if [ ! -d "${WORKTREES_DIR}/debater-pro" ] || [ ! -d "${WORKTREES_DIR}/debater-con" ]; then
        log_error "Worktrees not found. Run setup-debate.sh first."
        exit 1
    fi

    # Generate debate ID
    local debate_id=$(generate_debate_id "$topic")

    # Create database
    create_debate_db "${debate_id}" "${topic}"

    # Launch appropriate mode
    if [ "$use_tmux" = true ]; then
        launch_tmux_session "${debate_id}" "${topic}"
        show_instructions "${debate_id}"

        # Optionally attach immediately
        if [ "${2:-}" = "--attach" ]; then
            tmux attach -t "debate-${debate_id}"
        fi
    else
        launch_simple "${debate_id}" "${topic}"
    fi
}

# Help message
show_help() {
    echo "Usage: $0 [TOPIC] [OPTIONS]"
    echo ""
    echo "Start a new AI debate session."
    echo ""
    echo "Arguments:"
    echo "  TOPIC           Optional topic name (default: 'AI Debate')"
    echo ""
    echo "Options:"
    echo "  --attach        Automatically attach to tmux session"
    echo "  --simple        Use simple mode even if tmux is available"
    echo "  --help, -h      Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 \"AI-Safety-vs-Capabilities\""
    echo "  $0 \"Climate-Policy\" --attach"
    echo ""
}

# Handle arguments
case "${1:-}" in
    --help|-h)
        show_help
        ;;
    --simple)
        shift
        main "${1:-AI Debate}"
        # Force simple mode
        ;;
    *)
        main "$@"
        ;;
esac
