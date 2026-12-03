#!/usr/bin/env bash
HOST=http://127.0.0.1:8000
run() {  # users radius label run
  out="results/${3}_run${4}"
  if [ -f "${out}_stats.csv" ]; then echo "skip ${out}"; return; fi
  RADIUS=$2 locust -f loadtests/locustfile.py --headless -u $1 -r 10 -t 90s \
    --host $HOST --csv "$out" || true
  sleep 15
}
for r in 1 2 3; do
  for u in 10 50 100 200; do run $u 2000 load_u$u $r; done
  for rad in 500 5000; do run 50 $rad radius_$rad $r; done
done