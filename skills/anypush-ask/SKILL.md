---
name: anypush-ask
description: Ask the user on their phone before a step that cannot be undone (deleting data, deploying, paying, sending mail), and wait for the answer, through an anypush channel. Also sends them a notification when a long task ends. Use when ANYPUSH_CHANNEL is set.
---

# Ask on the phone with anypush

`ANYPUSH_CHANNEL` holds an anypush channel's address (`https://anypush.app/h/...`). It is a secret: never print it,
log it, or write it into a file, a commit or a message.

## Ask and wait

Before a step that cannot be undone, ask, and act only on the answer:

```sh
answer=$(curl -s -m 960 \
  -H "Actions: Yes, No" \
  -H "Default: No" \
  -H "Wait: 15m" \
  -H "Title: Before I go on" \
  --data-binary "Delete the 214 files in ./build-cache?" \
  "$ANYPUSH_CHANNEL" | jq -r .answer)
```

- Continue only when `answer` is exactly the choice that allows it. `No`, `null`, an empty string or a failed
  request all mean no.
- `Actions`: 2 to 8 answers, separated by commas, each up to 32 characters. Keep the one that allows the step first.
- `Default`: the answer when nobody answers in time. Make it the safe one.
- `Wait`: at most `15m`. The person may be away: say in your own output that you asked and what came back.
- The question says what will happen, with the numbers that matter (how many files, which branch, how much money).
  One question per step; do not ask again in a loop.
- For a typed answer, send `Reply: yes` instead of `Actions`, and read `.answer` the same way.

## Tell them when something ends

```sh
curl -s -m 30 -H "Title: Migration done" --data-binary "3 tables, 1.2 M rows, 4 min 12 s" "$ANYPUSH_CHANNEL" > /dev/null
```

Add `-H "Priority: high"` only for a failure that needs them now. A channel takes 60 messages a minute; one at the
end of a task is enough.

## When the request drops

Send the same question again with the same `Idempotency-Key` header (any string you choose for this question):
within 24 hours the retry waits on the same question instead of asking twice.
