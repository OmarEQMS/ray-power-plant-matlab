---
description: The four flow laws of the model — orifice, compressible p²-difference, choked nozzle, and true momentum — and the R-L-C network picture that organizes them.
---

# Pressure-driven flow

Between any two [storage nodes](@knowledge/mass-energy) sits a flow —
through a valve, a nozzle, a tube bundle, a turbine stage. The model
needs each flow as an *algebraic* function of the neighboring pressures.
There are exactly four laws to learn.

## 1. The incompressible orifice

Push liquid (or barely-expanding steam) through a restriction and
friction gives $\Delta p \propto F^2/\rho$. Inverted:

::: equation Orifice law
$$F = K\,A\,\sqrt{|p_1 - p_2|\;\rho}\;\cdot\;\mathrm{sgn}(p_1 - p_2)$$
:::

$K$ absorbs geometry and units, $A$ is the (normalized) valve area. The
model writes the sign logic with the CSMP switch `insw`:

```matlab
FCV = p.KCV*u.ACV*sqrt(abs(s.PCR-s.PCTI)*RCR)*model.insw(s.PCR-s.PCTI,-1,1);
```

Some flows are **reversible** like this one (`insw(Δ,-1,1)` — flow can
back up), others **one-way** (`insw(Δ,0,1)` — a check valve or a
physical impossibility of reversal, e.g. the reheater's `FRH`). The
[conventions page](@code/conventions) lists which is which.

## 2. The compressible p²-difference

For a gas expanding down a longer path (a header-to-header pipe, turbine
reaction stages), density falls with pressure along the way. Model the
path as polytropic, $p/\rho^\lambda$ constant, integrate the friction
law, and the clean result (thesis eq. B-28) is a difference of pressure
*powers*:

::: equation Polytropic path flow
$$F = K\sqrt{p_1^{\,\mu} - p_2^{\,\mu}}, \qquad \mu = \frac{k(2-\eta)+\eta}{k}$$
:::

For an adiabatic pipe ($\eta = 0$): $\mu = 2$, giving the workhorse
$F = K\sqrt{p_1^2 - p_2^2}$ used for `FHS`, `FCR`, `FIP`, `FLP`, `FDA`,
`FHT`. For working turbine stages $\mu$ lands near 1.8–1.9: the HP
reaction stages run on $\sqrt{p_1^{1.8} - p_2^{1.8}}$ and the LP
exhaust uses exponent 1.904. When $p_2 \ll p_1$ this law collapses to $F \propto
p_1$ — the famous linear "Stodola cone" regime where flow depends only
on inlet pressure.

## 3. The choked nozzle

A converging nozzle cannot pass more flow than sonic velocity at its
throat allows. Define the pressure ratio $\xi = p_2/p_0$; isentropic
ideal-gas theory (thesis eq. B-11) gives flow $F = K\sqrt{p_0\rho_0}\,
\Phi(\xi)$ with

::: equation Nozzle function
$$\Phi(\xi) = \begin{cases}
1 & \xi \le \xi_c \quad\text{(choked: downstream cannot be felt)}\\[2pt]
K_2\sqrt{\xi^{2/k} - \xi^{(k+1)/k}} & \xi_c < \xi < 1\\[2pt]
0 & \xi \ge 1
\end{cases}$$
:::

where the critical ratio $\xi_c = \left(\tfrac{2}{k+1}\right)^{k/(k-1)}$
is ≈ 0.546 for HP-turbine steam ($k = 1.3$) and ≈ 0.548 for
circulator-turbine steam ($k = 1.29$). The model implements $\Phi$ twice
— `MainSteamSystem.nozzle` and inline in `HeliumLoop` — and choking is
not exotic there: at 100% load the wide-open governor valves' nozzles
run *choked*, their flow set purely by chest pressure. That is exactly
what makes the HP impulse-stage pressure `PHPI` a clean internal flow
meter.

## 4. True momentum — one place only

Laws 1–3 are *static*: flow adjusts to pressures instantly. That is fine
when the fluid column is light. It fails for the **feedwater line**: a
1100 ft pipe full of dense water from the deaerator to the steam
generators. Newton for the column (thesis eq. D-22):

::: equation Flow inertia
$$\frac{1}{A}\,\frac{d(F\ell)}{dt} = p_1 - p_2 - (\text{friction}) + (\text{pump head})$$
:::

This makes the feedwater flow `WFP` itself a state — the model's fastest
one (eigenvalue ≈ −17 1/s at full load) — and note $d(F\ell)/dt = \ell\dot F +
F\dot\ell$: the column's effective length *changes* as the
economizer boundary `LSG13` moves, which couples the
[steam generator](@plant/steam-generator)'s slow boiling dynamics
directly into the plant's fastest equation. The full line is walked on
the [feedwater code page](@code/feedwater).

## The network picture

The thesis frames the whole plant as a nonlinear electrical network:

| Electrical | Hydraulic | In the model |
|---|---|---|
| Capacitor | storage volume | every pressure/density node |
| Resistor | valve, orifice, stage | laws 1–3 |
| Inductor | fluid column inertia | the feedwater line only |
| Source | pump/compressor head | [next pages](@knowledge/pumps-compressors) |

Every fluid state in the plant is a capacitor voltage or an inductor
current in this analogy. When you read a new component, sketching its
R-C ladder first makes the equations self-evident.

Next: [Reactor physics for one plant](@knowledge/nuclear) — the one
part of the toolkit thermal plants don't have.
