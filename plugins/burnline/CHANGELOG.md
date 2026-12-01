# Changelog

## 0.2.0 — 2026-12-01

Rename the installed script to burnline.sh.

- The renderer is now `scripts/burnline.sh` and installs to
  `~/.claude/burnline/burnline.sh` instead of `statusline.sh`
- /burnline:status now says whether burnline is active

## 0.1.2 — 2026-12-01

- Ship the 0.1.1 command fix as an update: the 0.1.1 release still reported
  version 0.1.0, so existing installs did not pick it up

## 0.1.1 — 2026-12-01

- Fix /burnline:install, /burnline:status and /burnline:uninstall failing with
  "This command requires approval": the commands now allow their setup script
  to run without a permission prompt

## 0.1.0 — 2026-12-01

Initial release.

- Status line with the current model name
- Context window usage bar with percent and tokens used / window size
- Session cost in USD
- 5-hour and weekly rate-limit bars with time until reset
- Bars turn yellow at 50% and red at 80%
- /burnline:install, /burnline:uninstall, /burnline:status commands
- Settings are backed up before replacing an existing status line
- Installed script is refreshed automatically after plugin updates
- BURNLINE_DEBUG=1 saves the last status line payload for debugging
