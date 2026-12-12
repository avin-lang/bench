# Results

The latest timing run: **2026-11-18**. Generated tables: [results/2026-11-18.md](results/2026-11-18.md)
(also as JSON, [results/2026-11-18.json](results/2026-11-18.json)); every individual measurement is in
[results/raw-2026-11-18/](results/raw-2026-11-18/) (hyperfine's own JSON, one file per program).

**Scope.** Six single-threaded programs, one machine, one run of the suite. Nothing here says anything
about multi-threaded code, other machines or other programs.

## Setup

- **Machine**: Apple M5 Pro, 64 GB, macOS 27.0.1, on AC power, `caffeinate -dimsu`.
- **Timing**: hyperfine 2.0.0, `-N` (no shell), **1 warm-up and 5 timed runs per column**; mean ±
  sample standard deviation of wall time. Run through marshal with `--exclusive --quiet-load auto`, so no
  other marshal job ran; the load average was 5.8 at the start and 4.5 at the end, from processes
  outside marshal (a virtual machine at ~36% of a core was the busiest), so the figures are not from an
  idle machine.
- **Verification**: every column's output was checked against the reference (small size, byte for
  byte) and against the C program's sha256 at the timed size before timing began; all 96 passed.
- **Sizes**: binarytrees 18, fannkuchredux 11, nbody 50,000,000, spectralnorm 5,500, fasta 25,000,000,
  knucleotide on the output of fasta 10,000,000 (101.7 MB).

## Compilers, flags and checks

| column | compiler | flags | runtime settings | overflow checks | bounds checks |
|---|---|---|---|---|---|
| avin-idiomatic, avin-tuned | avin 0.0.32 | `avin build -O2` | defaults | on (traps) | on |
| scala-native | scala-cli 1.19.0 (Scala Native, its default Scala 3) | `--native --native-mode release-fast` | defaults | off (wraps) | on |
| scala-native-tuned | the same | `--native-mode release-full --native-lto thin --native-gc immix` | `GC_INITIAL_HEAP_SIZE=256m` | off | on |
| kotlin-native | Kotlin/Native 2.4.21 | `kotlinc-native -opt` | defaults | off (wraps) | on |
| kotlin-native-tuned | the same | `-opt -Xbinary=gc=cms` | defaults | off | on |
| swift | Apple Swift 6.4.2 | `swiftc -O` | — | on (traps) | on |
| swift-tuned | the same | `swiftc -Ounchecked -wmo` | — | off | off |
| ocaml | OCaml 5.4.1, default switch (no flambda) | `ocamlopt` | defaults (knucleotide's program sets its own minor heap) | off (wraps) | on |
| ocaml-tuned | OCaml 5.4.1 + flambda | `ocamlopt -O3 -unsafe -inline 200` | `OCAMLRUNPARAM=s=4M,o=200` | off | off |
| go | go 1.27.3 | `go build` | defaults | off (wraps) | on |
| go-tuned | the same | `go build -gcflags=-B` | `GOGC=400` | off | off |
| crystal | Crystal 1.22.3 (LLVM 23.1.6) | `crystal build --release --no-debug` | defaults | on (raises) | on |
| crystal-tuned | the same | `--release --no-debug --mcpu native` | `GC_INITIAL_HEAP_SIZE=268435456` | on | on |
| c | Apple clang 21.0.0 | `clang -std=gnu17 -O3 -march=native` | — | off | off |
| rust | rustc 1.94.0 | `-C opt-level=3 -C target-cpu=native` | — | off in release | on |

## Mean wall time, seconds (± standard deviation, 5 runs)

| program | avin-idiomatic | avin-tuned | scala-native | scala-native-tuned | kotlin-native | kotlin-native-tuned | swift | swift-tuned | ocaml | ocaml-tuned | go | go-tuned | crystal | crystal-tuned | c | rust |
|---|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|---:|
| binarytrees | 0.617 ± 0.007 | 0.618 ± 0.002 | 0.513 ± 0.010 | 0.272 ± 0.005 | 0.732 ± 0.011 | 0.733 ± 0.008 | 1.994 ± 0.055 | 1.312 ± 0.025 | 0.295 ± 0.006 | 0.199 ± 0.004 | 0.560 ± 0.005 | 0.494 ± 0.005 | 0.515 ± 0.003 | 0.418 ± 0.007 | 0.659 ± 0.043 | 0.816 ± 0.027 |
| fannkuchredux | 3.566 ± 0.023 | 3.582 ± 0.059 | 1.657 ± 0.004 | 1.590 ± 0.009 | 1.611 ± 0.018 | 1.568 ± 0.035 | 1.674 ± 0.004 | 1.607 ± 0.004 | 2.158 ± 0.008 | 2.152 ± 0.006 | 1.665 ± 0.006 | 1.630 ± 0.003 | 1.684 ± 0.006 | 1.596 ± 0.008 | 1.615 ± 0.007 | 1.553 ± 0.009 |
| nbody | 3.068 ± 0.026 | 1.961 ± 0.004 | 7.817 ± 0.044 | 2.947 ± 0.023 | 2.225 ± 0.008 | 2.212 ± 0.004 | 1.617 ± 0.004 | 1.618 ± 0.021 | 1.699 ± 0.024 | 1.665 ± 0.002 | 2.575 ± 0.018 | 2.586 ± 0.006 | 1.516 ± 0.003 | 1.514 ± 0.003 | 1.615 ± 0.003 | 0.940 ± 0.004 |
| spectralnorm | 1.203 ± 0.003 | 1.205 ± 0.003 | 6.206 ± 0.067 | 0.754 ± 0.002 | 0.794 ± 0.001 | 0.793 ± 0.001 | 0.818 ± 0.009 | 0.781 ± 0.002 | 2.590 ± 0.016 | 2.664 ± 0.002 | 2.081 ± 0.008 | 3.121 ± 0.024 | 0.882 ± 0.007 | 0.814 ± 0.009 | 0.996 ± 0.006 | 0.358 ± 0.006 |
| fasta | 8.147 ± 0.113 | 2.748 ± 0.048 | 3.761 ± 0.223 | 2.714 ± 0.036 | 2.954 ± 0.016 | 2.927 ± 0.006 | 0.827 ± 0.010 | 2.189 ± 0.018 | 2.746 ± 0.009 | 2.486 ± 0.014 | 3.404 ± 0.006 | 3.391 ± 0.010 | 6.051 ± 0.018 | 6.170 ± 0.037 | 0.585 ± 0.005 | 1.103 ± 0.016 |
| knucleotide | 4.184 ± 0.018 | 3.425 ± 0.019 | 10.269 ± 0.043 | 4.850 ± 0.021 | 10.844 ± 0.131 | 11.083 ± 0.178 | 5.290 ± 0.225 | 5.174 ± 0.198 | 5.177 ± 1.613 | 2.726 ± 0.020 | 2.799 ± 0.033 | 2.795 ± 0.028 | 3.736 ± 0.081 | 3.740 ± 0.050 | 1.043 ± 0.012 | 0.883 ± 0.007 |

## Ratios

| program | avin-idiomatic ÷ C | avin-tuned ÷ C | best rival plain | avin-idiomatic ÷ it | avin-tuned ÷ it | best rival, any column | avin-tuned ÷ it |
|---|---:|---:|---|---:|---:|---|---:|
| binarytrees | 0.94 | 0.94 | ocaml 0.295 s | 2.09 | 2.10 | ocaml-tuned 0.199 s | 3.10 |
| fannkuchredux | 2.21 | 2.22 | kotlin-native 1.611 s | 2.21 | 2.22 | kotlin-native-tuned 1.568 s | 2.28 |
| nbody | 1.90 | 1.21 | crystal 1.516 s | 2.02 | 1.29 | crystal-tuned 1.514 s | 1.30 |
| spectralnorm | 1.21 | 1.21 | kotlin-native 0.794 s | 1.52 | 1.52 | scala-native-tuned 0.754 s | 1.60 |
| fasta | 13.93 | 4.70 | swift 0.827 s | 9.85 | 3.32 | swift 0.827 s | 3.32 |
| knucleotide | 4.01 | 3.28 | go 2.799 s | 1.49 | 1.22 | ocaml-tuned 2.726 s | 1.26 |
| **geometric mean** | **2.53** | **1.90** | | | | | |

Geometric means of the ratio to C for the other columns: scala-native 3.39, scala-native-tuned 1.52,
kotlin-native 2.00, kotlin-native-tuned 1.99, swift 1.63, swift-tuned 1.75, ocaml 1.83, ocaml-tuned 1.52,
go 1.89, go-tuned 1.97, crystal 1.71, crystal-tuned 1.62, rust 0.86.

**avin-idiomatic is more than 1.3× the best rival's plain column on all six programs**;
[FINDINGS.md](FINDINGS.md) traces each to a cause in the compiler, library or runtime.

## Caveats in this run

- **Some tuned settings were slower than plain**: swift-tuned fasta (2.19 s against 0.83 s) and go-tuned
  spectralnorm (3.12 s against 2.08 s). Neither was investigated in phase 1. They are reported as
  measured; a later run should look into them before the tuned columns are taken as each rival's best.
- **ocaml knucleotide varied** (5.18 ± 1.61 s); its other columns did not.
- **binarytrees at depth 18 is short** (0.2–2 s): start-up and heap growth weigh more than at the
  Benchmarks Game's depth 21.
- **Peak memory** and **CPU time** are in the generated table; Go's and Crystal's collectors used
  more CPU than wall time on binarytrees (1.37 s and 1.80 s CPU for 0.56 s and 0.52 s wall).

# Concurrency: avin against Go

A second suite, in [concurrency/](concurrency/): six programs that time lightweight threads,
idiomatic avin (`avin build -O2`) against idiomatic Go (`go build`), Go being the bar. Run
**2026-12-11**, avin 0.0.48 candidate (sysl 0.19 port, `sysl019` at a8ec9d15) and Go 1.27.4, Apple
M5 Pro (18 cores: 6 performance, 12 efficiency). Tables: [results/concurrency-2026-12-11.md](results/concurrency-2026-12-11.md)
(JSON: [results/concurrency-2026-12-11.json](results/concurrency-2026-12-11.json); every measurement in
[results/concurrency-raw-2026-12-11/](results/concurrency-raw-2026-12-11/)). Every answer was verified
before timing; hyperfine 2, 1 warm-up and 5 runs, median; marshal `--exclusive --quiet-load auto`
(load 5.3 at the start, 19.7 at the end, the end mostly `oha` itself on the same machine).

**avin has no setting for its worker count** (the scheduler takes `processors()`; no environment
variable or call changes it), so avin runs at all 18 cores only; Go runs at 1, 4 and 18 through
`GOMAXPROCS` where the core count matters.

| program | size | avin (s) | go (s) | avin ÷ go | go@4 | go@1 |
|---|---|---|---|---|---|---|
| spawn: start and join threads | 1,000,000 | 6.107 | 0.223 | **27.4** | | |
| ping-pong over rendezvous channels | 1,000,000 round trips | 1.993 | 0.173 | **11.5** | | |
| ring: 10,000 threads pass a token | 10,000,123 hops | 44.085 | 1.617 | **27.3** | | |
| fan-out/fan-in, 18 workers, ~1 µs each | 1,000,000 jobs | 1.496 | 0.407 | **3.7** | 0.303 | 0.917 |
| mutex: 18 threads × 200,000 increments | 3,600,000 | 0.707 | 0.240 | **2.9** | 0.320 | 0.018 |

Peak resident memory (MiB, avin / go): spawn 319.5 / 25.3, ring 192.8 / 34.4, the rest 11 / 5–6.

http hello-world (`oha -z 10s`, 5 runs each, median; `avin.net.http.serve` with
`maxConnections = 4096`, Go `net/http`):

| connections | avin req/s | go req/s | avin p50 / p99 / p99.9 ms | go p50 / p99 / p99.9 ms | avin success |
|---|---|---|---|---|---|
| 64 | 79,438 | 123,574 | 0.68 / 2.21 / 2.79 | 0.50 / 1.17 / 1.48 | 100% |
| 256 | 58,843 | 136,149 | 4.81 / 15.45 / 19.57 | 1.86 / 3.23 / 4.04 | 99.1% |
| 1024 | 67,401 | 134,511 | 24.70 / 89.05 / 1101.30 | 7.56 / 10.30 / 12.39 | **41.5%** |

## FINDINGS

- **Nowhere is avin within 10% of Go.** Closest: mutex 2.9×, fan-out 3.7×, http at 64 connections
  0.64× Go's throughput. Furthest: spawn and ring, 27×; ping-pong 11.5×.
- **The cost is in the kernel, waking and sleeping workers.** System time dwarfs user time in every
  avin run that switches a lot: ring 166 s system against 35 s user (Go: 0.7 s), spawn 24.4 / 5.3,
  fan-out 6.0 / 3.1, ping-pong 3.0 / 2.3. `sample` of each, in `results/concurrency-profile-*.txt`:
  - **fan-out at 18 cores**: a worker spent 629 of 956 samples in `work_loop`'s `sysl_futex_wait`
    (sleeping for work) and ~30 in `futex_wake`; the program's own arithmetic (`lambda#3`) and its
    channel calls ~280, of which ~150 in `take_contended` (the locks of the channels and `sched`).
    Workers are put to sleep and woken again for every hand-over instead of finding the next thread.
  - **spawn**: the spawning thread spent 378 of its 781 samples in `make_ready`'s `futex_wake`, one
    kernel wake of an idle worker per `spawn`; Go's `go` statement puts the goroutine on its own P's
    run queue with no syscall. `__mmap` (stack reservation) is 150 samples of the whole process, minor.
  - **ring**: the same picture, `__ulock_wait2`/`__ulock_wake` 16,600 of ~17,000 top-of-stack samples:
    each hop goes through the one ready queue under `sched` and a futex wake of a sleeping worker.
- **Reading:** one locked global ready queue plus wake-a-sleeping-worker-per-ready (`more_hands` →
  `work.notify_one()`) makes every wake a syscall, and with 18 workers mostly asleep the wake chain
  is wake latency end to end. Per-worker run queues with the woken thread run next on the waker's
  worker (Go's `runnext`), spinning workers before sleeping, and stealing would remove most of it.
  Go at 1 core is faster than avin at 18 on fan-out (0.92 s against 1.50 s) and on mutex (0.018 s against 0.71 s).
- **http at 1024 connections fails 58% of requests** (`connection error` 330,892, `Connection reset
  by peer` 68,185 in one run; the listen backlog is the system's 128 for both servers), and p99.9 is
  1.1 s; at 256 it already fails 0.9%. A finding for the avin server, separate from the scheduler.
- **spawn's peak memory is 12.6× Go's** (320 MiB for 1,000,000 threads alive at once).

To re-time avin against this baseline without re-timing Go:
`zsh concurrency/scripts/run.zsh --langs avin` (through marshal, `--exclusive`), then compare
`results/concurrency-<date>.json` with `results/concurrency-2026-12-11.json`.
