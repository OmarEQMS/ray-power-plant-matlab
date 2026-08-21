---
description: Films, flow-dependent conductances, tube walls as states, counterflow gas chains, and the moving-boundary treatment of a boiling tube.
---

# Heat exchangers and boiling

Between the 1350 °F helium and the 950 °F steam stand tube walls, and
across every wall the same three-layer question: how fast does heat move
gas → metal → fluid? This page builds the model's heat-transfer
vocabulary, then the moving-boundary idea that its centerpiece component
depends on.

## Films and conductances

Convective heat transfer across a surface is $\dot Q = O\,(T_{hot} -
T_{cold})$, where the conductance $O$ (BTU/s·°F; the thesis's letter for
these is `O`) bundles area and the **film coefficient** — the thin
boundary layer of slow fluid that provides most of the resistance.
Films thin as flow rises; classic turbulence correlations give
$O \propto F^{0.8}$ for fluids in tubes and $\approx F^{0.6}$ for gas
crossing tube banks. The model writes these as *ratios to design flow*,
e.g. for the helium side of every bank:

::: equation Helium-side film factor (shared by SG and reheater)
$$O_{gas} = \frac{K_{geom}}{0.03 + 0.97\,(K_{pcg}/G_{cc})^{0.6}}$$
:::

At design flow ($G_{cc} = K_{pcg}$) the denominator is 1 and $O =
K_{geom}$; halve the flow and the conductance falls to ~65%. The small
constant term (0.03) is the part of the resistance that does not depend
on flow (metal conduction, fouling). Water and steam sides use the same
pattern with exponents 0.8–0.85. **This flow-dependence is dynamics,
not detail**: it is how a feedwater change alters steam temperature,
and one such term — the reheater's — turns out to
[decide the plant's stability trend](@plant/reheater).

## The wall is a state

Tube metal stores real energy, and its time constant (mass × specific
heat ÷ conductance, tens of seconds) sits exactly in the band the model
cares about. So every heated bank carries a wall-temperature state
$T_m$ with the two-film balance:

::: equation Wall energy balance
$$C_m \dot T_m = \dot Q_{gas\to m} - \dot Q_{m\to fluid} = O_g (T_g - T_m) - O_f (T_m - T_f)$$
:::

The model has four: economizer `TSG2M`, evaporator `TSG4M`, superheater
`TSG6M`, reheater `TRHM` — plus the core's moderator states playing the
same role for fuel → helium. The wall states are the plant's thermal
"flywheels": they are why steam temperature answers a helium change
with a lag of half a minute, not instantly.

## Counterflow without PDEs

Helium enters each steam generator hot at the steam-outlet end and
leaves cool at the feedwater end — **counterflow**, the arrangement
that keeps the temperature difference alive along the whole length. A
faithful treatment is a PDE (partial differential equation) along the
tube; the model lumps it: for each bank, the *gas temperature drop* is
computed algebraically from an energy balance between the gas stream
and that bank's wall,

$$G c_p (T_{g,in} - T_{g,out}) = O_g\,(\bar T_g - T_m), \qquad
\bar T_g = \tfrac{1}{2}(T_{g,in} + T_{g,out}),$$

solved for $T_{g,out}$ in closed form. Chaining the banks in the gas's
flow order — reheater, then superheater, evaporator, economizer — gives
the little cascade of `TSG5G`, `TSG3G`, `TSG1G` lines you will meet in
[MainSteamGenerator.m](@code/steam-generator). The gas holds no state
anywhere in this chain: helium's heat capacity is so small that its
temperature profile follows the walls quasi-statically
([assumption 4](@plant/overview) of the model).

## Boiling, and the moving-boundary idea

Inside a once-through tube, feedwater heats to saturation, boils to dry
steam, then superheats — three regimes in series *in the same pipe*,
with wildly different heat-transfer character (nucleate boiling is so
effective the model treats the evaporator's fluid-side film as
constant; single-phase films use the flow laws above).

The classical trick — used by Ray and now standard for once-through
boilers — is to model **three lumped regions with moving boundaries**:

- the **economizer** from inlet to the *start-of-boiling point*
  $\ell_{13}$ (a state, `LSG13`);
- the **evaporator** from there to the *dry-out point* $\ell_{15}$
  (a state, `LSG15`);
- the **superheater** from dry-out to the fixed outlet
  ($\ell_{57} = L - \ell_{15}$, algebraic).

Each region keeps ordinary [lumped balances](@knowledge/mass-energy),
but written over a length that changes, so boundary-motion terms
$\propto \dot\ell$ appear and couple neighboring regions. Physically the
boundaries *are* the plant's response: feed more water and boiling
starts later — $\ell_{13}$ grows, the superheater shortens, steam
temperature falls. The full derivation lives on the
[steam generator page](@plant/steam-generator); it is the most
intricate — and most consequential — mathematics in the plant, the
component whose internal feedback
[destabilizes the whole unit at low load](@plant/stability).

Next: [Steam turbines](@knowledge/turbines) — the machines those
carefully-made steam conditions exist to feed.
