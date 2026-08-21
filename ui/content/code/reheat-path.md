---
description: Two short files covering steam's journey from circulator exhaust to condenser — the reheater's decisive film line and the IP/LP expansion ladder.
sourceFile:
  - src/+model/ReheatSteamGenerator.m
  - src/+model/ReheatTurbine.m
---

# ReheatSteamGenerator.m and ReheatTurbine.m

Two compact files carry the reheat path: the helium-heated
[reheat SG](@plant/reheater) (states 22–23) and the
[hot reheat header + IP/LP expansion](@plant/reheat-turbine) (states
32–35). The source button above shows both, tabbed.

## ReheatSteamGenerator: two states and one famous line

The `algebra` method is the [reheater page](@plant/reheater) in code:
weighted density `RRH`, average-state outlet `HRHO`, one-way flow
`FRH`, the shared helium film factor `OPCHT` (exported for the
[main SG](@code/steam-generator)), the gas-side effectiveness pair
`TRHGO`/`TRHG` — and the line the whole replication turned on:

```matlab
if p.QRH_DESIGN_OVER_FLOW
    QRH = (s.TRHM - TRH)*p.KRHMF/(.035 + .965*(p.KRHF/max(FRH,1e-6))^.75);
else
    QRH = (s.TRHM - TRH)*p.KRHMF/(.035 + .965*(max(FRH,1e-6)/p.KRHF)^.75);
end
```

Both readings of the scan, switchable; the first (design-over-flow) is
physical and [reproduces the thesis's stability trend](@plant/reheater).
The `max(FRH,1e-6)` guard exists because a one-way flow can be exactly
zero during transients and the exponent must not divide by it.
`derivs` is two lines: the bulk-enthalpy balance (with the
[node-correction](@knowledge/mass-energy) factor `.781*RRH*KRHV` in
the denominator) and the wall equation.

## ReheatTurbine: the expansion ladder

`algebra` walks down the pressures exactly as the
[plant page](@plant/reheat-turbine) describes:

```matlab
PHR = 0.68 + (1.1844*s.HHR - 952.28)*s.RHR;
FIP = p.KIP*sqrt(max(PHR^2 - s.PIP^2, 0));
...
FLP = p.KLP*sqrt(max(s.PIP^2 - s.PLP^2, 0));
FLPO= p.KLPO*sqrt(max(s.PLP^1.904 - p.PCD^1.904, 0));
```

Header pressure from the [node fit](@knowledge/steam-properties); then
three [p-power flow laws](@knowledge/flow-pressure) — note the `max(…,0)`
one-way guards, and the condenser pressure `PCD` as the fixed bottom
of the ladder. Between flows, two full
[expansion-kit](@knowledge/turbines) passes (IP with `(0.9, 2.0)`, LP
with `(0.88, 2.0)`) — with a subtlety: the entropy for each expansion
is evaluated at `PIV`/`PLPI`, the pressure *after* an entrance-loss
term (`KIV*FIP^2`), the model's nod to stop-valve and crossover losses.
The LP extraction enthalpy `HLP` comes from the `ENTHLP` lookup with
its temperature correction `((THR+460)/1460)^(1/3)` — extraction steam
runs hotter when reheat runs hotter.

`derivs` holds the header's [two-state node](@knowledge/mass-energy)
(fed by `3*FRH` — the [per-set factor](@knowledge/units)) and the two
extraction-pressure [one-state nodes](@knowledge/mass-energy), whose
in-minus-out lists read as the extraction ledger: `FIP − FDA − FPT −
FLP` and `FLP − FHT − FLPO`.

Power closes the file:

```matlab
bus.JRT = (FIP*(s.HHR-HIP) + FLP*(HIP-HLP) + FLPO*(HLP-HLPO))*p.KMW;
```

`Plant.f` later combines it with `JHP` into `JGN` via the
[one-constant generator](@plant/reheat-turbine).

::: code-map The two files at a glance
| Piece | Feeds |
|---|---|
| `FRH`, `HRHO` | [`HeliumLoop`](@code/helium-loop) exhaust node, HR header |
| `OPCHT`, `TRHGO` | [main SG](@code/steam-generator) gas side |
| `QRH` flag line | [the stability trend](@plant/stability) |
| `PHR`, `FIP`, `HIP` | deaerator + FP turbine supply ([feedwater](@code/feedwater)) |
| `bus.JRT` | output 12 via `JGN` |
:::

Next: [FeedwaterHeating.m and FeedwaterPumping.m](@code/feedwater) —
the water's way back, including the hairiest single line in the model.
