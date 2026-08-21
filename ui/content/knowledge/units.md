---
description: The English engineering unit system the model lives in — psia, °F, BTU, lbm — and the 144s and 778s that stitch it together.
---

# Units and the English engineering system

Every equation on this site, and every line of the MATLAB model, works in
the US customary units of 1976 American power engineering. Before any
physics, learn to read them fluently — half of the "mystery constants"
in the code are nothing but unit conversions.

::: why
The temptation is to convert everything to SI (Système International)
and be done. Resist it. The model is built from roughly 130 empirical
constants and property fits transcribed from the thesis, all expressed
in these units; converting them would touch every coefficient and
invite transcription errors with no physical payoff. The repository's
rule (see [Conventions](@code/conventions)) is fidelity to the original
— so the units come along.
:::

## The base units

| Quantity | Unit | Notes |
|---|---|---|
| Pressure | psia | pounds per square inch, **absolute** (not gauge) |
| Temperature | °F | absolute form: Rankine, $\degR = \degF + 460$ |
| Energy, enthalpy | BTU, BTU/lbm | 1 BTU ≈ 1055 J; enthalpy per pound-mass |
| Mass, flow | lbm, lbm/s | pound-mass |
| Density | lbm/ft³ | |
| Length, area, volume | ft, ft², ft³ | |
| Shaft speed | rad/s | not rpm — the model is already "SI-flavored" here |
| Torque | ft·lbf | pound-force × foot |
| Power | MW | converted from BTU/s at the last moment |

Two constants glue the mechanical and thermal halves together:

::: definition The two conversion constants
- **144** converts between ft² and in²: a pressure in psia (lbf/in²)
  multiplied by 144 becomes lbf/ft², which matches densities in lbm/ft³
  and lengths in ft.
- **778** (more precisely 778.16 ft·lbf/BTU) is the mechanical
  equivalent of heat: it converts shaft work in ft·lbf to thermal energy
  in BTU and back.
:::

You will meet both constantly. Two real lines from the model:

```matlab
XCT  = 778*FCT*HCTD/NCT;          % torque [ft.lbf] from power [BTU/s]
PFPS = bus.PDA + p.KDAL*bus.RDA/144;  % psia from a 55 ft water column
```

In the first, steam flow `FCT` (lbm/s) times enthalpy drop `HCTD`
(BTU/lbm) is power in BTU/s; times 778 it becomes ft·lbf/s; divided by
shaft speed (rad/s) it becomes torque. In the second, a static head
`KDAL` = 55 ft of water at density `RDA` (lbm/ft³) gives lbf/ft², and
/144 turns it into psi.

## Rankine when it matters

Property physics cares about *absolute* temperature. The model stores
temperatures in °F and adds 460 exactly where absolute temperature is
required — most visibly in the helium ideal-gas law:

::: equation Helium density at the (assumed constant) loop pressure
$$\rho_{He} = \frac{K_{pci}}{T + 460}$$
:::

with $K_{pci}$ baking in the loop pressure of 694.57 psia and helium's
gas constant, 386.25 ft·lbf/(lbm·°R). The same `+460` appears in
turbine-efficiency and compressor normalizations. When you see a bare
`460`, read "convert to Rankine".

## Normalized inputs

The five control inputs — governor valve area, rod insertion, circulator
control and bypass valve areas, feed-pump-turbine valve area — are all
expressed **per unit** (pu), from 0 to 1 of the design range. That makes
step experiments easy to state ("−5% governor valve area") and keeps
valve coefficients like `KCV` in one place. One oddity worth knowing
now: the circulator control valve sits at `ACV` = 1.016 pu at 100% load
— slightly more than "fully open," because the normalization point and
the operating point differ. The listing confirms the value; it is not a
typo.

## Per-set and per-loop bookkeeping

The real plant has **two identical turbine-generator sets** (580 MWe
each) fed by **six helium loops** (three per set). The model simulates
one representative set and one representative loop, so:

- steam-side flows (`WFP`, `FGV`, `FIP`, …) are **per set** — multiply
  by 2 for the whole plant;
- helium flow `GCC` is **per loop** — the reactor sees `GRE = 6*GCC`;
- factors of **3** convert between one set and its three steam
  generators: `WSG1 = WFP/3`, and the header nodes collect `3*FSGO`,
  `3*FRH`, `3*(FCV+FCB)`.

Electrical output `JGN` ≈ 588 MW is therefore *per set*; the plant total
is twice that, ≈ 1160 MWe — the plant's nameplate. When a number on this
site looks half or a sixth of what you expected, check this table first.

Next: [States, ODEs and equilibrium](@knowledge/states-odes) — what the
"40th order" in "40th-order model" actually means.
