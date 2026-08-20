classdef util
    %UTIL Shared helpers for the HTGR model test suite.

    methods (Static)
        function d = outDir()
            here = fileparts(fileparts(fileparts(mfilename('fullpath'))));
            d = fullfile(here, 'out');
            if ~exist(d, 'dir'), mkdir(d); end
        end

        function [t, Y, X] = simulateStep(plant, xeq, u0, iu, mag, tstep, tend, tsample)
            % Hold u0 until tstep, then step input iu by fraction mag.
            % Returns outputs Y (nt x 12) and states X (nt x 40) at tsample.
            u1 = u0;
            if iu > 0
                u1(iu) = u0(iu)*(1 + mag);
            end
            sol1 = plant.simulate([0 tstep], xeq, @(t) u0);
            xstep = deval(sol1, tstep);
            sol2 = plant.simulate([tstep tend], xstep, @(t) u1);
            t = tsample(:);
            nt = numel(t);
            X = zeros(nt, 40);
            Y = zeros(nt, 12);
            for k = 1:nt
                if t(k) <= tstep
                    xk = deval(sol1, t(k));
                    uk = u0;
                else
                    xk = deval(sol2, t(k));
                    uk = u1;
                end
                X(k,:) = xk';
                Y(k,:) = plant.outputs(0, xk, uk)';
            end
        end

        function plotOutputs(t, Y, ttl, file, finals, Y2)
            % 4x3 grid of the 12 thesis output variables vs time.
            % finals: optional 12x1 thesis final-steady-state values (dashed).
            % Y2: optional second run (thesis "merged output" style).
            names = {'N_{fp} [rad/s]','W_{fp} [lbm/s]','P_{hs} [psia]', ...
                     'T_{hs} [\circF]','P_{hpi} [psia]','P_{cr} [psia]', ...
                     'P_{cto} [psia]','N_{ct} [rad/s]','G_{cc} [lbm/s]', ...
                     'C_{re} [pu]','T_{hr} [\circF]','J_{gn} [MW]'};
            fig = figure('Visible','off','Position',[50 50 1500 950]);
            for i = 1:12
                subplot(4,3,i); hold on
                plot(t, Y(:,i), 'b-', 'LineWidth', 1.2);
                if nargin >= 6 && ~isempty(Y2)
                    plot(t, Y2(:,i), 'r-', 'LineWidth', 1.2);
                end
                if nargin >= 5 && ~isempty(finals) && ~isnan(finals(i))
                    yline(finals(i), 'k--');
                end
                grid on
                ylabel(names{i});
                if i > 9, xlabel('time [s]'); end
            end
            sgtitle(ttl, 'Interpreter', 'none');
            exportgraphics(fig, file, 'Resolution', 110);
            close(fig);
        end

        function plotStates(t, X, ttl, file)
            % 8x5 grid of all 40 states vs time.
            names = model.Plant.stateNames;
            fig = figure('Visible','off','Position',[30 30 1700 1100]);
            for i = 1:40
                subplot(8,5,i);
                plot(t, X(:,i), 'b-');
                grid on
                title(names{i}, 'FontSize', 7);
                set(gca, 'FontSize', 6);
            end
            sgtitle(ttl, 'Interpreter', 'none');
            exportgraphics(fig, file, 'Resolution', 100);
            close(fig);
        end

        function R = check(R, label, ok, detail)
            R.n = R.n + 1;
            if ok
                R.pass = R.pass + 1;
                fprintf('  PASS  %s\n', label);
            else
                R.fail = R.fail + 1;
                fprintf('  FAIL  %s  (%s)\n', label, detail);
                R.failures{end+1} = sprintf('%s: %s', label, detail);
            end
        end

        function R = newResults(name)
            R = struct('name', name, 'n', 0, 'pass', 0, 'fail', 0, ...
                       'failures', {{}});
        end
    end
end
