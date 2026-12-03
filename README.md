# claude-statusline

A two-row statusline for Claude Code: model and reasoning effort, context usage, working
directory with git status, and Claude Code version with an update indicator.

```
┌──────────────────────────────────────────────────────────────────────────────────────────────────┐
│ MODEL    Opus 5.5 · high                                CONTEXT  49.2k / 1.0M (4.9%)             │
│ PATH     ~/Development/claude-statusline  main (?2)     VERSION  2.1.183 ↑2.1.336                │
└──────────────────────────────────────────────────────────────────────────────────────────────────┘
```

- **Effort** comes from the session payload (`.effort.level`, so `/effort` shows up at once),
  falling back to `effortLevel` in `~/.claude/settings.json`. Colored by tier: off dim, low
  white, medium green, high yellow, xhigh orange, max red.
- **Git** shows the branch and counts of untracked (`?`), staged (`+`) and modified (`~`)
  files, cached per directory for 5 seconds in `/tmp/claude-statusline-git-<hash>.cache`.
- **Update indicator** (`↑<version>`, yellow) appears when
  `https://downloads.claude.ai/claude-code-releases/latest` is newer than the running version.
  It's fetched in the background and cached for an hour in `/tmp/claude-statusline-ccver-cache`,
  so it never blocks a render.

## Requirements

macOS (the scripts use BSD `stat -f`), `bash`, `jq`, `bc`, `git`, `curl`.

## Install

Point `statusLine` in `~/.claude/settings.json` at the wrapper:

```json
"statusLine": {
  "type": "command",
  "command": "/path/to/claude-statusline/statusline-wrapped.sh",
  "refreshInterval": 1
}
```

## Files

- `statusline-with-usage.sh`: the HUD.
- `statusline-wrapped.sh`: entry point `settings.json` calls; `exec`s the HUD. Keep it at
  a stable path so the HUD can be swapped behind it.
- `statusline.sh`: single-line fallback (`MODEL · CONTEXT · effort`) for when the multi-line
  box truncates or jitters (Claude Code v2.1.112+ cli-truncate regression, issue #37522).

## Testing a render

```bash
rm -f /tmp/claude-statusline-git-*.cache
P='{"model":{"display_name":"Opus 5.5"},"version":"2.1.183","effort":{"level":"high"},"workspace":{"current_dir":"'$PWD'","project_dir":"'$PWD'"},"context_window":{"context_window_size":1000000,"current_usage":{"input_tokens":1200,"cache_creation_input_tokens":3000,"cache_read_input_tokens":45000,"output_tokens":800}}}'
echo "$P" | ./statusline-with-usage.sh
```

Run `git config core.hooksPath .githooks` once per clone to enable the gitleaks pre-commit
hook.

## License

MIT
