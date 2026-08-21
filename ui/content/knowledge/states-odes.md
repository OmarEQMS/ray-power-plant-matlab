---
description: State variables, the state-space form ẋ = f(x,u), equilibrium, and why this plant needs exactly forty of them.
---

# States, ODEs and equilibrium

The whole model is one vector equation. This page builds the vocabulary
— state, input, output, equilibrium — that every later page uses.

## Storage makes states

A **state variable** is a quantity the system *stores* and therefore
cannot change instantaneously: you can slam a valve shut in a
millisecond, but the pressure in the header downstream changes at the
rate mass leaves it, no faster. Each independent storage gives one
first-order ODE (ordinary differential equation):

::: equation The state-space form
$$\dot{x} = f(x, u), \qquad y = g(x, u)$$
:::

Here $x$ is the vector of states, $u$ the vector of externally set
inputs (valve positions, rod position), and $y$ whatever the observer
chooses to watch. The model has $x \in \mathbb{R}^{40}$, $u \in
\mathbb{R}^{6}$, $y \in \mathbb{R}^{12}$.

Every one of the forty states is a physical storage:

| Storage mechanism | Example states |
|---|---|
| Delayed-neutron precursor inventory | `CRE1`, `CRE2` |
| Thermal energy in solid mass | fuel/moderator `TREF1`…`TREM2`, tube walls `TSG2M`, `TRHM` |
| Compressed fluid mass in a volume | pressures `PHS`, `PCR`, `PIP`, … |
| Mass *and* energy in a volume | density–enthalpy pairs (`RCX`,`HCX`), (`RSX`,`HSX`), … |
| Position of a phase boundary | `LSG13`, `LSG15` |
| Angular momentum of a shaft | `NCT`, `NFP` |
| Linear momentum of a water column | `WFP` |
| Transported composition/enthalpy | `HSG1` (a transport lag) |

If you can name the storage, you can usually write the ODE: rate of
change = (what flows in − what flows out) ÷ (how much storage per unit
of the state). The [balances page](@knowledge/mass-energy) makes this
mechanical.

## Algebraic variables ride on top

Most quantities in the plant are *not* states. Steam flow through a
valve responds to pressures in microseconds — effectively instantly at
the timescales the model cares about — so flows, temperatures-from-fits,
torques and powers are **algebraic variables**: computed fresh from the
current $(x,u)$ each evaluation, holding no memory. In the code they
live on a shared struct called the `bus`
(see [the repository tour](@code/tour)).

::: definition States chosen to break loops
Sometimes a variable is made a state *deliberately* even though its
physical storage is modest, because otherwise two components would each
need the other's answer first — an algebraic loop. The helium
temperature at the compressor inlet, `TCCI`, is the classic example: it
lumps the outer-duct gas capacity so that the steam generator and the
compressor can be evaluated in sequence rather than solved
simultaneously. The thesis engineered its state set so the model has
**no algebraic loops at all** — a fixed evaluation order works, which is
also why the MATLAB port can be a single sweep of function calls.
:::

## Equilibrium and trim

A **steady state** (equilibrium) is a pair $(x_0, u_0)$ with
$f(x_0,u_0) = 0$: every storage's inflow balances its outflow. The
thesis publishes five of them — 100, 87.5, 75, 67.5 and 50% load
(Table 4-1) — and this repository's [SteadyState.m](@code/steady-state)
carries them all.

Published numbers are rounded, though, so plugging them in leaves small
residuals. **Trim** is the act of polishing: hold $u_0$, adjust $x$ by
Newton iteration until $\|f\| \approx 0$. `Plant.trim` does this with a
damped Newton method (the thesis used Newton–Raphson plus steepest
descent). Every experiment on this site starts from a trimmed
equilibrium — otherwise you would be watching rounding noise relax
instead of your disturbance.

## Time constants, fast and slow

Divide a storage by its throughflow and you get its **time constant** —
the time to refill it from empty, and the rough timescale of its
response. In this plant they span a factor of several thousand:

- governor-valve chest pressures `PGV1`/`PGV2`: fractions of a second;
- the feedwater momentum state `WFP`: ~0.1 s (the fastest mode, ≈ −17 1/s);
- shaft speeds, header pressures: seconds;
- tube-wall and core temperatures: tens of seconds to minutes;
- the slowest steam-generator mode: tens of minutes (≈ 5.7·10⁻³ 1/s at
  full load — and it is this mode that goes *unstable* at low load).

That spread is called **stiffness**, and it dictates the integrator; the
[stiff integration page](@knowledge/stiff-integration) deals with it.
The eigenvalue machinery that turns $f$ into those numbers is on the
[stability page](@knowledge/stability-control).

Next: [Mass and energy balances](@knowledge/mass-energy) — the recipe
that generates most of the forty equations.
