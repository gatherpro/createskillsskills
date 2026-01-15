#!/bin/bash
# init-skill.sh - Initialize a new skill directory structure
# Usage: init-skill.sh <skill-name> <type>
# Types: simple, scripted, multi-agent

SKILL_NAME="$1"
SKILL_TYPE="${2:-simple}"
SKILLS_DIR="$HOME/.claude/skills"

if [ -z "$SKILL_NAME" ]; then
    echo "ERROR: Skill name is required"
    echo "Usage: $0 <skill-name> [type]"
    exit 1
fi

# Validate skill name (alphanumeric and hyphens only)
if [[ ! "$SKILL_NAME" =~ ^[a-z0-9-]+$ ]]; then
    echo "ERROR: Skill name must contain only lowercase letters, numbers, and hyphens"
    exit 1
fi

SKILL_PATH="$SKILLS_DIR/$SKILL_NAME"

# Check if skill already exists
if [ -d "$SKILL_PATH" ]; then
    echo "ERROR: Skill '$SKILL_NAME' already exists at $SKILL_PATH"
    exit 1
fi

# Create directory structure
echo "[INFO] Creating skill: $SKILL_NAME (type: $SKILL_TYPE)"
mkdir -p "$SKILL_PATH"

case "$SKILL_TYPE" in
    simple)
        # Just the base directory, SKILL.md will be created by Claude
        echo "[INFO] Created simple skill structure"
        ;;
    scripted)
        mkdir -p "$SKILL_PATH/scripts"
        # Create a template main.sh
        cat > "$SKILL_PATH/scripts/main.sh" << 'SCRIPT'
#!/bin/bash
# Main script for this skill
# Add your logic here

echo "Skill executed with args: $@"
SCRIPT
        chmod +x "$SKILL_PATH/scripts/main.sh"
        echo "[INFO] Created scripted skill structure with scripts/main.sh"
        ;;
    multi-agent)
        mkdir -p "$SKILL_PATH/scripts"
        # Create a template manager.sh based on codex-manager.sh pattern
        cat > "$SKILL_PATH/scripts/manager.sh" << 'SCRIPT'
#!/bin/bash
# Multi-agent manager script
# Commands: setup, send, capture, wait, cleanup, status

COMMAND="$1"
PANE_ID=""
PANE_FILE="/tmp/skill-pane-$$.id"

check_tmux() {
    if [ -z "$TMUX" ]; then
        echo "[ERROR] Not running inside tmux"
        exit 1
    fi
}

case "$COMMAND" in
    setup)
        check_tmux
        # Split pane horizontally
        PANE_ID=$(tmux split-window -h -P -F "#{pane_id}")
        echo "$PANE_ID" > "$PANE_FILE"
        echo "PANE_CREATED:$PANE_ID"
        echo "[INFO] Created new pane: $PANE_ID"
        ;;
    send)
        shift
        PROMPT="$*"
        if [ -f "$PANE_FILE" ]; then
            PANE_ID=$(cat "$PANE_FILE")
            tmux send-keys -t "$PANE_ID" "$PROMPT" Enter
            echo "PROMPT_SENT:$PANE_ID"
            echo "[INFO] Sent prompt to pane: $PANE_ID"
        else
            echo "[ERROR] No pane found. Run 'setup' first."
            exit 1
        fi
        ;;
    capture)
        LINES="${2:-100}"
        if [ -f "$PANE_FILE" ]; then
            PANE_ID=$(cat "$PANE_FILE")
            tmux capture-pane -t "$PANE_ID" -p -S -"$LINES"
        else
            echo "[ERROR] No pane found."
            exit 1
        fi
        ;;
    wait)
        TIMEOUT="${2:-60}"
        echo "[INFO] Waiting ${TIMEOUT}s for response..."
        sleep "$TIMEOUT"
        echo "[INFO] Wait complete"
        ;;
    cleanup)
        if [ -f "$PANE_FILE" ]; then
            PANE_ID=$(cat "$PANE_FILE")
            tmux kill-pane -t "$PANE_ID" 2>/dev/null
            rm -f "$PANE_FILE"
            echo "PANE_CLOSED"
            echo "[INFO] Closed pane: $PANE_ID"
        fi
        ;;
    status)
        if [ -f "$PANE_FILE" ]; then
            PANE_ID=$(cat "$PANE_FILE")
            echo "PANE_ID: $PANE_ID"
            tmux list-panes -F "#{pane_id}: #{pane_width}x#{pane_height}"
        else
            echo "No active pane"
        fi
        ;;
    *)
        echo "Usage: $0 {setup|send|capture|wait|cleanup|status}"
        exit 1
        ;;
esac
SCRIPT
        chmod +x "$SKILL_PATH/scripts/manager.sh"
        echo "[INFO] Created multi-agent skill structure with scripts/manager.sh"
        ;;
    *)
        echo "ERROR: Unknown type '$SKILL_TYPE'. Use: simple, scripted, multi-agent"
        exit 1
        ;;
esac

echo "[SUCCESS] Skill directory created at: $SKILL_PATH"
echo "[NEXT] Create SKILL.md in this directory"
