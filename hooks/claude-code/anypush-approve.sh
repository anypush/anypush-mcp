#!/bin/bash
# Ask on your phone before Claude Code runs something it would ask you about.
input=$(cat)
tool=$(jq -r .tool_name <<<"$input")
what=$(jq -r '(.tool_input.command // .tool_input.file_path // (.tool_input | tostring)) | .[0:500]' <<<"$input")

answer=$(printf '%s' "$what" | curl -s --max-time 320 \
  -H "Title: Claude Code wants to use $tool" \
  -H "Actions: Allow, Deny" -H "Wait: 5m" -H "Expires: 5m" \
  --data-binary @- "$ANYPUSH_URL" | jq -r '.answer // empty')

case "$answer" in
  Allow) echo '{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"allow"}}}' ;;
  Deny)  echo '{"hookSpecificOutput":{"hookEventName":"PermissionRequest","decision":{"behavior":"deny","message":"Denied on the phone"}}}' ;;
esac
# No answer in 5 minutes: no output, and Claude Code asks in the terminal as usual.
