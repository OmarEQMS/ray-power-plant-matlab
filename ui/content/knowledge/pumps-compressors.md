---
description: Homologous pump curves, the axial helium compressor and its closed-form flow solution, and the torque-balance ODE every variable-speed shaft obeys.
---

# Pumps, compressors and shafts

Turbines extract; pumps and compressors push. This plant has three that
matter dynamically — the feed pump, the condensate pump, and the six
helium circulator compressors — and two variable-speed shafts whose
speeds are states. One page covers all of them.

## Centrifugal pumps: homologous curves

A centrifugal pump's head depends on how fast it spins and how much it
passes. Scale flow $Q$ and speed $N$ by their design values and one
quadratic covers the whole family (thesis App. C):

::: equation Pump head and efficiency curves
$$H = a_1\left(\tfrac{N}{N_0}\right)^2 + a_2\tfrac{N}{N_0}\tfrac{Q}{Q_0} + a_3\left(\tfrac{Q}{Q_0}\right)^2,
\qquad \eta = a_0 - a_4\left(1 - \frac{Q/Q_0}{N/N_0}\right)^2$$
:::

Head rises with speed squared (the $a_1$ term), droops with flow (the
negative $a_3$), and efficiency peaks when flow tracks speed. The
model's two instances:

| Pump | $a_0$ | $a_1$ | $a_2$ | $a_3$ | $a_4$ |
|---|---|---|---|---|---|
| Feed pump (booster+main combined) | 0.85 | 8598 | 2615 | −3337 | 0.523 |
| Condensate pump (constant speed) | 0.82 | 906 | 29.5 | −184 | 0 |

From head come the quantities the rest of the plant needs: discharge
pressure $p = p_{suction} + H\rho/144$, enthalpy rise $\Delta h =
H/(778\,\eta)$ (the [unit constants](@knowledge/units) again), and
shaft torque $X = H W/(\eta N)$. The feed pump's suction pressure
includes the deaerator's static head — the NPSH (net positive suction
head) margin that is the reason deaerators sit high in real plant
buildings.

## The helium compressor, solved in closed form

Each circulator is a single-stage **axial** compressor. Its map is a
quadratic in normalized speed $\nu$ and corrected flow $\gamma$:
$\Delta p/p = \alpha_1\nu^2 + \alpha_2\nu\gamma + \alpha_3\gamma^2$.
But the compressor works against a *known* load — the helium loop's
friction, $\Delta p = K_f G^2/\rho$ — so the thesis equates the two and
solves the quadratic **once, analytically**, leaving the model a single
explicit line for loop flow:

```matlab
OCC1 = p.KCC/TCCU/RPC/p.KCCP + 0.049;
GCCU = NCTU*(0.031315 + sqrt(0.031315^2 + 0.015168*OCC1))/OCC1;
GCC  = GCCU*p.KCCG/sqrt(TCCU);
```

No iteration, no algebraic loop: given shaft speed `NCT` and loop
temperatures, helium flow follows. Efficiency uses the same peak-ratio
pattern as the pumps, $\eta_{cc} = 0.81 - 1.25(1 - \gamma/\nu)^2$, and
compressor torque is $X_{cc} = 144\,\Delta p\,G/(\rho N \eta)$.
Compression also *heats* the helium — the `TCCO` line adds the
isentropic temperature rise plus the inefficiency losses — and that
warmed helium is what enters the reactor core.

::: caution
The constant 0.031315 in the closed form is $\alpha_2/2$; one thesis
scan prints it as 0.31315. The tenfold difference sends loop flow to
4152 lbm/s instead of 517. The FORTRAN listing and the steady-state
check both pin the small value — a good example of why
[every ambiguous digit was resolved numerically](@code/conventions).
:::

## The shaft ODE

Anything spinning obeys Newton's rotational law. For each
variable-speed shaft (thesis eq. C-9):

::: equation Shaft speed dynamics
$$K_J\,\dot N = X_{turbine} - X_{load} - K_{fw}\left(\tfrac{N}{N_0}\right)^{1.7}$$
:::

Driving torque from the [turbine kit](@knowledge/turbines)
($X = 778\,F\,\Delta h/N$), load torque from this page, and a
friction-windage term with the empirical 1.7 exponent. Two shafts are
states:

- `NCT` — circulator turbine + compressor (inertia `KCTJ` = 10.56):
  *light and lively*, the plant's way of modulating helium flow within
  seconds;
- `NFP` — feed-pump turbine + feed pump (inertia `KFPJ` = 160):
  heavier, setting feedwater flow through the pump curves.

The main turbo-generator shaft is *not* a state: it is locked to the
grid at synchronous speed ($N = 1$ in every efficiency curve), so its
angular momentum never varies. A grid-coupled study would promote it —
[future work](@plant/transients).

## How speed becomes control

Neither variable-speed shaft has a speed *controller* in this open-loop
model — speeds settle wherever torques balance. The inputs merely tilt
the balance: `ACV`/`ACB` change steam admission to the circulator
turbines, `APT` to the feed-pump turbine. Watching `NCT` and `NFP`
drift to new equilibria after a valve step *is* watching these torque
balances re-solve themselves — see
[Cases D, E and F](@plant/transients).

Next: [Differential equations, a refresher](@knowledge/ode-refresher) —
the calculus warm-up before forty coupled equations get X-rayed.
