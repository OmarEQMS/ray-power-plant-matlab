function R = test_transients()
%TEST_TRANSIENTS Reproduce the thesis 200-s step-response cases at 100% load
%   (Figs 4-16..4-35): -5% governor valve (B), +5% control rod (C),
%   -5% circulator turbine control valve (D), -5% circulator bypass valve
%   (E), -5% feed pump turbine valve (F). Verifies the change of each of
%   the 12 output variables from the initial to the final steady state
%   against the thesis "STEADY STATE" printouts.
%   Produces: out/transient_case<X>_outputs.png / _states.png per case.

fprintf('\n--- test_transients ---\n');
R = test.util.newResults('transients');
plant = model.Plant();
[x0,u0] = model.SteadyState.load(100);
xeq = plant.trim(x0,u0);
y0 = plant.outputs(0, xeq, u0);
T = model.SteadyState.transientEndpoints();
names = {T.name};

% absolute agreement floors per output (units of the variable)
floors = [0.15 1.5 3 3 3 1 1 1.5 1.5 1e-3 3 2];

cases = {'B',1,-0.05,'-5% governor valve area (Figs 4-16..4-19)';
         'C',2,+0.05,'+5% reactor control rod insertion (Figs 4-20..4-23)';
         'D',3,-0.05,'-5% circ. turbine control valve (Figs 4-24..4-27)';
         'E',4,-0.05,'-5% circ. turbine bypass valve (Figs 4-28..4-31)';
         'F',5,-0.05,'-5% feed pump turbine valve (Figs 4-32..4-35)'};

od = test.util.outDir();
for c = 1:size(cases,1)
    cname = cases{c,1}; iu = cases{c,2}; mag = cases{c,3}; desc = cases{c,4};
    % 200-s window like the thesis figures
    ts = [linspace(0,200,201) linspace(210,1500,130)];
    [t, Y, X] = test.util.simulateStep(plant, xeq, u0, iu, mag, 10, 1500, ts);
    yf = Y(end,:)';
    finals = zeros(12,1); ok = true; worst = '';
    for i = 1:12
        thF  = T(i).(cname);
        finals(i) = thF - T(i).t0 + y0(i);  % thesis delta applied to our y0
        dmod = yf(i) - y0(i);
        dth  = thF - T(i).t0;
        err  = abs(dmod - dth);
        tol  = max(0.12*abs(dth), floors(i));
        if err > tol
            ok = false;
            worst = sprintf('%s: d=%.4g vs thesis %.4g', names{i}, dmod, dth);
        end
    end
    R = test.util.check(R, sprintf('case %s endpoints (%s)', cname, desc), ok, worst);

    m200 = t <= 200;
    test.util.plotOutputs(t(m200), Y(m200,:), ...
        sprintf('Case %s: %s, step at t=10 s', cname, desc), ...
        fullfile(od, sprintf('transient_case%s_outputs.png', cname)), finals);
    test.util.plotStates(t(m200), X(m200,:), ...
        sprintf('Case %s: %s - all 40 states', cname, desc), ...
        fullfile(od, sprintf('transient_case%s_states.png', cname)));
end
end
