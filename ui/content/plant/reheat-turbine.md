---
description: The hot reheat header, the lumped IP/LP expansion with its extractions, and the generator the model deliberately does not simulate.
---

# Reheat turbine and generator

Four states (32–35) cover everything downstream of the reheaters: the
hot reheat header, the IP (intermediate pressure) turbine, the two LP
(low pressure) turbines, and — as a single efficiency constant — the
generator. The thesis calls the lumped IP+LP machine the **reheat
turbine** (RT), and it produces about five-sixths of the plant's power.

## The hot reheat header

`RHR`, `HHR` — a full [two-state node](@knowledge/mass-energy),
collecting `3*FRH` from the three reheat SGs per BOP set. Its pressure
`PHR` (550 psia rated) and temperature `THR` (output 9, 1000 °F rated)
come from the [property fits](@knowledge/steam-properties). The header
matters dynamically because it is large (`KHRV` = 7290): it low-passes
reheater fluctuations before the IP sees them, and its enthalpy state
is how hot-reheat *temperature* excursions propagate on a
minutes-timescale.

## IP, LP, and the extraction ladder

Flows follow the [p²-difference law](@knowledge/flow-pressure) down the
ladder: header → IP (`FIP`), IP → LP (`FLP`), LP → condenser (`FLPO`,
with the 1.904 exponent). Two pressure states sit at the tap points:

- `PIP` — the IP extraction pressure (170 psia rated). From here steam
  bleeds to the [deaerator](@plant/feedwater) (`FDA`) and to the
  [feed-pump turbine](@plant/feedwater) (`FPT`); what remains enters
  the LP sections.
- `PLP` — the lumped LP extraction pressure (82 psia). One tap (`FHT`)
  feeds the [LP heater train](@plant/feedwater); the thesis folds the
  LP turbines' three physical extraction stages into this single
  highest-pressure point, with the extraction enthalpy `HLP`
  interpolated from a small table and corrected by the reheat
  temperature.

Work comes from the [standard kit](@knowledge/turbines) twice — IP
efficiency 0.90, LP 0.88, both at fixed synchronous speed — plus the
exhaust term:

::: equation Reheat-turbine power (per BOP set)
$$J_{rt} = \left[F_{ip}(H_{hr} - H_{ip}) + F_{lp}(H_{ip} - H_{lp}) + F_{lpo}(H_{lp} - H_{lpo})\right] K_{mw} \approx 495\ \text{MW}$$
:::

## The generator, by choice, is a constant

$J_{gn} = E_{gn}(J_{hp} + J_{rt})$ with `EGN` = 0.98, at fixed
synchronous speed — that is the entire electrical model, and output 12.
The thesis derives full synchronous-machine and AVR (automatic voltage
regulator) equations in its Appendix F but deliberately leaves them
unconnected: this is a *plant thermodynamics* model, its shaft is
grid-locked, and generator electromechanics (sub-second) would only
deepen the [stiffness](@knowledge/stiff-integration) for phenomena the
study never probes. The model keeps the door open — every efficiency
curve already carries the shaft-speed argument `NGN`, frozen at 1.

::: metrics The reheat turbine at 100% load (per BOP set)
| Quantity | Value |
|---|---|
| Hot reheat in | 550 psia, 1000 °F, `FIP` = 1106 lbm/s |
| IP extraction `PIP` | 170.1 psia; `FDA` 58.5 + `FPT` 44.8 lbm/s |
| LP extraction `PLP` | 81.7 psia; `FHT` 183.9 lbm/s |
| LP exhaust | 1.125 psia, 1032 BTU/lbm |
| Power `JRT` / electrical `JGN` | ≈495 MW / 588.5 MW (heat balance: 580) |
:::

## What the experiments show

The reheat turbine is mostly a faithful follower: in every
[transient case](@plant/transients) `JGN` tracks the enthalpy story
upstream. Its own signature is visible in Case F (feed-pump valve):
starving feedwater raises steam temperatures strongly, and `JGN`
*rises* 17 MW while every flow falls — pure quality-over-quantity, the
Rankine cycle rewarding hotter steam. The IP extraction states also
close two feedback loops nobody planned as control loops: `PIP` sets
both deaerator heating and feed-pump-turbine supply, so LP-side
pressure sags propagate into feedwater capability — visible as the
gentle `NFP` sag in Cases A and C.

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| header + turbines | `ReheatTurbine.algebra/derivs` | [`src/+model/ReheatTurbine.m`](@code/reheat-path) |
| extraction enthalpy table | `ENTHLP_x/_y` + temperature correction | [`src/+model/Parameters.m`](@code/parameters) |
| power lines | `bus.JRT`, `bus.JGN` | `ReheatTurbine.m` + [`Plant.m`](@code/plant-class) |
| generator constant | `EGN`, `NGN` | `src/+model/Parameters.m` |
:::

Next: [The feedwater train](@plant/feedwater) — closing the loop from
condenser vacuum back to 3200 psia.
