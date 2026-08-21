---
description: From SG discharge to cold reheat — the headers, the eight-valve admission scheme with its two lumped valve groups, and the HP turbine.
---

# Main steam and the HP turbine

Eight states (24–31) carry the steam from the steam generators' outlets
through the throttle and the HP (high pressure) turbine to the cold
reheat header. This is the plant's control front door: the governor
valves are input 1, and everything the operator does to load starts
here.

## Two nodes and a header

- **SX node** (`RSX`, `HSX`): the collection point for the three SGs'
  discharge per BOP set — a full
  [two-state node](@knowledge/mass-energy), because the SG hydraulics
  need its pressure (`PSX`) *and* the steam temperature calculation
  needs its enthalpy. The slow mode that
  [goes unstable at low load](@plant/stability) lives in `HSX`.
- **HS header** (`PHS`): the main steam header proper, a
  [one-state pressure node](@knowledge/mass-energy) held at 2415 psia
  across the whole load range by the plant's operating philosophy
  ([constant throttle pressure](@plant/steady-states)). Flow from SX to
  HS follows the compressible
  [$\sqrt{p_1^2 - p_2^2}$ law](@knowledge/flow-pressure), one-way.

Main steam temperature `THS` — output 4, rated 950 °F — is evaluated
right here from (`PHS`, `HSX`) by the superheated-steam
[property fit](@knowledge/steam-properties).

## Eight valves, two lumped groups

The HP turbine admits steam through eight parallel governor valves
opened [in sequence](@knowledge/turbines). The model lumps them into
exactly two groups:

- the **wide-open group** (`YGV1` valves, area fixed at 1/8 each) —
  pressure state `PGV1` behind them;
- the **partially-open group** (`YGV2` valves at area `AGV2` each) —
  pressure state `PGV2`.

A small valve-management routine maps the scalar demand `AGV` ∈ [0,1]
to the triple (`YGV1`, `YGV2`, `AGV2`) — at 100% load: 7 wide open +
1 partial. Valve flow uses a lookup of normalized flow vs. pressure
drop (the `HPZZZ` table) times an inlet-enthalpy correction; nozzle
flow downstream of each group uses the full
[choked/subsonic nozzle function](@knowledge/flow-pressure). The two
groups genuinely behave differently: the wide-open valves' *nozzles*
choke below ~60% rated flow, while a barely-open valve chokes at the
*valve* itself. Getting partial-arc admission right is why this model
carries two valve-chest states where a cruder one would carry none.

Downstream, both nozzle flows merge into the impulse chamber (`PHPI`,
output 5) — the linear-with-flow
["flow meter" pressure](@knowledge/turbines) — with the merged entropy
taken as the flow-weighted average of the two streams.

## HP turbine and the cold reheat node

The reaction stages pass flow by the Stodola-type law
$F_{hpo} = K_{hpo}\sqrt{P_{hpi}^{1.8} - P_{hx}^{1.8}}$, expand along
the [entropy path](@knowledge/turbines) with efficiency
$0.86 - 2.462(1-1/\sqrt\Gamma)^2$, and deliver `JHP` ≈ 106 MW per set —
a modest cut, because the HP expansion stops early: its exhaust still
has a circulator-driving and a reheat career ahead of it.
The exhaust collects in the **HX node** (`RHX`, `HHX` — two-state
again, ≈955 psia), from which three flows depart: the big one to the
cold reheat header (`FCR` → the
[circulator turbines](@plant/helium-loop)), a sub-1% bleed to the
[deaerator](@plant/feedwater) (`FHPDA`), and nothing else — no
extraction heaters on the HP side of this plant.

::: metrics Main steam and HP at 100% load (per BOP set)
| Quantity | Value |
|---|---|
| Throttle | 2415 psia, 950 °F, 1426 BTU/lbm |
| Governor valves | 7 wide open + 1 partial (`AGV` = 0.895) |
| Chest pressures `PGV1` / `PGV2` | 2309 / 1777 psia |
| Impulse pressure `PHPI` | 1748 psia (heat balance: 1750) |
| HP exhaust | 955 psia, 1335 BTU/lbm |
| HP power `JHP` | ≈106 MW mechanical |
:::

## What the experiments show

Closing the governor valves 5% ([Cases A and B](@plant/transients)) is
this subsystem's experiment: `PHS` rises ~43 psi (steam backs up),
`PHPI` drops abruptly then partially recovers, and — the thesis's
nicest physical result — electrical power dips, then ends *above* its
starting value: the backed-up SGs run hotter, main and reheat steam
temperatures climb ~45 and ~20 °F, and the cycle's efficiency gain
outweighs the throttling loss. Open-loop plants keep such surprises;
a pressure controller would trade them away.

::: caution
The valve-management logic recomputes its groups from the instantaneous
`AGV` each call. The original CSMP deck adds hysteresis bookkeeping
(a NOSORT block freezing `PGV2` tracking) that only matters during
large load *ramps* — the thesis's ±5% cases never leave the 7+1
configuration. The simplification is deliberate and documented; large
ramp studies should implement the bookkeeping first
([conventions](@code/conventions)).
:::

::: code-map Where this page lives in the code
| Concept | Code | Where |
|---|---|---|
| all of it | `MainSteamSystem.compute` | [`src/+model/MainSteamSystem.m`](@code/main-steam) |
| valve sequencing | `MainSteamSystem.valveManagement` | same file |
| choked nozzle | `MainSteamSystem.nozzle`, `KHP1/KHP2` | same file + [`Parameters.m`](@code/parameters) |
| valve-flow lookup | `HPZZZ_x/_y` + `model.afgen` | `src/+model/Parameters.m` |
| `THS` output | fit in `compute` | `src/+model/MainSteamSystem.m` |
:::

Next: [Reheat turbine and generator](@plant/reheat-turbine) — where
five-sixths of the megawatts come from.
