classdef FeedwaterPumping < handle
    %FEEDWATERPUMPING Feed pump turbine, variable-speed feed pump and the
    %   feedwater header (flow inertia + enthalpy transport lag).
    %   States: NFP WFP HSG1.
    %   Thesis Table 3-8, App. B/C/D; CSMP lines 05940-06240.

    properties
        p model.Parameters
    end

    methods
        function obj = FeedwaterPumping(p)
            obj.p = p;
        end

        function [d, bus] = compute(obj, s, u, bus)
            p = obj.p;
            % ---- feed pump ----
            PFPS = bus.PDA + p.KDAL*bus.RDA/144;
            OFPVW= s.WFP/bus.RDA/p.KFPVW;
            OFPN = s.NFP/p.KFPN;
            LFP  = -3336.6*OFPVW^2 + 2615.2*OFPVW*OFPN + 8598.45*OFPN^2;
            EFP  = .85 - .52274*(1 - OFPVW/OFPN)^2;
            PFP  = PFPS + LFP*bus.RDA/144;
            HFP  = s.HDA + LFP/EFP/778;
            XFP  = LFP*s.WFP/EFP/s.NFP;

            % ---- feed pump turbine ----
            FPT  = p.KPT*u.APT/sqrt(p.KPT31 + (p.KPT23 + p.KPT12)*u.APT^2)*s.PIP;
            PPTI = FPT/p.KPT3;
            SPT  = -6.12483 - .10885*log(PPTI) + 1.16605*log(bus.HIP);
            HPTOI= 21.11 + 547.225*SPT - 31/p.PCD + 18.209*SPT*p.PCD - 2.6*p.PCD^2;
            HPTD = bus.HIP - HPTOI;
            EPT  = .806 - 3.91*(1 - OFPN/sqrt(HPTD/p.KPTHD))^2;
            HPTO = bus.HIP - EPT*HPTD;
            XPT  = FPT*(bus.HIP - HPTO)*778/s.NFP;

            d.NFP = (XPT - XFP - p.KFPFW*OFPN^1.7)/p.KFPJ;

            % ---- feedwater header: momentum (flow inertia) ----
            d.WFP = (PFP - bus.PSG3 ...
                     - OFPVW^2*(p.KSG2F*s.LSG13*p.KSGR2/(p.KSGL13*bus.RSG2) ...
                                + p.KDAR/bus.RDA*(p.KFHF + p.KSGFV/u.ASGV^2))) ...
                    /(s.LSG13/3/p.KSGA + p.KFHL/p.KFHA)*32.2*144 ...
                    - bus.DLSG13*s.WFP/(s.LSG13 + p.KFHL*p.KSGA*3/p.KFHA);

            % ---- feedwater enthalpy transport lag ----
            OFHH = (p.KFHL*p.KFHA*bus.RDA + s.LSG13*bus.RSG2*p.KSGA*3)/s.WFP/4;
            d.HSG1 = (HFP - s.HSG1)/OFHH;

            bus.FPT = FPT;  bus.PFP = PFP;  bus.HFP = HFP;
        end
    end
end
