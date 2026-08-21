---
description: The eigenvalue analysis — stable at full load, unstable below about 75%, stiff everywhere — and the boiler feedback behind the thesis's headline result.
---

# Stability: unstable below 75%

Linearize the plant at each published operating point, take
eigenvalues, and the thesis's headline result appears: **the open-loop
plant loses stability somewhere below 75% load**. This page walks the
numbers, the mechanism, and how faithfully the replication reproduces
both.

## The spectrum across the load range

Forty eigenvalues per operating point (thesis Tables 4-3..4-7). The two
that tell the story are the *slowest* (smallest |Re| — the critical
mode) and the *largest magnitude* (the stiffness driver):

| Load | Critical eigenvalue (1/s) | Verdict | Largest \|λ\| (1/s) |
|---|---|---|---|
| 100% | −5.71·10⁻³ | stable | 16.6 |
| 87.5% | −2.77·10⁻³ | stable | 12.5 |
| 75% | −1.50·10⁻⁴ | *marginally* stable | 12.8 |
| 67.5% | **+9.48·10⁻⁴** | **unstable** | 15.3 |
| 50% | **+3.33·10⁻³** | **unstable** | 21.9 |

The critical eigenvalue marches monotonically toward zero as load
falls, crossing near ~70–75% — a genuine bifurcation of the plant, not
a numerical artifact. At 50% the unstable mode doubles roughly every
3.5 minutes: leave the plant alone at half load and it walks away from
its equilibrium. The replication's `test_eigenvalues` reproduces the
whole pattern, and also *simulates* it — hold the trimmed 50%
equilibrium with no disturbance whatsoever and watch the outputs
diverge from integration round-off alone.

## The mechanism lives in the boiler

Eigenvector association (thesis App. H) pins the critical mode to
`HSX` — the [SG discharge enthalpy](@plant/main-steam). Ray's actual
test was elimination: *freeze* a suspect state (set its derivative to
zero, App. H's $\tau = 0$ row-scaling) and re-run QR. Freezing `HSX`
made the RHP eigenvalue vanish — 39 left-half-plane eigenvalues plus
the frozen zero — while freezing other candidates one at a time left
the instability standing (§4.2.1, p. 71; the full 1976 toolchain is on
[the stability-control page](@knowledge/stability-control)). The
verdict implicates
the [once-through steam generator's](@plant/steam-generator)
boiling/pressure-drop feedback in interaction with the header and
[feedwater line](@plant/feedwater). Physically: at low flow the
two-phase pressure-drop and heat-transfer relations reinforce rather
than damp an enthalpy perturbation, and the loop closed through `PSX`,
the feed line's momentum and the boundary motion `DLSG13` has its gain
cross unity. This is why once-through boilers, unlike drum boilers,
are famous for *demanding* coordinated feedwater/firing control at low
load — and why the thesis's stated motivation is controller design.

At the other end of the spectrum, the largest eigenvalue belongs to the
`WFP` [momentum state](@knowledge/flow-pressure) (second-largest:
`RHX`). Spread between extremes ≈ 3000–4000:1 — the
[stiffness](@knowledge/stiff-integration) that shaped every numerical
decision in 1976 and still selects `ode15s` today.

## One state the inputs cannot reach

The linearized models carry one uncontrollable state: `PGV1`, the
wide-open-valve chest pressure, whose notional input (a wide-open
valve's area) is physically constant
([the valve groups](@plant/main-steam)). Eliminate it algebraically —
its eigenvalue ≈ −4.5 goes with it — and the remaining **39th-order
models are completely controllable and observable**: the thesis's
parting gift to whoever designs the stabilizing controller
([still open work](@knowledge/stability-control)).

::: metrics Replication scorecard for this page
| Check | Thesis | Model |
|---|---|---|
| Stable at 100 / 87.5% | yes | yes |
| Near-marginal at 75% | −1.5·10⁻⁴ | within 1.5·10⁻³ of zero |
| Unstable at 67.5 / 50% | +9.5·10⁻⁴ / +3.3·10⁻³ | one real RHP eigenvalue at each |
| Largest \|λ\| at all five loads | 16.6 … 21.9 | within 0.1–1.5% |
| Spectrum stiff | ≈2900:1 | ≈4000:1 |
:::

::: caution
The replication's critical eigenvalue tracks the thesis trend but sits
about +1·10⁻³ 1/s above it, putting the model's neutral-stability
boundary near **78%** load versus the thesis's ~72%. This hours-scale
mode is a fine balance of large opposing terms built from ~130
constants printed to 4–6 digits — accumulated rounding is the almost
certain cause, and `docs/next_steps.md` records the sharpening path
(re-verify the SG film/geometry constants against a cleaner scan). The
qualitative structure — monotone destabilization, one real mode, the
`HSX` association — replicates cleanly.
:::

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| linearization | `Plant.linearize`, `Plant.jacobianX` | [`src/+model/Plant.m`](@code/plant-class) |
| the eigenvalue test + plots | `test_eigenvalues` | [`src/+test`](@code/tests) |
| divergence-from-round-off run | end of `test_eigenvalues` | same file |
| thesis eigenvalue targets | `thesisSmall`, `thesisLarge` vectors | same file |
:::

Next: [The six transient experiments](@plant/transients) — the model
in motion.
