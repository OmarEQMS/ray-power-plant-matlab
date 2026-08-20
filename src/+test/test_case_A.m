function R = test_case_A()
%TEST_CASE_A Reproduce the thesis' 800-second dual-run experiment
%   (Figs 4-4..4-15): at full load, RUN1 = -5% step in governor valve area
%   and RUN2 = +5% step in control rod insertion, both applied at t = 40 s,
%   observed to t = 800 s. Verifies t=800 s output changes against the
%   printed figure columns and produces merged two-run plots in the style
%   of the thesis figures.
%   Produces: out/caseA_outputs.png, out/caseA_run1_states.png,
%             out/caseA_run2_states.png

fprintf('\n--- test_case_A ---\n');
R = test.util.newResults('case_A');
plant = model.Plant();
[x0,u0] = model.SteadyState.load(100);
xeq = plant.trim(x0,u0);
y0 = plant.outputs(0, xeq, u0);

% thesis values at t=800 s (figure printouts, RUN1 / RUN2), order:
% NFP WFP PHS THS PHPI PCR PCTO NCT GCC CRE THR JGN
t0  = [520.60 1109.4 2415.0 950.01 1748.3 937.26 650.84 707.83 517.39 0.98515 1000.0 588.47];
th1 = [520.33 1088.0 2457.5 995.29 1720.6 932.04 640.96 719.89 524.91 0.98356 1020.2 594.87];
th2 = [509.65 1112.2 2290.0 783.17 1722.0 890.35 641.54 671.89 498.84 0.91124 900.27 497.44];
floors = [0.15 1.5 6 3 3 1 1 1.5 1.5 1e-3 3 2];

ts = unique([0:5:35, 40:0.25:70, 75:5:800]);  % dense right after the step

[t, Y1, X1] = test.util.simulateStep(plant, xeq, u0, 1, -0.05, 40, 800, ts);
[~, Y2, X2] = test.util.simulateStep(plant, xeq, u0, 2, +0.05, 40, 800, ts);

names = model.Plant.outputNames;
for run = 1:2
    if run==1, Y=Y1; th=th1; else, Y=Y2; th=th2; end
    ok = true; worst = '';
    for i = 1:12
        dmod = Y(end,i) - y0(i);
        dth  = th(i) - t0(i);
        err  = abs(dmod - dth);
        tol  = max(0.12*abs(dth), floors(i));
        if err > tol
            ok = false;
            worst = sprintf('%s: d=%.4g vs thesis %.4g', names{i}, dmod, dth);
        end
    end
    lbl = {'RUN1 (-5% gov valve)','RUN2 (+5% rod insertion)'};
    R = test.util.check(R, sprintf('case A %s t=800s endpoints', lbl{run}), ok, worst);
end

od = test.util.outDir();
test.util.plotOutputs(t, Y1, ...
    'Case A (thesis Figs 4-4..4-15): RUN1 -5% gov valve (blue), RUN2 +5% rod (red), steps at t=40 s', ...
    fullfile(od,'caseA_outputs.png'), [], Y2);
test.util.plotStates(t, X1, 'Case A RUN1 (-5% gov valve): all 40 states', ...
    fullfile(od,'caseA_run1_states.png'));
test.util.plotStates(t, X2, 'Case A RUN2 (+5% rod insertion): all 40 states', ...
    fullfile(od,'caseA_run2_states.png'));
end
