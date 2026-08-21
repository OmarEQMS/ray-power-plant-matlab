# ui.md — The documentation website: architecture and working guide

A static documentation/learning website for this project: the physics
behind Ray's 1976 HTGR model, a guided tour of the plant, and a guided
tour of the MATLAB code. The site lives entirely under `ui/` (35
authored pages: landing + 11 The Knowledge + 11 The Plant + 12 The
Code — it does not read from `docs/` or `out/` at runtime, with one
sanctioned exception noted below). This file is the guide for working
on it: architecture, how-to, conventions, verification, and gotchas.

The architecture is inherited wholesale from the sibling project
`UsoroMatlab` (see its `docs/ui.md`); pipeline/component sources were
copied verbatim where possible so fixes can flow between the two.
Project-specific files: `ui/site.config.ts`, `ui/components/shell.ts`
(footer citation), `ui/pipeline/{macros,abbreviations,identifiers}.ts`,
the navbar color in `ui/styles/main.scss`, and all of `ui/content/`.

## Goals and audience

- **Learning first, reference second.** A reader who finishes the site
  in order should be able to open `src/+model/*.m` and recognize every
  equation.
- **Assumed background:** algebra and a first exposure to differential
  equations. Everything else — units, balances, property fits, reactor
  kinetics, heat exchangers, turbomachinery, stability, stiff
  integration — is taught in The Knowledge at the depth the model
  actually needs.
- **Three sections:** The Knowledge (toolkit), The Plant
  (component-by-component + the three results pages), The Code
  (file-by-file).
- **Epistemic honesty is a content requirement.** The Fulton plant was
  never built; the model replicates *Ray's model*, not a physical
  plant. Pages say so wherever it matters (overview, steady-states,
  tests), and every known fidelity gap (critical-eigenvalue offset,
  rod-table rounding, 75%-column scan digits, valve hysteresis
  simplification) is surfaced in a `caution` block on the page that
  owns it — never hidden, never repeated as history elsewhere.

## Tech stack

| Piece | Choice | Notes |
|---|---|---|
| Bundler | webpack 5 | multi-page build, dev server with live reload |
| Language | TypeScript (strict) | all components and build helpers |
| CSS/UI | Bootstrap 5 (npm, customized via Sass) | no jQuery |
| Math | KaTeX, rendered at build time | browser ships only `katex.css` |
| Code highlighting | Prism.js (`matlab` + `fortran`) | pre-highlighted in Node |
| Content format | Markdown (`markdown-it`) + front-matter (`gray-matter`) | one `.md` per page |

**Architecture decision — MPA, not SPA.** Each content page compiles
to its own `.html` via `html-webpack-plugin` (one instance per page,
generated from the manifest). Deep-linkable pages, trivial static
hosting, no router; the shared shell (navbar, sidebar, prev/next
pager, TOC) is injected at build time by TypeScript template
functions, and a small runtime bundle handles navbar collapse,
scrollspy, and the source modal.

**How markdown becomes HTML** (all in Node during the build):

1. `webpack.config.ts` (run via ts-node) loads `ui/site.config.ts` and
   creates one `HtmlWebpackPlugin` per manifest page.
2. `renderPage` (`ui/pipeline/render.ts`): `gray-matter` splits the
   front-matter; `markdown-it` renders the body —
   `markdown-it-container` maps `:::` blocks to the renderers in
   `components/blocks.ts`, `katex.renderToString()` turns
   `$…$`/`$$…$$` into static HTML, Prism pre-highlights fenced code;
   `h2`/`h3` tokens feed the in-page TOC.
3. `shell({page, description, body, toc})` wraps the fragment;
   `html-webpack-plugin` injects hashed `styles`/`runtime` bundles.
4. A companion plugin adds `ui/content/` to `contextDependencies` so
   editing a `.md` triggers a dev rebuild. `renderPage` resolves
   cross-page links through the manifest and **throws on unknown ids —
   broken links fail the build.**

## Repository layout

```
/                      repo root (npm files at root, per convention)
├─ webpack.config.ts
├─ ui/                 EVERYTHING site-related, isolated
│  ├─ site.config.ts        section/page manifest (nav order, titles)
│  ├─ components/           shell, navbar, sidebar, pager, toc, blocks
│  ├─ runtime/              browser TS entry (Bootstrap JS, scrollspy…)
│  ├─ styles/               Sass: Bootstrap import + site theme
│  ├─ content/              ALL page sources: index.md, knowledge/, plant/, code/
│  └─ pipeline/             build-time helpers (renderer, manifest loader,
│                           KaTeX macros, abbreviations, identifiers)
└─ dist/                    compiled site (gitignored, the ONLY generated dir)
```

## How-to

- **Build:** `npm run build` (production, to `dist/`). Dev server:
  `npm start` (port 8080). Also `npm run typecheck`.
- **Add a page:** add `{ id: 'section/name', title: '…' }` to
  `ui/site.config.ts` (order = sidebar/pager order), create
  `ui/content/section/name.md` with a `description:` front-matter
  line, build. A manifest entry without a file (or a broken `@id`
  link) fails the build — that's the safety net.
- **Watch-mode scope:** `ui/content/`, `ui/runtime/`, `ui/styles/`
  reload live. `ui/pipeline/`, `ui/components/` and `ui/site.config.ts`
  are loaded once by ts-node at config evaluation — **edits there (or
  new manifest pages) need a dev-server restart.** Never leave a
  background dev server running when done.

## Authoring conventions

- **Page recipe (plant pages):** why it exists → how it works → its
  states → governing equations → `metrics` (100%-load key figures) →
  what the thesis experiments show → `caution` where honesty is owed →
  `code-map` → prose hand-off to the next page. Code pages: what the
  file computes → the methods with excerpts → couplings out →
  `code-map`. Knowledge pages: concept → the model's exact usage → a
  verbatim code excerpt where it lands.
- **Containers** (`components/blocks.ts`): `equation` (numbered, with
  caption + thesis eq. ref), `definition`, `metrics`, `why`, `caution`,
  `code-map` (concept → code → file; the cross-linking workhorse),
  `figure`, `compare` (side-by-side fenced blocks; available, unused so
  far).
- **Cross-links:** `[text](@section/page)` — resolved and checked
  against the manifest at build time.
- **Math:** KaTeX `$…$` / `$$…$$`; shared macros in
  `ui/pipeline/macros.ts` (`\degF`, `\degR`, `\unit{…}`, `\pdc{p}{h}{\rho}`
  for constant-property partials). English engineering units
  everywhere, matching the model.
- **Abbreviations (site-wide rule):** first use in a page spelled out
  with the abbreviation in parentheses ("HTGR (high temperature
  gas-cooled reactor)"); every occurrence auto-wrapped in
  `<abbr title>` from `ui/pipeline/abbreviations.ts` (skips code and
  math). A build lint prints any all-caps prose token missing from the
  glossary — **a clean build must print nothing**. The thesis's
  two-letter component codes (CT, SG, RH, …) and CSMP keywords
  (AFGEN, INSW, INCON, INITIAL, NOSORT) are glossaried.
- **Identifiers:** thesis variable names in *inline code spans* and
  fenced blocks (`HSX`, `GCC`, `KRELT`, …) get tooltips from
  `ui/pipeline/identifiers.ts` (case-insensitive; ~150 entries: all 40
  states, the 6 inputs, the main bus quantities, prose-cited
  constants). Deliberately not applied to prose. When you introduce a
  new identifier on a page, add it there.
- **Code excerpts must match `src/+model`.** Verify against the source
  before citing. Pages with `sourceFile:` front-matter (a path or YAML
  list → tabbed modal) get a **view-source modal** read from `src/` at
  build time — the one sanctioned exception to the isolation rule, so
  listings can never go stale and a renamed model file fails the
  build. Every Code page carries one.
- **Numbers must trace.** Design values come from Table 4-1/4-2 as
  recorded in `docs/thesis.md`; derived figures (e.g. `JHP` ≈ 106 MW,
  reheater duty ≈ 82 MW(t)) were computed from the model's own
  relations — recompute before changing them.

## Verification checklist (run after any content change)

1. `npm run build` — must compile with **no output** from the abbr
   lint (silence = pass) and no broken-link errors. KaTeX errors fail
   the build loudly.
2. **Raw-math sweep:** grep `dist/` HTML for unrendered `$` sequences
   (`grep -l '\$[a-zA-Z\\]' dist/*.html dist/*/*.html` should match
   nothing).
3. `npm run typecheck`.
4. Spot-check rendered pages — beware that grep for a phrase like
   "550 psia" can miss because `<abbr>` markup splits it.

## Gotchas (learned here and inherited from UsoroMatlab)

- `markdown-it-container`'s types clash with markdown-it v14 — cast
  the plugin via `Parameters<MarkdownIt['use']>[0]` (already done in
  `blocks.ts`).
- Inline SVG in markdown works as an `html_block` — but **no blank
  lines inside the SVG**, or the parser splits it. The abbr plugin
  skips `html_block`, so SVG text is safe from wrapping.
- Inline math spans cannot contain a bare `$` mid-expression: writing
  `$\sqrt{p^{1.8}$-differences$}$` produced "Expected '}', got EOF" at
  build time (good — it failed instead of shipping). Keep each `$…$`
  self-contained.
- The identifier-tooltip pass on fenced blocks runs over Prism's *text
  nodes* only (`wrapIdentifiersInHtml` splits on tags) — keep it that
  way or tooltips corrupt the markup.
- The abbr wrapper and caps lint skip tokens attached to word
  characters or hyphens: `SGs`, `RUN1`, `CSMP-III` are invisible to
  both. Hyphenated forms that should carry tooltips need their own
  glossary key (`CSMP-III` has one).
- The pager is intra-section: the last page of a section gets no
  "next" link — hand off to the next section in prose (see
  `knowledge/stiff-integration.md`, `plant/transients.md`,
  `code/tests.md` closing lines).
- Per-set vs per-plant numbers are the classic content trap: `JGN` ≈
  588 MW is *per BOP set* (plant ≈ 1160 MWe), `GCC` is per loop,
  `WSG1 = WFP/3`. `knowledge/units.md` owns the explanation; every
  metrics block states its basis.
- The schematic on `plant/overview` is hand-placed SVG; two deliberate
  line crossings exist (steam CR→CT over the helium-return rail, FW
  return over the main-steam riser). If you edit coordinates, re-check
  crossings visually in the browser, not just by building.

## Not built (deliberate)

Client-side search; per-component diagrams (prose-first pages; the
clickable overview schematic is the only diagram); the print-book
build that UsoroMatlab has (`book/` was not copied — nothing here
depends on it, and `render.ts`'s optional hooks remain unused);
favicon/print styles. Mobile navigation is handled: below `lg` the
navbar collapse carries the current section's full page map plus
other-section jump links (the sidebar is `d-none` there), capped at
75vh with its own scrollbar. Deployment: `dist/` works from any
static file server; hosting choice deferred.
