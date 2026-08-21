---
description: The repository's layout, the component-class architecture, the algebraic bus, and the fixed causal sweep that evaluates the whole plant.
---

# Repository tour

Everything lives in two MATLAB packages plus documentation:

```
docs/thesis.md        notes from the thesis: plant, states, equations, results
docs/csmp_listing.md  cleaned transcription of the original CSMP-III/FORTRAN code
docs/model.md         MATLAB architecture + all adaptation decisions
docs/pdfs/            the source documents
src/+model/           the plant model: Plant + 8 component classes + helpers
src/+test/            verification suite vs the thesis's published results
out/                  test plots (time histories) and summary
```

Quick start, straight from the repository README:

```matlab
addpath('src');
test.run_all                      % full verification suite (~2 min)

plant   = model.Plant();
[x0,u0] = model.SteadyState.load(100);   % published 100% load point
xeq     = plant.trim(x0,u0);             % polish equilibrium
u1 = u0; u1(2) = u0(2)*1.05;             % +5% control rod insertion
sol = plant.simulate([0 800], xeq, @(t) u1);
```

## One class per thesis subsystem

The class boundaries are the thesis's own (its Tables 3-1..3-8), so
every file maps to one page of [The Plant](@plant/overview):

| Class | States | Plant page |
|---|---|---|
| `Reactor` | 1–6 | [Reactor core](@plant/reactor) |
| `HeliumLoop` | 7–13 | [Helium loops](@plant/helium-loop) |
| `MainSteamGenerator` | 14–21 | [Once-through SG](@plant/steam-generator) |
| `ReheatSteamGenerator` | 22–23 | [Reheat SG](@plant/reheater) |
| `MainSteamSystem` | 24–31 | [Main steam + HP](@plant/main-steam) |
| `ReheatTurbine` | 32–35 | [Reheat turbine](@plant/reheat-turbine) |
| `FeedwaterHeating` | 36–37 | [Feedwater train](@plant/feedwater) |
| `FeedwaterPumping` | 38–40 | [Feedwater train](@plant/feedwater) |

Plus three supporting files: [`Parameters`](@code/parameters) (every
constant), [`SteadyState`](@code/steady-state) (published operating
points), and two five-line CSMP shims, `afgen` and `insw`
([conventions](@code/conventions)). [`Plant`](@code/plant-class)
orchestrates.

## The bus and the sweep

Each component exposes `algebra` (compute shared quantities) and/or
`derivs` (compute its states' derivatives); both receive `s`, a struct
of named states unpacked once per evaluation, and `bus`, a struct
accumulating every cross-component algebraic quantity (`GCC`, `FRH`,
`HIP`, `PSX`, …). `Plant.f` runs one **fixed causal sweep**:

```matlab
bus = obj.helium.compressorAlgebra(s, u, bus);   % GCC, TREGI, PCTO
bus = obj.reactor.algebra(s, u, bus);            % QRE, TREGO
bus = obj.rht.algebra(s, u, bus);                % PHR, FIP, HIP, JRT
bus = obj.rhsg.algebra(s, u, bus);               % FRH, TRHGO, QRH
[dSG,  bus] = obj.mainsg.compute(s, u, bus);     % SG internals, PSG3, FSGO
[dMSS, bus] = obj.mss.compute(s, u, bus);        % valves, HP, FCR, JHP
bus = obj.fwh.algebra(s, u, bus);                % PDA, FDA, FHT, WHT
[dFWP, bus] = obj.fwp.compute(s, u, bus);        % pump, WFP', HSG1'
% ...then the remaining derivs calls, assembled into xdot(40x1)
```

The order is not stylistic — it is the *sorted* order the CSMP
compiler derived in 1976, and it works because the thesis
[chose states to break every algebraic loop](@knowledge/states-odes):
each call needs only states and already-computed bus entries. One
subtle dependency to know: the steam generator computes `DLSG13`
before `FeedwaterPumping` runs, because the
[feedwater momentum equation](@plant/feedwater) contains the boundary's
velocity.

## Reading order for this section

[Conventions](@code/conventions) first — it decodes the names.
Then [Parameters](@code/parameters), the component files in plant
order, [Plant](@code/plant-class), [SteadyState](@code/steady-state),
and the [verification suite](@code/tests). Every code page has a
source button next to its title (the `< >` icon) that opens the
current file contents, read from `src/` at build time so it can never
go stale.
