# anypush for AI agents

Let an AI agent or a script ask a person on their phone and wait for the answer, or send them a notification,
with [anypush](https://anypush.app), an app for Android and iPhone.

<p>
  <img src="docs/img/agent-ask.png" width="260" alt="Claude Code asks in anypush: Deploy v2.3 to production? 214 tests passed, 3 files changed in checkout. Answer by 6:48 PM, with Deploy and Hold buttons">
  <img src="docs/img/agents.png" width="260" alt="The Agents tab in anypush: Claude Code, Codex, Gemini CLI, Cursor and release-bot, each with what it may send and when it was last used, and Connect">
</p>

This repository holds the setup for anypush's hosted MCP server and an Agent Skill for agents that run shell
commands. There is nothing to install or run: the server is `https://anypush.app/mcp`.

## The MCP server

- **Address:** `https://anypush.app/mcp`, Streamable HTTP. In the MCP Registry as `app.anypush/anypush`.
- **Sign-in:** OAuth. Clients that register themselves need no client id. When the client opens the sign-in page,
  it shows a short code: open anypush on your phone, tap **Connect an agent**, type the code and approve. No password
  or email passes through the agent, and the agent never sees a channel's address.
- **Each agent gets a channel of its own** in the app, named after it. There you can see what it sent, set its
  highest priority, its daily limit and whether quiet hours hold its messages, or disconnect it. A disconnected
  agent loses access at once.

Most clients take a server entry like the one in [`mcp.json`](mcp.json):

```json
{
  "mcpServers": {
    "anypush": { "type": "http", "url": "https://anypush.app/mcp" }
  }
}
```

A client with a command line usually has an "add a remote HTTP server" command: give it the name `anypush` and the
address above.

### Tools

| Tool | What it does | Arguments |
|---|---|---|
| `notify` | Sends a notification. | `message` (required), `title`, `priority` (`low`, `normal`, `high`), `link` (https), `image`, `ring`, `idempotency_key` |
| `ask` | Asks a question with 2 to 8 answers to tap, a typed reply, or both, and waits up to `wait_seconds` (at most 50) for the answer. | `question` (required), `title`, `choices`, `reply`, `default`, `expires` (such as `30m`, `2h`; 24 hours unless set, at most 7 days), `sensitive`, `wait_seconds`, `image`, `ring`, `idempotency_key` |
| `get_answer` | Reads a question's answer, waiting up to `wait_seconds` (at most 50). | `id` (from `ask`), `wait_seconds` |
| `cancel_ask` | Takes back a question nobody needs answered any more. | `id` |
| `upload_image` | Gets a place for a picture that has no https address: send the file (PNG, JPEG or WebP, at most 5 MB) with an HTTP `PUT` to the `upload_url` within 15 minutes, then pass the `image` value it returned to one `notify` or `ask` within an hour. | none |

A question stays open until it expires, also after `wait_seconds` runs out, and `get_answer` reads the answer when
it comes. A `default` is the answer only when the question expires and nobody has answered it. Treat "no answer"
as no.

`image` is an https address of a picture (PNG, JPEG or WebP, at most 5 MB) or the value `upload_image` returned; the
phone shows it with the message. `ring` makes the phone ring, for what cannot wait: it works only when the person
lets this agent send high priority, at most 3 times an hour, and otherwise the message arrives without ringing and
the result has `ring_lowered`. A `priority` above what the person allows the agent is lowered the same way
(`priority_lowered`). An `idempotency_key` (the same for a retry) makes a repeated call within 24 hours send once.

An agent that signs in with the `notify` scope alone gets `notify` alone.

## Without MCP: one HTTP request

A channel's address takes the same questions over plain HTTP. Make a channel in the app and copy its address. The
address is a secret: anyone who has it can send to the phone, so keep it in an environment variable, never in code.

```sh
curl -H "Actions: Deploy, Hold" \
     -H "Default: Hold" \
     -H "Wait: 10m" \
     -d "Deploy build 412 to production?" \
     https://anypush.app/h/YOUR_CHANNEL_TOKEN
```

The request waits until the person answers (here at most 10 minutes; `Wait` goes up to 15) and returns:

```json
{"answer":"Deploy","ask":{"choices":["Deploy","Hold"],"reply":false,"default":"Hold","sensitive":false,"status":"answered","answer":"Deploy","answered_via":"app"},"duplicate":false,"id":2143,"timed_out":false}
```

(Shortened: the full answer also has `expires_at`, `answered_at` and `status_url`.) The other headers: `Reply: yes`
for a typed answer, `Expires`, `Sensitive: yes`, `Callback` (an https address that gets the outcome in a signed
POST) and `Idempotency-Key` (a retry waits on the same question). Without `Wait` the answer is `202` with a
`status_url`, which takes `?wait=` up to 900 seconds. All of it, with live examples:
[anypush.app/ai-agent-approvals](https://anypush.app/ai-agent-approvals). As OpenAPI:
[anypush.app/h/openapi.json](https://anypush.app/h/openapi.json).

## Agent Skills

Copy a folder to wherever your agent reads skills from.

- [`skills/anypush`](skills/anypush/SKILL.md), with the MCP server: when to reach you (a long task ended, the agent
  is stuck) and when to ask first. To give an agent the same rules without a skill, paste the text from
  [anypush.app/ai-agent-approvals](https://anypush.app/ai-agent-approvals) into it.
- [`skills/anypush-ask`](skills/anypush-ask/SKILL.md), without MCP: an agent that runs shell commands asks before a
  step that cannot be undone, through a channel's address in the `ANYPUSH_CHANNEL` environment variable.

## Claude Code hooks

Claude Code also reaches the phone without MCP, through its hooks: a notification when it finishes or waits for
you, and a `PermissionRequest` hook that puts Allow and Deny for its permission prompts on your phone. The files
are in [`hooks/claude-code`](hooks/claude-code); the walkthrough, tested with Claude Code 2.1.341:
[anypush.app/claude-code-notifications](https://anypush.app/claude-code-notifications).

## On the phone

On Android, up to three answers are buttons on the notification (two beside Reply); with more, a tap opens the
question in the app. On an iPhone, a question whose answers are Yes and No or Approve and Deny shows them as buttons
when you press and hold the notification; any other question opens in the app. A question on a shared channel goes
to everyone on it, and the first answer counts.

Get anypush on [Google Play](https://play.google.com/store/apps/details?id=app.anypush&utm_source=github&utm_medium=readme&utm_campaign=anypush-mcp)
or the [App Store](https://apps.apple.com/app/id6843514777). Free to start, no ads. The Free plan holds one channel or
one connected agent, counted together; a second of either needs Plus (100 channels and 50 agents).

## Alerts from Prometheus Alertmanager and Grafana

[anypush-alertmanager](https://github.com/anypush/anypush-alertmanager) connects the same way (a code or a QR
code, approved in the app) and turns each firing alert group into a question: Ack makes a silence in
Alertmanager or Grafana, a typed reply goes to your agent.

## License

MIT
