# RayMatlab — HTGR Steam Power Plant Model (Ray, 1976) in MATLAB

MATLAB replication of the 40th-order nonlinear dynamic model of a commercial
scale (1160 MWe, Fulton-station class) High Temperature Gas-Cooled Reactor
steam power plant from:

> Asok Ray, *"Mathematical Modeling and Digital Simulation of a Commercial
> Scale HTGR Steam Power Plant"*, PhD thesis, Northeastern University, 1976.
> (Condensed in Ray & Bowman, IEEE Trans. Nuclear Science 25(4), 1978.)

## Layout

```
docs/thesis.md        notes from the thesis: plant, states, equations, results
docs/csmp_listing.md  cleaned transcription of the original CSMP-III/FORTRAN code
docs/model.md         MATLAB architecture + all adaptation decisions
docs/next_steps.md    known gaps and extensions
docs/pdfs/            source documents
src/+model/           the plant model (OOP): Plant + 8 component classes
src/+test/            verification suite vs the thesis's published results
out/                  test plots (time histories) and summary
```

## Quick start

```matlab
addpath('src');
test.run_all                      % full verification suite (~2 min, writes out/)

% or drive the model directly:
plant   = model.Plant();
[x0,u0] = model.SteadyState.load(100);   % published 100% load point
xeq     = plant.trim(x0,u0);             % polish equilibrium
u1 = u0; u1(2) = u0(2)*1.05;             % +5% control rod insertion
sol = plant.simulate([0 800], xeq, @(t) u1);
```

Headless: `matlab -batch "addpath('src'); test.run_all"`

## Model summary

40 states, 5 inputs (governor valve, control rods, circulator-turbine control
and bypass valves, feed-pump turbine valve), 12 outputs. Components: point-
kinetics reactor with 2-zone core thermal model; six helium loops (lumped)
with steam-turbine-driven circulators; three-region moving-boundary
once-through steam generator; reheater; HP/IP/LP turbines with valve
management; condensate/deaerator train; turbine-driven feed pump. Stiff
system (eigenvalue spread ≈ 4000:1) integrated with `ode15s`.

Verified against the thesis: steady states at 5 loads (Table 4-1/4-2),
eigenvalue analysis incl. the open-loop instability below ~75 % load
(Tables 4-3..4-7), and all step-transient cases (Figs 4-4..4-35).
No toolboxes required.
