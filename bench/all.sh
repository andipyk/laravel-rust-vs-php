#!/bin/bash
# Runs each stack alone in Docker (2 CPU, 1 GB), same Postgres, then bench/run.sh against it.
cd "$(dirname "$0")/.."
run() { # name image label extra-env...
  local name=$1 image=$2 label=$3; shift 3
  docker rm -f "$name" >/dev/null 2>&1
  docker run -d --name "$name" --network lrlab --cpus=2 --memory=1g -p 8100:8000 "$@" "$image" >/dev/null
  for i in $(seq 1 60); do [ "$(curl -s -o /dev/null -w '%{http_code}' http://127.0.0.1:8100/up)" = 200 ] && break; sleep 1; done
  sleep 3
  bench/run.sh "$label" http://127.0.0.1:8100 "docker:$name"
  docker rm -f "$name" >/dev/null
}
{
  run lrlab-rust   lrlab-rust-app   "laravel-rust 0.1.2 release (docker 2cpu/1g)" -e SERVER_HOST=0.0.0.0 -e APP_URL=http://127.0.0.1:8100
  run lrlab-octane lrlab-php-octane "laravel 13.45 + octane 2.26 frankenphp, 2 workers (docker 2cpu/1g)"
  run lrlab-classic lrlab-php-app   "laravel 13.45 php 8.5 frankenphp classic (docker 2cpu/1g)"
} 2>&1 | tee bench/results-docker.txt
