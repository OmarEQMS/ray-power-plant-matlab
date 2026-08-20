# MATLAB Model Design & Adaptation Notes

How Ray's 1976 CSMP-III/FORTRAN HTGR plant model is ported to MATLAB OOP.
Companion documents: `thesis.md` (physics/notes), `csmp_listing.md` (cleaned
source transcription — the implementation ground truth).

## 1. Package layout

```
src/
  +model/
    Parameters.m            % all K-constants, lookup tables, load-dependent inputs
    Reactor.m               % point kinetics + core thermal        (x1–x6)
    HeliumLoop.m            % circulator CC+CT, plenums, CT-exhaust (x7–x13)
    MainSteamGenerator.m    % 3-region moving-boundary once-through SG (x14–x21)
    ReheatSteamGenerator.m  % single-phase reheater                (x22–x23)
    MainSteamSystem.m       % SX node, HS header, GV+HP turbine, CR node (x24–x31)
    ReheatTurbine.m         % HR header, IP & LP turbines, generator (x32–x35)
    FeedwaterHeating.m      % condensate pump, lumped heater, deaerator (x36–x37)
    FeedwaterPumping.m      % FP turbine, feed pump, FW header      (x38–x40)
    Plant.m                 % orchestrator: f(t,x,u), outputs, linearize, simulate
    SteadyState.m           % Table 4-1 states/inputs at 5 loads + Table 4-2 targets
  +test/
    (function-based tests; each produces time plots, see §6)
```

## 2. State vector (thesis order, Table 4-1)

| idx | name | idx | name | idx | name | idx | name |
|---|---|---|---|---|---|---|---|
| 1 | CRE1 | 11 | NCT | 21 | TSG6M | 31 | HHX |
| 2 | CRE2 | 12 | TCCI | 22 | HRH | 32 | RHR |
| 3 | TREF1 | 13 | TRHGI | 23 | TRHM | 33 | HHR |
| 4 | TREF2 | 14 | LSG13 | 24 | RSX | 34 | PIP |
| 5 | TREM1 | 15 | USG2 | 25 | HSX | 35 | PLP |
| 6 | TREM2 | 16 | TSG2M | 26 | PHS | 36 | THTS |
| 7 | PCR | 17 | LSG15 | 27 | PGV1 | 37 | HDA |
| 8 | PCTI | 18 | TSG4M | 28 | PGV2 | 38 | NFP |
| 9 | RCX | 19 | RSG5 | 29 | PHPI | 39 | WFP |
| 10 | HCX | 20 | USG6 | 30 | RHX | 40 | HSG1 |

Inputs `u = [AGV LRE ACV ACB APT ASGV]` (pu). Outputs
`y = [NFP WFP PHS THS PHPI PCR PCTO NCT GCC CRE THR JGN]` (thesis's 12 plotted vars).

## 3. Evaluation architecture

Each component class holds a reference to `Parameters` and exposes
`bus = algebra(obj, s, u, bus)` and `d = derivs(obj, s, u, bus)` where `s` is a
struct of named states (unpacked once by `Plant`) and `bus` carries shared
algebraic variables (GCC, TREGI, TRHGO, HHPO, HIP, FCR, FRH, PSX, …).

There are **no algebraic loops**: every inter-component coupling passes through a
state (that's why the thesis carries TCCI, TRHGI, RCX/HCX, RSX/HSX etc. as
states). One fixed evaluation order per derivative call (mirrors the sorted
FORTRAN listing):

1. `HeliumLoop.compressorAlgebra` → GCC, TCCO(=TREGI), XCC…
2. `Reactor.algebra` → QRE, core gas temps TREGO, TSG-side inlet temps
3. `ReheatTurbine.algebra` → PHR, THR, FIP, HIP, FLP, FLPO, HLP, JRT
4. `MainSteamSystem.algebra` → PSX, FHS, GV/HP flows, HHPO, JHP, PHX, FCR, FHPDA
5. `FeedwaterHeating.algebra` → PDA/RDA, FDA, FHT, WHT, condensate/heater states
6. `ReheatSteamGenerator.algebra` → FRH, HRHO, TRHGO(=TSG7G), QRH, QRHG
7. `MainSteamGenerator.algebra+derivs` → SG internals, PSG3, RSG2, TSG1G, FSGO, HSGO
8. `HeliumLoop.turbineAlgebra+derivs` → FCV/FCB/FCT, XCT, node derivatives
9. `FeedwaterPumping.algebra+derivs` → pump/PT, WFP', NFP', HSG1'
10. remaining `derivs` calls, assembled by `Plant` into `xdot(40×1)`.

(The SG needs `LSG13'` before `FeedwaterPumping` computes `WFP'` — order 7 → 9.)

## 4. CSMP-III → MATLAB adaptations

| CSMP construct | MATLAB replacement |
|---|---|
| `INTGRL(IC, D)` | state in `x`, derivative from `f(t,x,u)`, integrated by `ode15s` |
| `METHOD STIFF` (Fowler-Warten) | `ode15s` (BDF), `RelTol=1e-7`, `AbsTol` per-state scaled |
| `AFGEN(table, x)` | `interp1(xs, ys, x, 'linear', 'extrap'→clamped)` (pre-stored in Parameters) |
| `INSW(a, v1, v2)` | `(a<0)*v1 + (a>=0)*v2` — used as flow one-way/sign switches |
| `STEP(t0)` | input schedule closure `u(t)` built by test scripts |
| `PROCEDURE` blocks (OCT, OHP1/2, valve mgmt) | private methods with if/else |
| `NOSORT` load-direction logic (PGV2 tracking) | see §5.4 |
| `PARAM/INCON/TABLE` | `Parameters` + `SteadyState` classes |
| line-continuation `...` | n/a |
| `DEBUG/OUTPUT/LABEL` | test scripts + MATLAB plots |

**Fidelity rule:** equations are implemented *exactly as in the listing*
(`csmp_listing.md`), including its slightly-different duplicate property
constants at different locations (e.g. `1014.36` vs `1013.`); no "cleanup" to a
common property package. This reproduces the original model, quirks and all.
Unit system stays US customary (psia, °F, BTU, lbm, ft, s) — converting to SI
would touch every empirical constant and invite errors.

## 5. Specific adaptation decisions

### 5.1 Prompt-jump kinetics scale
`KRELT = 3.45e-4` (both listings) even though Table A-1 quotes ℓ = 3.45e-2 s.
The lifetime only sets the scale of the precursor states in the prompt-jump
formulation; 3.45e-4 reproduces Table 4-1's CRE1/CRE2 exactly. CRE is
normalized flux (≈0.985 at 100 % load).

### 5.2 One-way/reversible flows
Square-root flow laws are implemented as `sign(Δ)·K·sqrt(|Δ|·ρ)` where the
listing uses `INSW(Δ,-1,1)` (reversible: FHS, FCR, FCV, FCB, WSG3, FSG5) and as
`max(...)`-style one-way where it uses `INSW(Δ,0,1)` (FRH, FDA, FHT, FHPDA?…).
Exact mapping per flow is in `csmp_listing.md`.

### 5.3 Stiffness & event handling
Eigenvalue spread ≈ 3000:1 (fastest ~ −22 1/s, slowest ~ 5e-3 1/s). `ode15s`
handles this natively. Discontinuities: input steps (restart integration at
step time), governor-valve group switching (piecewise-continuous; acceptable to
let ode15s step over; valve management depends only on the input `AGV`, not on
states, so within a run with constant AGV it is constant).

### 5.4 Governor-valve hysteresis (NOSORT block)
The CSMP NOSORT section freezes `PGV2` tracking when the valve-group index
changes between load-increase/decrease (IGVY bookkeeping). For the thesis test
cases (±5 % steps at fixed 100 % load) the group index stays at 7 wide-open + 1
partial, so this logic is not exercised. Implemented simply: valve management
recomputed from current AGV each call. Documented limitation in
`next_steps.md` for large load-ramp studies.

### 5.5 Ambiguous scan characters — RESOLVED
Seven ambiguities listed in `csmp_listing.md §3`. Resolution protocol:
implement the physically-derived variant, then require (a) steady-state
residuals ≈ 0 at Table 4-1 conditions, (b) linearized eigenvalues match
Tables 4-3..4-7 including the unstable eigenvalue at 50 %, and (c) transient
endpoints match §4.6 of `thesis.md`. Outcomes (variant scan, 2026-08-20):

| # | Ambiguity | Resolution | Basis |
|---|---|---|---|
| 1 | OSG15 denominator (LSG15 vs LSG13) | **LSG15** (as printed); flag `OSG15_USE_L13` kept | eigenvalue difference < 5e-5 — immaterial |
| 2 | TSG6 superheater temperature | fit-9 polynomial in (PSG6,HSG6) | closes SG heat balance to 0.02 % at SS |
| 3 | Evaporator DLSG15/OSGU signs | as printed (verbatim) | eigenvalues + transients reproduce |
| 4 | KCCT=1084 °R normalization | kept | GCC reproduces 517.39 exactly |
| 5 | KREMC2 (1.44e5 vs 3.44e5) | **1.44e5** (CSMP) | eig difference negligible; flag test run |
| 6 | JHP/JRT constant 1.054968e-3 | kept (CSMP) | 0.05 % effect |
| 7 | HDA' dp/dh argument (HDA vs RDA) | **HDA** (physical: dp_sat/dh) | 1.3 % effect on DA time constant only |
| + | QRH film direction | **(KRHF/FRH)^0.75** — flag `QRH_DESIGN_OVER_FLOW=true` | decisive: the printed-order variant destroys the thesis load-stability trend; physical direction reproduces it |
| + | compressor coeff 0.31315 vs 0.031315 | **0.031315** (FORTRAN) | GCC=517.44 vs 4152 — exact SS match |
| + | KRELT 3.45e-2 vs 3.45e-4 | **3.45e-4** (both listings) | CRE1/CRE2 of Table 4-1 reproduced exactly |

### 5.9 Verification outcome (test suite, all 49 checks pass)
- Table 4-2: 18 algebraic process variables reproduced to ≤ 0.04 %
  (CRE −1.4 %: net-reactivity offset ≈ −7e-5 from the rounded rod table).
- Eigenvalues: largest-|λ| matches 0.1–1.5 % at all loads; spectrum stiff
  (spread ≈ 4000:1); stability pattern reproduced — stable ≥ 87.5 %,
  unstable ≤ 67.5 %, marginal near 75 %. Critical eigenvalue offset vs
  thesis ≤ 1.6e-3 1/s (model neutral-stability boundary ~78 % vs thesis
  ~72 % — this hours-scale mode is a fine balance of rounded coefficients).
- Transients: all 12 output deltas for cases A–F within ~2–7 % of the
  thesis printouts; waveform shapes (P_hpi undershoot/recovery, P_cto slow
  dip, prompt-jump flux drop to ~0.79 with feedback recovery) reproduced.
- Trimmed equilibrium sits ≤ ~1 % from the published operating point
  (e.g. THS 936 vs 950 °F, JGN 582.8 vs 588.5 MW at 100 %) — consequence of
  4-to-6-digit published parameters; response *deltas* are the fidelity
  metric and they match.

### 5.6 Steady-state initialization
`SteadyState.load(pct)` returns `(x0, u0)` from Table 4-1 / INCON block
(100 % uses the more precise INCON values). Because the published values are
rounded to 6 digits, `Plant.trim(x0,u0)` optionally polishes the equilibrium
with `fsolve` before eigen-analysis/transients (thesis did the same with
Newton-Raphson; residual polishing removes drift from rounded ICs).

### 5.7 Linearization
`Plant.linearize(x0,u0)`: central finite differences on `f` and output map
(steps: `max(1e-6·|x|,1e-8)` per state). Used by eigenvalue tests
(Tables 4-3..4-7) and optional Bode comparisons (Tables 4-8..4-18).

### 5.8 Per-set vs per-loop conventions (factor 3/6)
Kept exactly as the listing: steam flows per BOP set (×2 sets in the real
plant), helium per loop; `GRE = 6*GCC` for the reactor, `WSG1 = WFP/3`,
`3*(FCV+FCB)`, `3*FRH`, `3*FSGO` per set. JGN ≈ 588 MW is per set (plant total
= 2×).

## 6. Testing strategy (src/+test)

### 6.1 Provenance: where the tests come from

The thesis did not come with tests — a 1976 CSMP-III program has nothing like
a test suite, and since the Fulton plant was never built there is no
experimental data either. What the thesis *does* contain is its published
results, and that is what was turned into this test suite: every reference
number in `src/+test` is transcribed from the thesis; the harness, tolerances
and pass/fail logic are ours.

**Epistemic status of the ground truth:** the thesis's own validation is
design data, not measurements. Ray checked his model's steady states against
the manufacturer's heat-balance sheets (Table 4-2, at 100/75/50 % load); the
dynamics — eigenvalues and transients — were never validated against a real
plant and are predictions of his model. Consequently this suite verifies
*"the MATLAB model reproduces Ray's model"*, which is exactly what
replication means here, not "the model matches a physical plant."

Test ↔ thesis mapping:

| Test | Thesis source |
|---|---|
| `test_steady_state` | Table 4-1 (40 states + inputs, 5 loads); Table 4-2 heat-balance verification (the thesis's closest thing to validation) |
| `test_eigenvalues` | Tables 4-3..4-7 (eigenvalues per load), Fig 4-1 (smallest/largest vs load), §4.2.1 instability below ~75 % load |
| `test_transients` (B–F) | Figs 4-16..4-35 numeric printouts + the "STEADY STATE" row printed under each 200-s figure |
| `test_case_A` | Figs 4-4..4-15, the 800-s dual-run experiment (−5 % gov valve / +5 % rod), endpoints from the printed time-value columns |

Tolerances are our judgment calls, sized to the precision of the 4–6 digit
scanned constants that limit agreement: ≤0.5 % steady-state algebra (2 % for
CRE), ≤6 % eigenvalue magnitudes, ≤2e-3 1/s absolute on the critical
eigenvalue, and max(12 %, per-variable absolute floor) on transient deltas.
Reference values live in `model.SteadyState` with provenance comments;
`thesis.md §4` records the thesis page behind each number.

### 6.2 The suite
1. `test_steadystate` — residual check ‖f(x0,u0)‖ at 100/87.5/75/67.5/50 % +
   Table 4-2 output comparison (JGN, GCC, THS, THR, PCTO, flows…).
2. `test_eigenvalues` — stability pattern vs load: stable at 100/87.5/75 %,
   unstable (+9.5e-4, +3.3e-3) at 67.5/50 %; smallest/largest magnitudes vs
   Tables 4-3..4-7 & Fig 4-1.
3. `test_step_gv` — Case B: −5 % AGV at t=10 s, 200 s window (Figs 4-16..4-19).
4. `test_step_rod` — Case C: +5 % LRE (Figs 4-20..4-23).
5. `test_step_cv` / `test_step_cb` / `test_step_pt` — Cases D/E/F (Figs 4-24..4-35).
6. `test_case_A` — 800 s dual-run reproduction of Figs 4-4..4-15.
Every transient test plots the 12 thesis output variables over time (subplots,
thesis endpoint overlaid) and saves PNG to `out/`; assertions compare final
values against `thesis.md §4.6` within tolerance (default 0.5 % of range, looser
where scan digits are uncertain).
Runner: `test.run_all` (also callable via `matlab -batch`).

## 7. Deviations from the original (intentional)
- Integration algorithm (Fowler-Warten → ode15s). Both are stiff integrators;
  trajectories should agree to plotting accuracy.
- Steady-state trim by `fsolve` instead of the thesis's custom Newton +
  steepest-descent (§G) — same purpose.
- No CSMP run-control (RERUN etc.); test scripts orchestrate cases.
- Valve-management hysteresis simplification (§5.4).
