---
description: The 49-check verification suite — its provenance, the four test files, the tolerance philosophy, and what replication can and cannot claim.
sourceFile:
  - src/+test/run_all.m
  - src/+test/util.m
---

# The verification suite

`src/+test` holds four test functions, a shared `util` class and a
runner. Together they make the repository's central claim checkable in
one command:

```matlab
addpath('src'); test.run_all     % ~2 min, writes plots + summary to out/
```

## Where the tests come from

A 1976 CSMP deck has no test suite, and the
[plant was never built](@plant/overview), so there is no experimental
data either. What the thesis *does* have is published results — and
every reference number in `src/+test` is transcribed from them:

| Test | Thesis source |
|---|---|
| `test_steady_state` | Table 4-1 (five operating points), Table 4-2 (heat-balance comparison) |
| `test_eigenvalues` | Tables 4-3..4-7, Fig 4-1, the §4.2.1 instability claim |
| `test_transients` | Figs 4-16..4-35 printouts + their "STEADY STATE" rows |
| `test_case_A` | Figs 4-4..4-15, the 800-second dual run |

**What passing means:** the MATLAB model reproduces *Ray's model* —
replication, precisely. The steady states carry the only
plant-external validation (design heat balances); the dynamics were
always predictions. The suite never claims more.

## The four tests

- **`test_steady_state`** — three layers: the published points are
  near-equilibria (trim converges, states move little); the algebra at
  the published 100% point matches 18 Table 4-2 quantities; and an
  800-second undisturbed hold stays flat — the humble test that
  catches the most bugs.
- **`test_eigenvalues`** — linearizes at all five loads and asserts
  the [stability pattern](@plant/stability): stable/stable/marginal/
  unstable/unstable, largest-magnitude eigenvalues within 6%, critical
  eigenvalues within 2·10⁻³ 1/s absolute, spectrum stiff. Then the
  showpiece: simulate the trimmed 50% equilibrium with *no
  disturbance* and assert the outputs diverge — instability
  demonstrated in the time domain, from round-off alone.
- **`test_transients`** — [Cases B–F](@plant/transients): step, integrate
  1500 s (well past the 200 s plotted window, to reach the printed
  final steady state), compare all 12 output *deltas*.
- **`test_case_A`** — the 800-second dual run with dense sampling
  around the step, plotted merged-style like the thesis figures.

## Tolerances are judgment calls, and say so

The pass bands are sized to the transcription, not to wishfulness:
≤ 0.5% on steady-state algebra (2% for `CRE` — the
[rod-table rounding](@plant/reactor)), ≤ 6% on eigenvalue magnitudes,
max(12%, per-output absolute floor) on transient deltas. Deltas rather
than absolutes, because the trimmed equilibrium sits
[≈1% off the published point](@plant/steady-states) and absolute
comparison would double-count that offset. Each floor traces to a
documented uncertainty; when a cleaner scan of the thesis's pp.
217–226 improves the constants, the bands can tighten.

## util: the shared machinery

`simulateStep` implements the
[integrate-switch-restart pattern](@knowledge/stiff-integration) and
samples states and outputs on a caller's grid; `plotOutputs` /
`plotStates` draw the thesis-style 4×3 and 8×5 grids (with thesis
endpoints as dashed lines) and save PNGs to `out/`; `interactive`
detects desktop vs. `matlab -batch` so figures pop up live on a
desktop and save silently in headless runs; `check`/`newResults`
accumulate the pass/fail ledger that `run_all` prints, writes to
`out/summary.txt`, and converts into a nonzero exit on failure —
CSMP-era model, contemporary test etiquette.

::: metrics The scoreboard
| Suite | Checks |
|---|---|
| steady_state | 29 |
| eigenvalues | 13 |
| transients | 5 |
| case_A | 2 |
| **Total** | **49 — all passing** |
| Wall time | ≈2 min (`matlab -batch` friendly) |
:::

That is the end of the code — and of the site's guided path. Where the
model goes next (closed-loop control, scram, load ramps, modern
property fits) is catalogued in the repository's `docs/next_steps.md`,
with this site's [stability](@plant/stability) and
[transients](@plant/transients) pages as the map of what is already
solid ground.
