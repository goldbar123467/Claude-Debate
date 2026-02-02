#!/bin/bash
# AI Debate Arena - Setup Script
# Creates git worktrees, initializes database, and prepares environment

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

# Check dependencies
check_dependencies() {
    log_info "Checking dependencies..."

    local missing=0

    if ! command -v git &> /dev/null; then
        log_error "git is not installed"
        missing=1
    fi

    if ! command -v sqlite3 &> /dev/null; then
        log_warn "sqlite3 is not installed - install it to use database features"
        log_warn "  Ubuntu/Debian: sudo apt-get install sqlite3"
        log_warn "  macOS: brew install sqlite3"
    fi

    if ! command -v tmux &> /dev/null; then
        log_warn "tmux is not installed (optional, for start-debate.sh)"
    fi

    if [ $missing -eq 1 ]; then
        exit 1
    fi

    log_success "All required dependencies found"
}

# Initialize git repository if needed
init_git_repo() {
    log_info "Checking git repository..."

    cd "${ARENA_DIR}"

    if [ -d ".git" ]; then
        log_success "Git repository already initialized"
        return
    fi

    log_info "Initializing git repository..."
    git init
    git add .
    git commit -m "Initial commit: Debate arena setup"
    log_success "Git repository initialized"
}

# Create directory structure
create_directories() {
    log_info "Creating directory structure..."

    mkdir -p "${WORKTREES_DIR}"
    mkdir -p "${DEBATES_DIR}"
    mkdir -p "${ARENA_DIR}/scripts"
    mkdir -p "${ARENA_DIR}/schema"
    mkdir -p "${ARENA_DIR}/rules"
    mkdir -p "${ARENA_DIR}/prompts"

    log_success "Directory structure created"
}

# Create git worktrees for debaters
create_worktrees() {
    log_info "Creating git worktrees for debaters..."

    cd "${ARENA_DIR}"

    # Create branch for pro debater if it doesn't exist
    if ! git show-ref --verify --quiet refs/heads/debater-pro; then
        git branch debater-pro
        log_info "Created branch: debater-pro"
    fi

    # Create branch for con debater if it doesn't exist
    if ! git show-ref --verify --quiet refs/heads/debater-con; then
        git branch debater-con
        log_info "Created branch: debater-con"
    fi

    # Create worktree for pro
    if [ ! -d "${WORKTREES_DIR}/debater-pro" ]; then
        git worktree add "${WORKTREES_DIR}/debater-pro" debater-pro
        log_success "Created worktree: debater-pro"
    else
        log_info "Worktree debater-pro already exists"
    fi

    # Create worktree for con
    if [ ! -d "${WORKTREES_DIR}/debater-con" ]; then
        git worktree add "${WORKTREES_DIR}/debater-con" debater-con
        log_success "Created worktree: debater-con"
    else
        log_info "Worktree debater-con already exists"
    fi

    log_success "Git worktrees ready"
}

# Create a new debate database
create_debate_db() {
    local debate_id="$1"

    if [ -z "$debate_id" ]; then
        # Generate debate ID from timestamp
        debate_id=$(date +%Y%m%d-%H%M%S)
    fi

    local debate_dir="${DEBATES_DIR}/${debate_id}"
    local db_file="${debate_dir}/debate.db"

    log_info "Creating debate directory: ${debate_id}"
    mkdir -p "${debate_dir}"

    if [ -f "$db_file" ]; then
        log_warn "Database already exists: ${db_file}"
        return
    fi

    log_info "Initializing database..."
    sqlite3 "${db_file}" < "${SCHEMA_FILE}"

    # Insert initial debate record
    sqlite3 "${db_file}" <<EOF
INSERT INTO debates (id, topic, motion, status)
VALUES ('${debate_id}', 'Pending topic selection', 'TBD', 'pending');
EOF

    log_success "Database created: ${db_file}"

    # Create empty transcript file
    touch "${debate_dir}/transcript.md"

    echo "${debate_id}"
}

# Verify setup
verify_setup() {
    log_info "Verifying setup..."

    local errors=0

    # Check schema file
    if [ ! -f "${SCHEMA_FILE}" ]; then
        log_error "Schema file not found: ${SCHEMA_FILE}"
        errors=1
    fi

    # Check prompts
    for prompt in moderator debater judge; do
        if [ ! -f "${ARENA_DIR}/prompts/${prompt}.md" ]; then
            log_warn "Prompt file missing: ${prompt}.md"
        fi
    done

    # Check rules
    for rule in scoring-rubric debate-rules agent-protocols; do
        if [ ! -f "${ARENA_DIR}/rules/${rule}.md" ]; then
            log_warn "Rule file missing: ${rule}.md"
        fi
    done

    # Check worktrees
    if [ ! -d "${WORKTREES_DIR}/debater-pro" ]; then
        log_error "Pro worktree not found"
        errors=1
    fi

    if [ ! -d "${WORKTREES_DIR}/debater-con" ]; then
        log_error "Con worktree not found"
        errors=1
    fi

    if [ $errors -eq 0 ]; then
        log_success "Setup verification complete"
    else
        log_error "Setup verification failed"
        exit 1
    fi
}

# Main setup function
main() {
    echo ""
    echo "=========================================="
    echo "   AI Debate Arena - Setup Script"
    echo "=========================================="
    echo ""

    check_dependencies
    create_directories
    init_git_repo
    create_worktrees
    verify_setup

    echo ""
    echo "=========================================="
    echo "   Setup Complete!"
    echo "=========================================="
    echo ""
    echo "To create a new debate database:"
    echo "  ${ARENA_DIR}/scripts/setup-debate.sh --new-debate [optional-id]"
    echo ""
    echo "To start a debate:"
    echo "  ${ARENA_DIR}/scripts/start-debate.sh \"Topic-Name\""
    echo ""
}

# Handle arguments
case "${1:-}" in
    --new-debate)
        debate_id=$(create_debate_db "${2:-}")
        echo ""
        echo "New debate created: ${debate_id}"
        echo "Database: ${DEBATES_DIR}/${debate_id}/debate.db"
        ;;
    --verify)
        verify_setup
        ;;
    --help|-h)
        echo "Usage: $0 [OPTIONS]"
        echo ""
        echo "Options:"
        echo "  --new-debate [id]  Create a new debate database"
        echo "  --verify           Verify setup is complete"
        echo "  --help, -h         Show this help message"
        echo ""
        echo "Without options, runs full setup."
        ;;
    *)
        main
        ;;
esac
