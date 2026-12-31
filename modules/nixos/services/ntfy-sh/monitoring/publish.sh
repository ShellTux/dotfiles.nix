# shellcheck shell=bash
: "${NTFY_URL:?}"
: "${NTFY_TOPIC:?}"
: "${NTFY_TOKEN_FILE:?}"
: "${NTFY_TITLE:=}"
: "${NTFY_PRIORITY:=3}"
: "${NTFY_TAGS:=}"

token="$(<"$NTFY_TOKEN_FILE")"

curl \
  --fail \
  --silent \
  --show-error \
  --config <(printf 'header = "Authorization: Bearer %s"\n' "$token") \
  --header "Title: ${NTFY_TITLE}" \
  --header "Priority: ${NTFY_PRIORITY}" \
  --header "Tags: ${NTFY_TAGS}" \
  --data-binary @- \
  "${NTFY_URL%/}/${NTFY_TOPIC}"
