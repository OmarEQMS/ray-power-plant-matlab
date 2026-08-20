function R = test_eigenvalues()
%TEST_EIGENVALUES Reproduce the thesis stability analysis (Tables 4-3..4-7,
%   Fig 4-1): linearize at 5 load levels; the plant is open-loop stable at
%   100/87.5%, unstable at 67.5/50% (one real RHP eigenvalue), marginal
%   near 75%; the largest-magnitude eigenvalue matches the thesis; the
%   spectrum is stiff (spread > 1000). Also simulates the unstable drift
%   at 50% load (time plots of the divergence).
%   Produces: out/eigenvalues_map.png, out/eigenvalues_vs_load.png,
%             out/unstable_50pct_outputs.png

fprintf('\n--- test_eigenvalues ---\n');
R = test.util.newResults('eigenvalues');
plant = model.Plant();

loads       = [100 87.5 75 67.5 50];
thesisSmall = [-5.71171e-3 -2.77267e-3 -1.50080e-4 +9.47577e-4 +3.32617e-3];
thesisLarge = [16.62 12.5 12.79 15.28 21.87];

small = zeros(1,5); large = zeros(1,5); nrhp = zeros(1,5);
EV = cell(1,5);
for k = 1:5
    [x0,u0] = model.SteadyState.load(loads(k));
    xeq = plant.trim(x0,u0);
    ev = eig(plant.jacobianX(xeq,u0));
    EV{k} = ev;
    [~,imin] = min(abs(real(ev)));
    small(k) = real(ev(imin));
    large(k) = max(abs(ev));
    nrhp(k)  = sum(real(ev) > 0);
end

R = test.util.check(R, 'stable at 100% load', nrhp(1)==0, sprintf('%d RHP eigs', nrhp(1)));
R = test.util.check(R, 'stable at 87.5% load', nrhp(2)==0, sprintf('%d RHP eigs', nrhp(2)));
R = test.util.check(R, 'near-marginal at 75% load (thesis -1.5e-4)', ...
    abs(small(3)) < 1.5e-3, sprintf('critical eig %+..3e', small(3)));
R = test.util.check(R, 'unstable at 67.5% load (thesis +9.5e-4)', ...
    nrhp(4)>=1, sprintf('%d RHP eigs', nrhp(4)));
R = test.util.check(R, 'unstable at 50% load (thesis +3.3e-3)', ...
    nrhp(5)>=1, sprintf('%d RHP eigs', nrhp(5)));
R = test.util.check(R, 'critical eigenvalue trend matches (offset < 2e-3 all loads)', ...
    max(abs(small - thesisSmall)) < 2e-3, ...
    sprintf('max offset %.2e', max(abs(small - thesisSmall))));
for k = 1:5
    rel = abs(large(k)-thesisLarge(k))/thesisLarge(k);
    R = test.util.check(R, sprintf('largest |eig| @%g%% = %.2f (thesis %.2f)', ...
        loads(k), large(k), thesisLarge(k)), rel < 0.06, sprintf('rel %.2f%%', 100*rel));
end
stiff = large(1)/abs(small(1));
R = test.util.check(R, sprintf('stiff spectrum (spread %.0f:1, thesis ~2900:1)', stiff), ...
    stiff > 1000, 'spread too small');

od = test.util.outDir();
show = test.util.interactive();
fig = figure('Visible', matlab.lang.OnOffSwitchState(show), ...
             'Position',[50 50 1200 500], 'Name','Eigenvalue maps');
subplot(1,2,1); hold on; grid on
plot(real(EV{1}), imag(EV{1}), 'bx');
plot(real(EV{5}), imag(EV{5}), 'ro');
xline(0,'k-'); legend('100 %','50 %','Location','northwest');
xlabel('Re \lambda [1/s]'); ylabel('Im \lambda [1/s]');
title('Eigenvalue maps');
subplot(1,2,2); hold on; grid on
set(gca,'XScale','linear');
xlim([-6 6]*1e-3);
plot(real(EV{1}), imag(EV{1}), 'bx');
plot(real(EV{5}), imag(EV{5}), 'ro');
xline(0,'k-');
xlabel('Re \lambda [1/s]'); title('Zoom near origin (critical mode)');
exportgraphics(fig, fullfile(od,'eigenvalues_map.png'), 'Resolution',110);
if show, drawnow; else, close(fig); end

fig = figure('Visible', matlab.lang.OnOffSwitchState(show), ...
             'Position',[50 50 1100 420], 'Name','Eigenvalues vs load');
subplot(1,2,1); hold on; grid on
plot(loads, small*1e3, 'bo-', loads, thesisSmall*1e3, 'ks--');
yline(0,'k-');
xlabel('load [%]'); ylabel('smallest-|Re| eigenvalue [10^{-3}/s]');
legend('model','thesis (Fig 4-1)','Location','northeast');
title('Critical eigenvalue vs load');
subplot(1,2,2); hold on; grid on
plot(loads, large, 'bo-', loads, thesisLarge, 'ks--');
xlabel('load [%]'); ylabel('largest |eigenvalue| [1/s]');
legend('model','thesis','Location','north');
title('Largest eigenvalue vs load');
exportgraphics(fig, fullfile(od,'eigenvalues_vs_load.png'), 'Resolution',110);
if show, drawnow; else, close(fig); end

% time-domain confirmation of the 50% instability: hold the trimmed 50%
% equilibrium; the unstable mode grows from integration round-off alone.
[x0,u0] = model.SteadyState.load(50);
xeq = plant.trim(x0,u0);
xp = xeq.*(1 + 1e-5);   % tiny perturbation
ts = linspace(0, 2500, 251);
[t, Y] = test.util.simulateStep(plant, xp, u0, 0, 0, 1, 2500, ts);
grow = max(abs(Y(end,:) - Y(1,:))./max(abs(Y(1,:)),1e-6));
R = test.util.check(R, 'open-loop drift grows at 50% load (instability, thesis 4.2.1)', ...
    grow > 5e-3, sprintf('relative growth %.2e', grow));
test.util.plotOutputs(t, Y, ...
    '50% load, no disturbance: open-loop instability drift (thesis: unstable below ~75%)', ...
    fullfile(od,'unstable_50pct_outputs.png'), []);
end
