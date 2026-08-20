# Next Steps & Open Items

Status (2026-08-20): the 40th-order open-loop plant model is replicated in
MATLAB and passes all 49 verification checks against the thesis's published
results (see `model.md §5.9`, `out/summary.txt`, plots in `out/`).

## Known gaps / fidelity items

1. **Critical (slowest) eigenvalue offset.** The near-marginal SG-stability
   eigenvalue tracks the thesis trend but sits ~+1e-3 1/s above it; the model's
   open-loop neutral-stability boundary is ≈78 % load vs the thesis's ≈72 %.
   Root cause is almost certainly accumulated rounding in the ~130 printed
   parameters/property fits (this mode is a fine balance of large opposing
   terms). If tighter agreement is wanted: obtain a cleaner copy of pp.
   217–226 (CSMP listing) and re-verify every constant digit, starting with
   the SG film/geometry constants (KSGMF*, KSGGM*, KSG*).
2. **Rod-reactivity lookup digits.** The RODPOS table read from the scan
   leaves a net reactivity of −7e-5 at the published 100 % state (flux −1.4 %).
   Same remedy as (1): verify the 12 table pairs against a cleaner scan.
3. **Governor-valve hysteresis (NOSORT block).** The CSMP code freezes PGV2
   tracking when the valve group index changes during load ramps; we recompute
   groups from the instantaneous AGV. Irrelevant for the thesis's ±5 % cases
   (group index stays 7+1), but implement the IGVY bookkeeping before doing
   large load-ramp studies.
4. **Table 4-1 transcription digits at 75 % (x16–x21).** Uncertain scan
   digits; the trim step absorbs them, but re-checking against a cleaner copy
   would firm up `SteadyState.load(75)`.
5. **Transfer-function comparison (Tables 4-8..4-18).** The thesis tabulates
   Bode data for 66 input/output pairs at 100 % load. `Plant.linearize`
   provides A,B,C,D — writing a `test_bode` that spot-checks magnitudes at a
   few frequencies would add another independent verification layer.
6. **App. H association test.** Verify (via eigenvectors) that the unstable
   mode is dominated by H_sx as the thesis states (App. H tables).

## Natural extensions (thesis Ch. 5 recommendations + modern additions)

- **Closed-loop control**: the thesis derives 39th-order controllable/
  observable linear models for controller design (App. I surveys methods).
  Reproduce the model-order reduction (eliminate P_gv1) and design a
  multivariable controller (LQR/H∞) to stabilize the plant below 75 % load —
  the thesis's stated motivation.
- **Load-following simulations**: ramp AGV/LRE/ACV/ACB/APT along the
  load-schedule column of Table 4-1 (100→50 %) with the valve-management
  hysteresis of item 3.
- **Scram / start-up**: thesis recommends adapting the model for start-up;
  scram needs the decay-heat term CRED and the 25-s rod insertion.
- **Generator dynamics** (App. F) for grid-coupled studies.
- **Sensitivity analyses** (thesis rec. #2): heat-transfer and property-fit
  sensitivities via the `Parameters` handle class (perturb + re-trim).
- **Modernization option**: replace the 1976 empirical steam-property fits by
  IAPWS-IF97 behind the same interface, and quantify the difference (kept
  out of scope deliberately — fidelity to the original model came first).
- **Performance**: `Plant.f` is scalar/struct-based (~1 ms/eval). If long
  studies need speed: vectorize, cache the bus, or codegen.

## Proposal: live simulation animation (strip-chart mode)

Goal: watch the plant respond in real time while a transient integrates,
instead of seeing finished plots only — like the control-room trend displays
the thesis's plant would have had.

Design sketch:
- New method `Plant.animate(tspan, x0, ufun, opts)` (or a
  `test.util.simulateStep(..., 'Animate', true)` flag) that runs the same
  `ode15s` integration but streams results to a live figure.
- Implementation via `odeset('OutputFcn', @stripChart)`: MATLAB calls the
  output function at every accepted solver step, so no change to the model
  or accuracy. The callback appends `(t, y)` to `animatedline` objects in a
  4x3 grid of the 12 thesis output variables and calls `drawnow limitrate`
  (cheap; keeps integration speed within ~10-20 % of the non-animated run).
- Because outputs (THS, PCTO, GCC, CRE, THR, JGN) require the algebraic bus,
  the callback calls `plant.outputs` at each streamed point — at ~1 ms/eval
  this is negligible at solver-step cadence.
- Options: playback pacing (`'RealTime', factor` — pause so 1 s of plant
  time = 1/factor wall seconds; default: as fast as the solver runs),
  variable selection (12 outputs, chosen states, or both), moving time
  window for long runs (strip-chart style), and an event marker line at the
  input-step instant.
- Integration with tests: `test.run_all('Animate', true)` passes the flag
  through so cases A–F animate when run from the desktop; batch runs ignore
  it (reuse `test.util.interactive()` guard).
- Stretch idea: a small "mimic diagram" panel (plant schematic from Fig 4-3
  with live numbers at RE/SG/HP/RT/CD/FP nodes) driven by the same callback —
  effectively a miniature training-simulator display.

## Housekeeping

- The repo is not a git repository yet; `git init` recommended before further
  changes.
- MATLAB R2026a used; no toolboxes required (trim is a self-contained damped
  Newton; integration via `ode15s`).
