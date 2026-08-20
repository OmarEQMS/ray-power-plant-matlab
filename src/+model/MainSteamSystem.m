classdef MainSteamSystem < handle
    %MAINSTEAMSYSTEM SG-discharge node (SX), main steam header (HS),
    %   governor valves + HP turbine, and cold reheat header node (HX).
    %   States: RSX HSX PHS PGV1 PGV2 PHPI RHX HHX.
    %   Thesis Table 3-5, App. B; CSMP lines 04050-05330.

    properties
        p model.Parameters
    end

    methods
        function obj = MainSteamSystem(p)
            obj.p = p;
        end

        function [d, bus] = compute(obj, s, u, bus)
            p = obj.p;
            % ---- SG discharge node / main steam header ----
            PSX = bus.PSX;
            FHS = p.KHS*sqrt(abs(PSX^2 - s.PHS^2))*model.insw(PSX - s.PHS,-1,1);
            HHS = s.HSX;

            % ---- governor valve management ----
            [YGV1, YGV2, AGV2] = obj.valveManagement(u.AGV);
            OHPT  = 1 + (1426.4 - HHS)*.00082;
            FGVCR = p.KGV*s.PHS*OHPT;
            OGVP1 = (s.PHS - s.PGV1)/s.PHS;
            OGVZ1 = model.afgen(p.HPZZZ_x, p.HPZZZ_y, OGVP1);
            FGV1  = FGVCR*OGVZ1*p.AGV1;
            OGVP2 = (s.PHS - s.PGV2)/s.PHS;
            OGVZ2 = model.afgen(p.HPZZZ_x, p.HPZZZ_y, OGVP2);
            FGV2  = FGVCR*OGVZ2*AGV2;
            FGV   = YGV1*FGV1 + YGV2*FGV2;

            % ---- impulse-stage nozzles (choked/subsonic) ----
            OHP1 = obj.nozzle(s.PHPI/s.PGV1);
            OHP2 = obj.nozzle(s.PHPI/s.PGV2);
            FHP1 = p.KHPN*s.PGV1*OHP1*OHPT;
            FHP2 = p.KHPN*s.PGV2*OHP2*OHPT;

            % ---- HP reaction stages & exhaust ----
            PHX  = 4.33 + (1.2212*s.HHX - 1013.)*s.RHX;
            FHPO = p.KHPO*sqrt(max(s.PHPI^1.8 - PHX^1.8, 0));
            SGV1 = -5.14123 - .105977*log(s.PGV1) + 1.02839*log(HHS) ...
                   + .108325e-8*s.PGV1^2;
            SGV2 = -5.14123 - .105977*log(s.PGV2) + 1.02839*log(HHS) ...
                   + .108325e-8*s.PGV2^2;
            if FGV <= 100
                SGV = SGV2;
            else
                SGV = (FGV1*YGV1*SGV1 + FGV2*YGV2*SGV2)/FGV;
            end
            HHPOI = 18.3721 + 794.667*SGV - 8333.1/PHX + .151913*SGV*PHX ...
                    - 1.220855e-4*PHX^2;
            HHPD = HHS - HHPOI;
            EHP  = .86 - 2.462*(1 - p.NGN/sqrt(HHPD/p.KHPHD))^2;
            HHPO = HHS - EHP*HHPD;
            JHP  = FHPO*(HHS - HHPO)*p.KMW;
            FHPDA= p.KHPDA*PHX;
            FCR  = p.KCR*sqrt(abs(PHX - s.PCR)*s.RHX)*model.insw(PHX - s.PCR,-1,1);

            % ---- derivatives ----
            d.RSX  = (3*bus.FSGO - FHS)/p.KSXV;
            d.HSX  = (3*bus.FSGO*bus.HSGO - FHS*s.HSX ...
                      - (3*bus.FSGO - FHS)*(197.26 + .7676*s.HSX)) ...
                     /(.7676*s.RSX*p.KSXV);
            d.PHS  = (FHS - FGV)*(1.25566*HHS - 1065.75)/p.KHSV;
            d.PGV1 = (FGV1 - FHP1)/p.KGVV;
            d.PGV2 = (FGV2 - FHP2)/p.KGVV;
            d.PHPI = (YGV1*FHP1 + YGV2*FHP2 - FHPO)/p.KHPV;
            FXS    = FHPO - FHPDA - FCR;
            d.RHX  = FXS/p.KHXV;
            d.HHX  = ((FHPO - FHPDA)*HHPO - FCR*s.HHX ...
                      - FXS*(187.5 + .774*s.HHX))/(.774*s.RHX*p.KHXV);

            % ---- outputs / couplings ----
            RHS = (s.PHS - 9.65)/(1.25566*HHS - 1065.75);
            bus.THS = -1980.357 + 2.073*HHS + (193.99 - .12462*HHS)*RHS ...
                      - 265.94/RHS;
            bus.PHX = PHX;    bus.FCR = FCR;    bus.FHPDA = FHPDA;
            bus.HHPO = HHPO;  bus.JHP = JHP;    bus.FGV = FGV;
            bus.FHPO = FHPO;  bus.FHS = FHS;
        end

        function o = nozzle(obj, y)
            % Normalized impulse-nozzle flow vs pressure ratio y = p2/p0.
            p = obj.p;
            if y >= 1
                o = 0;
            elseif y <= p.KHP1
                o = 1;
            else
                o = p.KHP2*sqrt(y^(2/p.KHPK) - y^((p.KHPK+1)/p.KHPK));
            end
        end

        function [YGV1, YGV2, AGV2] = valveManagement(obj, AGVM)
            % Maps total demanded area AGVM (0..1) to the number of
            % wide-open valves YGV1, number of partially-open valves YGV2
            % and their per-valve area AGV2. CSMP lines 04610-05050.
            p = obj.p;
            if AGVM >= 1, AGVM = 1; end
            if AGVM <= p.YHP(1)
                YGV1 = 0;
                YGV2 = p.YGV(1);
                AGV2 = AGVM/YGV2;
                return
            end
            for i = 2:p.MGV
                if AGVM < p.YHP(i)
                    YGV1 = p.YHP(i-1)*p.KGVY;
                    YGV2 = p.YGV(i);
                    AGV2 = (AGVM - p.YHP(i-1))/YGV2;
                    return
                end
            end
            YGV1 = p.KGVY;  % all valves wide open
            YGV2 = 0;
            AGV2 = 0;
        end
    end
end
