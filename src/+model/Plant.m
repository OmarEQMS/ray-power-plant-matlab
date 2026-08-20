classdef Plant < handle
    %PLANT 40th-order nonlinear HTGR steam power plant model (Ray, 1976).
    %   Orchestrates the component models in the causal order of the sorted
    %   FORTRAN listing, exposes xdot = f(t,x,u), the 12 thesis output
    %   variables, numerical linearization, equilibrium trim and simulation.
    %
    %   State order (Table 4-1):
    %    1 CRE1   2 CRE2   3 TREF1  4 TREF2  5 TREM1  6 TREM2
    %    7 PCR    8 PCTI   9 RCX   10 HCX   11 NCT   12 TCCI  13 TRHGI
    %   14 LSG13 15 USG2  16 TSG2M 17 LSG15 18 TSG4M 19 RSG5  20 USG6
    %   21 TSG6M 22 HRH   23 TRHM  24 RSX   25 HSX   26 PHS   27 PGV1
    %   28 PGV2  29 PHPI  30 RHX   31 HHX   32 RHR   33 HHR   34 PIP
    %   35 PLP   36 THTS  37 HDA   38 NFP   39 WFP   40 HSG1
    %
    %   Inputs u = [AGV LRE ACV ACB APT ASGV] (normalized areas/positions).
    %   Outputs y = [NFP WFP PHS THS PHPI PCR PCTO NCT GCC CRE THR JGN].

    properties (Constant)
        stateNames = {'CRE1','CRE2','TREF1','TREF2','TREM1','TREM2', ...
            'PCR','PCTI','RCX','HCX','NCT','TCCI','TRHGI', ...
            'LSG13','USG2','TSG2M','LSG15','TSG4M','RSG5','USG6','TSG6M', ...
            'HRH','TRHM','RSX','HSX','PHS','PGV1','PGV2','PHPI','RHX','HHX', ...
            'RHR','HHR','PIP','PLP','THTS','HDA','NFP','WFP','HSG1'}
        inputNames  = {'AGV','LRE','ACV','ACB','APT','ASGV'}
        outputNames = {'NFP','WFP','PHS','THS','PHPI','PCR','PCTO','NCT', ...
            'GCC','CRE','THR','JGN'}
        % display labels (TeX subscripts + units) for plots
        stateLabels = {'C_{re1} [-]','C_{re2} [-]','T_{ref1} [\circF]', ...
            'T_{ref2} [\circF]','T_{rem1} [\circF]','T_{rem2} [\circF]', ...
            'P_{cr} [psia]','P_{cti} [psia]','R_{cx} [lbm/ft^3]', ...
            'H_{cx} [BTU/lbm]','N_{ct} [rad/s]','T_{cci} [\circF]', ...
            'T_{rhgi} [\circF]','L_{sg13} [ft]','U_{sg2} [BTU/lbm]', ...
            'T_{sg2m} [\circF]','L_{sg15} [ft]','T_{sg4m} [\circF]', ...
            'R_{sg5} [lbm/ft^3]','U_{sg6} [BTU/lbm]','T_{sg6m} [\circF]', ...
            'H_{rh} [BTU/lbm]','T_{rhm} [\circF]','R_{sx} [lbm/ft^3]', ...
            'H_{sx} [BTU/lbm]','P_{hs} [psia]','P_{gv1} [psia]', ...
            'P_{gv2} [psia]','P_{hpi} [psia]','R_{hx} [lbm/ft^3]', ...
            'H_{hx} [BTU/lbm]','R_{hr} [lbm/ft^3]','H_{hr} [BTU/lbm]', ...
            'P_{ip} [psia]','P_{lp} [psia]','T_{hts} [\circF]', ...
            'H_{da} [BTU/lbm]','N_{fp} [rad/s]','W_{fp} [lbm/s]', ...
            'H_{sg1} [BTU/lbm]'}
        outputLabels = {'N_{fp} [rad/s]','W_{fp} [lbm/s]','P_{hs} [psia]', ...
            'T_{hs} [\circF]','P_{hpi} [psia]','P_{cr} [psia]', ...
            'P_{cto} [psia]','N_{ct} [rad/s]','G_{cc} [lbm/s]', ...
            'C_{re} [pu]','T_{hr} [\circF]','J_{gn} [MW]'}
    end

    properties
        p        model.Parameters
        reactor  model.Reactor
        helium   model.HeliumLoop
        rhsg     model.ReheatSteamGenerator
        mainsg   model.MainSteamGenerator
        mss      model.MainSteamSystem
        rht      model.ReheatTurbine
        fwh      model.FeedwaterHeating
        fwp      model.FeedwaterPumping
    end

    methods
        function obj = Plant(p)
            if nargin < 1, p = model.Parameters(); end
            obj.p       = p;
            obj.reactor = model.Reactor(p);
            obj.helium  = model.HeliumLoop(p);
            obj.rhsg    = model.ReheatSteamGenerator(p);
            obj.mainsg  = model.MainSteamGenerator(p);
            obj.mss     = model.MainSteamSystem(p);
            obj.rht     = model.ReheatTurbine(p);
            obj.fwh     = model.FeedwaterHeating(p);
            obj.fwp     = model.FeedwaterPumping(p);
        end

        function s = unpack(obj, x)
            n = obj.stateNames;
            for i = 1:numel(n)
                s.(n{i}) = x(i);
            end
        end

        function u = inputStruct(obj, uv)
            if isstruct(uv)
                u = uv;
            else
                n = obj.inputNames;
                for i = 1:numel(n)
                    u.(n{i}) = uv(i);
                end
            end
        end

        function [xdot, bus] = f(obj, ~, x, uv)
            % Single derivative sweep in causal order.
            s = obj.unpack(x);
            u = obj.inputStruct(uv);
            bus = struct();
            bus = obj.helium.compressorAlgebra(s, u, bus);
            bus = obj.reactor.algebra(s, u, bus);
            bus = obj.rht.algebra(s, u, bus);
            bus = obj.rhsg.algebra(s, u, bus);
            [dSG,  bus] = obj.mainsg.compute(s, u, bus);
            [dMSS, bus] = obj.mss.compute(s, u, bus);
            bus = obj.fwh.algebra(s, u, bus);
            [dFWP, bus] = obj.fwp.compute(s, u, bus);
            dRE  = obj.reactor.derivs(s, u, bus);
            [dHE, bus] = obj.helium.derivs(s, u, bus);
            dRH  = obj.rhsg.derivs(s, u, bus);
            dRT  = obj.rht.derivs(s, u, bus);
            dFWH = obj.fwh.derivs(s, u, bus);

            d = obj.mergeStructs(dRE, dHE, dSG, dRH, dMSS, dRT, dFWH, dFWP);
            n = obj.stateNames;
            xdot = zeros(numel(n),1);
            for i = 1:numel(n)
                xdot(i) = d.(n{i});
            end
            bus.JGN = obj.p.EGN*(bus.JHP + bus.JRT);
        end

        function [y, bus] = outputs(obj, t, x, uv)
            [~, bus] = obj.f(t, x, uv);
            s = obj.unpack(x);
            y = [s.NFP; s.WFP; s.PHS; bus.THS; s.PHPI; s.PCR; bus.PCTO; ...
                 s.NCT; bus.GCC; bus.CRE; bus.THR; bus.JGN];
        end

        function [A, B, C, D] = linearize(obj, x0, u0)
            % Central finite-difference Jacobians.
            nx = numel(x0); nu = numel(u0); ny = 12;
            f0 = @(x,u) obj.f(0, x, u);
            g0 = @(x,u) obj.outputs(0, x, u);
            A = zeros(nx); B = zeros(nx,nu); C = zeros(ny,nx); D = zeros(ny,nu);
            for i = 1:nx
                h = max(1e-6*abs(x0(i)), 1e-8);
                xp = x0; xp(i) = xp(i)+h;
                xm = x0; xm(i) = xm(i)-h;
                A(:,i) = (f0(xp,u0) - f0(xm,u0))/(2*h);
                C(:,i) = (g0(xp,u0) - g0(xm,u0))/(2*h);
            end
            for i = 1:nu
                h = max(1e-6*abs(u0(i)), 1e-8);
                up = u0; up(i) = up(i)+h;
                um = u0; um(i) = um(i)-h;
                B(:,i) = (f0(x0,up) - f0(x0,um))/(2*h);
                D(:,i) = (g0(x0,up) - g0(x0,um))/(2*h);
            end
        end

        function [xeq, res] = trim(obj, x0, u0, maxIter)
            % Polish an approximate equilibrium with a damped Newton method
            % using the finite-difference Jacobian (thesis used
            % Newton-Raphson + steepest descent, App. G). Self-contained:
            % no Optimization Toolbox required.
            if nargin < 4, maxIter = 30; end
            xeq = x0;
            res = obj.f(0, xeq, u0);
            n0 = norm(res./max(abs(x0),1));
            for it = 1:maxIter
                if n0 < 1e-12, break; end
                A = obj.jacobianX(xeq, u0);
                dx = -A\res;
                % damped line search on scaled residual norm
                lam = 1;
                for ls = 1:8
                    xt = xeq + lam*dx;
                    rt = obj.f(0, xt, u0);
                    nt = norm(rt./max(abs(x0),1));
                    if nt < n0, break; end
                    lam = lam/2;
                end
                if nt >= n0, break; end
                xeq = xt; res = rt; n0 = nt;
            end
        end

        function A = jacobianX(obj, x0, u0)
            nx = numel(x0);
            A = zeros(nx);
            for i = 1:nx
                h = max(1e-6*abs(x0(i)), 1e-8);
                xp = x0; xp(i) = xp(i)+h;
                xm = x0; xm(i) = xm(i)-h;
                A(:,i) = (obj.f(0,xp,u0) - obj.f(0,xm,u0))/(2*h);
            end
        end

        function sol = simulate(obj, tspan, x0, ufun, opts)
            % Integrate with ode15s (stiff). ufun: @(t) -> 6x1 input vector.
            if nargin < 5
                opts = odeset('RelTol',1e-7,'AbsTol',obj.absTol(x0), ...
                              'MaxStep',5);
            end
            rhs = @(t,x) obj.f(t, x, ufun(t));
            sol = ode15s(rhs, tspan, x0, opts);
        end

        function at = absTol(~, x0)
            at = max(1e-9*abs(x0), 1e-10);
        end
    end

    methods (Static)
        function out = mergeStructs(varargin)
            out = struct();
            for k = 1:nargin
                fn = fieldnames(varargin{k});
                for j = 1:numel(fn)
                    out.(fn{j}) = varargin{k}.(fn{j});
                end
            end
        end
    end
end
