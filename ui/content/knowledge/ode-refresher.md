---
description: ẋ, ∂f/∂x and δx are three different animals, and solutions of linear systems are sums of modes — the calculus behind the stability analysis, rebuilt from one equation.
---

# Differential equations, a refresher

The [stability page](@knowledge/stability-control) juggles three
derivative-look-alikes — $\dot{x}$, $\partial f/\partial x$, $\delta x$
— and then declares that solutions are "sums of modes". This page
rebuilds both ideas from the smallest possible example, so that page
reads as grammar rather than magic.

## One equation, one exponential

An ODE is a rule for the **rate** of a quantity, and the simplest one
is "the rate is proportional to the amount":

::: equation The mother of all linear ODEs
$$\dot{x} = a\,x \qquad\Longrightarrow\qquad x(t) = x(0)\,e^{at}$$
:::

The exponential is not one solution among many — it is *the* function
whose slope is a fixed multiple of its value, which is exactly what the
equation demands. Every verdict in the eigenvalue tables is this
picture with a different $a$:

- $a < 0$ — exponential **decay**, with time constant $\tau = 1/|a|$:
  63% of the way to zero after one $\tau$, done for practical purposes
  after five;
- $a > 0$ — exponential **growth**, doubling every $\ln 2/a$ seconds;
- $a = 0$ — an integrator: the state stays wherever it is put,
  neither pulled back nor pushed away (the knife-edge the plant sits
  near at 75% load).

The plant's numbers span both signs: the fastest mode at full load,
$a \approx -16.6$ 1/s (the `WFP` momentum state), has $\tau \approx
60$ ms; the famous instability at 50% load is nothing more exotic than
this equation with $a = +3.3\cdot10^{-3}$ 1/s — doubling time
$\ln 2/a \approx 3.5$ minutes.

## Three symbols, three different animals

The linearization story uses three notations that all *look* like
derivatives. Only two are, and they are different derivatives:

| Symbol | Read as | What it actually is |
|---|---|---|
| $\dot{x} = dx/dt$ | "x-dot" | **ordinary** time derivative: the rate of change of $x(t)$ along the trajectory. One independent variable — time. |
| $\partial f/\partial x$ | "partial of $f$" | a **sensitivity**: how much $f$ moves when *one* argument is nudged, every other argument frozen. A slope, not a rate — no time involved. |
| $\delta x$ | "delta-x" | **not a derivative at all**: a small deviation from equilibrium, $\delta x(t) = x(t) - x_0$. A function of time with a dot of its own. |

The dot is *ordinary* (that is the O in ODE) because every model
variable depends on time alone — the spatial detail inside each
component was averaged into lumps when the
[balances](@knowledge/mass-energy) were written, which is precisely
what spared the thesis partial *differential* equations.

The partial derivative is a number you could tabulate. The plant is
full of them: the property-fit slope $\pdc{P}{H}{\rho}$ in the
[deaerator equation](@knowledge/states-odes), or any entry of the
Jacobian, $A_{ij} = \partial f_i/\partial x_j$ — "if state $j$ were
displaced a hair with everything else held, how would the *rate* of
state $i$ change?"

The three meet in one line. Expand $f$ to first order around an
equilibrium (Taylor), remember $f(x_0,u_0)=0$ there, and:

::: equation All three symbols, each doing a different job
$$\underbrace{\dot{\delta x}}_{\text{rate of the deviation}}
\;=\;
\underbrace{\left.\frac{\partial f}{\partial x}\right|_{x_0}}_{\text{matrix of slopes, }A}
\;\underbrace{\delta x}_{\text{deviation itself}}$$
:::

An ordinary derivative on the left, forty×forty partial derivatives in
the middle, and deviations — plain differences — on the right.

## Superposition: the license to decompose

The nonlinear model offers no shortcuts: the response to two
disturbances together is not the sum of the responses to each. The
*linearized* model is different in kind. If $\delta x_1(t)$ and
$\delta x_2(t)$ both solve $\dot{\delta x} = A\,\delta x$, then so
does every weighted sum of them — differentiation and multiplication
by $A$ both respect sums. This **superposition** property is the
entire license for what follows: split any deviation into convenient
pieces, evolve each piece alone, add the results back up. It holds
only near the equilibrium, which is why the stability analysis begins
by linearizing.

## Modes: eigenvalues with shapes attached

An **eigenvector** of $A$ is a direction the matrix maps onto itself,
$A v = \lambda v$. Start the system exactly along one, $\delta x(0) =
c\,v$, and it never leaves that line — the forty-dimensional equation
collapses to the scalar warm-up, $\delta x(t) = c\,v\,e^{\lambda t}$.
A **mode** is this pair: a *shape* $v$ (which states move together,
in what proportions) wearing a *clock* $e^{\lambda t}$.

A generic starting deviation lies along no eigenvector — so write it
as a mix of all of them and let superposition do the rest:

::: equation The sum of modes
$$\delta x(t) \;=\; \sum_{i=1}^{40} c_i\, v_i\, e^{\lambda_i t}$$
:::

with the constants $c_i$ set by the initial condition. That is the
whole meaning of "solutions are sums of modes": forty independent
exponential clocks, each ticking at its own eigenvalue, and every
physical state a fixed mixture of their readings. Stability asks that
*every* clock wind down; a single growing exponential eventually
dominates any mixture it appears in, which is why one RHP eigenvalue
condemns the equilibrium.

A two-state example makes it concrete. Two equal metal lumps exchange
heat with each other and leak to the environment (temperatures
measured from ambient):

$$\dot{x}_1 = -2x_1 + x_2, \qquad \dot{x}_2 = x_1 - 2x_2$$

The eigenpairs are $\lambda=-1$ with $v=(1,1)$ — the lumps moving
*together*, cooling slowly through the leak — and $\lambda=-3$ with
$v=(1,-1)$ — the lumps *opposed*, their difference evened out fast by
the mutual exchange. Heat lump 1 and watch: $(1,0) =
\tfrac12(1,1) + \tfrac12(1,-1)$, so

$$x_1(t) = \tfrac12 e^{-t} + \tfrac12 e^{-3t}, \qquad
  x_2(t) = \tfrac12 e^{-t} - \tfrac12 e^{-3t}.$$

Neither trace is a single exponential — $x_2$ *rises* before it decays
— yet underneath, two clean modes tick away independently. The plant
is this with forty terms: watching `PHS` or `NCT` during a transient,
you are watching a forty-exponential mixture, which is why raw output
traces look nothing like textbook exponentials even though the
linearized model is built from nothing else.

## Complex pairs: oscillation inside an envelope

A real matrix can have complex eigenvalues, but only in conjugate
pairs $\sigma \pm j\omega$, with conjugate eigenvectors. Their two
terms combine into something real:

$$e^{\sigma t}\left(\alpha \cos\omega t + \beta \sin\omega t\right)$$

— an oscillation of period $2\pi/\omega$ living inside the envelope
$e^{\sigma t}$. The real part alone decides stability; the imaginary
part only sets how fast the mode rings on its way in or out. The
plant's spectrum has several such pairs, all heavily damped: at 87.5%
load the largest is $\approx -12.5 \pm 0.66j$ — a 9.5-second swing
inside an envelope that dies in under half a second, so the
"oscillation" would never survive long enough to show a single wiggle.

::: definition Repeated eigenvalues, the small print
Ray notes his $A$ matrices are "multiply degenerate" — some
eigenvalues repeat (App. G, p. 196). With repeats the eigenvector
basis can fall short, and solutions pick up polynomial factors like
$t\,e^{\lambda t}$ (the Jordan form, thesis App. H, p. 203). No
drama for stability: a polynomial times a decaying exponential still
decays, so the verdict still hangs on the sign of
$\mathrm{Re}\,\lambda$.
:::

Armed with this, the stability page's moves are three sentences:
linearize (build the matrix of partials), take eigenvalues (find the
clocks), read the signs (any clock winding up?). The shapes $v_i$
answer the follow-up question — *which* states carry a given mode —
and that is how the thesis cornered its unstable one.

Next: [Linearization and stability](@knowledge/stability-control) —
the machinery applied to the real forty.
