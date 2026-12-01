#!/bin/bash
# Fairness check: same DB concurrency on both sides.
cd "$(dirname "$0")/.."
start() { # name label docker-run-args...
  local name=$1 label=$2; shift 2
  docker rm -f "$name" >/dev/null 2>&1
  docker run -d --name "$name" --network lrlab --cpus=2 --memory=1g -p 8100:8000 "$@" >/dev/null
  for i in $(seq 1 60); do [ "$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8100/up)" = 200 ] && break; sleep 1; done
  sleep 3
  bench/run.sh "$label" http://127.0.0.1:8100 "docker:$name"
  docker rm -f "$name" >/dev/null
}
{
  start lrlab-rust2 "laravel-rust, DB_MAX_CONNECTIONS=2 (docker 2cpu/1g)" -e SERVER_HOST=0.0.0.0 -e APP_URL=http://127.0.0.1:8100 -e DB_MAX_CONNECTIONS=2 lrlab-rust-app
  start lrlab-octane8 "laravel 13.45 + octane, 8 workers (docker 2cpu/1g)" lrlab-php-octane php artisan octane:frankenphp --host=0.0.0.0 --port=8000 --workers=8
} 2>&1 | tee bench/results-fair.txt
