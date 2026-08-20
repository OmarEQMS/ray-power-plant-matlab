classdef MainSteamGenerator < handle
    %MAINSTEAMGENERATOR Once-through subcritical steam generator with three
    %   regions and moving phase boundaries (economizer 1-3, evaporator 3-5,
    %   superheater 5-7). Counterflow: helium shell side, water/steam tubes.
    %   States: LSG13 USG2 TSG2M LSG15 TSG4M RSG5 USG6 TSG6M.
    %   Thesis Table 3-3, Ray & Bowman (1976); CSMP lines 03080-04040.

    properties
        p model.Parameters
    end

    methods
        function obj = MainSteamGenerator(p)
            obj.p = p;
        end

        function [d, bus] = compute(obj, s, u, bus) %#ok<INUSD>
            % Needs bus.GCC, bus.OPCHT, bus.TRHGO (gas inlet). Feed flow is
            % WFP/3 at enthalpy HSG1 (states); discharge pressure ties to
            % the SG-discharge node: PSG7 = PSX(RSX,HSX).
            p = obj.p;
            WSG1 = s.WFP/3;

            % ---- state relations: economizer ----
            HSG2 = s.USG2 + 11.7;
            HSG3 = (HSG2 - p.KSG2H*s.HSG1)/(1-p.KSG2H);
            RSG3 = -181.43 + .9212*HSG3 - .12053e-2*HSG3^2 + .4784e-6*HSG3^3;
            TSG3 = 526.55 + 14.491*RSG3 - .2986*RSG3^2;
            PSG3 = 15014. - 54.365*TSG3 + .05334*TSG3^2;
            TSG2 = 91.9 - 7.155e-4*PSG3 + .84175*HSG2;
            RSG2 = 72.237 + 3.2965e-4*PSG3 - .047484*HSG2;

            % ---- state relations: evaporator ----
            TSG5 = -.9921*s.RSG5^2 + 25.422*s.RSG5 + 531.66;
            HSG5 = 1252.5 - 22.8*s.RSG5 + .26003*s.RSG5^2;
            PSG5 = 116060. - 341.62*HSG5 + .34883*HSG5^2 - .12017e-3*HSG5^3;
            RSG4 = 1/(p.KSG4R/RSG3 + (1-p.KSG4R)/s.RSG5);
            HSG4 = p.KSG4H*HSG3 + (1-p.KSG4H)*HSG5;
            USG4 = HSG4 - 35.;
            TSG4 = p.KSG4T*TSG3 + (1-p.KSG4T)*TSG5;
            LSG35 = s.LSG15 - s.LSG13;
            LSG57 = p.KSGL - s.LSG15;

            % ---- state relations: superheater ----
            PSX  = 9.65 + (1.25566*s.HSX - 1065.75)*s.RSX;
            PSG7 = PSX;
            HSG6 = s.USG6 + 99.6;
            HSG7 = (HSG6 - p.KSG6H*HSG5)/(1-p.KSG6H);
            RSG7 = (PSG7 - 9.6564)/(1.25566*HSG7 - 1065.7512);
            RSG6 = 1/(p.KSG6R/s.RSG5 + (1-p.KSG6R)/RSG7);
            PSG6 = p.KSG6P*PSG5 + (1-p.KSG6P)*PSG7;
            TSG6 = 2119.245 + .23115*PSG6 - .101325e-4*PSG6^2 ...
                   - .837951e-4*PSG6*HSG6 - 3.62587*HSG6 + .0018637*HSG6^2;
            TSG7 = -1980.36 + 2.073*HSG7 + (194. - .12462*HSG7)*RSG7 ...
                   - 265.94124/RSG7;

            % ---- momentum (steady) equations: interior flows ----
            OSG4P = PSG3 - PSG5;
            WSG3 = sqrt(abs(OSG4P)*RSG4/(LSG35*p.KSG4F))*model.insw(OSG4P,-1,1)*p.KSGW;
            OSG6P = PSG5 - PSG7;
            FSG5 = sqrt(abs(OSG6P)*RSG6/(LSG57*p.KSG6F))*model.insw(OSG6P,-1,1)*p.KSGW;

            % ---- heat-transfer conductances ----
            OPCHT = bus.OPCHT;
            OSG2G = p.KSGGM2*s.LSG13/OPCHT;
            OSG2  = p.KSGMF2*s.LSG13/(.035 + .965*abs(p.KSGW/WSG1)^.8);
            OSG4G = p.KSGGM4*LSG35/OPCHT;
            OSG4  = p.KSGMF4*LSG35;
            OSG6G = p.KSGGM6*LSG57/OPCHT;
            OSG6  = p.KSGMF6*LSG57/(.035 + .965*abs(p.KSGW/FSG5)^.851);

            % ---- gas temperatures (counterflow, gas enters at station 7) ----
            GCP  = 2*bus.GCC*p.KPCCP;
            TSG7G = bus.TRHGO;
            OSG6Y = OSG6G/GCP;
            TSG5G = ((1-OSG6Y)*TSG7G + 2*OSG6Y*s.TSG6M)/(1+OSG6Y);
            OSG4Y = OSG4G/GCP;
            TSG3G = ((1-OSG4Y)*TSG5G + 2*OSG4Y*s.TSG4M)/(1+OSG4Y);
            OSG2Y = OSG2G/GCP;
            TSG1G = ((1-OSG2Y)*TSG3G + 2*OSG2Y*s.TSG2M)/(1+OSG2Y);
            TSG2G = (TSG1G+TSG3G)/2;
            TSG4G = (TSG5G+TSG3G)/2;
            TSG6G = (TSG7G+TSG5G)/2;

            % ---- heat flows ----
            QSG2G = (TSG2G - s.TSG2M)*OSG2G;
            QSG2  = (s.TSG2M - TSG2)*OSG2;
            QSG4G = (TSG4G - s.TSG4M)*OSG4G;
            QSG4  = (s.TSG4M - TSG4)*OSG4;
            QSG6G = (TSG6G - s.TSG6M)*OSG6G;
            QSG6  = (s.TSG6M - TSG6)*OSG6;

            % ---- derivatives ----
            DLSG13 = (WSG1 - WSG3)/(p.KSGA*(RSG2 - RSG3));
            DUSG2  = ((WSG1*(s.HSG1-s.USG2) - WSG3*(HSG3-s.USG2) + QSG2)/p.KSGA ...
                      + RSG3*(HSG3-s.USG2)*DLSG13)/(RSG2*s.LSG13);
            DRSG5  = ((WSG3 - FSG5)/p.KSGA - DLSG13*(RSG3 - s.RSG5))/(p.KSGL - s.LSG13);
            DUSG4  = p.KSG4H*DUSG2/(1-p.KSG2H) ...
                     + (1-p.KSG4H)*(.52*s.RSG5 - 22.8)*DRSG5;
            OSGU   = RSG4*LSG35*DUSG4 ...
                     - (WSG3*(HSG3-USG4) - FSG5*(HSG5-USG4) + QSG4)/p.KSGA;
            DLSG15 = (OSGU + RSG3*(HSG3-USG4)*DLSG13)/(s.RSG5*(HSG5-USG4));
            DLSG57 = -DLSG15;
            if p.OSG15_USE_L13
                OSG15 = (s.TSG4M - s.TSG2M)*DLSG13/s.LSG13;
            else
                OSG15 = (s.TSG4M - s.TSG2M)*DLSG13/s.LSG15;
            end
            OSG37  = (s.TSG4M - s.TSG6M)*DLSG57/(LSG35 + LSG57);
            DTSG2M = (QSG2G - QSG2)/(p.KSGM*s.LSG13) + OSG15;
            if p.TSG4M_HAS_OSG15
                DTSG4M = (QSG4G - QSG4)/(p.KSGM*LSG35) + OSG15 + OSG37;
            else
                DTSG4M = (QSG4G - QSG4)/(p.KSGM*LSG35) + OSG37;
            end
            DTSG6M = (QSG6G - QSG6)/(p.KSGM*LSG57) + OSG37;
            DUSG6  = ((FSG5*(HSG5-HSG7) + QSG6)/p.KSGA ...
                      + s.RSG5*(HSG5-s.USG6)*DLSG57)/(RSG6*LSG57);

            d.LSG13 = DLSG13;  d.USG2 = DUSG2;   d.TSG2M = DTSG2M;
            d.LSG15 = DLSG15;  d.TSG4M = DTSG4M; d.RSG5 = DRSG5;
            d.USG6  = DUSG6;   d.TSG6M = DTSG6M;

            % ---- coupling outputs ----
            bus.PSG3 = PSG3;   bus.RSG2 = RSG2;   bus.DLSG13 = DLSG13;
            bus.TSG1G = TSG1G; bus.FSGO = FSG5;   bus.HSGO = HSG7;
            bus.PSX = PSX;     bus.WSG1 = WSG1;   bus.WSG3 = WSG3;
        end
    end
end
