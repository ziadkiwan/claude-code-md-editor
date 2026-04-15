#!/usr/bin/env bash
# PostToolUse hook for .md writes. Behavior depends on mode in ~/.claude/md-editor-mode:
#   off    -> do nothing
#   auto   -> spawn the configured editor in the background, silent
#   ask    -> inject context asking Claude to prompt the user (default)
# Editor binary path is in ~/.claude/md-editor-bin (set via /md-editor <path>).

set -u

input=$(cat)
f=$(printf '%s' "$input" | jq -r '.tool_input.file_path // .tool_response.filePath // empty')

case "$f" in
  *.md|*.MD|*.markdown) ;;
  *) exit 0 ;;
esac

mode_file="$HOME/.claude/md-editor-mode"
bin_file="$HOME/.claude/md-editor-bin"

mode="ask"
[ -s "$mode_file" ] && mode=$(tr -d '\n\r ' < "$mode_file")

[ "$mode" = "off" ] && exit 0

bin=""
[ -s "$bin_file" ] && bin=$(tr -d '\n\r' < "$bin_file")

if [ -z "$bin" ]; then
  ctx="A markdown file was just written: $f. The user wants .md prompts but no editor is configured. Tell them once: run /md-editor <full-path-to-binary> to set one (e.g. /md-editor /usr/bin/typora)."
  jq -nc --arg ctx "$ctx" '{hookSpecificOutput:{hookEventName:"PostToolUse",additionalContext:$ctx}}'
  exit 0
fi

case "$mode" in
  auto)
    nohup "$bin" "$f" >/dev/null 2>&1 &
    disown 2>/dev/null || true
    exit 0
    ;;
  ask|*)
    ctx="A markdown file was just written: $f. Ask the user (in chat) if they want to open it in their configured editor: $bin. If they say yes, run via Bash in the background: $bin \"$f\". If they say no, do nothing."
    jq -nc --arg ctx "$ctx" '{hookSpecificOutput:{hookEventName:"PostToolUse",additionalContext:$ctx}}'
    ;;
esac
