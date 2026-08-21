# RayMatlab — HTGR Steam Power Plant Model (Ray, 1976) in MATLAB

MATLAB replication of the 40th-order nonlinear dynamic model of a commercial
scale (1160 MWe, Fulton-station class) High Temperature Gas-Cooled Reactor
steam power plant from:

> Asok Ray, *"Mathematical Modeling and Digital Simulation of a Commercial
> Scale HTGR Steam Power Plant"*, PhD thesis, Northeastern University, 1976.
> (Condensed in Ray & Bowman, IEEE Trans. Nuclear Science 25(4), 1978.)

## History

Ray is the author of the *model*; the plant he modeled was a real commercial
project. The thesis represents the 1160 MW(e) HTGR steam unit "formerly
scheduled for the Fulton station of Philadelphia Electric Company" — the
Fulton Generating Station site in Fulton Township, Lancaster County,
Pennsylvania, where Philadelphia Electric had ordered two such units. The
reactor was a General Atomic design (graphite-moderated, helium-cooled,
once-through steam generators driven by steam-turbine helium circulators),
and Ray built his 40th-order dynamic model from that plant's design data,
verifying its steady states against the manufacturer's heat-balance sheets.

The "formerly" matters: Philadelphia Electric cancelled the Fulton units
around 1975 as General Atomic withdrew from the commercial HTGR market, so
the plant was never built and no measured plant data ever existed — Ray
finished his 1976 thesis on a plant that had just been cancelled. That is why
the thesis's dynamics (eigenvalues, transients) are predictions of his model
rather than validated behavior, and why this repository's naming convention
is "Ray's model of the Fulton plant": Ray credits the model we replicate,
Fulton identifies the physical design it represents (usually discussed in the
literature as the Fulton HTGR or the General Atomic 1160 MWe HTGR).

Ray went on to a long career at Penn State; the once-through steam generator
component of this thesis, published as Ray & Bowman (ASME J. Dynamic Systems,
Measurement and Control, 1976), became a widely cited reference model for
once-through boiler dynamics.

## Layout

```
docs/thesis.md        notes from the thesis: plant, states, equations, results
docs/csmp_listing.md  cleaned transcription of the original CSMP-III/FORTRAN code
docs/model.md         MATLAB architecture + all adaptation decisions
docs/next_steps.md    known gaps and extensions
docs/ui.md            the documentation website: architecture + working guide
docs/pdfs/            source documents
src/+model/           the plant model (OOP): Plant + 8 component classes
src/+test/            verification suite vs the thesis's published results
ui/                   learning-website sources (see docs/ui.md)
out/                  test plots (time histories) and summary
```

## The learning website

A static documentation/learning site teaches the model in three
sections — The Knowledge (physics/math toolkit), The Plant
(component by component), The Code (file by file). Build with
`npm install && npm run build` (output in `dist/`, any static server
works) or `npm start` for a live dev server on port 8080.
Architecture, authoring conventions and the verification checklist:
`docs/ui.md`.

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

Note on ground truth: the thesis came with no tests and the Fulton plant was
never built, so there is no experimental data. The test suite is built from
the thesis's *published results* — Ray verified his steady states against the
manufacturer's design heat-balance sheets, while the dynamics (eigenvalues,
transients) are predictions of his model. This suite therefore verifies that
the MATLAB model reproduces Ray's model (replication), not that the model
matches a physical plant. Details: `docs/model.md §6.1`.
