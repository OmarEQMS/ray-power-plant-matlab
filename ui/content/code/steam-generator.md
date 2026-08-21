---
description: One compute() in five acts — state relations, interior momentum, conductances, the gas chain, and the derivative cascade with its moving-boundary couplings.
sourceFile: src/+model/MainSteamGenerator.m
---

# MainSteamGenerator.m

One method, `compute`, structured in five labeled acts. Read it with
the [SG plant page](@plant/steam-generator) open; every act below
names its opening line so you can follow in the source (the `< >`
button above).

## Act 1 — state relations

From the eight states, reconstruct the physical picture using the
[region fits](@knowledge/steam-properties): economizer enthalpy from
`USG2` (+11.7), boundary-3 saturation (`RSG3`→`TSG3`→`PSG3`),
boundary-5 saturation from `RSG5`, superheater from `USG6` (+99.6),
and — imported from next door — the discharge pressure:

```matlab
PSX  = 9.65 + (1.25566*s.HSX - 1065.75)*s.RSX;
PSG7 = PSX;
```

The SG's outlet boundary condition is the SX node's state — the direct
hydraulic coupling that later carries the
[instability loop](@plant/stability). Region averages use the
"average-state" device from the [reheater](@plant/reheater):
mid-region values are fixed weightings of the endpoints (`KSG2H`,
`KSG4H`, `KSG6H`…), so knowing a bulk state and one endpoint yields
the other endpoint.

## Act 2 — interior flows

```matlab
OSG4P = PSG3 - PSG5;
WSG3 = sqrt(abs(OSG4P)*RSG4/(LSG35*p.KSG4F))*model.insw(OSG4P,-1,1)*p.KSGW;
```

[Friction-dominated momentum](@knowledge/flow-pressure) between the
boundary pressures, with the *current region length* in the
denominator — shorter region, steeper gradient, more flow. `FSG5`
repeats the pattern for evaporator → superheater.

## Acts 3–4 — conductances and the gas chain

Each region's two [film conductances](@knowledge/heat-exchangers)
scale with its length and its flow ratio (`(KSGW/W)^.8` water-side,
`^.851` steam-side, the shared helium `OPCHT` from the
[reheater file](@code/reheat-path)); then the
[counterflow chain](@knowledge/heat-exchangers) marches gas
temperature from `TSG7G` (= the reheater's outlet, on the bus) down
through `TSG5G`, `TSG3G` to `TSG1G` — which leaves on the bus to cool
the [compressor-inlet lag](@code/helium-loop). Heat flows `QSG*G` /
`QSG*` (gas→wall, wall→fluid) close the act.

## Act 5 — the derivative cascade

The eight derivatives come out in strict dependency order, exactly as
the [moving-boundary math](@plant/steam-generator) demands:

```matlab
DLSG13 = (WSG1 - WSG3)/(p.KSGA*(RSG2 - RSG3));
DUSG2  = ((WSG1*(s.HSG1-s.USG2) - WSG3*(HSG3-s.USG2) + QSG2)/p.KSGA ...
          + RSG3*(HSG3-s.USG2)*DLSG13)/(RSG2*s.LSG13);
DRSG5  = ((WSG3 - FSG5)/p.KSGA - DLSG13*(RSG3 - s.RSG5))/(p.KSGL - s.LSG13);
```

Boundary velocity first; then every downstream balance carries a
`DLSG13` term — mass and energy swept across a moving frontier. The
evaporator's energy bookkeeping (`OSGU`) yields `DLSG15`; wall
equations add the boundary-sweep corrections `OSG15`/`OSG37` (a wall
segment reassigned from one region to another carries its temperature
along). Two of the [ambiguity flags](@code/parameters) live in exactly
these correction terms — both near-ties, kept switchable.

## The couplings out

```matlab
bus.PSG3 = PSG3;   bus.RSG2 = RSG2;   bus.DLSG13 = DLSG13;
bus.TSG1G = TSG1G; bus.FSGO = FSG5;   bus.HSGO = HSG7;
```

`PSG3`, `RSG2` and `DLSG13` go to the
[feedwater momentum equation](@code/feedwater) — the SG's boundary
motion appears inside the plant's fastest ODE. `FSGO`/`HSGO` feed the
[SX node](@code/main-steam); `TSG1G` closes the helium circuit. This
six-line block is the [plant coupling diagram](@plant/overview) in
miniature.

::: code-map This file at a glance
| Act | Source landmark |
|---|---|
| state relations | `% ---- state relations: economizer ----` |
| interior flows | `% ---- momentum (steady) equations ----` |
| conductances | `% ---- heat-transfer conductances ----` |
| gas chain | `% ---- gas temperatures (counterflow…) ----` |
| derivative cascade | `% ---- derivatives ----` |
:::

Next: [MainSteamSystem.m](@code/main-steam) — valves, nozzles and the
HP turbine.
