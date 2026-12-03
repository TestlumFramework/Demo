#!/bin/sh
# Checks that the sender started by send-webhook-async.sh is still waiting for its reply.
# Exit codes: 0 - still waiting, 1 - already got a reply.
set -u

status_file="${TMPDIR:-/tmp}/testlum-webhook-$1.status"
if [ -f "$status_file" ]; then
    echo "Sender of $1 already got $(cat "$status_file")" >&2
    exit 1
fi
