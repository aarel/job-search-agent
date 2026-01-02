#!/bin/bash
# Watch sources/ for new alert files using polling (WSL-compatible)
# Runs full pipeline: job-alert-formatter → job-feed-digest → job-fit-filter
#
# Usage: ./watch-alerts.sh [interval]
#   interval: seconds between checks (default: 30)
#
# Manual alternative: tell Claude "clean and eval latest"

SOURCES_DIR="/mnt/c/Users/aarel/Documents/coding/job-search-agent/sources/alerts"
PROJECT_DIR="/mnt/c/Users/aarel/Documents/coding/job-search-agent"
STATE_FILE="$PROJECT_DIR/.claude/processed-alerts.log"
POLL_INTERVAL="${1:-30}"

# Ensure state file exists
touch "$STATE_FILE"

echo "============================================"
echo "Job Alert Watcher (Polling Mode)"
echo "============================================"
echo "Watching: $SOURCES_DIR"
echo "Interval: ${POLL_INTERVAL}s"
echo "Pipeline: formatter → digest → fit-filter"
echo ""
echo "Manual trigger: tell Claude 'clean and eval latest'"
echo "Press Ctrl+C to stop"
echo "============================================"
echo ""

is_processed() {
    local file="$1"
    grep -qF "$file" "$STATE_FILE" 2>/dev/null
}

mark_processed() {
    local file="$1"
    echo "$file" >> "$STATE_FILE"
}

is_raw_alert() {
    local file="$1"

    # Skip directories
    [[ -d "$file" ]] && return 1

    # Skip already-formatted files (YYYY-MM-DD__ prefix)
    [[ "$(basename "$file")" =~ ^[0-9]{4}-[0-9]{2}-[0-9]{2}__ ]] && return 1

    # Skip jobfit output files
    [[ "$file" =~ __jobfit\.txt$ ]] && return 1

    # Skip analysis output files
    [[ "$file" =~ __analysis\.txt$ ]] && return 1

    # Skip temp/swap files
    [[ "$file" =~ \.(swp|tmp|bak)$ ]] && return 1
    [[ "$(basename "$file")" =~ ^\..*$ ]] && return 1

    # Accept: .txt files OR extensionless files (raw pastes)
    # Check if it has content (not empty)
    [[ -s "$file" ]] && return 0

    return 1
}

process_alert() {
    local file="$1"
    local relpath="${file#$SOURCES_DIR/}"

    echo ""
    echo "========================================"
    echo "NEW ALERT: $relpath"
    echo "Time: $(date '+%Y-%m-%d %H:%M:%S')"
    echo "========================================"
    echo ""

    cd "$PROJECT_DIR"

    # Run Claude with the full pipeline
    claude --print "Run full pipeline on $file:
1. job-alert-formatter: format the raw alert into dated postcard file, then delete the raw file
2. job-feed-digest: create digest summary with priority shortlist
3. job-fit-filter: evaluate priority jobs

After completion, summarize: how many jobs found, how many in priority shortlist, verdicts for priority jobs."

    mark_processed "$file"

    echo ""
    echo "Done: $relpath"
    echo "Watching for more... (checking every ${POLL_INTERVAL}s)"
}

# Main polling loop
while true; do
    # Find all potential raw alert files
    while IFS= read -r -d '' file; do
        if is_raw_alert "$file" && ! is_processed "$file"; then
            process_alert "$file"
        fi
    done < <(find "$SOURCES_DIR" -type f -print0 2>/dev/null)

    sleep "$POLL_INTERVAL"
done
