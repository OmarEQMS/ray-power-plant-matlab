classdef util
    %UTIL Shared helpers for the HTGR model test suite.

    methods (Static)
        function d = outDir()
            here = fileparts(fileparts(fileparts(mfilename('fullpath'))));
            d = fullfile(here, 'out');
            if ~exist(d, 'dir'), mkdir(d); end
        end

        function tf = interactive()
            % True when MATLAB runs with a desktop (figures should pop up
            % and stay open); false under "matlab -batch" (save PNGs only).
            try
                tf = usejava('desktop') && ~batchStartupOptionUsed;
            catch
                tf = usejava('desktop');
            end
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
            labels = model.Plant.outputLabels;
            show = test.util.interactive();
            fig = figure('Visible', matlab.lang.OnOffSwitchState(show), ...
                         'Position',[50 50 1500 950], 'Name', ttl);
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
                title(labels{i}, 'FontSize', 9, 'FontWeight', 'normal', ...
                      'Interpreter', 'tex');
                if nargin >= 6 && ~isempty(Y2)
                    test.util.tidyYLim([Y(:,i); Y2(:,i)]);
                else
                    test.util.tidyYLim(Y(:,i));
                end
                if i > 9, xlabel('time [s]'); end
            end
            sgtitle(ttl, 'Interpreter', 'none');
            exportgraphics(fig, file, 'Resolution', 110);
            if show
                drawnow;          % render live while the suite keeps running
            else
                close(fig);
            end
        end

        function plotStates(t, X, ttl, file)
            % 8x5 grid of all 40 states vs time.
            labels = model.Plant.stateLabels;
            show = test.util.interactive();
            fig = figure('Visible', matlab.lang.OnOffSwitchState(show), ...
                         'Position',[30 30 1700 1100], 'Name', ttl);
            for i = 1:40
                subplot(8,5,i);
                plot(t, X(:,i), 'b-');
                grid on
                title(labels{i}, 'FontSize', 9, 'FontWeight', 'normal', ...
                      'Interpreter', 'tex');
                set(gca, 'FontSize', 7);
                test.util.tidyYLim(X(:,i));
                if i > 35, xlabel('time [s]'); end
            end
            sgtitle(ttl, 'Interpreter', 'none');
            exportgraphics(fig, file, 'Resolution', 100);
            if show
                drawnow;
            else
                close(fig);
            end
        end

        function tidyYLim(y)
            % For near-constant signals, widen the y-axis to a readable
            % band (avoids 13-digit tick labels on flat hold plots).
            y = y(isfinite(y));
            if isempty(y), return; end
            rng   = max(y) - min(y);
            scale = max(abs(y));
            if rng < 1e-4*max(scale, 1)
                mid  = (max(y) + min(y))/2;
                half = max(0.005*scale, 1e-3);
                ylim([mid-half, mid+half]);
            end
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
