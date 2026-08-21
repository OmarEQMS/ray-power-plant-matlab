---
description: Sixty-four lines for the whole nuclear side — reactivity sum, prompt-jump flux, the two-zone thermal ladder and the helium temperature chain.
sourceFile: src/+model/Reactor.m
---

# Reactor.m

The entire nuclear side of the plant in 64 lines: `algebra` computes
reactivity, flux and the helium-side temperatures; `derivs` returns
six derivatives. Physics: [reactor page](@plant/reactor); theory:
[kinetics page](@knowledge/nuclear).

## algebra: reactivity and the prompt jump

```matlab
TREF = (s.TREF1+s.TREF2)/2;
TREM = (s.TREM1+s.TREM2)/2;
ZREFT = 3.01906e-9*TREF^2 - 3.037e-5*TREF + 7.91197e-3;
ZREMT = 1.0185e-5*TREM - 1.0374e-2;
ZREL  = model.afgen(p.RODPOS_x, p.RODPOS_y, u.LRE) * p.KREZ;
ZRE   = ZREFT + ZREMT + ZREL;
CRE = (p.KRED1*s.CRE1 + p.KRED2*s.CRE2)*p.KRELT/(p.KREB1+p.KREB2-ZRE);
```

Line for line: zone-averaged fuel and moderator temperatures; the two
[feedback fits](@knowledge/nuclear) (quadratic fuel, linear
moderator); rod worth from the lookup table scaled by `KREZ`; the sum;
then the [prompt-jump flux](@knowledge/nuclear) — precursor decay rate
over prompt margin. Power follows as `JRE = KREMW*(CRE + CRED)` in MW
(with `CRED` the dormant decay-heat hook) and `QRE` in BTU/s.

## algebra: the helium chain

```matlab
OREG1 = p.KREMG1/(.1 + .9*abs(p.KPCG/bus.GCC)^.8);
TREG1O = (OREG1*s.TREM1 + (GRECP - p.KRETG1*OREG1)*TREGI) ...
         /(GRECP + OREG1*(1-p.KRETG1));
```

The [flow-dependent conductance](@knowledge/heat-exchangers) with its
0.8 exponent, then the closed-form gas outlet for zone 1 — the lumped
counterflow relation solved for `TREG1O`. Zone 2 repeats the pattern,
producing the core outlet `TREGO`. Inlet `TREGI` arrives on the bus
from the [compressor discharge](@code/helium-loop) — which is why
`HeliumLoop.compressorAlgebra` runs *before* the reactor in the
[sweep](@code/tour).

## derivs: six lines, six states

```matlab
d.CRE1  = p.KREB1*bus.CRE/p.KRELT - p.KRED1*s.CRE1;
d.CRE2  = p.KREB2*bus.CRE/p.KRELT - p.KRED2*s.CRE2;
d.TREF1 = (bus.QRE1 - bus.QREFM1)/p.KREFC1;
d.TREM1 = (bus.QREFM1 - bus.QREMG1)/p.KREMC1;
d.TREF2 = (bus.QRE2 - bus.QREFM2)/p.KREFC2;
d.TREM2 = (bus.QREFM2 - bus.QREMG2)/p.KREMC2;
```

Two precursor balances, four in-minus-out-over-capacity
[thermal balances](@knowledge/mass-energy) down the ladder
fission → fuel → moderator → helium, with the 55:45 split (`KREQ`)
applied upstream in `algebra`.

::: caution
`KREMC2` — the lower-zone moderator heat capacity — reads ambiguously
in the scans (1.44e5 vs 3.44e5). The CSMP value 1.44e5 is implemented;
a flagged test run showed the eigenvalue impact negligible either way.
This is the pattern for all [ambiguity calls](@code/conventions):
decide, document, and quantify what the other reading would have done.
:::

::: code-map This file at a glance
| Piece | Lines | Feeds |
|---|---|---|
| reactivity + flux | `algebra` top | `bus.CRE` (output 10), `bus.QRE` |
| zone heat splits | `QRE1/QRE2` | the four thermal derivs |
| helium chain | `OREG*`, `TREG*` | `bus.TREGO` → [`HeliumLoop`](@code/helium-loop) lower-plenum lag |
| six derivatives | `derivs` | states 1–6 |
:::

Next: [HeliumLoop.m](@code/helium-loop) — the file that runs first and
closes the primary circuit.
