---
description: Six steam-driven circulators in series with the main cycle — the compressor map, the choked turbine, the shaft, and seven states of plumbing.
---

# Helium loops and circulators

Seven states (7–13) describe how helium gets moved and how the steam
that moves it gets managed. This is the plant's most distinctive
subsystem: the circulators are powered by the *main steam cycle
itself*, in series between the HP (high pressure) turbine and the
reheaters.

## The circuit

Each of the six identical loops: helium leaves the lower plenum at
~1350 °F, passes the [reheat SG](@plant/reheater), an unheated inner
duct, the [main SG](@plant/steam-generator), an unheated outer duct,
and reaches the **circulator compressor** (CC) at ~590 °F, which
discharges it back to the upper plenum. The compressor is a single-stage
axial machine on a common shaft with its drive: a **single-stage
impulse steam turbine** (CT) fed from the cold reheat header. Two
valves manage each CT:

- the **control valve** `ACV` (input 3) throttles steam *into* the
  turbine — the main handle on helium flow;
- the **bypass valve** `ACB` (input 4) shunts steam *around* the
  turbine straight to the reheater — it maintains the pressure cascade
  when the turbine needs less steam than the reheat cycle must pass.

At full load the bypass carries only 12.6 lbm/s against the turbine's
355.9; at 50% load the split shifts dramatically (`ACB` opens from 0.08
to 0.63 pu) because the reheat steam must keep flowing even as the
circulators throttle back.

## The seven states

| State | What it stores |
|---|---|
| `PCR` | cold-reheat pressure upstream of the valves ([1-state node](@knowledge/mass-energy)) |
| `PCTI` | CT inlet pressure between valve and nozzle |
| `RCX`, `HCX` | CT exhaust node — density and enthalpy ([2-state node](@knowledge/mass-energy)) |
| `NCT` | the circulator shaft speed ([torque balance](@knowledge/pumps-compressors)) |
| `TCCI` | helium temperature at the compressor inlet (outer-duct lag) |
| `TRHGI` | helium temperature in the lower plenum (hot-leg lag) |

The two temperature lags are the loop's only helium dynamics —
[assumption 4](@plant/overview) removed everything else — and both
exist partly to [break algebraic loops](@knowledge/states-odes) between
the steam generators, the compressor and the reactor.

## Compressor: flow in closed form

Given shaft speed and inlet temperature, loop flow comes from the
[analytically-solved compressor map](@knowledge/pumps-compressors):
match the axial stage's pressure rise against the loop's friction and
solve the quadratic once. The result, `GCC` ≈ 517.4 lbm/s per loop at
rated conditions, reproduces the heat-balance value to four digits.
Compression heats the helium from 590 to ~600 °F — that warmed
discharge `TCCO` *is* the reactor's inlet temperature `TREGI`.

## Turbine: choked almost always

The CT is an impulse machine living across a hefty pressure ratio
(907 → 651 psia at full load — just above the
[critical ratio](@knowledge/flow-pressure) for $k = 1.29$), so its
nozzle spends its life at or near choking: flow follows `PCTI` nearly
linearly and barely feels the exhaust. Work comes from the
[isentropic-drop kit](@knowledge/turbines): entropy at the inlet,
ideal exhaust enthalpy at `PCTO`, efficiency
$0.85 - 2.2(1 - N/\sqrt{\Gamma})^2$ — with $N$ *not* fixed here: this
shaft floats, and its efficiency curve is part of the dynamics.

::: equation The circulator shaft
$$K_{ctj}\,\dot N_{ct} = \frac{778\,F_{ct}\,\Delta h_{ct}}{N_{ct}} - X_{cc} - 200\left(\frac{N_{ct}}{N_0}\right)^{1.7}$$
:::

Turbine torque minus compressor torque minus friction-windage. The
shaft is light (`KCTJ` ≈ 10.6): after a valve step, `NCT` settles to a
new equilibrium within roughly half a minute —
[Cases D and E](@plant/transients) are exactly this experiment.

## The cascade bookkeeping

Steam arrives from the HP exhaust (`FCR`, set by the
[cold-reheat node](@plant/main-steam)) and leaves through valves and
nozzle (per BOP set: `3*(FCV+FCB)` — three loops per set, the
[factor-of-three convention](@knowledge/units)). The exhaust node
(`RCX`, `HCX`) collects turbine and bypass steam at their different
enthalpies — the bypass steam skipped the turbine and kept its energy,
which is why `HCX` *rises* when the bypass opens — and hands both to
the [reheat SG](@plant/reheater) at pressure `PCTO`, computed from the
node pair by its [property fit](@knowledge/steam-properties).

::: metrics One helium loop at 100% load
| Quantity | Value |
|---|---|
| Helium flow `GCC` | 517.4 lbm/s (heat balance: 517.7) |
| Compressor inlet / discharge | 590.2 °F / ≈600 °F |
| Shaft speed `NCT` | 707.8 rad/s (≈6760 rpm) |
| CT steam flow `FCT` / bypass `FCB` | 355.9 / 12.6 lbm/s |
| Pressures `PCR` → `PCTI` → `PCTO` | 937 → 907 → 651 psia |
| Control / bypass valve | `ACV` 1.016, `ACB` 0.080 pu |
:::

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| compressor + `PCTO` | `HeliumLoop.compressorAlgebra` | [`src/+model/HeliumLoop.m`](@code/helium-loop) |
| valves, nozzle, shaft, nodes | `HeliumLoop.derivs` | `src/+model/HeliumLoop.m` |
| closed-form flow constants | `0.031315`, `0.015168` lines | `src/+model/HeliumLoop.m` |
| plenum/duct lags | `d.TRHGI`, `d.TCCI` | `src/+model/HeliumLoop.m` |
| nozzle constants | `KCT1`, `KCT2` (derived from `KCTK`) | [`src/+model/Parameters.m`](@code/parameters) |
:::

Next: [Once-through steam generator](@plant/steam-generator) — the
component the whole thesis orbits.
