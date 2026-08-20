classdef FeedwaterHeating < handle
    %FEEDWATERHEATING Condenser (constant state), condensate pump, lumped
    %   LP feedwater heater and deaerator. States: THTS HDA.
    %   Thesis Table 3-7; CSMP lines 05720-05930.

    properties
        p model.Parameters
    end

    methods
        function obj = FeedwaterHeating(p)
            obj.p = p;
        end

        function bus = algebra(obj, s, ~, bus)
            p = obj.p;
            % deaerator state relations
            PDA = (6.6822e-3*s.HDA - 2.6448)*s.HDA + 294.07;
            TDA = (-2.29387e-4*s.HDA + 1.09583)*s.HDA + 21.522;
            RDA = -(2.4637e-5*s.HDA + 1.814e-2)*s.HDA + 63.98;
            FDA = p.KDA*sqrt(abs(s.PIP^2 - PDA^2))*model.insw(s.PIP - PDA,0,1);
            WHT = s.WFP - FDA - bus.FHPDA;
            % condensate pump + lumped heater
            OCPVW = WHT/p.RCD/p.KCPVW;
            LCP  = -183.98*OCPVW^2 + 29.466*OCPVW + 905.7;
            HHTI = p.HCD + LCP/p.KCPE/778;
            PHTS = 3.88817e-3*s.THTS^2 - 1.38773*s.THTS + 136.661;
            THT  = .993*s.THTS;
            HHTS = .016*s.THTS + 83.73;
            HHT  = 1.0186*THT - 35.737;
            FHT  = p.KHT*sqrt(abs(s.PLP^2 - PHTS^2))*model.insw(s.PLP - PHTS,0,1);

            bus.PDA = PDA;  bus.TDA = TDA;  bus.RDA = RDA;
            bus.FDA = FDA;  bus.WHT = WHT;  bus.FHT = FHT;
            bus.HHT = HHT;  bus.HHTI = HHTI; bus.HHTS = HHTS;
        end

        function d = derivs(obj, s, ~, bus)
            p = obj.p;
            d.THTS = (bus.FHT*(bus.HLP - bus.HHTS) ...
                      - bus.WHT*(bus.HHT - bus.HHTI))/p.KHTC;
            d.HDA  = (bus.WHT*(bus.HHT - s.HDA) + bus.FDA*(bus.HIP - s.HDA) ...
                      + bus.FHPDA*(bus.HHPO - s.HDA)) ...
                     /(p.KDAV*(bus.RDA - .1851*(1.336e-2*s.HDA - 2.645)));
        end
    end
end
