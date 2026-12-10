# Claude Code hooks for anypush

Two notifications and one question, from [Claude Code hooks](https://code.claude.com/docs/en/hooks) to your phone.
No MCP needed: the hooks post to a plain channel address with `curl` and `jq`.

| Hook | What reaches the phone |
|---|---|
| `Notification` (`permission_prompt`, `idle_prompt`) | "Claude Code needs you", with its own words: a permission prompt is open, or a reply has waited 60 seconds |
| `Stop` | "Claude Code is done", with its last message (up to 1000 characters) |
| `PermissionRequest` (`Bash`, `Edit`, `Write`) | The command or file, as a question with **Allow** and **Deny**. Your tap answers the prompt; with no answer in 5 minutes the terminal asks as usual |

## Set up

1. In anypush, make a channel (tap New, choose Script or app) and copy its address. It is a secret: anyone who has
   it can send to your phone.
2. Copy [`anypush-approve.sh`](anypush-approve.sh) to `~/.claude/hooks/` and make it executable.
3. Merge [`settings.json`](settings.json) into `~/.claude/settings.json`, with your channel's address in
   `ANYPUSH_URL`. Leave out `PermissionRequest` if you only want the notifications.

The walkthrough, with what the phone shows and how it was tested:
[anypush.app/claude-code-notifications](https://anypush.app/claude-code-notifications). To let Claude Code decide
when to message or ask you, add the MCP server instead: see the [repository README](../../README.md).
