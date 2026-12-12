# Concurrency run 2026-12-12

Load at start: `3:14  up 12 days,  3:10, 13 users, load averages: 13.80 17.61 26.20`  
Load at end: `3:21  up 12 days,  3:18, 13 users, load averages: 43.84 34.62 30.83`

## Median wall time, seconds (`go@n` is Go under GOMAXPROCS=n, `avin@n` avin under AVIN_WORKERS=n)

| program | column | median | mean ± sd | user | system | avin ÷ go at the same cores |
|---|---|---|---|---|---|---|
| fanout | avin@1 | 1.046 | 1.050 ± 0.024 | 1.033 | 0.009 | 1.07 |
| fanout | avin@4 | 0.527 | 0.534 ± 0.049 | 1.614 | 0.067 | 1.31 |
| fanout | avin | 0.750 | 0.755 ± 0.018 | 2.654 | 0.348 | 1.63 |
| fanout | go@1 | 0.976 | 0.976 ± 0.005 | 0.967 | 0.005 |  |
| fanout | go@4 | 0.402 | 0.408 ± 0.023 | 1.276 | 0.074 |  |
| fanout | go | 0.459 | 0.441 ± 0.039 | 1.715 | 1.423 |  |
| mutex | avin@1 | 0.081 | 0.081 ± 0.000 | 0.077 | 0.003 | 3.56 |
| mutex | avin@4 | 0.087 | 0.087 ± 0.003 | 0.085 | 0.004 | 0.32 |
| mutex | avin | 0.092 | 0.090 ± 0.004 | 0.089 | 0.004 | 0.31 |
| mutex | go@1 | 0.023 | 0.030 ± 0.018 | 0.018 | 0.002 |  |
| mutex | go@4 | 0.268 | 0.247 ± 0.048 | 0.705 | 0.029 |  |
| mutex | go | 0.291 | 0.304 ± 0.022 | 1.025 | 0.307 |  |
| pingpong | avin | 0.186 | 0.186 ± 0.004 | 0.182 | 0.004 | 0.89 |
| pingpong | go | 0.209 | 0.207 ± 0.008 | 0.210 | 0.099 |  |
| ring | avin | 5.389 | 5.482 ± 0.270 | 5.329 | 0.412 | 2.19 |
| ring | go | 2.465 | 2.453 ± 0.086 | 2.595 | 0.975 |  |
| spawn | avin | 1.017 | 1.020 ± 0.044 | 2.573 | 0.620 | 3.10 |
| spawn | go | 0.328 | 0.322 ± 0.025 | 0.849 | 0.199 |  |

## Peak resident memory, MiB (median of 3, every core)

| program | avin | go |
|---|---|---|
| spawn | 320.0 | 30.5 |
| ring | 193.3 | 33.5 |
| pingpong | 10.8 | 4.5 |
| mutex | 11.2 | 5.8 |
| fanout | 11.2 | 6.2 |

## http hello-world (oha, median of the runs)

| server | connections | req/s | p50 ms | p99 ms | p99.9 ms | success |
|---|---|---|---|---|---|---|
| avin | 64 | 69552 | 0.468 | 4.975 | 28.809 | 1.0000 |
| avin | 256 | 53012 | 1.159 | 22.845 | 34.369 | 0.9879 |
| avin | 1024 | 54238 | 20.043 | 116.666 | 1111.706 | 0.4741 |
| go | 64 | 94055 | 0.323 | 5.557 | 10.259 | 1.0000 |
| go | 256 | 132119 | 1.226 | 11.225 | 17.004 | 1.0000 |
| go | 1024 | 143536 | 6.609 | 24.480 | 40.834 | 0.9997 |
