classdef Parameters < handle
    %PARAMETERS All constants of Ray's 1976 HTGR steam plant model.
    %   Values transcribed from the CSMP-III / FORTRAN listings (thesis
    %   Appendix J), cross-validated between the two. See
    %   docs/csmp_listing.md for provenance and ambiguity notes.
    %
    %   Units: psia, degF, BTU/lbm, lbm/ft3, lbm/s, rad/s, ft, s.

    properties
        % --- generator / misc ---
        EGN   = 0.98        % generator efficiency
        NGN   = 1.0         % normalized turbo-generator speed (synchronous)
        CRED  = 0.0         % decay-heat term (used only for scram studies)
        HCD   = 73.82       % condensate enthalpy (constant condenser model)
        KUNG  = 32.2        % g, ft/s^2
        KUNJ  = 778.        % J, ft.lbf/BTU

        % --- helium circulator: bypass/control valves, turbine, compressor ---
        KCB   = 7.6
        KCC   = 3.757
        KCCG  = 525.
        KCCP  = 685.87
        KCCT  = 1084.
        KCR   = 209.8
        KCRV  = 6358.
        KCT   = 10.526
        KCTFW = 200.
        KCTHD = 32.67
        KCTJ  = 10.56
        KCTK  = 1.29
        KCTN  = 706.86
        KCTV  = 707.
        KCV   = 51.66
        KCXV  = 606.

        % --- condensate / deaerator / heaters ---
        KCPE  = 0.82
        KCPVW = 16.9223
        KDA   = 0.91194
        KDAL  = 55.
        KDAR  = 55.147
        KDAV  = 6818.
        KHT   = 5.8244
        KHTC  = 14600.

        % --- feedwater header / pump / pump-turbine ---
        KFHA  = 2.4
        KFHF  = 324.88
        KFHL  = 1100.
        KFPJ  = 160.
        KFPFW = 150.
        KFPN  = 525.
        KFPVW = 21.
        KPT1  = 0.709751
        KPT2  = 0.78
        KPT3  = 0.41141
        KPTHD = 375.7

        % --- governor valves / HP turbine ---
        KGV   = 0.75367
        KGVV  = 0.3
        KGVY  = 8.
        KHPDA = 3.946e-3
        KHPHD = 105.57
        KHPK  = 1.3
        KHPN  = 7.48435e-2
        KHPO  = 1.6442
        KHPV  = 2.
        KHS   = 1.15177
        KHSP  = 2415.
        KHSV  = 2000.
        KHXV  = 3000.
        KSXV  = 1000.
        MGV   = 6
        YGV   = [2 2 1 1 1 1 0 0]

        % --- IP / LP turbines, hot reheat header ---
        KHRV  = 7290.
        KIP   = 2.1139
        KIPHD = 158.79
        KIPV  = 6.75
        KIV   = 9.8e-3
        KLP   = 6.7159
        KLPHD = 390.4
        KLPI  = 1.007e-3
        KLPO  = 12.38
        KLPV  = 25.9

        % --- primary coolant (helium) globals ---
        KPCCP = 1.242       % helium cp, BTU/lbm.F
        KPCG  = 517.        % rated helium flow per loop
        KPCK  = 1.66        % helium gamma (plenum/duct temperature lags)
        KPCT  = 0.4515      % weight for average primary temperature
        KPLGV = 15000.      % lower plenum gas volume
        KUPGV = 25000.      % upper plenum + outer duct gas volume

        % --- reactor ---
        KREB1 = 1.46884e-3
        KREB2 = 3.23512e-3
        KRED1 = 0.52369
        KRED2 = 2.40276e-2
        KRELT = 3.45e-4     % listing value (Table A-1 prints 3.45e-2; see notes)
        KREFC1= 4890.
        KREFC2= 4890.
        KREMC1= 1.44e5
        KREMC2= 1.44e5
        KREFM1= 4614.3
        KREFM2= 4487.4
        KREMG1= 5382.9
        KREMG2= 5022.8
        KREMW = 3000.
        KREQ  = 0.55
        KRETG1= 0.53
        KRETG2= 0.47
        KREZ  = 0.04

        % --- reheat steam generator ---
        KRH   = 40.211
        KRHC  = 2250.
        KRHF  = 368.55
        KRHG  = 0.5
        KRHGM = 300.94
        KRHH  = 0.43567
        KRHMF = 434.6
        KRHR  = 0.4034
        KRHV  = 245.

        % --- main steam generator ---
        KSGA  = 0.9811
        KSGL  = 349.
        KSGL13= 175.94
        KSGM  = 54.86
        KSGR2 = 46.53
        KSGW  = 369.8
        KSG2F = 34.
        KSG2H = 0.49273
        KSG4F = 13.2
        KSG4H = 0.5
        KSG4R = 0.5241
        KSG4T = 0.5
        KSG6F = 7.80881
        KSG6H = 0.42382
        KSG6P = 0.5
        KSG6R = 0.46
        KSGFV = 44.1332
        KSGGM2= 7.9308
        KSGGM4= 6.7188
        KSGGM6= 6.0794
        KSGMF2= 23.62
        KSGMF4= 36.253
        KSGMF6= 18.034

        % --- lookup tables (AFGEN) ---
        HPZZZ_x = [0 .01 .02 .03 .04 .05 .06 .07 .1 .45 1.]
        HPZZZ_y = [0 .36 .46 .56 .64 .725 .8 .85 .94 .95 .95]
        RODPOS_x= [0 .1 .2 .3 .4 .5 .6 .7 .75 .8 .9 1.]
        RODPOS_y= [1. .9816 .9273 .8455 .74255 .6 .4 .184 .116 .091 .0364 0.]
        ENTHLP_x= [19.9 41.7 62.1 81.6 86.1]
        ENTHLP_y= [1240.85 1231.1 1221.89 1215.76 1215.46]

        % --- energy conversion (as in CSMP listing) ---
        KMW   = 1.054968e-3 % BTU/s -> MW factor used by JHP/JRT lines
        KMWQ  = 1.05506e-3  % MW -> BTU/s factor used by QRE line

        % --- scan-ambiguity resolution switches (see csmp_listing.md sec.3) ---
        OSG15_USE_L13   = false % economizer boundary term denom: LSG13 vs LSG15
        TSG4M_HAS_OSG15 = true  % evaporator metal eq includes +OSG15 term
        QRH_DESIGN_OVER_FLOW = true % reheater film: (KRHF/FRH)^.75 vs (FRH/KRHF)^.75
    end

    properties (SetAccess = private)
        % Derived constants (INITIAL section of the listing)
        KPT; KPT12; KPT23; KPT31
        KHP1; KHP2          % HP nozzle critical ratio / subsonic coeff
        KCT1; KCT2          % CT nozzle critical ratio / subsonic coeff
        KPCI                % helium: rho = KPCI/(T+460)
        AGV1                % area of one wide-open governor valve
        PCD; RCD            % condenser pressure/density from HCD
        YHP                 % cumulative valve-opening thresholds
    end

    methods
        function p = Parameters()
            p.recompute();
        end

        function recompute(p)
            p.KPT   = p.KPT1*p.KPT2*p.KPT3;
            p.KPT12 = (p.KPT1*p.KPT2)^2;
            p.KPT23 = (p.KPT2*p.KPT3)^2;
            p.KPT31 = (p.KPT3*p.KPT1)^2;
            k = p.KHPK;
            p.KHP1 = ((1+k)/2)^(k/(1-k));
            p.KHP2 = sqrt(2*((k+1)/2)^((k+1)/(k-1))/(k-1));
            k = p.KCTK;
            p.KCT1 = ((1+k)/2)^(k/(1-k));
            p.KCT2 = sqrt(2*((k+1)/2)^((k+1)/(k-1))/(k-1));
            p.KPCI = 694.57*144*4/1545;
            p.AGV1 = 1/p.KGVY;
            p.PCD  = 5.26e-4*p.HCD^2 - 4.4896e-2*p.HCD + 1.573;
            p.RCD  = -6.7567e-5*p.HCD^2 - 3.6242e-3*p.HCD + 62.554;
            p.YHP  = cumsum(p.YGV(1:p.MGV))/p.KGVY;
        end
    end
end
