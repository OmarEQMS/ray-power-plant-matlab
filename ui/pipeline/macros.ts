/**
 * Shared KaTeX macros — recurring symbols of the model, so content pages
 * stay short and consistent. Extend here, never inline per page.
 */
export const macros: Record<string, string> = {
  // degrees Rankine / Fahrenheit
  '\\degR': '^{\\circ}\\mathrm{R}',
  '\\degF': '^{\\circ}\\mathrm{F}',
  // common units, upright
  '\\unit': '\\;\\mathrm{#1}',
  // partial derivative held at constant #3: \pdc{p}{\rho}{h}
  '\\pdc': '\\left(\\tfrac{\\partial #1}{\\partial #2}\\right)_{\\!#3}',
  // thesis-style subscripted symbols: \sub{P}{hs} -> P_hs upright subscript
  '\\sub': '#1_{\\mathrm{#2}}',
};
