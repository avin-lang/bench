# Concurrency run 2026-12-11

Load at start: `20:45  up 11 days, 20:42, 11 users, load averages: 5.29 5.66 8.25`  
Load at end: `20:59  up 11 days, 20:56, 11 users, load averages: 19.69 14.84 11.24`

## Median wall time, seconds (`go@n` is Go under GOMAXPROCS=n)

| program | column | median | mean ± sd | user | system | avin ÷ go at the same cores |
|---|---|---|---|---|---|---|
| fanout | avin | 1.496 | 1.497 ± 0.005 | 3.093 | 6.004 | 3.68 |
| fanout | go@1 | 0.917 | 0.916 ± 0.004 | 0.909 | 0.005 |  |
| fanout | go@4 | 0.303 | 0.303 ± 0.000 | 1.129 | 0.025 |  |
| fanout | go | 0.407 | 0.406 ± 0.001 | 1.559 | 1.296 |  |
| mutex | avin | 0.707 | 0.702 ± 0.015 | 1.391 | 0.010 | 2.95 |
| mutex | go@1 | 0.018 | 0.018 ± 0.000 | 0.016 | 0.001 |  |
| mutex | go@4 | 0.320 | 0.320 ± 0.003 | 0.967 | 0.097 |  |
| mutex | go | 0.240 | 0.240 ± 0.003 | 0.748 | 0.730 |  |
| pingpong | avin | 1.993 | 1.710 ± 0.416 | 2.310 | 3.037 | 11.54 |
| pingpong | go | 0.173 | 0.172 ± 0.002 | 0.181 | 0.068 |  |
| ring | avin | 44.085 | 44.136 ± 0.074 | 35.151 | 165.968 | 27.27 |
| ring | go | 1.617 | 1.613 ± 0.051 | 1.734 | 0.685 |  |
| spawn | avin | 6.107 | 6.113 ± 0.022 | 5.287 | 24.410 | 27.36 |
| spawn | go | 0.223 | 0.223 ± 0.001 | 0.605 | 0.129 |  |

## Peak resident memory, MiB (median of 3, every core)

| program | avin | go |
|---|---|---|
| spawn | 319.5 | 25.3 |
| ring | 192.8 | 34.4 |
| pingpong | 10.8 | 4.6 |
| mutex | 11.3 | 5.8 |
| fanout | 11.1 | 6.0 |

## http hello-world (oha, median of the runs)

| server | connections | req/s | p50 ms | p99 ms | p99.9 ms | success |
|---|---|---|---|---|---|---|
| avin | 64 | 79438 | 0.682 | 2.209 | 2.789 | 1.0000 |
| avin | 256 | 58843 | 4.806 | 15.451 | 19.571 | 0.9910 |
| avin | 1024 | 67401 | 24.697 | 89.051 | 1101.304 | 0.4150 |
| go | 64 | 123574 | 0.499 | 1.167 | 1.478 | 1.0000 |
| go | 256 | 136149 | 1.856 | 3.234 | 4.037 | 1.0000 |
| go | 1024 | 134511 | 7.560 | 10.301 | 12.388 | 1.0000 |
