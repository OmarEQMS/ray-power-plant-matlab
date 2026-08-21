/**
 * Central abbreviation glossary — the site-wide rule is that every
 * abbreviation carries its long name: spelled out at first use by the
 * author, and auto-wrapped in <abbr title="..."> everywhere by the
 * markdown pipeline (prose only; code and math are skipped).
 *
 * The build lints prose for all-caps tokens missing from this glossary,
 * so add new entries here as content grows.
 */
export const abbreviations: Record<string, string> = {
  // the plant, globally
  HTGR: 'high temperature gas-cooled reactor',
  PCRV: 'prestressed concrete reactor vessel',
  BOP: 'balance of plant — everything on the steam side of one turbine-generator set',
  // thesis component codes (Ch. 2 nomenclature) — two letters per component
  CB: 'circulator-turbine bypass valve',
  CC: 'circulator compressor (helium)',
  CD: 'condenser',
  CP: 'condensate pump',
  CR: 'cold reheat header',
  CT: 'circulator turbine (single-stage steam turbine driving the helium compressor)',
  CV: 'circulator-turbine control (admission) valve',
  CX: 'circulator-turbine exhaust node',
  DA: 'deaerator',
  FH: 'feedwater header',
  FP: 'feed pump',
  FW: 'feedwater',
  GN: 'generator',
  GV: 'governor valves',
  HP: 'high pressure',
  HR: 'hot reheat header',
  HS: 'main (high-pressure) steam header',
  HT: 'lumped low-pressure feedwater heater',
  HX: 'HP-turbine exhaust node',
  IP: 'intermediate pressure',
  LP: 'low pressure',
  PT: 'feed-pump turbine',
  RE: 'reactor',
  RH: 'reheat steam generator',
  RT: 'reheat turbine — the lumped IP + two LP turbine sections',
  SG: 'main (once-through) steam generator',
  SX: 'main steam generator discharge node',
  // control / operation
  DEH: 'digital electro-hydraulic (turbine control system)',
  AVR: 'automatic voltage regulator',
  NPSH: 'net positive suction head',
  // math / numerics
  ODE: 'ordinary differential equation',
  PDE: 'partial differential equation',
  BDF: 'backward differentiation formula (implicit multistep method)',
  QR: 'QR algorithm — the standard dense-matrix eigenvalue method',
  LHP: 'left half-plane (of the complex plane): stable eigenvalues',
  RHP: 'right half-plane: unstable eigenvalues',
  LQR: 'linear-quadratic regulator',
  // units
  psia: 'pounds per square inch, absolute',
  psig: 'pounds per square inch, gauge',
  BTU: 'British thermal unit',
  lbm: 'pound-mass',
  lbf: 'pound-force',
  MW: 'megawatt',
  MWe: 'megawatt, electrical',
  MWt: 'megawatt, thermal',
  // general
  SI: 'Système International — the metric unit system',
  US: 'United States',
  // provenance / tech
  IEEE: 'Institute of Electrical and Electronics Engineers',
  ASME: 'American Society of Mechanical Engineers',
  IBM: 'International Business Machines',
  CSMP: 'Continuous System Modeling Program (IBM simulation language)',
  'CSMP-III': 'Continuous System Modeling Program III (IBM simulation language)',
  FORTRAN: 'FORmula TRANslation (1950s programming language)',
  MATLAB: 'MATrix LABoratory (numerical computing environment)',
  LAPACK: 'Linear Algebra PACKage — the standard numerical linear-algebra library, behind MATLAB\'s eig',
  AFGEN: 'CSMP Arbitrary Function GENerator — a piecewise-linear lookup table',
  INSW: 'CSMP INput SWitch — selects one of two values by the sign of its argument',
  INCON: 'CSMP INitial CONdition block',
  INITIAL: 'CSMP program section evaluated once before integration (derived constants)',
  NOSORT: 'CSMP section whose statements keep their written order (procedural code)',
  CPU: 'central processing unit',
  KB: 'kilobyte',
  OOP: 'object-oriented programming',
  OCR: 'optical character recognition',
  SVG: 'Scalable Vector Graphics',
  TOC: 'table of contents',
  PDF: 'Portable Document Format',
};

/** All-caps tokens the lint should ignore (not abbreviations). */
export const lintIgnore: Set<string> = new Set([
  'II', 'III', 'IV', 'VI', 'VII', 'VIII', // roman numerals (figure/table refs)
  'TODO',
  'README',
  'RUN', // the thesis's "RUN 1"/"RUN 2" experiment labels
  'STEADY', 'STATE', // the thesis figures' printed "STEADY STATE" rows
]);
