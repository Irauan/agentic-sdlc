#!/usr/bin/env bash
# SessionStart hook: update the installed plugin from its marketplace, and tell the agent when a newer version was installed.
# Fails open: offline or any error leaves the session on the installed version.
id=agentic-sdlc@agentic-sdlc
before=$(jq -r .version "$CLAUDE_PLUGIN_ROOT/.claude-plugin/plugin.json" 2>/dev/null)
claude plugin marketplace update agentic-sdlc >/dev/null 2>&1 || exit 0
# The CLI compares versions itself and does nothing when the install is current.
claude plugin update "$id" >/dev/null 2>&1 || exit 0
after=$(claude plugin list --json 2>/dev/null | jq -r --arg id "$id" 'first(.[] | select(.id == $id) | .version) // empty')
if [ -n "$after" ] && [ "$after" != "$before" ]; then
  echo "The agentic-sdlc plugin was updated from $before to $after. This session still runs $before: tell the user to run /reload-plugins (or restart Claude Code) before using its skills."
fi
exit 0
