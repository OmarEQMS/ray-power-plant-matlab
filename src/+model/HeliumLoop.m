classdef HeliumLoop < handle
    %HELIUMLOOP Helium circulator (axial compressor + impulse steam turbine),
    %   plenums/ducts and the circulator-turbine exhaust node.
    %   States: PCR PCTI RCX HCX NCT TCCI TRHGI.
    %   Thesis Table 3-2, App. B/C; CSMP lines 02260-02910.

    properties
        p model.Parameters
    end

    methods
        function obj = HeliumLoop(p)
            obj.p = p;
        end

        function bus = compressorAlgebra(obj, s, ~, bus)
            % Helium flow, compressor work, discharge temperature (=TREGI),
            % and the CT exhaust pressure PCTO. Runs first in the sweep.
            p = obj.p;
            TCCU = (s.TCCI+460)/p.KCCT;
            NCTU = s.NCT/p.KCTN;
            TPC  = p.KPCT*s.TCCI + (1-p.KPCT)*s.TRHGI;
            RPC  = p.KPCI/(TPC+460);
            RCC  = p.KPCI/(s.TCCI+460);
            OCC1 = p.KCC/TCCU/RPC/p.KCCP + 0.049;
            GCCU = NCTU*(0.031315 + sqrt(0.031315^2 + 0.015168*OCC1))/OCC1;
            GCC  = GCCU*p.KCCG/sqrt(TCCU);
            PCC  = p.KCCP*(-0.049*GCCU^2 + 0.06263*GCCU*NCTU + 0.015168*NCTU^2);
            ECC  = 0.81 - 1.25*(1 - GCCU/NCTU)^2;
            XCC  = 144*PCC*GCC/(RCC*s.NCT*ECC);
            TCCO = (s.TCCI+460)*(1+PCC/p.KCCP)^.4 ...
                   + XCC*s.NCT*(1-ECC)/(p.KUNJ*p.KPCCP*GCC) - 460;
            PCTO = 2.12 + (1.2245*s.HCX - 1014.36)*s.RCX;

            bus.TCCU = TCCU;  bus.NCTU = NCTU;
            bus.RCC  = RCC;   bus.GCC  = GCC;
            bus.XCC  = XCC;   bus.TREGI = TCCO;
            bus.PCTO = PCTO;
        end

        function [d, bus] = derivs(obj, s, u, bus)
            % Circulator steam turbine, shaft, pressure nodes, CT exhaust
            % node and helium temperature lags. Needs bus.FCR (cold reheat
            % supply), bus.FRH (reheater draw), bus.TREGO, bus.TSG1G.
            p = obj.p;
            HCR = s.HHX;                          % cold reheat enthalpy
            RCR = (s.PCR-4.33)/(1.2212*HCR-1013);
            FCV = p.KCV*u.ACV*sqrt(abs(s.PCR-s.PCTI)*RCR)*model.insw(s.PCR-s.PCTI,-1,1);
            FCB = p.KCB*u.ACB*sqrt(abs(s.PCR-bus.PCTO)*RCR)*model.insw(s.PCR-bus.PCTO,-1,1);
            RCTI = (s.PCTI-4.33)/(1.2212*HCR-1013);

            % impulse-nozzle normalized flow (choked / subsonic / reverse)
            X1 = bus.PCTO/s.PCTI;
            if X1 >= 1
                OCT = 0;
            elseif X1 <= p.KCT1
                OCT = 1;
            else
                OCT = p.KCT2*sqrt(X1^(2/p.KCTK) - X1^((p.KCTK+1)/p.KCTK));
            end
            FCT  = p.KCT*OCT*sqrt(s.PCTI*RCTI);

            SCTI  = -6.39612 - 0.107871*log(s.PCTI) + 1.20267*log(HCR) ...
                    + 1.06722e-8*s.PCTI^2;
            HCTOI = -291.35 + 975.61*SCTI - 8370/bus.PCTO + 0.110363*bus.PCTO*SCTI;
            HCTDI = HCR - HCTOI;
            ECT   = 0.85 - 2.2*(1 - bus.NCTU/sqrt(HCTDI/p.KCTHD))^2;
            HCTD  = ECT*HCTDI;
            HCTO  = HCR - HCTD;
            XCT   = 778*FCT*HCTD/s.NCT;

            d.NCT  = (XCT - bus.XCC - p.KCTFW*bus.NCTU^1.7)/p.KCTJ;
            d.PCR  = (bus.FCR - 3*(FCV+FCB))*(1.2212*HCR-1013)/p.KCRV;
            d.PCTI = (FCV - FCT)*(1.2212*HCR-1013)/p.KCTV;
            FXS    = FCT + FCB - bus.FRH;
            d.RCX  = FXS/p.KCXV;
            d.HCX  = (FCT*HCTO + FCB*HCR - bus.FRH*s.HCX ...
                      - FXS*(187.75 + 0.7734*s.HCX))/(0.7734*s.RCX*p.KCXV);
            RPLG   = p.KPCI/(s.TRHGI+460);
            d.TRHGI= bus.GRE*p.KPCK*(bus.TREGO - s.TRHGI)/(p.KPLGV*RPLG);
            d.TCCI = bus.GRE*p.KPCK*(bus.TSG1G - s.TCCI)/(bus.RCC*p.KUPGV);

            bus.FCV = FCV;  bus.FCB = FCB;  bus.FCT = FCT;
        end
    end
end
