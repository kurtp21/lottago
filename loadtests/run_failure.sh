#!/usr/bin/env bash
HOST=http://127.0.0.1:8000
fail_run() {  # service label run
  until curl -sf $HOST/health >/dev/null; do sleep 2; done
  out="results/${2}_run${3}"
  RADIUS=2000 locust -f loadtests/locustfile.py --headless -u 50 -r 10 -t 90s \
    --host $HOST --csv "$out" &
  LPID=$!
  sleep 40
  echo "$(date +%T) restarting $1"
  docker compose restart $1
  wait $LPID || true
  sleep 20
}
for r in 1 2 3; do
  fail_run api fail_api $r
  fail_run db  fail_db  $r
done