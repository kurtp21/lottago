#!/usr/bin/env bash
HOST=http://127.0.0.1:8000
for r in 1 2 3; do
  for u in 400 800; do
    until curl -sf $HOST/health >/dev/null; do sleep 2; done
    RADIUS=2000 locust -f loadtests/locustfile.py --headless -u $u -r 50 -t 90s \
      --host $HOST --csv results/stress_u${u}_run$r || true
    sleep 20
  done
done