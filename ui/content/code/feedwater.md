---
description: Deaerator saturation algebra, the pump and its turbine, and a line-by-line walk of the feedwater momentum equation — the model's hairiest expression.
sourceFile:
  - src/+model/FeedwaterHeating.m
  - src/+model/FeedwaterPumping.m
---

# FeedwaterHeating.m and FeedwaterPumping.m

Two files, five states, and the one expression in the model that
everyone needs walked through once. Physics:
[feedwater train page](@plant/feedwater).

## FeedwaterHeating: saturation states and extraction flows

`algebra` evaluates the deaerator's saturation triple (`PDA`, `TDA`,
`RDA`) from the enthalpy state `HDA` via
[quadratic fits](@knowledge/steam-properties), then the two one-way
extraction flows (`FDA` from `PIP`, `FHT` from `PLP`) and the
condensate-pump/heater chain. `derivs` holds two energy balances: the
heater shell (`d.THTS`) and the deaerator —

```matlab
d.HDA  = (bus.WHT*(bus.HHT - s.HDA) + bus.FDA*(bus.HIP - s.HDA) ...
          + bus.FHPDA*(bus.HHPO - s.HDA)) ...
         /(p.KDAV*(bus.RDA - .1851*(1.336e-2*s.HDA - 2.645)));
```

Three streams, each weighted by its enthalpy distance from the stored
water, over volume times the [node-correction factor](@knowledge/mass-energy)
— here $\rho - \pdc{p}{h}{\rho}$ with the derivative taken along the
*saturation* line (the `.1851*(…)` term is `dPDA/dHDA` times 144/778).

## FeedwaterPumping: pump, turbine, shaft

The [homologous pump curves](@knowledge/pumps-compressors) and the
[FP-turbine expansion](@knowledge/turbines) appear verbatim from the
listing, ending in the torque balance `d.NFP`. One line worth pausing
on:

```matlab
FPT  = p.KPT*u.APT/sqrt(p.KPT31 + (p.KPT23 + p.KPT12)*u.APT^2)*s.PIP;
```

The FP-turbine's admission is a valve *in series with* fixed nozzles;
composing the two restrictions gives this saturating-in-`APT` form —
open the valve wide and the nozzles take over the metering.

## The momentum equation, walked

The model's densest expression, `d.WFP`, is
[Newton for the feedwater column](@knowledge/flow-pressure):

```matlab
d.WFP = (PFP - bus.PSG3 ...
         - OFPVW^2*(p.KSG2F*s.LSG13*p.KSGR2/(p.KSGL13*bus.RSG2) ...
                    + p.KDAR/bus.RDA*(p.KFHF + p.KSGFV/u.ASGV^2))) ...
        /(s.LSG13/3/p.KSGA + p.KFHL/p.KFHA)*32.2*144 ...
        - bus.DLSG13*s.WFP/(s.LSG13 + p.KFHL*p.KSGA*3/p.KFHA);
```

Term by term:

- **`PFP - PSG3`** — driving head: pump discharge minus the pressure
  at the boiling boundary (the column physically ends where boiling
  starts).
- **`OFPVW^2*(...)`** — friction, scaled by flow squared: one term for
  the economizer tubes (proportional to the *current* economizer
  length `LSG13`) and one for the header pipe plus the trim valve —
  note `KSGFV/ASGV^2`: the [trim valve](@plant/feedwater)'s resistance
  rises as it closes.
- **`/(LSG13/3/KSGA + KFHL/KFHA)`** — the column's inertance
  $\sum \ell/A$: header pipe plus economizer (per-SG area × 3
  [parallel SGs](@knowledge/units)); `*32.2*144` converts
  [psi to lbm-ft units](@knowledge/units).
- **`- DLSG13*WFP/(…)`** — the moving-boundary term: the column
  lengthens as the economizer grows, and $d(F\ell)/dt$ pays for it.

Below it, the transport lag: `OFHH` is the line's fill mass over flow,
over four — the thesis's quarter-transit-time
[lag-for-delay](@plant/feedwater) — giving `d.HSG1 = (HFP - HSG1)/OFHH`.

::: code-map The two files at a glance
| Piece | Feeds |
|---|---|
| `PDA`, `RDA` | FP suction (NPSH), momentum friction |
| `FDA`, `FHT` | [`ReheatTurbine`](@code/reheat-path) pressure nodes |
| `WHT` | heater balance, `d.HDA` |
| `d.NFP`, `d.WFP`, `d.HSG1` | states 38–40; `WSG1 = WFP/3` into the [SG](@code/steam-generator) |
:::

Next: [Plant.m](@code/plant-class) — the orchestrator that turns eight
files into one $f(x,u)$.
