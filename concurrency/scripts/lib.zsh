# Shared definitions for the concurrency suite's scripts. Sourced, never run.

CROOT=${0:A:h:h}
export PATH=/opt/homebrew/bin:$PATH

# The avin compiler: `avin` on the PATH unless AVIN_BIN names another (with AVIN_ROOT set for it).
AVIN_BIN=${AVIN_BIN:-avin}

PROGRAMS=(spawn pingpong ring fanout mutex http)
LANGS=(avin go)
(( ${+BENCH_PROGRAMS} )) && PROGRAMS=(${=BENCH_PROGRAMS})

ALL_CORES=$(sysctl -n hw.ncpu)

# The arguments each timed program is given, and the answer it must print with them.
typeset -A ARGS ANSWER
ARGS=(spawn "1000000" pingpong "1000000" ring "10000 10000123" fanout "1000000 $ALL_CORES" mutex "$ALL_CORES 200000")
ANSWER=(spawn 999999000000 pingpong 500000500000 ring 123 fanout 32767395040 mutex $(( ALL_CORES * 200000 )))

# The core counts each program runs at. avin has no setting for its worker count, so it runs at
# every core only; Go runs at each count through GOMAXPROCS.
typeset -A CORES
CORES=(spawn "$ALL_CORES" pingpong "$ALL_CORES" ring "$ALL_CORES" fanout "1 4 $ALL_CORES" mutex "1 4 $ALL_CORES")

BUILD=$CROOT/build
exe() { print -r -- $BUILD/$1/$2; }
