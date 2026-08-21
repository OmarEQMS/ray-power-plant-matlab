---
description: Isentropic drops, impulse and reaction stages, stage efficiency, and the reheat cycle — how the model turns steam conditions into megawatts.
---

# Steam turbines

Four different steam turbines live in this plant — the HP (high
pressure) pair, the lumped IP/LP (intermediate/low pressure) "reheat
turbine", six little circulator turbines, and a feed-pump turbine — and
the model computes all of them with one small kit: an isentropic drop, a
flow law, and an efficiency curve.

## Work from an enthalpy drop

Steam expanding through a stage trades enthalpy for kinetic energy and
then shaft work. The ideal (reversible, adiabatic) expansion follows a
line of constant entropy: from inlet state $(p_1, h_1)$, compute
$s_1$, then the **isentropic exhaust enthalpy** $h_{2s}(s_1, p_2)$ —
both via [property fits](@knowledge/steam-properties). The ideal drop is
$\Delta h_s = h_1 - h_{2s}$; the real machine delivers a fraction:

::: equation Stage work and efficiency
$$w = \eta\,\Delta h_s \;\;\text{per lbm}, \qquad
\eta = a_0 - a_1\left(1 - \frac{N}{\sqrt{\Gamma}}\right)^{2}$$
:::

The efficiency curve (thesis eq. B-31) says: a stage is happiest when
blade speed matches steam speed. $N$ is shaft speed relative to design
and $\Gamma$ the isentropic drop relative to design; run the machine off
that ratio and efficiency falls quadratically. Coefficients per machine:

| Machine | $a_0$ | $a_1$ | Note |
|---|---|---|---|
| HP reaction stages | 0.86 | 2.462 | $N = 1$ always (synchronous) |
| IP | 0.90 | 2.0 | $N = 1$ |
| LP | 0.88 | 2.0 | $N = 1$ |
| Circulator turbine | 0.85 | 2.2 | $N$ varies — this term *matters* |
| Feed-pump turbine | 0.806 | 3.91 | $N$ varies |

For the grid-locked HP/IP/LP the curve only moves when the *drop*
changes (part load); for the two variable-speed machines it is the
heart of their [shaft dynamics](@knowledge/pumps-compressors).

## Impulse vs reaction, and which flow law applies

- An **impulse (Rateau) stage** takes the whole pressure drop in a
  fixed nozzle and hits the wheel with a jet — flow follows the
  [choked-nozzle law](@knowledge/flow-pressure). The HP turbine's first
  stage and the entire (single-stage) circulator turbine are impulse;
  that is why both carry the $\Phi(\xi)$ nozzle function, and why the
  HP impulse-chamber pressure `PHPI` is such a faithful flow meter.
- A **reaction multi-stage group** spreads the drop over many rows;
  seen from outside it behaves like the
  [polytropic path](@knowledge/flow-pressure): $F =
  K\sqrt{p_1^{\mu} - p_2^{\mu}}$ with $\mu \approx 1.8$–1.9 (Stodola).
  The HP after its impulse stage, the IP, and the LP groups all use it.

## The cascade this plant runs

Follow the steam once, because this plant's arrangement is unusual and
everything downstream depends on it:

**SG → HP turbine → circulator turbines → reheaters → IP → LP →
condenser.**

The HP exhaust ("cold reheat", ~955 psia) does not go straight to a
reheater as in a fossil unit — it first **drives the six helium
circulators** as their turbine steam supply, dropping to ~651 psia, and
only then flows through the reheat steam generators to the IP turbines.
The circulators are thus *in series with the main cycle*: helium
pumping power is taken not from the electrical bus but as an enthalpy
toll on the reheat steam. Elegant — and dynamically consequential,
because anything that changes HP exhaust conditions immediately shakes
the helium loop. A bypass valve around the circulator turbines gives
the operator a second, faster handle on that coupling
([the helium loop page](@plant/helium-loop) takes it from here).

## Why reheat at all

Expanding 2415 psia steam in one pass to condenser vacuum would end
deep in the wet region — droplets erode blades and efficiency falls.
Reheating back to 1000 °F at ~550 psia keeps the LP expansion dry and
adds cycle efficiency. The price is plumbing: two more headers (cold
and hot reheat), each a [storage node with states](@plant/main-steam).

## Governor valves and admission

The HP turbine drinks through **eight parallel governor valves** feeding
separate nozzle arcs. At partial load the plant does not throttle all
eight equally (that wastes availability); it opens them *in sequence* —
some wide open, one partially open — so most steam passes unthrottled.
The model's valve-management logic reproduces the sequencing (at 100%
load: 7 wide open + 1 partial), and it is the reason the model carries
*two* valve-chest pressure states `PGV1`/`PGV2` rather than one. Details
on the [main steam page](@plant/main-steam).

## From work to megawatts

Sum flow × drop over the sections and convert
[BTU/s to MW](@knowledge/units):

```matlab
JHP = FHPO*(HHS - HHPO)*p.KMW;
JRT = (FIP*(s.HHR-HIP) + FLP*(HIP-HLP) + FLPO*(HLP-HLPO))*p.KMW;
bus.JGN = p.EGN*(bus.JHP + bus.JRT);   % electrical, per BOP set
```

The generator itself is not simulated — it is a constant 98% efficiency
(`EGN`) at fixed synchronous speed. The thesis derives full generator
equations in its Appendix F for future grid studies; the model keeps
the turbine side honest and leaves electromechanics out.

Next: [Pumps, compressors and shafts](@knowledge/pumps-compressors) —
the machines that push instead of extract.
