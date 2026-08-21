---
description: Why the model computes water and steam properties from region-specific polynomial fits, what they look like, and helium's one-line equation of state.
---

# Steam, helium and property fits

Every balance on the [previous page](@knowledge/mass-energy) needs
thermodynamic properties: given a pressure, what is the saturation
temperature? Given density and enthalpy, what pressure? In 1976 there
was no property library worth calling inside a simulation loop — so the
thesis fits **local polynomials** to the steam tables, one small fit per
plant location. The model inherits all of them.

## The property surface, in one paragraph

Water has three regimes the plant uses: **compressed liquid** (feedwater,
economizer), the **two-phase dome** (evaporator — liquid and vapor
coexisting at the saturation temperature fixed by pressure), and
**superheated steam** (everything from the superheater to the condenser
inlet). Inside the dome, pressure and temperature are locked together
(saturation); outside it, two properties are needed to fix the state.
The model's favorite working pair is $(\rho, h)$ — exactly the pair its
[two-state nodes](@knowledge/mass-energy) store.

## Region-specific fits

Rather than one global correlation, Appendix E of the thesis fits each
*location's* neighborhood. Samples, exactly as they appear in the code:

```matlab
% saturated water at the economizer/evaporator boundary (station 3)
RSG3 = -181.43 + .9212*HSG3 - .12053e-2*HSG3^2 + .4784e-6*HSG3^3;
TSG3 = 526.55 + 14.491*RSG3 - .2986*RSG3^2;
PSG3 = 15014. - 54.365*TSG3 + .05334*TSG3^2;

% superheated steam at the SG discharge node
PSX  = 9.65 + (1.25566*s.HSX - 1065.75)*s.RSX;

% superheated steam entering the IP turbine (hot reheat header)
PHR  = 0.68 + (1.1844*s.HHR - 952.28)*s.RHR;
```

Note the pattern of the superheated-steam fits: $p = a + (b\,h -
c)\,\rho$ — linear in $\rho$, linear in $h$. That is deliberate. It
makes the partial derivatives $\pdc{p}{h}{\rho}$ and $\pdc{p}{\rho}{h}$
needed by every node equation trivial constants-times-state, which in
1976 meant the difference between a model that ran and one that did not.

Entropy shows up too, but only where a turbine needs it: expansion work
is computed by following an isentrope, so the model fits $s(p,h)$ at a
turbine's inlet and $h(s,p)$ at its exhaust:

```matlab
SCTI  = -6.39612 - 0.107871*log(s.PCTI) + 1.20267*log(HCR) ...
        + 1.06722e-8*s.PCTI^2;
HCTOI = -291.35 + 975.61*SCTI - 8370/bus.PCTO + 0.110363*bus.PCTO*SCTI;
```

First line: entropy at the circulator-turbine inlet. Second: the
*ideal* (isentropic) exhaust enthalpy at the exhaust pressure. The
difference `HCR - HCTOI` is the ideal enthalpy drop that the
[turbine page](@knowledge/turbines) converts to work.

::: caution
The same physical property appears with *slightly different constants*
at different nodes — e.g. the exhaust-steam fit uses `1013.` in the
cold-reheat density line and `1014.36` in the exhaust-pressure line.
These are separate local fits, not typos, and the repository keeps each
one verbatim ([fidelity rule](@code/conventions)): "cleaning them up"
to a common property package would change the model being replicated.
The trade-off: fits are only valid near the operating range, roughly
50–100% load. Far outside it — start-up, scram — they extrapolate
nonsense, which is one reason those studies are listed as future work.
:::

## Shortcuts inside the steam generator

Two one-line fits carry a surprising amount of the
[steam generator](@plant/steam-generator)'s structure:

- **Compressed water:** $h = u + 11.7$ — enthalpy and internal energy
  differ by the small flow-work term $p/\rho$, nearly constant for
  liquid at ~2500 psia.
- **Superheated SG steam:** $h = u + 99.6$ — same idea, vapor-sized.

They let the SG store internal energy (`USG2`, `USG6`) — the physically
conserved quantity in a fixed volume — while the balances trade in
enthalpy.

## Helium: one line

The primary coolant is a near-ideal gas at ~700 psia, and the model
[neglects its pressure dynamics](@plant/helium-loop) entirely (helium
transients settle in milliseconds). So its entire equation of state is

::: equation Helium density
$$\rho_{He} = \frac{K_{pci}}{T + 460}, \qquad K_{pci} = \frac{144 \cdot 694.57 \cdot 4}{1545}$$
:::

— the ideal-gas law at the fixed loop pressure 694.57 psia, with
helium's gas constant $R = 1545/4$ ft·lbf/(lbm·°R) (universal gas
constant over molar mass 4). Its heat capacity is likewise one constant,
$c_p$ = `KPCCP` = 1.242 BTU/(lbm·°F). Monatomic gases are kind to
modelers.

Next: [Pressure-driven flow](@knowledge/flow-pressure) — the laws that
connect all these nodes together.
