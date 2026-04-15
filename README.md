# claude-code-md-editor

A Claude Code hook + slash command that opens Markdown files in your editor of choice whenever Claude writes one.

Useful for reviewing plans, specs, notes, and design docs in a real Markdown editor (Typora, Obsidian, Marktext, VS Code, etc.) as Claude produces them.

## How it works

A `PostToolUse` hook watches `Write` and `Edit` tool calls. When the target path ends in `.md` / `.MD` / `.markdown`, the hook consults a user-configured mode and either:

- **`auto`** — spawns your editor in the background, silently
- **`ask`** — injects context so Claude asks you in chat before opening (default)
- **`off`** — does nothing

The editor binary and mode are stored in:

- `~/.claude/md-editor-bin` — full path to the editor binary
- `~/.claude/md-editor-mode` — one of `auto`, `ask`, `off`

## Install

```bash
git clone https://github.com/ziadkiwan/claude-code-md-editor.git
cd claude-code-md-editor
bash install.sh
```

Requires `jq`.

Restart Claude Code (or open `/hooks` once) so the new hook is picked up.

## Usage

Inside Claude Code:

```
/md-editor /usr/bin/typora     # set editor binary
/md-editor auto-open           # open .md files silently on every write
/md-editor request             # prompt in chat before opening (default)
/md-editor off                 # disable the hook
/md-editor status              # show current bin + mode
/md-editor clear               # reset bin and mode
```

First-time setup:

```
/md-editor /usr/bin/typora
/md-editor auto-open
```

From that point on, any `.md` file Claude writes or edits opens in Typora automatically.

## Uninstall

Remove the hook entry from `~/.claude/settings.json` (any block whose command contains `md-editor-prompt`), then delete:

```bash
rm -f ~/.claude/hooks/md-editor-prompt.sh
rm -f ~/.claude/commands/md-editor.md
rm -f ~/.claude/md-editor-bin ~/.claude/md-editor-mode
```

## License

MIT
