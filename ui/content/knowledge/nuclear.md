---
description: Fission, delayed neutrons, point kinetics with the prompt-jump approximation, and temperature-feedback reactivity — exactly the reactor physics this model uses.
---

# Reactor physics for one plant

This page teaches the minimum nuclear physics needed to read six
equations — the model's reactor — honestly. No cross-section libraries,
no transport theory: a power-plant dynamics model treats the core as a
*power source with feedback*, and that is what we build here.

## Fission, moderation, and why helium

A fissile nucleus (here uranium-235, with thorium breeding uranium-233
over the fuel's life) splits when it absorbs a neutron, releasing ~200
MeV and two-to-three fresh neutrons. Those neutrons are born *fast*;
they split further nuclei far more readily once slowed to thermal
speeds. Slowing them down is the **moderator**'s job — in an HTGR (high
temperature gas-cooled reactor), massive blocks of graphite, which also
happen to be refractory: the core tolerates temperatures a water
reactor never could. The coolant is **helium**: transparent to neutrons
(no reactivity penalty, no activation), chemically inert, and a
[one-line gas to model](@knowledge/steam-properties). The price is
pumping power — moving enough thin gas to carry 3000 MW takes the
[six steam-driven circulators](@plant/helium-loop) that make this
plant's dynamics so distinctive.

## Reactivity

Let one fission generation produce $k$ times the neutrons of the last.
**Reactivity** $\rho = (k-1)/k$ measures the imbalance: $\rho = 0$ is
steady (critical), $\rho > 0$ grows, $\rho < 0$ decays. Reactivity is
the *sum of small contributions* — control-rod position, fuel
temperature, moderator temperature — and the art of reactor dynamics is
bookkeeping them:

::: equation Net reactivity in the model
$$Z_{re} = \underbrace{\Phi_{rod}(L_{re})\cdot K_{rez}}_{\text{control rods}}
\;+\; \underbrace{3.019\!\cdot\!10^{-9}T_f^2 - 3.037\!\cdot\!10^{-5}T_f + 7.912\!\cdot\!10^{-3}}_{\text{fuel feedback (negative slope)}}
\;+\; \underbrace{1.019\!\cdot\!10^{-5}T_m - 1.037\!\cdot\!10^{-2}}_{\text{moderator feedback (positive slope)}}$$
:::

- **Rods** ($L_{re}$, input 2): an S-shaped worth curve, stored as an
  `afgen` lookup table. Inserting rods (larger $L_{re}$) removes
  reactivity.
- **Fuel temperature** (Doppler effect): hotter fuel absorbs more
  neutrons uselessly — *negative* feedback, fast (the fuel heats within
  seconds of a power rise). This is the reactor's built-in brake.
- **Moderator temperature**: in this core the coefficient is
  *positive* — hotter graphite slightly helps reactivity. Alone that
  would be alarming; in practice the graphite warms slowly (its
  [thermal mass is huge](@plant/reactor)) and the fuel's negative
  coefficient dominates the combined transient, as the thesis's
  rod-step experiment ([Case C](@plant/transients)) shows directly.

## Delayed neutrons — the gift

If all fission neutrons appeared instantly, reactor power would respond
to reactivity on the neutron lifetime (~10⁻² s here) — hopeless for
control. But ~0.47% of neutrons ($\beta_t = 4.7\cdot10^{-3}$) are
**delayed**: they emerge seconds to minutes later from decaying fission
fragments ("precursors"). Power can only change quickly by the small
prompt margin; the rest waits for precursor inventories to follow.
Point kinetics tracks exactly this: one equation for flux $n$, one per
precursor group $c_i$.

### Prompt jump

As long as $\rho$ stays well below $\beta_t$ (always true in normal
operation), the prompt-neutron balance settles in milliseconds —
so the thesis sets its derivative to zero and solves for flux
*algebraically*:

::: equation Prompt-jump flux (thesis eq. A-3, two lumped groups)
$$n = \frac{\ell\,(\lambda_1 c_1 + \lambda_2 c_2)}{\beta_t - \rho}, \qquad
\dot c_i = \frac{\beta_i}{\ell}\,n - \lambda_i c_i$$
:::

Watch the mechanism: step the rods in and $\rho$ drops, so $n$ *jumps
down instantly* (denominator grows) — then recovers partially as fuel
cools and feedback returns some reactivity, while the precursors decay
over minutes toward the new level. That double signature — prompt jump,
slow tail — is stamped on every reactor transient in
[the experiments](@plant/transients).

### Six groups lumped to two

Precursors come in six conventional groups. Carrying six states for
them is harmless but wasteful; the thesis compresses them into **two
equivalent groups** by moment-matching (Skinner–Cohen), yielding
$\lambda_1 = 0.524$ 1/s, $\lambda_2 = 0.0240$ 1/s, $\beta_1 =
1.47\cdot10^{-3}$, $\beta_2 = 3.24\cdot10^{-3}$. Those four constants
are `KRED1`, `KRED2`, `KREB1`, `KREB2` in
[Parameters.m](@code/parameters), and the two inventories are states 1
and 2 of the model. Two groups reproduce the six-group step response to
within plotting accuracy at this plant's timescales.

::: caution
The flux in the code, `CRE`, is *normalized* (≈ 0.985 at 100% load) and
the kinetics scale `KRELT` is 3.45·10⁻⁴ — not the physical neutron
lifetime 3.45·10⁻² s that the thesis's Table A-1 quotes. Both listings
agree on 3.45·10⁻⁴, and only that value reproduces the published
precursor states; in the prompt-jump formulation the constant merely
scales the precursor states, so the discrepancy is a normalization
choice, not a physics change. History: [Conventions](@code/conventions).
:::

## What point kinetics leaves out

No spatial power shape (the model splits fission heat 55/45 between two
fixed axial zones instead), no xenon poisoning (hours-scale, ignored for
these minutes-scale studies), and decay heat only as a placeholder
(`CRED = 0`) — which is why scram simulation is
[future work](@plant/transients). For control-oriented plant dynamics
between 50 and 100% load, none of these omissions bite.

Next: [Heat exchangers and boiling](@knowledge/heat-exchangers) — how
those 3000 MW get from graphite to steam.
