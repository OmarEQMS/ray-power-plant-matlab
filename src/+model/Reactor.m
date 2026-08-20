classdef Reactor < handle
    %REACTOR Point kinetics (prompt-jump, 2 lumped delayed groups) + 2-zone
    %   core thermal model. States: CRE1 CRE2 TREF1 TREF2 TREM1 TREM2.
    %   Thesis Table 3-1, Appendix A; CSMP lines 01860-02250.

    properties
        p model.Parameters
    end

    methods
        function obj = Reactor(p)
            obj.p = p;
        end

        function bus = algebra(obj, s, u, bus)
            p = obj.p;
            % --- reactivity & prompt-jump flux ---
            TREF = (s.TREF1+s.TREF2)/2;
            TREM = (s.TREM1+s.TREM2)/2;
            ZREFT = 3.01906e-9*TREF^2 - 3.037e-5*TREF + 7.91197e-3;
            ZREMT = 1.0185e-5*TREM - 1.0374e-2;
            ZREL  = model.afgen(p.RODPOS_x, p.RODPOS_y, u.LRE) * p.KREZ;
            ZRE   = ZREFT + ZREMT + ZREL;
            CRE = (p.KRED1*s.CRE1 + p.KRED2*s.CRE2)*p.KRELT/(p.KREB1+p.KREB2-ZRE);
            JRE = p.KREMW*(CRE + p.CRED);          % MW
            QRE = JRE/p.KMWQ;                      % BTU/s

            % --- core thermal / helium side ---
            QRE1 = p.KREQ*QRE;  QRE2 = QRE - QRE1;
            GRE   = 6*bus.GCC;
            GRECP = GRE*p.KPCCP;
            OREG1 = p.KREMG1/(.1 + .9*abs(p.KPCG/bus.GCC)^.8);
            OREG2 = OREG1*p.KREMG2/p.KREMG1;
            TREGI = bus.TREGI;
            TREG1O = (OREG1*s.TREM1 + (GRECP - p.KRETG1*OREG1)*TREGI) ...
                     /(GRECP + OREG1*(1-p.KRETG1));
            TREGO  = (OREG2*s.TREM2 + (GRECP - p.KRETG2*OREG2)*TREG1O) ...
                     /(GRECP + OREG2*(1-p.KRETG2));
            TREG1 = p.KRETG1*TREGI  + (1-p.KRETG1)*TREG1O;
            TREG2 = p.KRETG2*TREG1O + (1-p.KRETG2)*TREGO;

            bus.CRE   = CRE;
            bus.QRE   = QRE;
            bus.GRE   = GRE;
            bus.TREGO = TREGO;
            bus.QREMG1 = OREG1*(s.TREM1 - TREG1);
            bus.QREMG2 = OREG2*(s.TREM2 - TREG2);
            bus.QREFM1 = p.KREFM1*(s.TREF1 - s.TREM1);
            bus.QREFM2 = p.KREFM2*(s.TREF2 - s.TREM2);
            bus.QRE1  = QRE1;
            bus.QRE2  = QRE2;
        end

        function d = derivs(obj, s, ~, bus)
            p = obj.p;
            d.CRE1  = p.KREB1*bus.CRE/p.KRELT - p.KRED1*s.CRE1;
            d.CRE2  = p.KREB2*bus.CRE/p.KRELT - p.KRED2*s.CRE2;
            d.TREF1 = (bus.QRE1 - bus.QREFM1)/p.KREFC1;
            d.TREM1 = (bus.QREFM1 - bus.QREMG1)/p.KREMC1;
            d.TREF2 = (bus.QRE2 - bus.QREFM2)/p.KREFC2;
            d.TREM2 = (bus.QREFM2 - bus.QREMG2)/p.KREMC2;
        end
    end
end
