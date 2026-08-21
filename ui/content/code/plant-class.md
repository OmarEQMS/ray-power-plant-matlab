---
description: The orchestrator — f(t,x,u) as one causal sweep, the output map, finite-difference linearization, a damped-Newton trim, and ode15s simulation.
sourceFile: src/+model/Plant.m
---

# Plant.m

The only file that sees the whole plant. It owns one instance of each
component, defines the canonical name orders (`stateNames`,
`inputNames`, `outputNames`, plus TeX plot labels), and exposes five
verbs: `f`, `outputs`, `linearize`, `trim`, `simulate`.

## f: the sweep

```matlab
function [xdot, bus] = f(obj, ~, x, uv)
    s = obj.unpack(x);
    u = obj.inputStruct(uv);
    bus = struct();
    bus = obj.helium.compressorAlgebra(s, u, bus);
    bus = obj.reactor.algebra(s, u, bus);
    ...
    bus.JGN = obj.p.EGN*(bus.JHP + bus.JRT);
```

`unpack` turns the 40-vector into a named struct once (every component
reads `s.PHS`, not `x(26)` — the code stays greppable against the
thesis); then the [fixed causal order](@code/tour) runs; then component
`derivs` structs merge into `xdot`. The `bus` returns as a second
output — tests and the output map reuse it rather than recompute. The
last line is the [entire generator model](@plant/reheat-turbine).

`outputs` assembles the twelve thesis variables — seven straight from
states, five (`THS`, `PCTO`, `GCC`, `CRE`, `THR`) from the bus — which
is why it simply calls `f` and reads both results.

## linearize and jacobianX

[Central finite differences](@knowledge/stability-control), state by
state and input by input, with per-variable steps
`max(1e-6*|x0|, 1e-8)` — relative where the state is large, floored
where it is near zero. `jacobianX` is the A-matrix-only variant that
`trim` and the [eigenvalue test](@code/tests) share. Forty states means
eighty `f`-evaluations per Jacobian — at roughly a millisecond each,
interactive.

## trim: damped Newton, no toolboxes

```matlab
A  = obj.jacobianX(xeq, u0);
dx = -A\res;
lam = 1;
for ls = 1:8
    xt = xeq + lam*dx;  rt = obj.f(0, xt, u0);
    nt = norm(rt./max(abs(x0),1));
    if nt < n0, break; end
    lam = lam/2;
end
```

Newton steps on the residual with a halving line search, residuals
*scaled per state* (a BTU/lbm and a psia should count equally). This
replaces the thesis's Newton–Raphson-plus-steepest-descent (its
App. G) and — deliberately — requires no Optimization Toolbox: the
repository runs on a bare MATLAB Home license. Convergence from any
published point takes a handful of iterations
([why trim exists](@plant/steady-states)).

## simulate: ode15s with scaled tolerances

```matlab
opts = odeset('RelTol',1e-7,'AbsTol',obj.absTol(x0),'MaxStep',5);
sol  = ode15s(@(t,x) obj.f(t, x, ufun(t)), tspan, x0, opts);
```

The [stiff-integration page](@knowledge/stiff-integration) explains
every choice. `ufun` is a function of time, so test scripts express
steps as closures; step *discontinuities* are handled by the
[stop-and-restart pattern](@knowledge/stiff-integration) in
`test.util.simulateStep`, not by making `ufun` discontinuous
mid-integration.

::: why
Why structs and a sweep instead of one long vectorized function? At
~1 ms per evaluation the model is fast enough for every study in the
thesis, and the struct/bus style keeps a 1:1 correspondence between
code lines and listing lines — the property the whole
[verification effort](@code/tests) rests on. `docs/next_steps.md`
lists vectorization and caching as the upgrade path if long parameter
sweeps ever need it.
:::

::: code-map This file at a glance
| Verb | Used by |
|---|---|
| `f` | everything |
| `outputs` | test plotting, endpoint checks |
| `linearize` / `jacobianX` | [`test_eigenvalues`](@code/tests), `trim` |
| `trim` | every test's starting point |
| `simulate` | transient tests |
:::

Next: [SteadyState.m](@code/steady-state) — the numbers the model is
asked to reproduce.
