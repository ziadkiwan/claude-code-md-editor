---
description: Configure the md-editor-prompt hook (editor binary + behavior mode)
argument-hint: <bin-path> | auto-open | request | off | status | clear
---

Configure the markdown editor prompt hook.

Arguments: $ARGUMENTS

Files:
- `~/.claude/md-editor-bin`  — editor binary path
- `~/.claude/md-editor-mode` — one of: `auto`, `ask`, `off` (default `ask` if file missing)

Parse the trimmed argument and act:

1. **Empty / `status`** → Read both files. Print, on separate lines:
   - `bin: <path or "not set">`
   - `mode: <auto|ask|off>` (show "ask (default)" if file missing)
   Stop.

2. **`off`** → Write `off` to `~/.claude/md-editor-mode`. Confirm: `MD editor: off (hook will skip .md writes)`. Stop.

3. **`auto-open` or `auto`** → Write `auto` to `~/.claude/md-editor-mode`. Confirm: `MD editor: auto-open (will open .md files silently in <bin>)`. If no bin is set, also remind: `Set a binary first: /md-editor <full-path>`. Stop.

4. **`request` or `ask`** → Write `ask` to `~/.claude/md-editor-mode`. Confirm: `MD editor: ask (will prompt before opening)`. Stop.

5. **`clear` or `unset`** → Delete both `~/.claude/md-editor-bin` and `~/.claude/md-editor-mode`. Confirm: `MD editor cleared (bin + mode reset)`. Stop.

6. **Anything else** → treat as a binary path:
   - Run `test -x <path>` via Bash. If it fails, warn (path missing or not executable) and ask the user whether to save anyway before proceeding.
   - Write the path (no trailing newline) to `~/.claude/md-editor-bin` via Write tool.
   - Confirm: `MD editor bin set to: <path>`. Also print the current mode (read from `md-editor-mode`, default `ask`).

Be terse. No preamble. Use Bash tool for tests/reads, Write tool for file writes.
