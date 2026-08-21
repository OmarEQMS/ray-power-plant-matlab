---
description: Linearization, eigenvalues and what they say about a plant; controllability, transfer functions, and why an unstable boiler still gets built.
---

# Linearization and stability

The model is nonlinear, but its most famous result — *the plant is
open-loop unstable below about 75% load* — is a statement about a
matrix. This page builds the machinery: linearize, take eigenvalues,
interpret. If $\dot{x}$, $\partial f/\partial x$ and $\delta x$ read
as three flavors of the same thing, or "sums of modes" feels like
jargon, take [the refresher](@knowledge/ode-refresher) first — this
page leans on all of it.

## The Jacobian

Near an equilibrium $(x_0, u_0)$, write $x = x_0 + \delta x$ and expand
$f$ to first order:

::: equation The linear model
$$\dot{\delta x} = A\,\delta x + B\,\delta u, \qquad
\delta y = C\,\delta x + D\,\delta u$$
:::

with $A = \partial f/\partial x$ (40×40 here), $B = \partial f/\partial
u$ (40×6), and $C, D$ the same derivatives of the output map. Nobody
differentiates forty equations by hand; `Plant.linearize` perturbs each
state up and down and takes **central finite differences** — a
computation the thesis ran in FORTRAN in 1976 and this repository runs
in a few seconds.

## Eigenvalues are the plant's pulse

Solutions of $\dot{\delta x} = A\,\delta x$ are sums of **modes**
$e^{\lambda_i t}$, one per eigenvalue $\lambda_i$ of $A$ (why linear
solutions decompose like this is
[the refresher's](@knowledge/ode-refresher) main event):

- $\mathrm{Re}\,\lambda < 0$: the mode decays — time constant
  $1/|\mathrm{Re}\,\lambda|$;
- $\mathrm{Re}\,\lambda > 0$: the mode **grows** — the equilibrium is
  unstable;
- complex pairs: oscillation at $\mathrm{Im}\,\lambda$ rad/s inside the
  growing/decaying envelope.

Stability of the whole linear model = every eigenvalue in the LHP (left
half-plane). One eigenvalue in the RHP (right half-plane) is enough to
condemn the equilibrium: any disturbance with a component along that
mode — and round-off alone provides one — grows exponentially until
nonlinearity takes over.

Each eigenvalue also has an eigenvector saying *which states move
together* in that mode. The thesis used this association (its App. H)
to identify the culprit behind the low-load instability: the mode is
dominated by `HSX`, the steam-generator discharge enthalpy — pinning
the mechanism to the once-through boiler's thermal-hydraulics. The
[stability page](@plant/stability) tells that story with numbers.

## How Ray actually got the eigenvalues in 1976

Today the whole analysis is `eig(plant.jacobianX(xeq,u0))` — one line,
a few seconds. In 1976 it was a small campaign, documented in App. G
(pp. 194–200):

1. **Two copies of the model.** The CSMP-III program ran the transient
   simulations, but CSMP is a simulation language, not a linear-algebra
   one — so a plain FORTRAN twin of all forty equations was kept for
   everything matrix-shaped (both listed in App. J). The machine was an
   IBM 370/158.
2. **Find the equilibrium.** A modified Newton–Raphson iteration: solve
   $[\partial \phi_i/\partial x_j]\,\delta x = -\phi$ by Gaussian
   elimination and step, with the correction clipped to a fraction of
   each state ($\delta x_j \leftarrow \min(|\delta x_j|,
   \xi|x_j|)\,\mathrm{sgn}\,\delta x_j$) so a bad step could not fling
   the iterate out of the physical region; steepest descent supplied a
   starting guess when Newton alone would not converge (App. G.1,
   pp. 194–196). `Plant.trim`'s damped Newton is the same idea.
3. **Linearize.** Taylor expansion about each of the five trimmed
   equilibria gives $A, B, C, D$ (Eqs. G-3/G-4, p. 194) — and note the
   Newton solver already builds $[\partial \phi_i/\partial x_j]$ at
   every step, so the $A$ matrix falls out of the steady-state
   machinery for free. The matrices themselves never made the thesis:
   "though not presented here due to sheer bulk, they are available
   from the author in both printed and hard deck forms" (p. 70) — a
   *hard deck* being a box of punched cards.
4. **Take eigenvalues by QR.** Ray's stated reasoning (App. G.2,
   p. 196): the matrix is "real, nonsymmetric, multiply degenerate
   \[repeated eigenvalues\], has a large dimension (in this study 40),
   and is difficult to decouple into a number of smaller matrices" — so
   he adopted the QR algorithm, citing Francis's original 1961–62
   papers and Wilkinson's *Algebraic Eigenvalue Problem* (refs. 4–5,
   p. 200). The algorithm was barely fifteen years old then; it is also
   what MATLAB's `eig` runs today (balance, reduce to Hessenberg form,
   shifted QR, via LAPACK). The replication is literally the same
   mathematics with fifty years of polish.
5. **Pin each mode to states** — App. H (pp. 202–203). In modal
   coordinates $q = P^{-1}x$ each mode is a weighted mix of physical
   states, and in a big system the weights usually concentrate on a
   few. For a 40×40 where $P$ is expensive, Ray adds a trick: multiply
   row $i$ of $A$ by a scalar $\tau$ and sweep it — a root locus of all
   forty eigenvalues per computer run. At $\tau = 0$ the state is
   *frozen* ($\dot{x}_i = 0$), and that is how `HSX` was convicted:
   freezing it made the RHP eigenvalue vanish (39 left-half-plane
   eigenvalues plus the frozen zero), while freezing other suspects one
   at a time left the instability standing (§4.2.1, p. 71).

Stiffness poisoned even the linear algebra: the controllability rank
test on $[B\;\,AB\;\cdots\,A^{39}B]$ suffered "gross inaccuracy due to
widely separated eigenvalues" and needed double precision (~16 decimal
digits) — quadruple precision bought nothing further (App. G.3,
p. 197).

::: caution Ray's own caveat
On the instability's cause, the thesis is careful: with temperatures,
flows and pressures coupled through every component, "it is difficult
to establish a firm reason for plant instabilities", and the model
results were accepted only "after carefully examining the governing
equations, system parameters, and numerical algorithms" (p. 71). The
`HSX` association is diagnosis by elimination, not a closed-form
proof — the honest epistemic state of a plant that had never been
built.
:::

## What "open-loop unstable" means for a real plant

No operating plant is open loop: controllers trim valves continuously.
An open-loop instability with a doubling time of minutes (the 50% load
eigenvalue, $+3.3\cdot10^{-3}$ 1/s, doubles in ~3.5 minutes) is
routine work for feedback — but *knowing it is there* changes
everything about controller design, because the controller is no longer
optional equipment. Quantifying exactly this, for a plant that had
never been built, was the thesis's engineering payoff.

## Controllability, and the one stuck state

A linear model is **controllable** if the inputs can steer every mode.
Ray found his 40th-order models have exactly one uncontrollable state:
`PGV1`, the pressure behind the *wide-open* governor valves — stuck
because its notional input (the wide-open valves' area) is physically
constant. Eliminate it algebraically and the remaining **39th-order
models are completely controllable and observable** — the clean
starting point the thesis offers future controller designers, LQR
(linear-quadratic regulator) and friends included. (This repository
verifies the eigenvalues; the controller itself remains open work.)

## Transfer functions

For any input–output pair, the linear model yields a frequency response
$G(j\omega) = C(j\omega I - A)^{-1}B + D$ — how much a small sinusoidal
valve wiggle at frequency $\omega$ shows up in, say, throttle pressure.
The thesis tabulates Bode data for all 11 outputs × 6 inputs at 100%
load (its Tables 4-8..4-18, computed by Rosenbrock's method); the
repository's `Plant.linearize` provides the matrices to reproduce any
of them, though the test suite currently spot-checks eigenvalues rather
than full Bode curves.

::: definition Reading a Bode magnitude
Magnitude in dB is $20\log_{10}|G|$. Flat at low frequency = a
proportional channel; −20 dB/decade rolloff = one dominant lag;
resonant peaks = underdamped complex pairs. The thesis's tables are
line-printer numbers rather than plots, but they encode exactly these
shapes.
:::

## The loop not closed

Everything above is *analysis*. Closing the loop — a multivariable
controller holding throttle pressure, steam temperatures and speeds
across the load range, stabilizing the plant below 75% — is the
thesis's declared motivation and its explicitly recommended future
work. The repository inherits that boundary honestly: it replicates
the open-loop plant and its analysis, and stops where Ray stopped.

Next: [Integrating a stiff plant](@knowledge/stiff-integration) — the
numerical craft that turns $f$ into trajectories.
