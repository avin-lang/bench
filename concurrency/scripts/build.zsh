#!/bin/zsh
# Builds every concurrency program in avin and Go into concurrency/build/<program>/<language>.
# Each failure is reported and the build exits non-zero at the end. Run it through marshal.
#
#   concurrency/scripts/build.zsh [<language>...]      the languages to build (default: both)

source ${0:A:h}/lib.zsh
cd $CROOT

(( $# )) && LANGS=($@)

failed=0
for prog in $PROGRAMS; do
  mkdir -p $BUILD/$prog
  for lang in $LANGS; do
    dir=programs/$prog/$lang
    out=$BUILD/$prog/$lang
    rm -f $out
    case $lang in
      avin) $AVIN_BIN build -O2 $dir/$prog.avin -o $out >$out.log 2>&1 ;;
      go)   go build -o $out $dir/$prog.go >$out.log 2>&1 ;;
    esac
    if [[ -x $out && -s $out ]]; then
      print "built  $prog/$lang"
    else
      print "FAILED $prog/$lang (see build/$prog/$lang.log)"
      tail -20 $out.log
      failed=1
    fi
  done
done
exit $failed
