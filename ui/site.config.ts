/**
 * Site manifest — single source of truth for sections, page order and
 * titles. The sidebar, pager and cross-link checker are all derived from
 * this file; a page missing here does not exist.
 */

export interface PageDef {
  /** id doubles as content path (ui/content/<id>.md) and output path (<id>.html) */
  id: string;
  title: string;
}

export interface SectionDef {
  id: string;
  title: string;
  pages: PageDef[];
}

export const siteName = 'Ray HTGR Power Plant';

export const sections: SectionDef[] = [
  {
    id: 'knowledge',
    title: 'The Knowledge',
    pages: [
      { id: 'knowledge/units', title: 'Units and the English engineering system' },
      { id: 'knowledge/states-odes', title: 'States, ODEs and equilibrium' },
      { id: 'knowledge/mass-energy', title: 'Mass and energy balances' },
      { id: 'knowledge/steam-properties', title: 'Steam, helium and property fits' },
      { id: 'knowledge/flow-pressure', title: 'Pressure-driven flow' },
      { id: 'knowledge/nuclear', title: 'Reactor physics for one plant' },
      { id: 'knowledge/heat-exchangers', title: 'Heat exchangers and boiling' },
      { id: 'knowledge/turbines', title: 'Steam turbines' },
      { id: 'knowledge/pumps-compressors', title: 'Pumps, compressors and shafts' },
      { id: 'knowledge/ode-refresher', title: 'Differential equations, a refresher' },
      { id: 'knowledge/stability-control', title: 'Linearization and stability' },
      { id: 'knowledge/stiff-integration', title: 'Integrating a stiff plant' },
    ],
  },
  {
    id: 'plant',
    title: 'The Plant',
    pages: [
      { id: 'plant/overview', title: 'The 1160 MW HTGR at a glance' },
      { id: 'plant/reactor', title: 'Reactor core' },
      { id: 'plant/helium-loop', title: 'Helium loops and circulators' },
      { id: 'plant/steam-generator', title: 'Once-through steam generator' },
      { id: 'plant/reheater', title: 'Reheat steam generator' },
      { id: 'plant/main-steam', title: 'Main steam and the HP turbine' },
      { id: 'plant/reheat-turbine', title: 'Reheat turbine and generator' },
      { id: 'plant/feedwater', title: 'The feedwater train' },
      { id: 'plant/steady-states', title: 'Steady states, 50–100% load' },
      { id: 'plant/stability', title: 'Stability: unstable below 75%' },
      { id: 'plant/transients', title: 'The six transient experiments' },
    ],
  },
  {
    id: 'code',
    title: 'The Code',
    pages: [
      { id: 'code/tour', title: 'Repository tour' },
      { id: 'code/conventions', title: 'Naming and conventions' },
      { id: 'code/parameters', title: 'Parameters.m' },
      { id: 'code/reactor', title: 'Reactor.m' },
      { id: 'code/helium-loop', title: 'HeliumLoop.m' },
      { id: 'code/steam-generator', title: 'MainSteamGenerator.m' },
      { id: 'code/main-steam', title: 'MainSteamSystem.m' },
      { id: 'code/reheat-path', title: 'ReheatSteamGenerator.m and ReheatTurbine.m' },
      { id: 'code/feedwater', title: 'FeedwaterHeating.m and FeedwaterPumping.m' },
      { id: 'code/plant-class', title: 'Plant.m' },
      { id: 'code/steady-state', title: 'SteadyState.m' },
      { id: 'code/tests', title: 'The verification suite' },
    ],
  },
];
