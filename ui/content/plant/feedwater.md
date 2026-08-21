---
description: Condenser, heaters, deaerator, the turbine-driven feed pump, and the momentum-carrying feedwater line — five states closing the loop.
---

# The feedwater train

Five states (36–40) return the water: two for heating and storage
(`THTS`, `HDA`), three for pumping and delivery (`NFP`, `WFP`, `HSG1`).
Unglamorous, but wired into everything — the feedwater states include
both the *fastest* mode in the plant and the pathway by which the
[SG instability](@plant/stability) closes its loop.

## Condenser: a fixed floor

The model holds the condenser at constant state — 1.125 psia, condensate
at 73.8 BTU/lbm — assuming cooling water is regulated for constant
back-pressure. No states; the structure would allow reviving the
condenser enthalpy as a state, but none of the thesis studies need it.
Idealized level controllers are assumed throughout the train, which
eliminates the water-inventory free integrators a drum plant would
carry.

## Heating: one lumped heater and a deaerator

The real train — gland steam heater, drain cooler, three LP (low
pressure) heaters — lumps into **one** shell whose saturation
temperature is state `THTS`: extraction steam `FHT` (from
[`PLP`](@plant/reheat-turbine)) condenses on the shell side, condensate
`WHT` warms in the tubes to `0.993·THTS`. Then the **deaerator**, a
direct-contact heater where IP extraction steam (`FDA`) mixes straight
into the water while stripping dissolved gases; its storage tank's
saturated-water enthalpy is state `HDA`, and its
[energy balance](@knowledge/mass-energy) collects three streams —
heater condensate, `FDA`, and the small HP-exhaust bleed `FHPDA`. The
deaerator is the train's flywheel: `KDAV` = 6818 ft³ of stored water
make `HDA` one of the plant's slower states, smoothing every upstream
disturbance before the feed pump drinks it.

## Pumping: a turbine-driven feed pump

Two cascaded centrifugal pumps on one shaft, driven by an auxiliary
steam turbine on IP extraction — a common arrangement at this scale
because a feed pump this size (≈16 MW) is cheaper to drive with steam
than through a motor. Three interacting pieces from the
[machinery toolkit](@knowledge/pumps-compressors):

- **Pump**: [homologous curves](@knowledge/pumps-compressors) give head
  `LFP` and efficiency from (`WFP`, `NFP`); discharge ≈3195 psia at
  rated point.
- **Turbine**: valve `APT` (input 5) admits `FPT` from `PIP`,
  expanding to condenser pressure with the
  [efficiency curve](@knowledge/turbines) $(0.806, 3.91)$ — the
  steepest in the plant, so this machine hates running off-speed.
- **Shaft**: `NFP` from the [torque balance](@knowledge/pumps-compressors),
  inertia `KFPJ` = 160.

## The feedwater line: real momentum

The delivery from deaerator to the SG (steam generator) inlets is the
one place the model keeps [flow inertia](@knowledge/flow-pressure):
1100 ft of header plus the economizer's water column, so `WFP` is a
state obeying Newton, not an algebraic flow. Its equation balances pump
pressure against the SG's saturation-boundary pressure `PSG3`, pipe and
trim-valve friction (`ASGV`, input 6, fixed at 0.9 — its margin exists
to add hydraulic resistance for low-load stability), and — the subtle
term — the *changing column length*: the boundary motion `DLSG13`
appears directly in $d(F\ell)/dt$. This is the stiff end of the plant
(eigenvalue ≈ −17 1/s), and it is bolted straight onto the SG's slowest
dynamics — a 4000:1 timescale marriage in one equation.

Finally `HSG1`, the enthalpy actually arriving at the SG, follows the
pump discharge through a first-order transport lag whose time constant
is the line's transit time over four — the thesis's standard lag-for-delay
approximation.

::: metrics The train at 100% load (per BOP set)
| Quantity | Value |
|---|---|
| Condensate `WHT` | ≈1047 lbm/s from 1.125 psia |
| Heater: `THTS` / extraction `FHT` | 305 °F / 183.9 lbm/s |
| Deaerator: `TDA` / `FDA` | 363 °F / 58.5 lbm/s |
| Feed pump: `WFP` at `NFP` | 1109 lbm/s at 520.6 rad/s |
| Pump discharge / SG inlet enthalpy | 3195 psia / 346.7 BTU/lbm |
| FP turbine steam `FPT` | 44.8 lbm/s |
:::

## What the experiments show

[Case F](@plant/transients) (−5% `APT`) is the train's own test: the
pump-turbine slows 5 rad/s, `WFP` falls ~49 lbm/s, and the
under-fed SGs over-superheat — `THS` climbs 127 °F to 1077 °F, the
largest temperature excursion in any thesis experiment. In every other
case the train is a quiet stabilizer: watch `NFP` barely dip while
`WFP` re-settles through the pump curves.

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| condenser, heater, deaerator | `FeedwaterHeating.algebra/derivs` | [`src/+model/FeedwaterHeating.m`](@code/feedwater) |
| pump, FP turbine, shaft | `FeedwaterPumping.compute` | [`src/+model/FeedwaterPumping.m`](@code/feedwater) |
| momentum line | `d.WFP` expression | `FeedwaterPumping.m` |
| transport lag | `OFHH`, `d.HSG1` | `FeedwaterPumping.m` |
| trim valve | `KSGFV/ASGV^2` friction term | `FeedwaterPumping.m` |
:::

Next: [Steady states, 50–100% load](@plant/steady-states) — the
operating map all these components share.
