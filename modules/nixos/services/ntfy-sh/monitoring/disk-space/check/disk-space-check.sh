# shellcheck shell=bash
if [ "$#" -ne 1 ]
then
  printf '\033[31m[ FAIL ]\033[0m Expected exactly one JSON argument\n' >&2
  exit 1
fi

config="$1"

if ! jq --exit-status '
  [.url, .topic, .title, .tokenFile, .priority, .tags, .mountPoints]
  | all(. != null)
' <<< "$config" > /dev/null
then
  printf '\033[31m[ FAIL ]\033[0m Invalid or incomplete JSON argument\n' >&2
  exit 1
fi

NTFY_URL="$(jq -r '.url' <<< "$config")"
NTFY_TOPIC="$(jq -r '.topic' <<< "$config")"
NTFY_TOKEN_FILE="$(jq -r '.tokenFile' <<< "$config")"
NTFY_TAGS="$(jq -r '.tags | join(",")' <<< "$config")"
export NTFY_URL NTFY_TOPIC NTFY_TOKEN_FILE NTFY_TAGS

title="$(jq -r '.title' <<< "$config")"
entries="$(
  jq -c '
    .priority as $fallback
    | .mountPoints
    | to_entries[]
    | {
        mount: .key,
        threshold: .value.freeThresholdPercentage,
        priority: (.value.priority // $fallback)
      }
  ' <<< "$config"
)"

failed=0

while IFS= read -r entry
do
  if [ -z "$entry" ]
  then
    continue
  fi

  mount="$(jq -r '.mount' <<< "$entry")"
  threshold="$(jq -r '.threshold' <<< "$entry")"
  priority="$(jq -r '.priority' <<< "$entry")"

  if ! usage="$(df --output=pcent -- "$mount" | tail -n +2)"
  then
    printf '\033[31m[ FAIL ]\033[0m Failed to read disk usage for %s\n' "$mount" >&2
    failed=1
    continue
  fi

  usage="${usage//[[:space:]]/}"
  usage="${usage%%%}"

  if ! [[ "$usage" =~ ^[0-9]+$ ]]
  then
    printf '\033[33m[ WARN ]\033[0m Unexpected disk usage for %s: %s\n' "$mount" "$usage" >&2
    failed=1
    continue
  fi

  free=$((100 - usage))
  if [ "$free" -le "$threshold" ]
  then
    message="${mount}: ${usage}% used (${free}% free, alert threshold: ${threshold}% free)"
    if ! printf '%s\n' "$message" | NTFY_TITLE="${title} (${mount})" NTFY_PRIORITY="$priority" ntfy-publish
    then
      printf '\033[31m[ FAIL ]\033[0m Failed to publish low disk space alert for %s\n' "$mount" >&2
      failed=1
    else
      printf '\033[32m[  OK  ]\033[0m Published low disk space alert for %s\n' "$mount"
    fi
  fi
done <<< "$entries"

exit "$failed"
