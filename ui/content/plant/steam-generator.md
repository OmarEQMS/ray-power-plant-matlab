---
description: The three-region moving-boundary model of the once-through boiler — eight states, the derivative cascade, and the seed of the plant's instability.
---

# Once-through steam generator

Eight states (14–21), the plant's most intricate component, and the
reason the thesis exists twice over: its moving-boundary treatment
became a widely-cited reference model for once-through boiler dynamics
(Ray & Bowman, ASME 1976), and its internal feedback is what
[destabilizes the plant at low load](@plant/stability).

## Once-through means no drum

A drum boiler recirculates water through its evaporator many times,
storing an enormous saturated inventory that buffers every transient. A
**once-through** SG (steam generator) has none of that: feedwater enters
one end of a long tube, superheated steam leaves the other, single pass.
Compressed water at ≈2500 psia heats to saturation, boils dry, and
superheats — [three regimes in series](@knowledge/heat-exchangers) in
349 ft of counterflow tubing, helium on the shell side. No drum means
fast response and no bulky vessel inside the PCRV (prestressed concrete
reactor vessel) — and it means the *location where boiling happens* is
a dynamic quantity the model must track.

## Three regions, two moving boundaries

Number the stations 1 (feed inlet), 3 (start of boiling), 5 (dry-out),
7 (outlet). The regions and their eight states:

| Region | Span | States |
|---|---|---|
| Economizer (compressed water) | 1→3, length `LSG13` | `LSG13`, `USG2`, `TSG2M` |
| Evaporator (two-phase) | 3→5, `LSG15 − LSG13` | `LSG15`, `TSG4M`, `RSG5` |
| Superheater (dry steam) | 5→7, `KSGL − LSG15` | `USG6`, `TSG6M` |

Boundary positions are states; boundary *conditions* are saturation
physics: at station 3 the water is exactly saturated liquid, at
station 5 exactly saturated vapor, both fully determined by local
pressure through the [saturation fits](@knowledge/steam-properties).
Each region keeps a [mass and an energy balance](@knowledge/mass-energy)
written over its varying length, plus a
[tube-wall state](@knowledge/heat-exchangers); the wall picks up helium
heat through a $(K_{pcg}/G_{cc})^{0.6}$ film and hands it to the fluid
through flow-dependent films of its own (boiling: effectively constant).

::: equation The economizer boundary (mass balance with a moving end)
$$\dot\ell_{13} = \frac{W_{sg1} - W_{sg3}}{K_{sga}\,(\rho_2 - \rho_3)}$$
:::

Feed more water than the boiling front consumes and the front retreats
($\ell_{13}$ grows — more tube spent heating water, less superheating
steam). This one derivative then appears inside *every other* SG
equation — the model literally computes `DLSG13` first and threads it
through the energy balances, the evaporator, and even the
[feedwater line's momentum equation](@plant/feedwater), whose moving
column length is $\ell_{13}$ itself.

## Interior flows: friction, not valves

Between the regions, flow follows pressure gradients through tube
friction — [orifice-law style](@knowledge/flow-pressure) with the
region length in the denominator, e.g. the boundary flow
`WSG3` $\propto \sqrt{(P_{sg3}-P_{sg5})\,\rho / \ell_{35}}$. The
discharge pressure ties to the SX node (`PSX` from `RSX`,`HSX` — the
[main-steam page](@plant/main-steam)'s first states), so the SG's
hydraulics and the header's dynamics are directly coupled. On the gas
side, the [counterflow chain](@knowledge/heat-exchangers) marches the
helium temperature through superheater, evaporator, economizer
(`TSG5G`, `TSG3G`, `TSG1G`) — that last one being the temperature the
[compressor inlet lag](@plant/helium-loop) relaxes toward.

## Why this component destabilizes the plant

The mechanism, in one paragraph. At low load, flows drop; the
water-side films weaken, and the balance of heat delivered along the
tube shifts. A small *increase* in discharge enthalpy `HSX` pushes the
dry-out point upstream (longer superheater), which lowers frictional
resistance in the two-phase region and lets flow redistribute in a way
that — through pressure at the SX node and the feedwater line's
response — feeds *more* heat per pound into the steam: positive
feedback around the boiler-header-feedwater loop. Above ~75% load the
loop gain stays below one and the mode is a slow stable drift; below,
it crosses, and the plant's slowest eigenvalue walks into the right
half-plane. The thesis traced the unstable mode to `HSX` explicitly
(its App. H eigenvector tables). Numbers on the
[stability page](@plant/stability).

::: metrics One SG at 100% load (six per plant, three per BOP set)
| Quantity | Value |
|---|---|
| Feed / steam flow `WSG1` | 369.8 lbm/s (= `WFP`/3) |
| Water in | 347 BTU/lbm at ≈2500 psia |
| Steam out | 950 °F, 2415 psia class (1426 BTU/lbm) |
| Tube length / regions | 349 ft = 175.9 econ + 81.8 evap + 91.3 superheat |
| Helium side | 517.4 lbm/s, 1333 → ≈590 °F |
| Duty | ≈ 420 MW(t) per SG |
:::

::: caution
Four of the model's scan-ambiguity decisions live in this file's
equations (boundary-term denominators, an evaporator sign group, the
`TSG6` fit choice, a wall-equation term) — each resolved by requiring
the published steady states, eigenvalues *and* transients to reproduce,
and each kept as a documented flag in
[Parameters.m](@code/parameters). The [conventions page](@code/conventions)
explains the resolution protocol; `docs/csmp_listing.md` in the
repository records the raw evidence.
:::

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| everything on this page | `MainSteamGenerator.compute` | [`src/+model/MainSteamGenerator.m`](@code/steam-generator) |
| the derivative cascade | `DLSG13 → DUSG2 → DRSG5 → DLSG15 → …` | same file |
| saturation fits | `RSG3/TSG3/PSG3`, `TSG5/HSG5/PSG5` lines | same file |
| geometry/film constants | `KSGL`, `KSGA`, `KSGGM*`, `KSGMF*` | [`src/+model/Parameters.m`](@code/parameters) |
| ambiguity flags | `OSG15_USE_L13`, `TSG4M_HAS_OSG15` | `src/+model/Parameters.m` |
:::

Next: [Reheat steam generator](@plant/reheater) — the SG's small,
single-phase sibling with an outsized role in the stability story.
