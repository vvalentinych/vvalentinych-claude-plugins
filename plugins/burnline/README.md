# burnline

A Claude Code plugin that shows a line at the bottom of the screen with:

- current model;
- context window usage bar (percent and tokens used / window size);
- session cost in USD;
- 5-hour and weekly rate-limit bars with time until reset.

```
Opus 5.5 │ Context Window █░░░░░░░░░ 6%   60k/1M │ $0.62 │ 5-Hour Limit ████░░░░ 45% (resets in 2h 16m) │ Weekly Limit █░░░░░░░ 10% (resets in 5d 18h)
```

Bars turn yellow at 50% and red at 80%.

## Requirements

- Claude Code 2.1.275 or later
- `bash`, `jq`

## Install

```
/plugin install burnline --marketplace vvalentinych/vvalentinych-claude-plugins
/burnline:install
```

Or add the marketplace first, then install from it:

```
/plugin marketplace add vvalentinych/vvalentinych-claude-plugins
/plugin install burnline@vvalentinych-claude-plugins
/burnline:install
```

burnline runs as Claude Code's `statusLine` command. Plugins cannot set
`statusLine` on their own, so `/burnline:install` does it: it copies the script
to `~/.claude/burnline/burnline.sh` (a path that stays the same across plugin
updates) and points `statusLine` in `~/.claude/settings.json` at it. If
`statusLine` was already set to something else, settings are backed up to
`~/.claude/settings.json.burnline.bak` first.

A `SessionStart` hook refreshes the copied script after plugin updates.

## Commands

| Command | What it does |
| --- | --- |
| `/burnline:install` | Enable burnline |
| `/burnline:uninstall` | Remove it from settings and delete the copied script |
| `/burnline:status` | Show whether it is active |

## Debugging

Set `BURNLINE_DEBUG=1` to save the last JSON payload Claude Code sends to
`$TMPDIR/burnline-last.json` (defaults to `/tmp`).

## Changelog

See [CHANGELOG.md](CHANGELOG.md).

## Layout

```
.claude-plugin/plugin.json   plugin manifest
commands/                    slash commands
hooks/hooks.json             SessionStart sync hook
scripts/burnline.sh          the burnline renderer
scripts/setup.sh             install / uninstall / sync / status
CHANGELOG.md                 release notes
```

## License

[MIT](../../LICENSE)
