---
description: The thesis's published numbers as code — five operating points, the heat-balance targets, the transient endpoints, and their provenance.
sourceFile: src/+model/SteadyState.m
---

# SteadyState.m

A value class with no dynamics at all: it is the thesis's data,
transcribed. Three static methods, three tables from the source.

## load(pct): the five operating points

```matlab
[x0, u0] = model.SteadyState.load(100);   % also 87.5, 75, 67.5, 50
```

Each case returns the 40 published states and 6 inputs from the
thesis's Table 4-1. The 100% point is special: it uses the CSMP deck's
INCON block instead — the same operating point at higher precision
(`937.26` rather than `937.3`), which measurably tightens the
[trim](@plant/steady-states) at the load level all the transient
experiments start from. The other four columns carry Table 4-1's four
digits, and the 75% column inherits the
[scan-uncertain digits](@plant/steady-states) noted in
`docs/next_steps.md`.

## targets100: the heat-balance checks

The Table 4-2 "model" column at 100% load — 31 named quantities
(`GCC`, `JGN`, `THS`, `PCTO`, `FCT`…) that the
[steady-state test](@code/tests) compares against the algebra `bus`.
These are the replication's deepest anchors: Ray checked this column
against the manufacturer's design heat balance, so matching it chains
the MATLAB model to the only plant-external numbers that exist
([the epistemics](@plant/overview)).

## transientEndpoints: the step-response table

```matlab
v = {  % name    t0       B        C        D        E        F
    'NFP',  520.60,  520.32,  509.66,  520.53,  520.62,  515.39;
    'WFP',  1109.4,  1087.7,  1112.3,  1108.7,  1108.3,  1060.2;
    ...
```

Twelve outputs × five cases: the initial value and the final steady
state after each of the [Case B–F steps](@plant/transients), read from
the "STEADY STATE" rows printed under the thesis's figures. (Case A's
800-second endpoints live in `test_case_A` itself, since they are
t = 800 s values rather than final equilibria.) The
`cell2struct` at the bottom turns the table into a struct array the
tests index by name.

::: caution
Every number in this file is a *transcription* — from a 1970s
line-printer listing, photocopied, scanned. The repository's rule is
that provenance lives next to the data: the class comment names the
thesis table and page for each block, `docs/thesis.md §4` records the
page-by-page reading, and uncertain digits are flagged there rather
than silently rounded. When a test tolerance looks generous, this file
is usually the reason.
:::

::: code-map This file at a glance
| Method | Consumed by |
|---|---|
| `load` | every test, every example in the README |
| `targets100` | `test_steady_state` Table 4-2 block |
| `transientEndpoints` | `test_transients` endpoint assertions |
:::

Next: [The verification suite](@code/tests) — what 49 checks actually
establish.
