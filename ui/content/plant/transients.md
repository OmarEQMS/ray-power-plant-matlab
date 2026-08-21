---
description: Cases A through F — step each input at full load, watch twelve outputs, and read the physics in the shapes. The replication's dynamic benchmark.
---

# The six transient experiments

The thesis's Chapter 4 closes with a suite of open-loop step
experiments at 100% load: perturb one input by 5%, integrate, and plot
twelve outputs. These figures — with their printed numeric columns —
are the only dynamic "data" this never-built plant has, so they double
as the replication's [transient benchmark](@code/tests).

## The experimental design

All cases start from the trimmed 100% equilibrium. **Case A** is the
long look: two 800-second runs — RUN 1 steps the governor valves −5%,
RUN 2 steps rod insertion +5%, both at t = 40 s. **Cases B–F** are
200-second close-ups of single steps at t = 10 s:

| Case | Step | Exercises |
|---|---|---|
| B | −5% `AGV` | [governor valves / HP](@plant/main-steam) |
| C | +5% `LRE` | [reactor](@plant/reactor) |
| D | −5% `ACV` | [circulator control valve](@plant/helium-loop) |
| E | −5% `ACB` | [circulator bypass](@plant/helium-loop) |
| F | −5% `APT` | [feed pump](@plant/feedwater) |

The observed outputs are the twelve of the model: `NFP`, `WFP`, `PHS`,
`THS`, `PHPI`, `PCR`, `PCTO`, `NCT`, `GCC`, `CRE`, `THR`, `JGN`.

## Case B (and A RUN 1): close the throttle

Steam backs up: `PHS` rises 43 psi to 2458. `PHPI` — the
[flow meter](@knowledge/turbines) — drops abruptly with admitted flow,
then partially recovers. Residence time in the superheaters grows, so
`THS` climbs to ≈997 °F and `THR` to ≈1021 °F. And then the thesis's
best plot twist: `JGN` dips on the throttling, crosses back, and
settles ~7 MW *above* its starting point — hotter steam beats more
steam. Meanwhile the circulators feel the ripple through the cold
reheat cascade: `GCC` and `NCT` dip briefly, then rise (the CT's
pressure ratio improves). The reactor barely notices: `CRE` moves 0.2%.

## Case C (and A RUN 2): insert the rods

The reactor's own experiment. Flux prompt-jumps down to ≈0.79
([prompt-jump physics](@knowledge/nuclear)), then Doppler feedback
claws back to 0.911 as fuel cools. Every steam variable follows
downhill over minutes: `THS` −167 °F, `THR` −100 °F, `JGN` −93 MW —
the plant at reduced power with unchanged valve settings, which is why
main steam runs *cold*: the same water flow now carries less heat.
`PCTO` shows a slow low-frequency wobble on the way down — the
helium-loop/reheater interaction breathing — and the circulators slow
with the cooler, denser steam cascade.

## Cases D and E: poke the circulators

Small valve steps on `ACV` (admission) and `ACB` (bypass) re-balance
the [circulator shaft torque equation](@plant/helium-loop) within tens
of seconds: `NCT` and `GCC` shift by a fraction of a percent, `PCR` and
`PCTO` adjust a few psi, and essentially nothing propagates to the
reactor or the electrical output (`JGN` changes < 1 MW). The lesson is
architectural: the helium loop is a *stiff, self-regulating servo*
around the reactor — exactly the property that lets an operator steer
helium flow without touching everything else.

## Case F: starve the feed pump

−5% on `APT` and the [feed-pump turbine](@plant/feedwater) settles
5 rad/s slower, `WFP` 49 lbm/s lower. Three steam generators now
receive 4% less water with unchanged helium heat: superheat length
grows and `THS` soars to **1077 °F** — the largest excursion in any
experiment — with `THR` following to 1058 °F. `JGN` *rises* 17 MW on
steam quality. In a real plant, alarms; in the open-loop model, a
clean demonstration that feedwater flow is the steam-temperature
control knob of a once-through plant
([the SG's balance](@plant/steam-generator) made flesh).

::: metrics Endpoint samples (initial → final steady state)
| Output | Case B | Case C | Case F |
|---|---|---|---|
| `PHS` psia | 2415 → 2458 | 2415 → 2285 | 2415 → 2418 |
| `THS` °F | 950 → 997 | 950 → 783 | 950 → 1077 |
| `CRE` | 0.985 → 0.984 | 0.985 → 0.911 | 0.985 → 0.983 |
| `JGN` MW | 588 → 595 | 588 → 495 | 588 → 606 |
| `WFP` lbm/s | 1109 → 1088 | 1109 → 1112 | 1109 → 1060 |
| `NCT` rad/s | 708 → 720 | 708 → 672 | 708 → 748 |
:::

## How the replication scores itself

For every case, the suite compares each output's *delta* (final minus
initial) against the thesis printouts, within max(12%, an absolute
per-output floor) — deltas, because the trimmed equilibrium sits
[≈1% from the published point](@plant/steady-states) and offsets would
double-count that. All cases pass, with waveform shapes (the `PHPI`
undershoot-recovery, the flux prompt-jump, the slow `PCTO` dip)
visually reproduced in the plots the suite writes to `out/`.

## What was not run

No scram, no start-up, no load ramps, no closed-loop control — the
thesis names all four as future work and the repository inherits the
list (`docs/next_steps.md`), adding modern options like swapping the
1976 property fits for current standards behind the same interface.
The [property fits' validity range](@knowledge/steam-properties) and
the [valve-management simplification](@plant/main-steam) are the
technical gates to the ramp studies.

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| Cases B–F | `test_transients` | [`src/+test`](@code/tests) |
| Case A dual run | `test_case_A` | same package |
| step machinery | `test.util.simulateStep` | `src/+test/util.m` |
| thesis endpoint data | `SteadyState.transientEndpoints` | [`src/+model/SteadyState.m`](@code/steady-state) |
:::

That closes the plant tour. [The Code](@code/tour) section starts from
the top of the repository and reads every file.
