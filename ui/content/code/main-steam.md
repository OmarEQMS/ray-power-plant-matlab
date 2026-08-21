---
description: The valve-management routine, two chest states, the nozzle function, entropy mixing and the HP expansion — the model's control front door in code.
sourceFile: src/+model/MainSteamSystem.m
---

# MainSteamSystem.m

States 24–31 in one `compute`, plus the file's two personality pieces:
the `valveManagement` routine and the `nozzle` function. Physics:
[main steam page](@plant/main-steam).

## valveManagement: demand in, configuration out

```matlab
function [YGV1, YGV2, AGV2] = valveManagement(obj, AGVM)
```

Walks the cumulative-opening thresholds `YHP` (precomputed in
[Parameters](@code/parameters) from the valves-per-step table `YGV`)
and returns: how many valves are wide open, how many partially open,
and the partial group's per-valve area. At `AGV` = 0.895 → 7 wide open
+ 1 partial. A `PROCEDURE` block in the CSMP deck, a private method
here — and deliberately *stateless*: groups recompute from the
instantaneous demand, dropping the deck's load-ramp hysteresis
bookkeeping ([documented simplification](@plant/main-steam)).

## Valve and nozzle flows

```matlab
OHPT  = 1 + (1426.4 - HHS)*.00082;          % inlet-enthalpy correction
FGVCR = p.KGV*s.PHS*OHPT;                   % critical (choked) valve flow
OGVP1 = (s.PHS - s.PGV1)/s.PHS;
OGVZ1 = model.afgen(p.HPZZZ_x, p.HPZZZ_y, OGVP1);
FGV1  = FGVCR*OGVZ1*p.AGV1;
```

Valve flow is the choked baseline times the `HPZZZ` lookup (normalized
flow vs. pressure-drop ratio — rising steeply, saturating near 0.95).
Downstream, each group's fixed nozzles use the analytic
[choked/subsonic function](@knowledge/flow-pressure) `nozzle(PHPI/PGV*)`
with the `KHP1`/`KHP2` constants. Two chest states integrate the
difference: `d.PGV1 = (FGV1 - FHP1)/p.KGVV` — the fastest capacitors
in the model.

## Entropy mixing and the HP expansion

```matlab
if FGV <= 100
    SGV = SGV2;
else
    SGV = (FGV1*YGV1*SGV1 + FGV2*YGV2*SGV2)/FGV;
end
```

The two nozzle streams enter the impulse chamber with different
entropies (different throttling histories); the merged entropy is the
flow-weighted average, with a low-flow guard branch. From there the
[standard expansion kit](@knowledge/turbines): Stodola flow
`FHPO = KHPO*sqrt(PHPI^1.8 - PHX^1.8)`, ideal exhaust enthalpy from
the entropy fit, efficiency `(0.86, 2.462)`, power `JHP`, plus the two
small side flows (`FHPDA` deaerator bleed, proportional to `PHX`;
`FCR` to cold reheat, [reversible](@code/conventions)).

## The nodes

The SX node pair (`d.RSX`/`d.HSX`) is the
[standard two-state node](@knowledge/mass-energy) fed by `3*FSGO`; the
HS header `d.PHS` and impulse chamber `d.PHPI` are
[one-state nodes](@knowledge/mass-energy); the HX exhaust pair closes
the file. Note `d.HSX`'s node constants (`197.26 + .7676*HSX`) differ
from the CX node's (`187.75 + .7734*HCX`) — different local
[property fits](@knowledge/steam-properties), same structure.

The file also computes the throttle temperature output:

```matlab
RHS = (s.PHS - 9.65)/(1.25566*HHS - 1065.75);
bus.THS = -1980.357 + 2.073*HHS + (193.99 - .12462*HHS)*RHS - 265.94/RHS;
```

— `THS`, output 4, the 950 °F the plant is famous for holding.

::: code-map This file at a glance
| Piece | Feeds |
|---|---|
| SX node | `PSX` → [SG hydraulics](@code/steam-generator) |
| valve + nozzle flows | states 26–29, `bus.FGV` |
| HP expansion | `bus.JHP`, `bus.HHPO` |
| HX node | `PHX` → `FCR` → [`HeliumLoop`](@code/helium-loop), `FHPDA` → [deaerator](@code/feedwater) |
| `bus.THS` | output 4 |
:::

Next: [ReheatSteamGenerator.m and ReheatTurbine.m](@code/reheat-path) —
the reheat path's two short files.
