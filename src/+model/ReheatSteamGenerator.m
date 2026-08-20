classdef ReheatSteamGenerator < handle
    %REHEATSTEAMGENERATOR Single-phase (superheated steam) reheater heated
    %   by primary helium. States: HRH TRHM.
    %   Thesis Table 3-4; CSMP lines 02930-03070.

    properties
        p model.Parameters
    end

    methods
        function obj = ReheatSteamGenerator(p)
            obj.p = p;
        end

        function bus = algebra(obj, s, ~, bus)
            % Needs bus.PCTO, bus.GCC and bus.PHR (from ReheatTurbine).
            p = obj.p;
            RRH  = p.KRHR*s.RCX + (1-p.KRHR)*s.RHR;
            HRHO = (s.HRH - p.KRHH*s.HCX)/(1-p.KRHH);
            FRH  = p.KRH*sqrt(abs(bus.PCTO-bus.PHR)*RRH)*model.insw(bus.PCTO-bus.PHR,0,1);
            OPCHT= .03 + .97*abs(p.KPCG/bus.GCC)^.6;
            ORHG = p.KRHGM/OPCHT;
            TRHGO= ((bus.GCC*p.KPCCP - ORHG*p.KRHG)*s.TRHGI + ORHG*s.TRHM) ...
                   /(bus.GCC*p.KPCCP + ORHG*(1-p.KRHG));
            TRHG = p.KRHG*s.TRHGI + (1-p.KRHG)*TRHGO;
            QRHG = ORHG*(TRHG - s.TRHM);
            TRH  = -1986.75 + 1.94611*s.HRH + (160.16 - .0743*s.HRH)*RRH;
            % Metal->steam film: resistance grows as flow drops, pattern
            % (Kdesign/F)^n as in the main-SG economizer/superheater lines.
            if p.QRH_DESIGN_OVER_FLOW
                QRH = (s.TRHM - TRH)*p.KRHMF/(.035 + .965*(p.KRHF/max(FRH,1e-6))^.75);
            else
                QRH = (s.TRHM - TRH)*p.KRHMF/(.035 + .965*(max(FRH,1e-6)/p.KRHF)^.75);
            end

            bus.RRH = RRH;   bus.HRHO = HRHO;  bus.FRH = FRH;
            bus.OPCHT = OPCHT;
            bus.TRHGO = TRHGO;                 % = TSG7G (inner duct)
            bus.QRHG = QRHG;  bus.QRH = QRH;
        end

        function d = derivs(obj, s, ~, bus)
            p = obj.p;
            d.HRH  = (bus.FRH*(s.HCX - bus.HRHO) + bus.QRH)/(.781*bus.RRH*p.KRHV);
            d.TRHM = (bus.QRHG - bus.QRH)/p.KRHC;
        end
    end
end
