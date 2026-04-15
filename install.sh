#!/bin/bash
set -e

SCRIPT_DIR="$(cd "$(dirname "$0")" && pwd)"
CLAUDE_DIR="$HOME/.claude"

echo "Installing claude-code-md-editor..."

mkdir -p "$CLAUDE_DIR/hooks"
cp "$SCRIPT_DIR/hooks/md-editor-prompt.sh" "$CLAUDE_DIR/hooks/md-editor-prompt.sh"
chmod +x "$CLAUDE_DIR/hooks/md-editor-prompt.sh"

mkdir -p "$CLAUDE_DIR/commands"
cp "$SCRIPT_DIR/commands/md-editor.md" "$CLAUDE_DIR/commands/md-editor.md"

SETTINGS="$CLAUDE_DIR/settings.json"

if [ ! -f "$SETTINGS" ]; then
    echo '{}' > "$SETTINGS"
fi

if jq -e '.hooks.PostToolUse[]? | select(.hooks[]?.command | contains("md-editor-prompt"))' "$SETTINGS" > /dev/null 2>&1; then
    echo "Hook already configured in settings.json, skipping."
else
    jq '.hooks.PostToolUse = (.hooks.PostToolUse // []) + [{
        "matcher": "Write|Edit",
        "hooks": [{
            "type": "command",
            "command": "bash ~/.claude/hooks/md-editor-prompt.sh",
            "timeout": 5,
            "statusMessage": "Checking for .md file..."
        }]
    }]' "$SETTINGS" > "$SETTINGS.tmp" && mv "$SETTINGS.tmp" "$SETTINGS"
    echo "Hook added to settings.json."
fi

echo ""
echo "claude-code-md-editor installed!"
echo ""
echo "Usage:"
echo "  /md-editor <full-path>   - set editor binary (e.g. /md-editor /usr/bin/typora)"
echo "  /md-editor auto-open     - open .md files silently on write"
echo "  /md-editor request       - ask in chat before opening (default)"
echo "  /md-editor off           - disable the hook"
echo "  /md-editor status        - show current bin + mode"
echo "  /md-editor clear         - reset bin and mode"
echo ""
echo "Restart Claude Code (or open /hooks once) to activate."
