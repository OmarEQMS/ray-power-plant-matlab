---
description: Every constant of the model in one handle class — provenance, the derived INITIAL-section quantities, the lookup tables, and the ambiguity switches.
sourceFile: src/+model/Parameters.m
---

# Parameters.m

One class holds every constant: ~130 `K`-prefixed values transcribed
from the thesis's Appendix J listings (CSMP-III and FORTRAN,
cross-validated against each other), grouped by component, each with
the [naming scheme](@code/conventions) doing the documenting. It is a
`handle` class deliberately: pass one `Parameters` instance around,
perturb a constant, and every component sees the change — the hook for
sensitivity studies.

## The groups

The property blocks mirror the plant tour: generator/misc, helium
circulator, condensate/deaerator, feedwater pump/turbine, governor
valves + HP turbine, IP/LP turbines, primary-coolant globals, reactor,
reheat SG, main SG. A sampling with their stories:

```matlab
KRELT = 3.45e-4     % listing value (Table A-1 prints 3.45e-2; see notes)
KPCG  = 517.        % rated helium flow per loop
KSGW  = 369.8       % rated SG water flow (film-term normalization)
EGN   = 0.98        % generator efficiency
CRED  = 0.0         % decay-heat term (used only for scram studies)
```

Comments carry provenance where a value has history — `KRELT`'s
[kinetics-scale story](@plant/reactor) being the canonical example.

## Derived constants: the INITIAL section

CSMP programs compute secondary constants once before integrating; the
class reproduces that in `recompute()`, called by the constructor:

```matlab
k = p.KHPK;
p.KHP1 = ((1+k)/2)^(k/(1-k));                  % critical pressure ratio
p.KHP2 = sqrt(2*((k+1)/2)^((k+1)/(k-1))/(k-1)); % subsonic coefficient
p.KPCI = 694.57*144*4/1545;                    % helium rho = KPCI/(T+460)
p.PCD  = 5.26e-4*p.HCD^2 - 4.4896e-2*p.HCD + 1.573;  % condenser pressure
p.YHP  = cumsum(p.YGV(1:p.MGV))/p.KGVY;        % valve-opening thresholds
```

The first two turn a heat-capacity ratio into the
[choked-nozzle constants](@knowledge/flow-pressure); `KPCI` bakes
helium's gas constant and the loop pressure into
[one density line](@knowledge/steam-properties); `PCD`/`RCD` derive
the condenser state from its enthalpy; `YHP` precomputes where each
[governor-valve group](@plant/main-steam) finishes opening. Because
`recompute()` is public, a sensitivity study can perturb a primitive
constant and refresh the derived ones.

## The lookup tables

Three `afgen` tables — the CSMP program's empirical curves:

| Table | Curve | Used by |
|---|---|---|
| `RODPOS` (12 points) | normalized rod worth vs. insertion | [`Reactor`](@code/reactor) |
| `HPZZZ` (11 points) | governor-valve flow vs. pressure-drop ratio | [`MainSteamSystem`](@code/main-steam) |
| `ENTHLP` (5 points) | LP extraction enthalpy vs. pressure | [`ReheatTurbine`](@code/reheat-path) |

`RODPOS` was read from a plotted figure, which is why the
[flux check](@plant/reactor) carries a 2% tolerance where everything
else gets 0.5%.

## The ambiguity switches

Three booleans keep both readings of the
[scan ambiguities](@code/conventions) runnable:

```matlab
OSG15_USE_L13   = false % economizer boundary term denom: LSG13 vs LSG15
TSG4M_HAS_OSG15 = true  % evaporator metal eq includes +OSG15 term
QRH_DESIGN_OVER_FLOW = true % reheater film: (KRHF/FRH)^.75 vs (FRH/KRHF)^.75
```

The first two are near-ties (eigenvalue differences below 5·10⁻⁵); the
third [decides the stability trend](@plant/reheater). Flipping them is
a one-line experiment — the variant scan that resolved them did
exactly that.

Next: [Reactor.m](@code/reactor) — the first component file, and the
shortest.
