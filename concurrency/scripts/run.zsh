#!/bin/zsh
# Verifies every concurrency program's answer, then times them and writes
# results/concurrency-<date>.{json,md} and results/concurrency-raw-<date>/.
#
#   concurrency/scripts/run.zsh             verify, then time
#   concurrency/scripts/run.zsh --verify    verify only
#   concurrency/scripts/run.zsh --langs avin [--verify]
#                                           only these languages (to re-time avin against a saved baseline)
#
# Run it through marshal, the timing run with --exclusive (README, Concurrency).
# BENCH_RUNS (default 5) timed runs per column after BENCH_WARMUP (default 1); the http load lasts
# BENCH_HTTP_SECONDS (default 10) per run at each of BENCH_HTTP_CONNS (default "64 256 1024").

source ${0:A:h}/lib.zsh
cd $CROOT

verify_only=0
while (( $# )); do
  case $1 in
    --verify) verify_only=1 ;;
    --langs) LANGS=(${=2}); shift ;;
  esac
  shift
done

RUNS=${BENCH_RUNS:-5}
WARMUP=${BENCH_WARMUP:-1}
HTTP_SECONDS=${BENCH_HTTP_SECONDS:-10}
HTTP_CONNS=(${=${BENCH_HTTP_CONNS:-64 256 1024}})
PORT=18931

# The command line of one column: Go under GOMAXPROCS for its core count, avin under AVIN_WORKERS
# for its, and as it is, with neither set, at every core.
command_of() {  # <program> <language> <cores>
  if [[ $2 == go ]]; then
    print -r -- "env GOMAXPROCS=$3 $(exe $1 $2) $ARGS[$1]"
  elif [[ $3 == $ALL_CORES ]]; then
    print -r -- "env -u AVIN_WORKERS $(exe $1 $2) $ARGS[$1]"
  else
    print -r -- "env AVIN_WORKERS=$3 $(exe $1 $2) $ARGS[$1]"
  fi
}

# The column's name: the language, with its core count where it is not every core.
column_of() {  # <language> <cores>
  if [[ $2 == $ALL_CORES ]]; then print -r -- $1; else print -r -- "$1@$2"; fi
}

# The core counts a program runs at, the same for both languages.
cores_of() {  # <program> <language>
  print -r -- $CORES[$1]
}

server_pid=0
start_server() {  # <language>
  $(exe http $1) $PORT &
  server_pid=$!
  local tries=0
  until curl -s -o /dev/null http://127.0.0.1:$PORT/; do
    sleep 0.1
    tries=$((tries + 1))
    if (( tries > 100 )); then print "server http/$1 did not answer"; return 1; fi
  done
}
stop_server() {
  kill $server_pid
  wait $server_pid 2>/dev/null
  server_pid=0
}

ulimit -n 10240
failures=0
print "== verifying answers"
for prog in $PROGRAMS; do
  for lang in $LANGS; do
    if [[ ! -x $(exe $prog $lang) ]]; then
      print "MISSING  $prog/$lang (run concurrency/scripts/build.zsh)"
      failures=$((failures + 1))
      continue
    fi
    if [[ $prog == http ]]; then
      start_server $lang || { failures=$((failures + 1)); continue; }
      got=$(curl -s http://127.0.0.1:$PORT/)
      stop_server
      if [[ $got == "Hello, world!" ]]; then print "ok       http/$lang"; else print "WRONG    http/$lang: $got"; failures=$((failures + 1)); fi
      continue
    fi
    for cores in ${=$(cores_of $prog $lang)}; do
      got=$(${(z)$(command_of $prog $lang $cores)})
      if [[ $got == $ANSWER[$prog] ]]; then
        print "ok       $prog/$(column_of $lang $cores)"
      else
        print "WRONG    $prog/$(column_of $lang $cores): $got, not $ANSWER[$prog]"
        failures=$((failures + 1))
      fi
    done
  done
done
if (( failures > 0 )); then
  print "== $failures program(s) failed verification; no timings taken"
  exit 1
fi
(( verify_only )) && exit 0

stamp=$(date +%Y-%m-%d)
raw=$CROOT/../results/concurrency-raw-$stamp
mkdir -p $raw
uptime > $raw/load-start.txt

print "== timing ($WARMUP warm-up, $RUNS runs per column)"
for prog in $PROGRAMS; do
  [[ $prog == http ]] && continue
  cmds=()
  for lang in $LANGS; do
    for cores in ${=$(cores_of $prog $lang)}; do
      cmds+=(-n $(column_of $lang $cores) "$(command_of $prog $lang $cores)")
    done
  done
  print -- "-- $prog"
  hyperfine -N --warmup $WARMUP --runs $RUNS --output null --export-json $raw/$prog-${(j:-:)LANGS}.json $cmds >/dev/null || { print "hyperfine failed on $prog"; exit 1; }
  print "timed    $prog"
done

print "== peak resident memory (3 runs per column)"
for prog in $PROGRAMS; do
  [[ $prog == http ]] && continue
  for lang in $LANGS; do
    for i in 1 2 3; do
      /usr/bin/time -l ${(z)$(command_of $prog $lang $ALL_CORES)} >/dev/null 2>$raw/rss-$prog-$lang-$i.txt
    done
    print "measured $prog/$lang"
  done
done

if (( ${PROGRAMS[(Ie)http]} )); then
  print "== http load (${HTTP_SECONDS}s per run, $RUNS runs per connection count)"
  for lang in $LANGS; do
    start_server $lang || exit 1
    oha -z 3s -c 64 --no-tui --output-format quiet http://127.0.0.1:$PORT/
    for conns in $HTTP_CONNS; do
      for i in $(seq 1 $RUNS); do
        oha -z ${HTTP_SECONDS}s -c $conns --no-tui --output-format json http://127.0.0.1:$PORT/ > $raw/http-$lang-$conns-$i.json
        print "loaded   http/$lang c=$conns run $i: exit $?"
      done
    done
    stop_server
  done
fi
uptime > $raw/load-end.txt

python3 -I $CROOT/scripts/report.py $raw $stamp
