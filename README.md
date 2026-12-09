# Claude Code token status line

A status line for [Claude Code](https://code.claude.com) that shows, along the bottom of the terminal:

```
Opus 5.5  in:1,234,567 out:8,901 total:1,243,468  [####----------------] 21.3%
```

- **Model**: the model the session is using
- **in / out / total**: tokens sent to and received from the model this session
- **Bar and %**: how full the context window is; when it gets close to full, Claude Code compacts (summarises) the conversation

## Install

You need macOS or Linux (on Windows, use WSL), plus `jq` (`brew install jq` on a Mac).

```sh
git clone https://github.com/DaithiMartin/claude-statusline.git
bash claude-statusline/install.sh
```

Then restart Claude Code.

The installer copies `statusline-tokens.sh` into `~/.claude/` and adds a `statusLine` entry to your personal `~/.claude/settings.json`, keeping everything else in that file. It saves the old settings as `~/.claude/settings.json.bak-statusline`. If you already have a status line, it stops without changing anything. Run `bash install.sh --force` to replace yours.

Nothing goes into any project repo. The status line is yours alone and works in every project.

## Update

```sh
cd claude-statusline && git pull && bash install.sh
```

## Uninstall

```sh
bash claude-statusline/uninstall.sh
```

## Do it by hand instead

Copy `statusline-tokens.sh` to `~/.claude/` and add this to `~/.claude/settings.json`:

```json
"statusLine": {
  "type": "command",
  "command": "bash ~/.claude/statusline-tokens.sh"
}
```

## Customise

Edit `~/.claude/statusline-tokens.sh`. Claude Code passes the script a JSON description of the session on every refresh, and whatever the script prints becomes the status line. To see the fields you can use, check the [status line docs](https://code.claude.com/docs/en/statusline), or type `/statusline` in Claude Code and describe what you want.
