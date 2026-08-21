---
description: Stiffness, why explicit integrators choke on this plant, BDF methods and ode15s, and the 1976 numerical stack the model came from.
---

# Integrating a stiff plant

You have $\dot x = f(x,u)$ and an initial state. Producing the actual
800-second trajectory is a numerical craft with one dominating fact:
this system is **stiff**.

## What stiffness is

Recall the [eigenvalue spread](@knowledge/states-odes): the fastest mode
here decays at ≈ 17 1/s (the feedwater momentum state), the slowest at
≈ 0.006 1/s — a ratio of roughly 3000:1 (up to 4000:1 across the load
range). A simulation must run ~800 s to show the slow modes settling.

An **explicit** integrator (forward Euler, classical Runge–Kutta)
computes $x_{n+1}$ from already-known values. Its stability demands a
step smaller than roughly $2/|\lambda_{max}|$ — here ~0.1 s — *even
after the fast modes have completely died out*. That is 8000+ steps per
run, not because accuracy needs them, but because the method would
explode otherwise. The fast modes are long gone; their ghost still
dictates the step. That is stiffness: stability-limited, not
accuracy-limited, integration.

## Implicit methods and BDF

An **implicit** method makes $x_{n+1}$ satisfy an equation involving
$f(x_{n+1})$ itself — e.g. backward Euler, $x_{n+1} = x_n + h
f(x_{n+1})$ — and pays for it by solving a nonlinear system each step
(Newton iteration, needing the Jacobian). The reward: unconditional
stability. Steps are chosen by *accuracy* alone, so once transients
decay the integrator strides through the slow dynamics in steps of many
seconds.

The industry workhorses are the **BDF** (backward differentiation
formula) family — multistep implicit methods of orders 1–5. MATLAB's
`ode15s` is a variable-order, variable-step BDF implementation, and it
is what this repository uses:

```matlab
opts = odeset('RelTol',1e-7,'AbsTol',obj.absTol(x0),'MaxStep',5);
sol  = ode15s(@(t,x) obj.f(t,x,ufun(t)), tspan, x0, opts);
```

Two settings deserve a note. `AbsTol` is scaled **per state**
(`1e-9*abs(x0)`): a tolerance meaningful for a 2415 psia pressure is
absurd for a 1.1 lbm/ft³ density, so each state gets its own floor.
`MaxStep = 5` keeps at least one evaluation every 5 s so plotted
curves stay smooth even when the solver could leap further.

## Discontinuities: stop and restart

Step inputs are discontinuities, and multistep methods hate stepping
*across* one (their memory of past points becomes a lie). The clean
pattern — used by `test.util.simulateStep` — is to integrate up to the
step time, change the input, and **restart** the integration from that
point. Within a run at constant input the model is smooth except for
benign switch points (`insw` sign changes, nozzle choking boundaries),
which `ode15s`'s error control handles by shortening steps locally.

## The 1976 stack, for perspective

The thesis ran this same model in CSMP-III (Continuous System Modeling
Program) — IBM's block-oriented simulation language — on an IBM 370/158:
about 200 s of CPU per 800 s of plant time, in 120 KB of core. Its
stiff integrator was **Fowler–Warten**, an early exponential-fitting
method (CSMP's `METHOD STIFF`); its states were declared with `INTGRL`
blocks and its lookup tables with AFGEN. The MATLAB port swaps
Fowler–Warten for `ode15s` — a deliberate, documented
[deviation](@code/conventions): both are stiff integrators, and to
plotting accuracy the trajectories agree. Today the full 800 s run
takes a couple of seconds; the entire 49-check
[verification suite](@code/tests), about two minutes.

::: why
Why does an integrator page belong in the Knowledge section at all?
Because the model's *design* answered to the integrator: states were
chosen to avoid algebraic loops, helium pressure dynamics were dropped
because their microsecond modes would have made a stiff system
hopeless, and the one-state pressure nodes exist to keep the state
count down. You cannot read the model's structure without seeing the
1976 machine behind it.
:::

This closes the toolkit. Take it to [The Plant](@plant/overview) — the
machine all of it was built to describe.
