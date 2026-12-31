# shellcheck shell=bash
: "${NTFY_PUBLISH:?}"
: "${NTFY_JOURNAL_GREP:?}"

journalctl \
  --follow \
  --no-pager \
  --lines=0 \
  --output=json \
  --grep="$NTFY_JOURNAL_GREP" \
  SYSLOG_IDENTIFIER=sshd + SYSLOG_IDENTIFIER=sshd-session |
  jq --unbuffered --raw-output '
    __JQ_FILTER__
  ' |
  while IFS= read -r line
  do
    if [ -z "$line" ]
    then
        printf '\033[33m[ WARN ]\033[0m empty line\n' >&2
    elif ! printf '%s\n' "$line" | "${NTFY_PUBLISH}"
    then
        printf '\033[31m[ FAIL ]\033[0m Failed to publish SSH login attempt: %s\n' "$line" >&2
    else
        printf '\033[32m[  OK  ]\033[0m Published successfully to %s\n' "$NTFY_TOPIC"
    fi
  done
