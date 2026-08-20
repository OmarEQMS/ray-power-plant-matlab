function R = test_steady_state()
%TEST_STEADY_STATE Verify the model reproduces the thesis steady states.
%   1) Published Table 4-1/INCON points are near-equilibria of the model
%      (equilibrium trim converges with small state adjustments).
%   2) At the published 100% point, the algebraic process variables match
%      the thesis Table 4-2 "model" column.
%   3) An 800 s hold simulation at trimmed 100% equilibrium stays flat.
%   Produces: out/steady_state_hold_outputs.png / _states.png (time plots).

fprintf('\n--- test_steady_state ---\n');
R = test.util.newResults('steady_state');
plant = model.Plant();

% (1) equilibrium proximity at all five published load levels
loads = [100 87.5 75 67.5 50];
maxMove = [0.03 0.04 0.06 0.06 0.06];   % allowed worst relative state move
for k = 1:numel(loads)
    [x0, u0] = model.SteadyState.load(loads(k));
    [xeq, res] = plant.trim(x0, u0);
    move = max(abs(xeq - x0)./max(abs(x0), 1e-6));
    R = test.util.check(R, sprintf('trim converges @%g%% load', loads(k)), ...
        max(abs(res)) < 1e-6, sprintf('max|res|=%.2e', max(abs(res))));
    R = test.util.check(R, sprintf('published point near equilibrium @%g%%', loads(k)), ...
        move < maxMove(k), sprintf('worst state move %.2f%%', 100*move));
end

% (2) Table 4-2 comparison at the published (untrimmed) 100% point
[x0, u0] = model.SteadyState.load(100);
[~, bus] = plant.f(0, x0, u0);
T = model.SteadyState.targets100();
cmp = {'GCC',bus.GCC,.005; 'CRE',bus.CRE,.02;  'PCTO',bus.PCTO,.005; ...
       'THS',bus.THS,.005; 'THR',bus.THR,.005; 'PHX',bus.PHX,.005;  ...
       'PHR',bus.PHR,.005; 'FIP',bus.FIP,.005; 'HIP',bus.HIP,.005;  ...
       'FDA',bus.FDA,.005; 'FHT',bus.FHT,.005; 'FPT',bus.FPT,.005;  ...
       'FCT',bus.FCT,.005; 'FCB',bus.FCB,.005; 'HLP',bus.HLP,.005;  ...
       'TDA',bus.TDA,.005; 'PFP',bus.PFP,.005; 'JGN',bus.JGN,.005};
for k = 1:size(cmp,1)
    name = cmp{k,1}; val = cmp{k,2}; tol = cmp{k,3}; tgt = T.(name);
    rel = abs(val - tgt)/abs(tgt);
    R = test.util.check(R, sprintf('Table 4-2 %-4s = %.5g (thesis %.5g)', name, val, tgt), ...
        rel < tol, sprintf('rel err %.3f%%', 100*rel));
end

% (3) hold simulation at trimmed 100% equilibrium (stability + flatness)
xeq = plant.trim(x0, u0);
ts = linspace(0, 800, 161);
[t, Y, X] = test.util.simulateStep(plant, xeq, u0, 0, 0, 1, 800, ts);
drift = max(abs(Y(end,:) - Y(1,:))./max(abs(Y(1,:)), 1e-6));
R = test.util.check(R, '800 s hold at 100% stays flat', drift < 1e-3, ...
    sprintf('max output drift %.4f%%', 100*drift));
od = test.util.outDir();
test.util.plotOutputs(t, Y, ...
    'Steady-state hold at 100% load (trimmed equilibrium, no disturbance)', ...
    fullfile(od, 'steady_state_hold_outputs.png'), []);
test.util.plotStates(t, X, ...
    'Steady-state hold at 100% load - all 40 states', ...
    fullfile(od, 'steady_state_hold_states.png'));
end
