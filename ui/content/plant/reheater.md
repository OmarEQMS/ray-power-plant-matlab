---
description: The helium-heated reheater — two states, a weighted-density trick, and the film-coefficient term that decides the plant's stability trend.
---

# Reheat steam generator

Two states (22–23), the simplest heat exchanger in the plant — and the
home of the single most consequential modeling decision in the
replication. The reheat SG (steam generator) takes the circulator
turbines' exhaust and returns it to 1000 °F for the IP (intermediate
pressure) turbines, using primary helium as the heat source.

## Nuclear reheat

In a fossil unit, reheat happens in the furnace's gas path. Here the
reheater is the *first* bank the 1350 °F helium meets after the lower
plenum — reheat is done by the reactor itself. Placement first in the
gas path is deliberate: hot reheat must reach 1000 °F, hotter than the
main steam, so it needs the hottest helium. Whatever the reheater
takes (~82 MW(t) per loop), the [main SG](@plant/steam-generator)
downstream receives slightly cooled helium — the two exchangers are in
series and always negotiate.

## Two states, everything else algebra

Single-phase superheated steam, fixed length, so no
[moving boundaries](@plant/steam-generator): one bulk-steam enthalpy
state `HRH` and one tube-wall state `TRHM`, exactly the
[wall-plus-fluid pattern](@knowledge/heat-exchangers).

Two modeling tricks are worth reading closely:

- **Weighted density.** The reheater's steam density is not stored; it
  is interpolated, $R_{rh} = 0.4034\,R_{cx} + 0.5966\,R_{hr}$, between
  the upstream ([CT exhaust](@plant/helium-loop)) and downstream
  ([hot reheat header](@plant/reheat-turbine)) node states. The long
  unheated pipe from reheater to header is thus absorbed into the
  neighbors' storage rather than given states of its own.
- **Average-state outlet.** The outlet enthalpy comes from inverting
  the average: $H_{rho} = (H_{rh} - K_{rhh}H_{cx})/(1 - K_{rhh})$ —
  the bulk state is a weighted mean of inlet and outlet, so knowing
  the bulk and the inlet gives the outlet. The main SG uses the same
  device at both of its single-phase regions.

Flow through the bank is one-way ([check-valve style](@knowledge/flow-pressure)):
$F_{rh} = K_{rh}\sqrt{(P_{cto} - P_{hr})\,R_{rh}}$ when the CT exhaust
runs above the hot-reheat header, else zero.

## The film term that decides stability

The metal-to-steam heat flow uses the standard
[flow-dependent film](@knowledge/heat-exchangers):

::: equation Reheater steam-side heat transfer
$$Q_{rh} = \frac{K_{rhmf}\,(T_{rhm} - T_{rh})}{0.035 + 0.965\,(K_{rhf}/F_{rh})^{0.75}}$$
:::

Look at the exponent's argument: **design flow over actual flow**. As
load drops and `FRH` falls, the denominator grows and the conductance
*weakens* — physically correct for a convective film.

::: caution
The thesis scan prints this term in the *opposite* orientation,
$(F_{rh}/K_{rhf})^{0.75}$ — conductance improving as flow vanishes.
Implemented that way, the model's load-stability trend inverts and the
famous [instability below 75% load](@plant/stability) disappears.
Implemented physically, every published eigenvalue falls into place.
This was the decisive ambiguity of the whole replication; the model
carries it as the flag `QRH_DESIGN_OVER_FLOW = true` in
[Parameters.m](@code/parameters), with the reasoning logged in
`docs/csmp_listing.md`. A one-character transcription question, worth
the entire qualitative behavior of a power plant.
:::

On the helium side, the reheater introduces the shared film factor
`OPCHT` = $0.03 + 0.97(K_{pcg}/G_{cc})^{0.6}$ that the main SG reuses
for all three of its banks, and its gas outlet `TRHGO` is precisely the
main SG's gas inlet — the series coupling made explicit in code.

::: metrics One reheat SG at 100% load
| Quantity | Value |
|---|---|
| Steam flow `FRH` | ≈369 lbm/s per loop |
| In | CT exhaust: 651 psia, 1308 BTU/lbm (≈713 °F) |
| Out | hot reheat: ≈556 psia, 1519 BTU/lbm, 1000 °F |
| Duty | ≈82 MW(t) per loop |
| Helium side | 1332 °F in, `GCC` = 517.4 lbm/s |
| Wall temperature `TRHM` | 1014 °F |
:::

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| all algebra | `ReheatSteamGenerator.algebra` | [`src/+model/ReheatSteamGenerator.m`](@code/reheat-path) |
| the two states | `d.HRH`, `d.TRHM` | same file |
| the decisive film flag | `QRH_DESIGN_OVER_FLOW` | [`src/+model/Parameters.m`](@code/parameters) |
| weighted density / outlet | `RRH`, `HRHO` lines | `src/+model/ReheatSteamGenerator.m` |
:::

Next: [Main steam and the HP turbine](@plant/main-steam) — headers,
eight governor valves, and the machine that takes the first cut.
