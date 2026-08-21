---
description: Two methods bracketing the causal sweep — the closed-form compressor first, then valves, choked nozzle, shaft and four nodes on the way out.
sourceFile: src/+model/HeliumLoop.m
---

# HeliumLoop.m

Split deliberately in two: `compressorAlgebra` runs *first* in the
[causal sweep](@code/tour) (everything downstream needs helium flow and
the core inlet temperature), while `derivs` runs near the end (the
turbine side needs `FCR` and `FRH`, which the steam files compute in
between). Physics: [helium loop page](@plant/helium-loop).

## compressorAlgebra: flow, work, discharge, exhaust pressure

```matlab
TCCU = (s.TCCI+460)/p.KCCT;
NCTU = s.NCT/p.KCTN;
OCC1 = p.KCC/TCCU/RPC/p.KCCP + 0.049;
GCCU = NCTU*(0.031315 + sqrt(0.031315^2 + 0.015168*OCC1))/OCC1;
GCC  = GCCU*p.KCCG/sqrt(TCCU);
```

Normalize temperature and speed, fold loop friction into `OCC1`, and
apply the [analytically-solved compressor map](@knowledge/pumps-compressors).
Then efficiency, torque `XCC`, and the discharge temperature:

```matlab
TCCO = (s.TCCI+460)*(1+PCC/p.KCCP)^.4 ...
       + XCC*s.NCT*(1-ECC)/(p.KUNJ*p.KPCCP*GCC) - 460;
PCTO = 2.12 + (1.2245*s.HCX - 1014.36)*s.RCX;
```

`TCCO` is isentropic compression heating (the `^.4` is helium's
$(\gamma-1)/\gamma$) plus the inefficiency dumped into the gas — and it
goes on the bus as `TREGI`, the reactor's inlet. The last line computes
the CT exhaust pressure from the node pair — parked here so every later
file finds `PCTO` ready.

## derivs: the steam side of the circulator

In order: valve flows `FCV`/`FCB`
([reversible orifice laws](@knowledge/flow-pressure)); the
[choked/subsonic nozzle](@knowledge/flow-pressure) branch:

```matlab
X1 = bus.PCTO/s.PCTI;
if X1 >= 1,          OCT = 0;
elseif X1 <= p.KCT1, OCT = 1;      % choked
else, OCT = p.KCT2*sqrt(X1^(2/p.KCTK) - X1^((p.KCTK+1)/p.KCTK));
end
FCT  = p.KCT*OCT*sqrt(s.PCTI*RCTI);
```

then the [expansion work path](@knowledge/turbines) — entropy fit at
the inlet, ideal exhaust enthalpy at `PCTO`, the floating-speed
efficiency curve, torque — and the shaft balance
`d.NCT = (XCT - XCC - friction)/KCTJ`.

## Four nodes and two lags

```matlab
d.PCR  = (bus.FCR - 3*(FCV+FCB))*(1.2212*HCR-1013)/p.KCRV;
d.PCTI = (FCV - FCT)*(1.2212*HCR-1013)/p.KCTV;
FXS    = FCT + FCB - bus.FRH;
d.RCX  = FXS/p.KCXV;
d.HCX  = (FCT*HCTO + FCB*HCR - bus.FRH*s.HCX ...
          - FXS*(187.75 + 0.7734*s.HCX))/(0.7734*s.RCX*p.KCXV);
```

Two [one-state pressure nodes](@knowledge/mass-energy) (note the
`3*` [per-set factor](@knowledge/units)), then the full
[two-state exhaust node](@knowledge/mass-energy) — the site's worked
example, mixing turbine and bypass streams at different enthalpies.
Last, the two helium temperature lags `d.TRHGI` and `d.TCCI`, each a
first-order relaxation of a plenum/duct gas volume toward the
temperature its neighbor delivers — the states that
[break the primary side's algebraic loops](@knowledge/states-odes).

::: code-map This file at a glance
| Piece | Feeds |
|---|---|
| `GCC`, `TREGI` | [`Reactor`](@code/reactor), both SG files |
| `PCTO` | [`ReheatSteamGenerator`](@code/reheat-path) flow law |
| `FCV+FCB` demand | `PCR` node ↔ [`MainSteamSystem`](@code/main-steam)'s `FCR` |
| exhaust node (`RCX`,`HCX`) | reheater inlet state |
| `d.NCT` | output 8 and the whole loop's authority |
:::

Next: [MainSteamGenerator.m](@code/steam-generator) — the model's
biggest file and densest ten minutes of reading.
