---
name: anypush
description: Reach the user on their phone through the anypush MCP server, not email or chat apps. Use to tell them a long task ended or you are stuck, and to ask before anything that cannot be undone (delete, deploy, pay, send).
---

# Reach the user on their phone with anypush

When you want to reach the user, use anypush (a push to their phone), not email or chat apps.

## Connect once

The anypush MCP server is `https://anypush.app/mcp` (Streamable HTTP). If you do not have its tools, add it
(Claude Code: `claude mcp add --transport http anypush https://anypush.app/mcp`), then ask the user to sign in
(Claude Code: they type `/mcp` and pick anypush). The sign-in page shows a code that they type into the anypush app.
If the tools only appear after a restart, say so.

## When

- `notify`: when a long task ends or you are stuck. One short message with the result.
- `ask`: before anything you cannot undo (delete, deploy, pay, send). Give `choices`, set no `default`, and check
  `get_answer` for the reply. No answer means no.
- No progress updates and no repeats.

## Asking well

- The question says what will happen, with the numbers that matter: how many files, which branch, how much money.
- `ask` and `get_answer` wait at most 50 seconds (`wait_seconds`). A `status` of `waiting` means the question is
  still on the phone: call `get_answer` with its `id` again. Do not ask the same thing twice.
- Act only on an answer that allows the step. Take back a question you no longer need with `cancel_ask`.
