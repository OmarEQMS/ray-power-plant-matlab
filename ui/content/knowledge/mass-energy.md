---
description: Control volumes, the two-state density–enthalpy node, the one-state pressure node, and a worked example straight from the model.
---

# Mass and energy balances

Most of the model's forty equations come from one recipe: draw a box
around a volume, count what crosses the boundary, divide by the storage.
This page derives the two standard "node" forms the thesis uses over and
over (its Appendix D), then walks a real one.

## The control volume

Fix a volume $V$ holding fluid of average density $\bar\rho$ and average
specific enthalpy $\bar h$. Flows $F_1$ (in, carrying $h_1$) and $F_2$
(out, carrying $h_2$) cross the boundary and heat $\dot Q$ arrives
through the walls. Conservation of mass and energy give:

::: equation Two-state node — mass (thesis eq. D-13)
$$\dot{\bar\rho} = \frac{F_1 - F_2}{V}$$
:::

::: equation Two-state node — energy (thesis eq. D-14)
$$\dot{\bar h} = \frac{F_1 h_1 - F_2 h_2 + \dot Q - (F_1 - F_2)\left(\bar h - \pdc{p}{\rho}{h}\right)}{V\left(\bar\rho - \pdc{p}{h}{\rho}\right)}$$
:::

The mass equation is exactly what you would guess. The energy equation
carries two correction terms that beginners omit and then wonder why
their pressures drift: because the volume is *fixed*, changing density
does compression work on the contents ($\partial p/\partial\rho$ term),
and the stored quantity is internal energy while flows carry enthalpy
($\partial p/\partial h$ term in the denominator). Both partial
derivatives come from the local
[property fit](@knowledge/steam-properties): with the fits' linear form
$p = a + (b\,h - c)\,\rho$, they are simply $\pdc{p}{h}{\rho} =
\tfrac{144}{778}\,b\rho$ and $\pdc{p}{\rho}{h} = \tfrac{144}{778}(b h -
c)$ — the $144/778$ being the [unit stitching](@knowledge/units) between
psia·ft³ and BTU.

A node carrying both equations stores the pair $(\bar\rho, \bar h)$ as
two states, and its pressure is *computed* from them. The model has four
such pairs: the circulator-turbine exhaust (`RCX`,`HCX`), the SG
discharge (`RSX`,`HSX`), the HP-turbine exhaust (`RHX`,`HHX`) and the
hot reheat header (`RHR`,`HHR`) — precisely the places where both
pressure *and* temperature dynamics matter downstream.

## The one-state shortcut

Where thermal changes are slow compared with pressure changes (a header
between two throttles), the thesis freezes enthalpy and keeps only mass:

::: equation One-state pressure node (thesis eq. D-15)
$$\dot{\bar p} = \frac{(F_1 - F_2)}{V}\,\pdc{p}{\rho}{\xi}$$
:::

evaluated along a constant-enthalpy (or entropy, or temperature) path
$\xi$. One state instead of two. The thesis's own error analysis found
the pressure response merely 11–23% slower than the full node —
acceptable — and used this form for eight states: `PHS`, `PCR`, `PCTI`,
`PGV1`, `PGV2`, `PHPI`, `PIP`, `PLP`.

## Worked example: the circulator-turbine exhaust node

Steam leaves the circulator turbine (flow `FCT`, enthalpy `HCTO`), is
joined by bypass steam (`FCB` at cold-reheat enthalpy), and is drawn off
by the reheat steam generator (`FRH` at the node's own enthalpy). From
[HeliumLoop.m](@code/helium-loop), verbatim:

```matlab
FXS    = FCT + FCB - bus.FRH;
d.RCX  = FXS/p.KCXV;
d.HCX  = (FCT*HCTO + FCB*HCR - bus.FRH*s.HCX ...
          - FXS*(187.75 + 0.7734*s.HCX))/(0.7734*s.RCX*p.KCXV);
```

Read it against eq. D-14 term by term: `FXS` is $F_1-F_2$; `KCXV` is the
volume (606 ft³); `187.75 + 0.7734*HCX` is $\bar h - \pdc{p}{\rho}{h}$
for this node's property fit, and `0.7734*RCX` is $\bar\rho -
\pdc{p}{h}{\rho}$. Nothing else is going on. Once you can do this read,
every node in [The Plant](@plant/overview) is the same five lines with
different constants.

::: caution
The numeric constants inside these node equations (187.75, 0.7734, …)
are *node-specific*, pre-evaluated from each location's property fit at
its operating neighborhood. Do not expect the same numbers at the SG
discharge node or the hot reheat header — and do not "unify" them; the
[fidelity rule](@code/conventions) keeps each node exactly as the
listing has it.
:::

## Moving boundaries — a preview

The once-through steam generator adds one twist: two of its "volumes"
(economizer, evaporator) have an end that *moves* — the point where
boiling starts, and the point where it completes. Differentiating a
balance over a region of varying length $\ell(t)$ produces extra terms
in $\dot\ell$, and the boundary position itself becomes a state. That
machinery gets its own treatment on the
[steam generator page](@plant/steam-generator); the balances there are
this page's equations plus the chain rule.

Next: [Steam, helium and property fits](@knowledge/steam-properties) —
where all those $p = a + (bh - c)\rho$ expressions come from.
