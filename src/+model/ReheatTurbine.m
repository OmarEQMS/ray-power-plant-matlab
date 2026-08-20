classdef ReheatTurbine < handle
    %REHEATTURBINE Hot reheat header + IP and LP turbine sections
    %   ("reheat turbine") + generator power. States: RHR HHR PIP PLP.
    %   Thesis Table 3-6; CSMP lines 05340-05710.

    properties
        p model.Parameters
    end

    methods
        function obj = ReheatTurbine(p)
            obj.p = p;
        end

        function bus = algebra(obj, s, ~, bus)
            p = obj.p;
            PHR = 0.68 + (1.1844*s.HHR - 952.28)*s.RHR;
            THR = -1986.75 + 1.94611*s.HHR + (160.16 - .07403*s.HHR)*s.RHR;
            FIP = p.KIP*sqrt(max(PHR^2 - s.PIP^2, 0));
            PIV = sqrt(max(PHR^2 - p.KIV*FIP^2, 1e-6));
            SIV = -5.31039 + 1.05409*log(s.HHR) - 0.108697*log(PIV);
            HIPI= 307.5665*exp(.65658*SIV)*s.PIP^.0685543;
            HIPD= s.HHR - HIPI;
            EIP = 0.9 - 2*(1 - p.NGN/sqrt(HIPD/p.KIPHD))^2;
            HIP = s.HHR - EIP*HIPD;
            FLP = p.KLP*sqrt(max(s.PIP^2 - s.PLP^2, 0));
            PLPI= sqrt(max(s.PIP^2 - p.KLPI*FLP^2, 1e-6));
            SLPI= -5.81311 + 1.123279*log(HIP) - .1093875*log(PLPI);
            HLPOI = 371.1376*exp(.55978*SLPI)*(p.PCD/1.125)^.0557;
            HLPD= HIP - HLPOI;
            ELP = 0.88 - 2*(1 - p.NGN/sqrt(HLPD/p.KLPHD))^2;
            HLPO= HIP - ELP*HLPD;
            FLPO= p.KLPO*sqrt(max(s.PLP^1.904 - p.PCD^1.904, 0));
            HLP = model.afgen(p.ENTHLP_x, p.ENTHLP_y, s.PLP) ...
                  *((THR+460)/1460)^.3333;

            bus.PHR = PHR;   bus.THR = THR;   bus.FIP = FIP;
            bus.HIP = HIP;   bus.FLP = FLP;   bus.FLPO = FLPO;
            bus.HLP = HLP;   bus.HLPO = HLPO;
            bus.JRT = (FIP*(s.HHR-HIP) + FLP*(HIP-HLP) + FLPO*(HLP-HLPO))*p.KMW;
        end

        function d = derivs(obj, s, ~, bus)
            p = obj.p;
            d.RHR = (3*bus.FRH - bus.FIP)/p.KHRV;
            d.HHR = (3*bus.FRH*bus.HRHO - bus.FIP*s.HHR ...
                     - (3*bus.FRH - bus.FIP)*(176.26 + .781*s.HHR)) ...
                    /(.781*s.RHR*p.KHRV);
            d.PIP = (bus.FIP - bus.FDA - bus.FPT - bus.FLP)/p.KIPV;
            d.PLP = (bus.FLP - bus.FHT - bus.FLPO)/p.KLPV;
        end
    end
end
