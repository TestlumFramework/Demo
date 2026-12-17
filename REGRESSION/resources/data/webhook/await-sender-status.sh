#!/bin/sh
# Waits until the senders started by send-webhook-async.sh get their replies and checks the status they got.
# Exit codes: 0 - every sender got the expected status, 1 - a sender got another status,
# 2 - a sender got no reply within 20 seconds.
set -u

expected="$1"
shift
timeout=20
result=0
for delivery_id do
    status_file="${TMPDIR:-/tmp}/testlum-webhook-${delivery_id}.status"
    waited=0
    while [ ! -f "$status_file" ]; do
        if [ "$waited" -ge "$timeout" ]; then
            echo "Sender of ${delivery_id} got no reply within ${timeout}s" >&2
            exit 2
        fi
        sleep 1
        waited=$((waited + 1))
    done
    actual=$(cat "$status_file")
    rm -f "$status_file"
    if [ "$actual" != "$expected" ]; then
        echo "Sender of ${delivery_id} got ${actual}, expected ${expected}" >&2
        result=1
    fi
done
exit "$result"
