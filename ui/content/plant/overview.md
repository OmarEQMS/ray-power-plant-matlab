---
description: The 1160 MW Fulton-station HTGR at a glance — the plant that was never built, its unusual steam cycle, and the map for the component-by-component tour.
---

# The 1160 MW HTGR at a glance

This section walks through the plant the way energy goes through it:
fission heat into helium, helium heat into steam, steam into megawatts,
water back to the boilers. Every component page follows the same shape —
*why it exists, how it works, its design numbers, its governing
equations, and which of the model's 40 states live in it.*

## A plant that exists only as equations

The unit is real engineering: the 1160 MWe (megawatt-electrical) HTGR
(high temperature gas-cooled reactor) that General Atomic designed and
Philadelphia Electric ordered — two of them — for its **Fulton
station** in Lancaster County, Pennsylvania. Around 1975, as General
Atomic withdrew from the commercial HTGR market, the Fulton units were
cancelled. Asok Ray finished his 1976 thesis — a complete 40th-order
dynamic model built from the plant's design data — on a plant that had
just ceased to exist. No field data was ever taken, because there was
never a plant to take it from.

That history sets this site's epistemics. Ray verified his model's
*steady states* against the manufacturer's heat-balance sheets; his
*dynamics* — eigenvalues, transients — are predictions of the model,
validated by nothing but care. The MATLAB code documented here
[replicates Ray's model](@code/tests), quirks included: the claim is
"this is Ray's plant, in MATLAB", never "this is how Fulton would have
behaved."

## The plant, on one page

::: figure Helium in amber, main/reheat steam in blue, feedwater in teal, extraction dashed. Every component is clickable — it opens that component's page.
<svg class="plant-schematic" viewBox="0 0 900 560" role="img" aria-label="Schematic of the 1160 MW HTGR steam plant: helium loop on the left, steam cycle on the right">
<defs>
<marker id="mH" markerWidth="7" markerHeight="7" refX="5.5" refY="3" orient="auto"><path d="M0,0 L6,3 L0,6 z" fill="#b45309"/></marker>
<marker id="mS" markerWidth="7" markerHeight="7" refX="5.5" refY="3" orient="auto"><path d="M0,0 L6,3 L0,6 z" fill="#1d4ed8"/></marker>
<marker id="mW" markerWidth="7" markerHeight="7" refX="5.5" refY="3" orient="auto"><path d="M0,0 L6,3 L0,6 z" fill="#0f766e"/></marker>
</defs>
<a href="helium-loop.html"><title>Helium loops and circulators</title>
<g>
<rect class="comp" x="40" y="50" width="240" height="26" rx="4" fill="#fff7ed" stroke="#b45309" stroke-width="1.5"/>
<text x="160" y="67" text-anchor="middle" font-size="9" fill="#7c2d12">UPPER PLENUM · ≈600 °F</text>
<rect class="comp" x="40" y="194" width="240" height="26" rx="4" fill="#fff7ed" stroke="#b45309" stroke-width="1.5"/>
<text x="160" y="211" text-anchor="middle" font-size="9" fill="#7c2d12">LOWER PLENUM · ≈1350 °F</text>
</g></a>
<a href="reactor.html"><title>Reactor core</title>
<g>
<rect class="comp" x="100" y="76" width="120" height="118" rx="5" fill="#fdeaea" stroke="#b91c1c" stroke-width="1.6"/>
<text x="168" y="126" text-anchor="middle" font-size="10.5" fill="#7f1d1d">REACTOR</text>
<text x="168" y="140" text-anchor="middle" font-size="10.5" fill="#7f1d1d">CORE</text>
<text x="168" y="156" text-anchor="middle" font-size="8.5" fill="#991b1b">3000 MW(t)</text>
</g></a>
<path d="M115,84 V186" stroke="#b45309" stroke-width="2.4" marker-end="url(#mH)" fill="none"/>
<path d="M80,220 V256" stroke="#b45309" stroke-width="2.4" marker-end="url(#mH)" fill="none"/>
<path d="M150,285 H170" stroke="#b45309" stroke-width="2.4" marker-end="url(#mH)" fill="none"/>
<path d="M225,350 V400" stroke="#b45309" stroke-width="2.4" marker-end="url(#mH)" fill="none"/>
<path d="M225,444 V472 H20 V63 H40" stroke="#b45309" stroke-width="2.4" marker-end="url(#mH)" fill="none"/>
<text x="128" y="465" font-size="8" fill="#b45309">helium return</text>
<a href="reheater.html"><title>Reheat steam generator</title>
<g>
<rect class="comp" x="40" y="256" width="110" height="64" rx="5" fill="#eff6ff" stroke="#1d4ed8" stroke-width="1.6"/>
<text x="95" y="284" text-anchor="middle" font-size="9.5" fill="#1e3a8a">REHEAT SG</text>
<text x="95" y="298" text-anchor="middle" font-size="8" fill="#3730a3">one per loop</text>
</g></a>
<a href="steam-generator.html"><title>Once-through main steam generator</title>
<g>
<rect class="comp" x="170" y="256" width="110" height="94" rx="5" fill="#eff6ff" stroke="#1d4ed8" stroke-width="1.6"/>
<text x="225" y="296" text-anchor="middle" font-size="9.5" fill="#1e3a8a">MAIN SG</text>
<text x="225" y="310" text-anchor="middle" font-size="8" fill="#3730a3">once-through</text>
</g></a>
<a href="helium-loop.html"><title>Circulator turbine and compressor</title>
<g>
<rect class="comp" x="40" y="400" width="110" height="44" rx="5" fill="#f5f3ff" stroke="#6d28d9" stroke-width="1.6"/>
<text x="95" y="418" text-anchor="middle" font-size="8.5" fill="#4c1d95">CIRCULATOR</text>
<text x="95" y="431" text-anchor="middle" font-size="8.5" fill="#4c1d95">TURBINE (CT)</text>
<rect class="comp" x="170" y="400" width="110" height="44" rx="5" fill="#f5f3ff" stroke="#6d28d9" stroke-width="1.6"/>
<text x="225" y="418" text-anchor="middle" font-size="8.5" fill="#4c1d95">He COMPRESSOR</text>
<text x="225" y="431" text-anchor="middle" font-size="8.5" fill="#4c1d95">(CC)</text>
<line x1="150" y1="422" x2="170" y2="422" stroke="#6b7280" stroke-width="2.5" stroke-dasharray="4,3"/>
</g></a>
<a href="main-steam.html"><title>Main steam and the HP turbine</title>
<g>
<rect class="comp" x="340" y="80" width="140" height="34" rx="4" fill="#eff6ff" stroke="#1d4ed8" stroke-width="1.6"/>
<text x="410" y="94" text-anchor="middle" font-size="8.5" fill="#1e3a8a">MAIN STEAM HEADER</text>
<text x="410" y="107" text-anchor="middle" font-size="8" fill="#3730a3">2415 psia · 950 °F</text>
<rect class="comp" x="540" y="75" width="100" height="44" rx="5" fill="#f5f3ff" stroke="#6d28d9" stroke-width="1.6"/>
<text x="590" y="100" text-anchor="middle" font-size="9.5" fill="#4c1d95">HP TURBINE</text>
<rect class="comp" x="700" y="80" width="150" height="34" rx="4" fill="#eff6ff" stroke="#1d4ed8" stroke-width="1.6"/>
<text x="775" y="94" text-anchor="middle" font-size="8.5" fill="#1e3a8a">COLD REHEAT</text>
<text x="775" y="107" text-anchor="middle" font-size="8" fill="#3730a3">≈940 psia</text>
</g></a>
<a href="reheat-turbine.html"><title>Reheat turbine and generator</title>
<g>
<rect class="comp" x="340" y="430" width="140" height="34" rx="4" fill="#eff6ff" stroke="#1d4ed8" stroke-width="1.6"/>
<text x="410" y="444" text-anchor="middle" font-size="8.5" fill="#1e3a8a">HOT REHEAT HEADER</text>
<text x="410" y="457" text-anchor="middle" font-size="8" fill="#3730a3">550 psia · 1000 °F</text>
<rect class="comp" x="540" y="425" width="100" height="50" rx="5" fill="#f5f3ff" stroke="#6d28d9" stroke-width="1.6"/>
<text x="590" y="446" text-anchor="middle" font-size="9" fill="#4c1d95">IP + LP</text>
<text x="590" y="460" text-anchor="middle" font-size="9" fill="#4c1d95">TURBINES</text>
<circle class="comp" cx="590" cy="272" r="16" fill="#f5f3ff" stroke="#6d28d9" stroke-width="1.6"/>
<text x="590" y="277" text-anchor="middle" font-size="11" fill="#4c1d95">G</text>
<line x1="590" y1="119" x2="590" y2="256" stroke="#6b7280" stroke-width="2" stroke-dasharray="4,3"/>
<line x1="590" y1="288" x2="590" y2="425" stroke="#6b7280" stroke-width="2" stroke-dasharray="4,3"/>
<text x="602" y="340" font-size="8" fill="#6b7280">one shaft · 3600 rpm</text>
</g></a>
<a href="feedwater.html"><title>The feedwater train</title>
<g>
<rect class="comp" x="700" y="425" width="110" height="44" rx="5" fill="#ecfeff" stroke="#0e7490" stroke-width="1.6"/>
<text x="755" y="444" text-anchor="middle" font-size="9" fill="#155e75">CONDENSER</text>
<text x="755" y="457" text-anchor="middle" font-size="8" fill="#155e75">1.125 psia</text>
<rect class="comp" x="700" y="330" width="150" height="44" rx="5" fill="#f0fdfa" stroke="#0f766e" stroke-width="1.6"/>
<text x="775" y="348" text-anchor="middle" font-size="8.5" fill="#134e4a">LP HEATER +</text>
<text x="775" y="361" text-anchor="middle" font-size="8.5" fill="#134e4a">DEAERATOR</text>
<rect class="comp" x="700" y="255" width="150" height="40" rx="5" fill="#f0fdfa" stroke="#0f766e" stroke-width="1.6"/>
<text x="775" y="271" text-anchor="middle" font-size="8.5" fill="#134e4a">TURBINE-DRIVEN</text>
<text x="775" y="284" text-anchor="middle" font-size="8.5" fill="#134e4a">FEED PUMP</text>
<rect class="comp" x="700" y="180" width="150" height="34" rx="4" fill="#f0fdfa" stroke="#0f766e" stroke-width="1.6"/>
<text x="775" y="201" text-anchor="middle" font-size="8.5" fill="#134e4a">FEEDWATER HEADER</text>
</g></a>
<path d="M280,272 H315 V97 H340" stroke="#1d4ed8" stroke-width="2.4" marker-end="url(#mS)" fill="none"/>
<path d="M480,97 H540" stroke="#1d4ed8" stroke-width="2.4" marker-end="url(#mS)" fill="none"/>
<path d="M640,97 H700" stroke="#1d4ed8" stroke-width="2.4" marker-end="url(#mS)" fill="none"/>
<path d="M850,97 H860 V520 H60 V444" stroke="#1d4ed8" stroke-width="2.4" marker-end="url(#mS)" fill="none"/>
<text x="420" y="514" font-size="8" fill="#1d4ed8">cold reheat steam drives the circulator turbines</text>
<path d="M95,400 V320" stroke="#1d4ed8" stroke-width="2.4" marker-end="url(#mS)" fill="none"/>
<path d="M140,320 V360 H320 V447 H340" stroke="#1d4ed8" stroke-width="2.4" marker-end="url(#mS)" fill="none"/>
<text x="235" y="374" font-size="8" fill="#1d4ed8">to hot reheat</text>
<path d="M480,447 H540" stroke="#1d4ed8" stroke-width="2.4" marker-end="url(#mS)" fill="none"/>
<path d="M640,450 H700" stroke="#1d4ed8" stroke-width="2.4" marker-end="url(#mS)" fill="none"/>
<path d="M630,425 V352 H700" stroke="#1d4ed8" stroke-width="1.8" stroke-dasharray="5,4" marker-end="url(#mS)" fill="none"/>
<text x="600" y="390" font-size="8" fill="#1d4ed8">extraction</text>
<path d="M775,425 V374" stroke="#0f766e" stroke-width="2.4" marker-end="url(#mW)" fill="none"/>
<path d="M775,330 V295" stroke="#0f766e" stroke-width="2.4" marker-end="url(#mW)" fill="none"/>
<path d="M775,255 V214" stroke="#0f766e" stroke-width="2.4" marker-end="url(#mW)" fill="none"/>
<path d="M700,197 H300 V310 H280" stroke="#0f766e" stroke-width="2.4" marker-end="url(#mW)" fill="none"/>
<text x="490" y="191" font-size="8" fill="#0f766e">feedwater</text>
</svg>
:::

Follow the loops. **Helium** (amber): six circulator compressors
discharge ~600 °F helium into the upper plenum; it flows *down* through
the core, leaves the lower plenum at ~1350 °F, and gives its heat to
each loop's reheat SG (steam generator) and then main SG before
returning to its compressor. **Steam** (blue): the once-through SGs
raise 2415 psia, 950 °F steam for the HP (high pressure) turbines; the
HP exhaust — "cold reheat" — first *drives the circulator turbines*,
then is reheated to 1000 °F by primary helium and expanded through the
IP and LP (intermediate/low pressure) turbines. **Water** (teal):
condensate is heated, deaerated, and pumped by a turbine-driven feed
pump back to the SGs.

That cascade — circulators powered *in series* with the main steam
cycle, reheat done by the reactor's own helium instead of a furnace —
is what makes this plant's dynamics unlike a fossil unit's. Steam-side
disturbances immediately shake helium flow, and through it, the reactor.

::: metrics The plant at 100% load (per BOP set where applicable)
| Quantity | Value |
|---|---|
| Reactor thermal power | 3000 MW(t) |
| Electrical output | 2 × ≈580 MWe (model: 588.5 per set) |
| Main steam | 2415 psia, 950 °F, constant over 50–100% load |
| Hot reheat | 550 psia, 1000 °F |
| Helium, per loop | 517.4 lbm/s; 600 °F cold leg, 1350 °F hot leg |
| Feedwater flow, per set | 1109 lbm/s at ≈3195 psia pump discharge |
| Condenser | 1.125 psia |
| Configuration | 6 helium loops, 6 SGs, 6 reheat SGs, 2 turbine-generator sets |
:::

## The model at a glance

**40 states, 6 inputs, 12 outputs.** Nonlinear, open loop (no
controllers), continuous-time, built from first principles with every
distributed process [lumped](@knowledge/mass-energy) to ODEs (ordinary
differential equations). Where the states live:

| Subsystem | States | Page |
|---|---|---|
| Reactor kinetics + core thermal | 1–6 | [Reactor core](@plant/reactor) |
| Helium circulation | 7–13 | [Helium loops](@plant/helium-loop) |
| Main steam generator | 14–21 | [Once-through SG](@plant/steam-generator) |
| Reheat steam generator | 22–23 | [Reheat SG](@plant/reheater) |
| Main steam, governor valves, HP turbine | 24–31 | [Main steam](@plant/main-steam) |
| Hot reheat, IP/LP turbines | 32–35 | [Reheat turbine](@plant/reheat-turbine) |
| Condensate, heater, deaerator | 36–37 | [Feedwater train](@plant/feedwater) |
| Feed pumping and header | 38–40 | [Feedwater train](@plant/feedwater) |

The six inputs are normalized actuator positions: governor-valve area
`AGV`, rod insertion `LRE`, circulator control valve `ACV`, circulator
bypass valve `ACB`, feed-pump-turbine valve `APT`, and the SG trim
valve `ASGV` (held at 0.9). The twelve outputs are the thesis's plotted
variables — speeds, pressures, temperatures, flux, and electrical power.

## The global assumptions

Six assumptions shape everything (thesis Ch. 3): (1) lumped parameters
throughout; (2) no axial heat conduction; (3) unheated pipes and ducts
are perfectly insulated and store no heat; (4) **helium compressibility
and flow inertia are negligible** — primary-side pressure dynamics
settle in milliseconds and are dropped; (5) velocity and gravity heads
negligible in the flow laws; (6) macroscopic component models only (no
blade-level or condensation micro-dynamics). Assumption 4 is why the
helium loop contributes only *temperature* states, and why the whole
primary side rides on [one ideal-gas line](@knowledge/steam-properties).

## Where the tour goes

The next seven pages follow the energy: [reactor core](@plant/reactor),
[helium loops](@plant/helium-loop),
[once-through SG](@plant/steam-generator), [reheat SG](@plant/reheater),
[main steam and HP turbine](@plant/main-steam),
[reheat turbine and generator](@plant/reheat-turbine), and the
[feedwater train](@plant/feedwater). Three closing pages read the model
as a whole: its [steady states](@plant/steady-states), its
[stability across the load range](@plant/stability) — including the
famous open-loop instability below ~75% — and the
[six transient experiments](@plant/transients) that the MATLAB
replication reproduces.
