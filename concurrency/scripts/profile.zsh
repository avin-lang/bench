#!/bin/zsh
# Samples one avin program while it runs at every core, for the findings: starts it with
# arguments large enough to outlast the sample, runs `sample` on it for a few seconds, and writes
# the call tree to results/concurrency-profile-<program>-<date>.txt.
#
#   concurrency/scripts/profile.zsh <program> <arguments...>

source ${0:A:h}/lib.zsh
cd $CROOT

prog=$1; shift
out=$CROOT/../results/concurrency-profile-$prog-$(date +%Y-%m-%d).txt
$(exe $prog avin) $@ >/dev/null &
pid=$!
sleep 1
sample $pid 4 -mayDie -file $out >/dev/null 2>&1
print "sampled  $prog: exit $?, $out"
kill $pid 2>/dev/null
wait $pid 2>/dev/null
