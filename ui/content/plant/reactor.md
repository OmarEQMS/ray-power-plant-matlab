---
description: Graphite core inside a concrete vessel, two-group point kinetics, a two-zone thermal model, and the feedback that makes the reactor self-steadying.
---

# Reactor core

Six states, and the only nuclear physics in the plant: states 1–2 carry
the [delayed-neutron precursors](@knowledge/nuclear), states 3–6 the
fuel and moderator temperatures of a two-zone core thermal model.
Everything else about the reactor is algebra.

## The hardware

The core sits inside a **PCRV** (prestressed concrete reactor vessel) —
a massive concrete monolith that also contains the steam generators and
circulators, so the entire primary circuit lives in one block with no
external helium piping. The core itself is a cylinder of stacked
hexagonal **graphite** blocks; fuel is coated microspheres of thorium
and 93%-enriched uranium bonded into rods within the graphite. Control
is by rod pairs driven from above; a scram drives all rods fully in
within 25 seconds. Helium enters the top at ~600 °F, flows *down*
through the columns, and leaves at ~1350 °F into the lower plenum.

::: why
Graphite is the plant's character. It moderates the neutrons, it *is*
most of the core's ~10⁶ lbm of hot mass, and its enormous heat capacity
makes the reactor thermally sluggish and forgiving: power excursions
have minutes of thermal buffer, which is why this reactor's transients
look gentle compared with a water reactor's. The price appears at the
[stability analysis](@plant/stability): the core contributes some of
the slowest modes in an already-stiff plant.
:::

## Kinetics: two groups, prompt jump

The model uses [prompt-jump point kinetics](@knowledge/nuclear) with six
delayed-neutron groups lumped into two. Flux is algebraic; the two
precursor inventories are states:

::: equation Prompt-jump kinetics (thesis Table 3-1, App. A)
$$C_{re} = \frac{K_{relt}\,(K_{red1}C_{re1} + K_{red2}C_{re2})}{K_{reb1} + K_{reb2} - Z_{re}}, \qquad
\dot C_{re,i} = \frac{K_{reb,i}}{K_{relt}}\,C_{re} - K_{red,i}\,C_{re,i}$$
:::

`CRE` is normalized flux (0.985 at 100% load) and reactor power is
simply `QRE` proportional to it — 3000 MW(t) at `CRE` = 1.05. Net
reactivity `ZRE` sums three terms: the control-rod worth curve (an
`afgen` table over `LRE`, scaled by `KREZ` = 0.04), the quadratic
fuel-temperature fit (negative feedback), and the linear
moderator-temperature fit (positive) — all from the
[reactivity page](@knowledge/nuclear), evaluated at zone-averaged
temperatures.

## The two-zone thermal model

The core splits into upper and lower halves. Fission heat deposits 55%
in the upper zone (`KREQ`), 45% in the lower; each zone has a fuel node
and a moderator node in series, and the moderator hands heat to the
helium:

::: equation Zone thermal balances (per zone i)
$$K_{refc,i}\,\dot T_{ref,i} = Q_{re,i} - K_{refm,i}(T_{ref,i} - T_{rem,i}), \qquad
K_{remc,i}\,\dot T_{rem,i} = K_{refm,i}(T_{ref,i} - T_{rem,i}) - Q_{remg,i}$$
:::

Fuel runs hottest (1710 °F average in the lower zone at full power),
moderator cooler (1429 °F), helium coolest — the temperature ladder
heat must descend. Note the asymmetry of the time constants: fuel heat
capacity `KREFC` is ~4890 per zone, moderator `KREMC` is 1.44·10⁵ —
thirty times larger. Fuel responds to a power change in seconds
(driving the fast Doppler feedback); the graphite follows over many
minutes.

## Helium side: pure algebra

Because helium stores [negligible heat in the core](@plant/overview),
its temperatures are computed algebraically by the
[lumped counterflow relations](@knowledge/heat-exchangers): given inlet
temperature `TREGI` (the compressor discharge, a quantity of the
[helium loop](@plant/helium-loop)) and total core flow `GRE = 6*GCC`,
the model solves each zone's gas outlet in closed form, with the
gas-film conductance scaling as $(K_{pcg}/G_{cc})^{0.8}$. The final
outlet `TREGO` (~1333 °F) feeds the lower-plenum lag state `TRHGI` —
which is where the [next page](@plant/helium-loop) picks up the story.

::: metrics The reactor at 100% load
| Quantity | Value |
|---|---|
| Thermal power `QRE` | 3000 MW(t) × `CRE` ≈ 2956 MW(t) |
| Normalized flux `CRE` | 0.9853 (heat balance: 0.9800) |
| Fuel temperatures (upper/lower) | 1413 / 1710 °F |
| Moderator temperatures | 1080 / 1429 °F |
| Helium in → out | 590 → 1333 °F (heat balance: 1340 °F) |
| Rod insertion `LRE` | 0.400 pu (rods withdraw as load rises) |
| Power split upper:lower | 55 : 45 (fixed) |
:::

## What the experiments show

The rod-step experiment ([Case C](@plant/transients), +5% insertion) is
this component's signature: flux prompt-jumps down to ~0.79, then fuel
cools, Doppler feedback returns reactivity, and flux recovers to 0.911
over several minutes — the two-timescale shape that
[prompt-jump kinetics](@knowledge/nuclear) predicts. Conversely, the
steam-side experiments (Cases B, D, E, F) barely move the flux at all:
the reactor only feels the steam plant through slow moderator- and
helium-temperature drifts, an insulation provided by all that graphite.

::: caution
The rod-worth lookup table was transcribed from a figure scan
(12 points, Fig A-1); its rounding leaves a net reactivity offset of
about −7·10⁻⁵ at the published 100% state, which shows up as `CRE`
sitting 1.4% below the thesis value. All other Table 4-2 quantities
reproduce to ≤ 0.04%. The [verification page](@code/tests) carries the
tolerance bookkeeping.
:::

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| kinetics + reactivity | `Reactor.algebra` | [`src/+model/Reactor.m`](@code/reactor) |
| zone thermal balances | `Reactor.derivs` | `src/+model/Reactor.m` |
| rod worth table | `RODPOS_x/_y` + `model.afgen` | [`src/+model/Parameters.m`](@code/parameters) |
| kinetics constants | `KREB1/2`, `KRED1/2`, `KRELT` | `src/+model/Parameters.m` |
| helium-side algebra | `OREG1/2`, `TREG1O`, `TREGO` lines | `src/+model/Reactor.m` |
:::

Next: [Helium loops and circulators](@plant/helium-loop) — the machines
that make eleven million pounds of helium per hour move.
