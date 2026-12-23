#!/bin/sh
# Sends a webhook to the local inbound server in the background.
# The request stays open until a <webhook> step claims the webhook or the scenario ends (the sender gets 404).
# The status the sender gets is saved for await-sender-status.sh.
set -eu

method="$1"
path="$2"
body="$3"
delivery_id="$4"
shift 4
for header do
    set -- "$@" -H "$header"
    shift
done
base_url="${INBOUND_URL:-http://127.0.0.1:58743}"
status_file="${TMPDIR:-/tmp}/testlum-webhook-${delivery_id}.status"

rm -f "$status_file" "$status_file.tmp"
(
    curl -s -o /dev/null -w '%{http_code}' --max-time 120 -X "$method" -H 'Content-Type: application/json' \
        ${1+"$@"} -d "$body" "$base_url$path" > "$status_file.tmp" || true
    mv "$status_file.tmp" "$status_file"
) < /dev/null > /dev/null 2>&1 &
