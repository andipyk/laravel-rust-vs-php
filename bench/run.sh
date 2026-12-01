#!/bin/bash
# usage: bench/run.sh <label> <base-url> <process-pattern-for-rss>
# 3 runs per endpoint, ab -k -c 50 -n 5000; prints median req/s, p50/p99 ms, peak RSS of matching processes.
label=$1 base=$2 pat=$3
endpoints=("/up" "/api/posts?page=2" "/api/posts?page=2000" "/posts?page=2")
rss() {
  if [[ $pat == docker:* ]]; then
    docker stats --no-stream --format '{{.MemUsage}}' "${pat#docker:}" | awk '{v=$1; if (v ~ /GiB/) {sub(/GiB/,"",v); v*=1024} else if (v ~ /MiB/) {sub(/MiB/,"",v)} else if (v ~ /KiB/) {sub(/KiB/,"",v); v/=1024} print int(v)}'
  else
    ps -axo rss=,command= | grep -E "$pat" | grep -v grep | awk '{s+=$1} END {print int(s/1024)}'
  fi
}
echo "== $label  $(date '+%Y-%m-%d %H:%M')  idle RSS: $(rss) MB"
for ep in "${endpoints[@]}"; do
  ab -q -k -c 50 -n 500 "$base$ep" >/dev/null 2>&1  # warm-up
  rps=(); p50=(); p99=(); peak=0
  for run in 1 2 3; do
    ab -q -k -c 50 -n 5000 "$base$ep" > /tmp/ab.$$ 2>&1 &
    abpid=$!
    while kill -0 $abpid 2>/dev/null; do r=$(rss); [ "$r" -gt "$peak" ] && peak=$r; sleep 0.5; done
    rps+=($(awk '/Requests per second/ {print $4}' /tmp/ab.$$))
    p50+=($(awk '/^  50%/ {print $2}' /tmp/ab.$$))
    p99+=($(awk '/^  99%/ {print $2}' /tmp/ab.$$))
    fail=$(awk '/Failed requests/ {print $3}' /tmp/ab.$$); non2xx=$(awk '/Non-2xx/ {print $3}' /tmp/ab.$$)
  done
  med() { printf '%s\n' "$@" | sort -n | sed -n 2p; }
  printf '%-24s req/s %8s  p50 %4s ms  p99 %5s ms  peak RSS %4s MB  failed %s non2xx %s  (runs: %s)\n' \
    "$ep" "$(med "${rps[@]}")" "$(med "${p50[@]}")" "$(med "${p99[@]}")" "$peak" "${fail:-0}" "${non2xx:-0}" "${rps[*]}"
done
rm -f /tmp/ab.$$
