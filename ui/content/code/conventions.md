---
description: The thesis naming scheme, the fidelity rule, CSMP-to-MATLAB translations, flow-switch conventions, and how scan ambiguities were resolved.
sourceFile:
  - src/+model/afgen.m
  - src/+model/insw.m
---

# Naming and conventions

Five conventions carry the whole codebase. Learn them once and every
file reads like the thesis with semicolons.

## 1. The thesis naming scheme

Every variable name is quantity-letter + component-tail (thesis §3.3):

| First letter | Quantity | | First letter | Quantity |
|---|---|---|---|---|
| `A` | area | | `N` | angular speed |
| `C` | neutron concentration | | `O` | dummy/intermediate |
| `E` | efficiency | | `P` | pressure |
| `F` | steam flow | | `Q` | heat flow |
| `G` | helium flow | | `R` | density |
| `H` | sp. enthalpy | | `S` | sp. entropy |
| `J` | power | | `T` | temperature |
| `K` | constant | | `U` | sp. internal energy |
| `L` | length/head | | `W` | water flow |
| `X` | torque | | | |

So `PHPI` = pressure, HP impulse stage; `QRHG` = heat flow,
reheater, gas side; `KSGW` = constant, steam generator, water-flow
normalization. Numbers are stations: `HSG1` is enthalpy at SG
station 1. Hover any identifier in code on this site for its meaning.

## 2. The fidelity rule

**Equations are implemented exactly as the listing has them** —
including duplicated property constants that differ in the last digit
at different locations (`1013.` vs `1014.36`), including the
[per-set/per-loop factors](@knowledge/units) (`GRE = 6*GCC`,
`WSG1 = WFP/3`, `3*(FCV+FCB)`), and including US customary units
throughout. No cleanup, no property package, no SI. The point of the
repository is to replicate *Ray's model*; every "improvement" would
make verification against his numbers meaningless. Modernizations
(IAPWS-grade properties behind the same interface) are catalogued as
future work instead.

## 3. CSMP constructs and their MATLAB replacements

| CSMP | MATLAB |
|---|---|
| `INTGRL(ic, expr)` | a state in `x`; `expr` becomes a `d.NAME` line |
| `METHOD STIFF` (Fowler–Warten) | `ode15s`, per-state `AbsTol` ([why](@knowledge/stiff-integration)) |
| `AFGEN(table, x)` | `model.afgen` — clamped linear interpolation |
| `INSW(a, v1, v2)` | `model.insw` — sign switch |
| `STEP(t0)` | input-schedule closures in the test scripts |
| `PROCEDURE` blocks | private methods (`valveManagement`, `nozzle`) |
| `PARAM` / `INCON` / `TABLE` | [`Parameters`](@code/parameters) / [`SteadyState`](@code/steady-state) |

The two shims are shown verbatim by this page's source button — eleven
and eight lines. `afgen` clamps at the table ends (CSMP semantics)
rather than extrapolating; `insw` is the sign selector that encodes
flow direction.

## 4. One-way vs. reversible flows

Square-root flow laws come in two flavors, following the listing's own
`INSW` usage:

- **reversible** — `insw(dp,-1,1)` makes the law odd in Δp: `FHS`,
  `FCR`, `FCV`, `FCB`, `WSG3`, `FSG5`. Steam may momentarily reverse
  during transients and the model lets it.
- **one-way** — `insw(dp,0,1)` clamps reverse flow to zero: `FRH`,
  `FDA`, `FHT` (physical check valves or configurations that cannot
  back-feed).

`docs/csmp_listing.md` records the mapping flow by flow.

## 5. Ambiguity resolutions are flags, not folklore

The thesis listings survive only as scans, and roughly ten characters
resisted OCR-level certainty. Each ambiguity was resolved by a
protocol — implement both readings, require (a) near-zero steady-state
residuals, (b) the published eigenvalue pattern, (c) the transient
endpoints — and the decision is either a documented constant or an
explicit boolean in `Parameters` (`QRH_DESIGN_OVER_FLOW`,
`OSG15_USE_L13`, `TSG4M_HAS_OSG15`) so both variants stay runnable.
Three examples with teeth:

| Ambiguity | Resolution | Stakes |
|---|---|---|
| reheater film direction | `(KRHF/FRH)^0.75` | [the load-stability trend itself](@plant/reheater) |
| compressor coefficient 0.31315 vs 0.031315 | 0.031315 | helium flow 4152 vs 517 lbm/s |
| `KRELT` 3.45e-2 vs 3.45e-4 | 3.45e-4 | reproduces published precursor states exactly |

Next: [Parameters.m](@code/parameters) — the 130 constants those
conventions organize.
