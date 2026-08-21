---
description: Learn the physics, the machinery and the MATLAB behind Ray's 1976 model of a 1160 MW high temperature gas-cooled reactor steam power plant.
---

# A nuclear power plant you can read

This site teaches one specific thing, thoroughly: the 40th-order dynamic
model of a commercial-scale HTGR (high temperature gas-cooled reactor)
steam power plant from Asok Ray's 1976 PhD thesis, and the MATLAB
implementation that lives in this repository. By the end you should be
able to open any model file and recognize every equation in it — where it
comes from, what it assumes, and why it is written the way it is.

<div class="row row-cols-1 row-cols-md-3 g-4 my-2">
  <div class="col">
    <div class="card h-100">
      <div class="card-body">
        <h2 class="card-title h5">1 · The Knowledge</h2>
        <p class="card-text">The physics and math toolkit: units, balances,
        steam and helium properties, flow networks, reactor kinetics, heat
        exchangers, turbomachinery, stability analysis and stiff
        integration. Assumes algebra and a first exposure to differential
        equations — everything else is built here.</p>
      </div>
      <div class="card-footer bg-transparent border-0 pb-3">
        <a class="btn btn-primary btn-sm" href="knowledge/units.html">Start with units</a>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100">
      <div class="card-body">
        <h2 class="card-title h5">2 · The Plant</h2>
        <p class="card-text">A guided walk through the unit, component by
        component — reactor core to feedwater header — with each
        component's purpose, design values, governing equations, states,
        and what the thesis experiments reveal about it.</p>
      </div>
      <div class="card-footer bg-transparent border-0 pb-3">
        <a class="btn btn-primary btn-sm" href="plant/overview.html">Tour the plant</a>
      </div>
    </div>
  </div>
  <div class="col">
    <div class="card h-100">
      <div class="card-body">
        <h2 class="card-title h5">3 · The Code</h2>
        <p class="card-text">File by file through <code>src/+model</code>
        and <code>src/+test</code>: what each class computes, how the
        1976 CSMP-III program became MATLAB classes, and how the
        verification suite pins the replication to the thesis's published
        results.</p>
      </div>
      <div class="card-footer bg-transparent border-0 pb-3">
        <a class="btn btn-primary btn-sm" href="code/tour.html">Read the code</a>
      </div>
    </div>
  </div>
</div>

## How to read this site

The three sections are ordered: **The Knowledge** pages only use earlier
pages, **The Plant** pages link back to the concepts they rely on, and
**The Code** pages link back to the components they implement. Reading
straight through works; jumping in anywhere works too, because every page
links to its prerequisites.

Abbreviations are spelled out on first use and always carry a tooltip —
hover over one, like HTGR or SG, to see its long name. Model variable
names in `code spans` carry tooltips too: hover `HSX` or `GCC`.

## The source

> Asok Ray, *Mathematical Modeling and Digital Simulation of a Commercial
> Scale High Temperature Gas-Cooled Reactor (HTGR) Steam Power Plant*,
> PhD thesis, Department of Mechanical Engineering, Northeastern
> University, Boston, June 1976.

The plant Ray modeled was real — the 1160 MWe General Atomic unit ordered
by Philadelphia Electric for its Fulton station — but it was cancelled
around 1975 and never built. The thesis, finished months later, is
therefore a complete dynamic portrait of a power plant that exists only
as equations; this repository re-creates that portrait in MATLAB and
verifies it against every number the thesis published. The
[overview page](@plant/overview) tells the story; the
[verification suite page](@code/tests) explains exactly what
"verified" can mean for a plant that never ran.

The model is **40th order**: forty ordinary differential equations
covering neutron kinetics, helium circulation, once-through boiling,
three turbine stages and the feedwater train, all in the English
engineering units of its era — the first Knowledge page,
[Units](@knowledge/units), explains exactly what that means and why this
repository keeps them.
