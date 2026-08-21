---
description: Constant-pressure operation from 50 to 100% load, the five published operating points, and how the model was checked against the design heat balance.
---

# Steady states, 50–100% load

The thesis publishes the plant's complete operating map at five loads —
every state, every input (its Table 4-1) — and validates the 100/75/50%
points against the manufacturer's heat-balance sheets (Table 4-2).
Those tables are the bedrock of the whole replication: they are the
only numbers about this plant that were ever checked against anything
outside the model.

## The operating philosophy

Across the entire 50–100% range the plant holds **constant steam
conditions**: throttle at 2415 psia and 950 °F, hot reheat at 1000 °F.
Load changes by *flow*, not by pressure — feedwater from 555 to
1109 lbm/s per BOP set, helium from 292 to 517 lbm/s per loop — with
the [governor valves](@plant/main-steam) admitting proportionally more
steam. Constant-pressure operation keeps thermal stresses in the thick
components steady and lets every [property fit](@knowledge/steam-properties)
live in a narrow neighborhood; the cost is that part-load operation
throttles (the partially-open valve destroys availability), and — as
the [next page](@plant/stability) shows — the *plant itself* changes
character as flows fall.

## How the inputs schedule with load

Reading the input rows of Table 4-1 top to bottom (100 → 50%):

| Input | 100% | 75% | 50% | Reading |
|---|---|---|---|---|
| `AGV` governor valves | 0.896 | 0.586 | 0.373 | close roughly with load |
| `LRE` rod insertion | 0.400 | 0.440 | 0.485 | rods go *in* as power falls |
| `ACV` circulator valve | 1.016 | 0.427 | 0.339 | helium demand falls fast |
| `ACB` bypass valve | 0.080 | 0.466 | 0.631 | bypass opens to keep reheat fed |
| `APT` feed-pump valve | 0.503 | 0.472 | 0.587 | non-monotonic — see below |

Two of these repay a second look. The `ACV`/`ACB` pair moves in
opposition: at part load the [circulator turbines](@plant/helium-loop)
need much less steam, but the reheat cycle still must pass its full
flow, so the bypass takes over the difference. And `APT` falls then
*rises* again toward 50% — at low flow the feed pump works against
nearly the same SG pressure with much weaker
[pump-curve](@knowledge/pumps-compressors) help from flow, so the
pump-turbine needs proportionally more steam per pound delivered.

## Model vs. heat balance

Ray's own validation, reproduced by the replication's
[steady-state test](@code/tests). Highlights at 100% load (model |
heat balance):

::: metrics Table 4-2 highlights, 100% load
| Quantity | Model | Heat balance |
|---|---|---|
| Electrical power (per set) | 588.5 MW | 580.0 MW |
| Helium flow (per loop) | 517.4 lbm/s | 517.7 lbm/s |
| Reactor outlet helium | 1333 °F | 1340 °F |
| Main steam | 2415 psia / 950 °F | 2415 / 950 |
| Hot reheat | 550.0 psia / 1000 °F | 550.0 / 1000 |
| Feedwater flow | 1109 lbm/s | 1116 lbm/s |
| Feed pump discharge | 3195 psia | 3197 psia |
| Condenser | 1.125 psia | 1.125 psia |
:::

The 1.5% electrical-power gap was Ray's, not the replication's — his
model ran slightly efficient against the design sheets and he judged it
acceptable. The MATLAB model reproduces *Ray's* column: 18 algebraic
process variables match to ≤ 0.04% (flux `CRE` to 1.4%, limited by the
[rod-table rounding](@plant/reactor)).

## Published points are near-equilibria, not equilibria

The published states carry 4–6 digits; plug them into $f$ and the
residuals are small but not zero. Every use of an operating point in
the repository therefore begins with a [trim](@knowledge/states-odes) —
`Plant.trim` polishes the published point into the model's own
equilibrium, moving states by well under a percent (the
[steady-state test](@code/tests) asserts how far: worst-case a few
percent of a state's value at the low-load points, where the published
digits are scarcest). The trimmed 100% equilibrium sits about 1% from
the published one in a few outputs (`THS` 936 vs 950 °F, `JGN` 582.8
vs 588.5 MW) — the accumulated effect of ~130 rounded constants — and
*response deltas* from that equilibrium, the quantities the
[transient tests](@plant/transients) measure, match the thesis within
a few percent.

::: caution
At the 75% column of Table 4-1, six scanned digits (states 16–21) are
uncertain in the source PDF. The trim step absorbs the doubt, but
anyone re-deriving `SteadyState.load(75)` against a cleaner copy of
the thesis should expect small corrections there — the repository's
`docs/next_steps.md` tracks this.
:::

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| the five operating points | `SteadyState.load(pct)` | [`src/+model/SteadyState.m`](@code/steady-state) |
| heat-balance targets | `SteadyState.targets100` | same file |
| equilibrium polish | `Plant.trim` | [`src/+model/Plant.m`](@code/plant-class) |
| the assertions | `test_steady_state` | [`src/+test`](@code/tests) |
:::

Next: [Stability](@plant/stability) — what happens to these
equilibria when you stop holding their hand.
