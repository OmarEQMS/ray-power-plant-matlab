# Cleaned transcription of Appendix J (CSMP-III + FORTRAN listings)

Cross-validated between the CSMP-III listing (thesis pp. 216–226) and the FORTRAN
listing (pp. 227–236). Where the two scans disagree, the resolution and reasoning
are noted with `[!]`. Steady-state arithmetic checks against Table 4-1 marked `[✓ss]`.

Units: p psia, T °F, h/u BTU/lbm, ρ lbm/ft³, F/W/G lbm/s, N rad/s, Q BTU/s,
J MW, torque ft·lbf, lengths ft, s BTU/(lbm·°R). J=778 ft·lbf/BTU, g=32.2 ft/s².
Flows steam-side are PER BOP SET (2 sets in plant); helium per loop (6 loops; 3 per set).

## 1. Parameters

### Load-dependent inputs (100 % values; see Table 4-1 for other loads)
```
KGVA = .8954589   % A_gv  governor valve demand (pu)
KREL = .4002459   % L_re  rod insertion (pu)
KCVA = 1.016495   % A_cv  CT control valve (pu)
KCBA = .7988603E-01 % A_cb CT bypass valve (pu)
KPTA = .5028335   % A_pt  FP turbine valve (pu)
ASGV = .9         % A_sgv SG trim valve (pu, fixed)
```
Disturbance form: `AGV = KGVA*(1 - KGVMAG*step(t-KSTP))`, etc.
Run cases: KSTP=40; RUN1 KGVMAG=.05 (others 0); RUN2 KREMAG=-0.05 (i.e. L_re +5 %).

### Governor valve management data
```
MGV=6; YGV=[2 2 1 1 1 1 0 0]  % valves per opening step (8 valves total)
KGVY=8.        % total number of valves
AGV1=1/KGVY    % area of one wide-open valve (=0.125)
IGVY=7         % initial # wide-open valves at 100 % load
```

### System parameters (K-constants), alphabetical
```
CRED=0.          % decay-heat reactivity term (scram only)
EGN=.98          % generator efficiency
HCD=73.82        % condensate enthalpy (constant condenser state)
KCB=7.6          % CT bypass valve flow coeff
KCC=3.757        % He compressor/loop friction coeff (in OCC1)
KCCG=525.        % rated He flow per loop G0
KCCP=685.87      % compressor Δp normalization (psi·?; PCC=KCCP*(...))
KCCT=1084.       % rated compressor inlet temp (°R = 624°F? = 590.2+460 ≈ 1050? [!] 1084 as printed)
KCPE=.82         % condensate pump efficiency
KCPVW=16.9223    % condensate pump rated volumetric flow (ft³/s)
KCR=209.8        % cold-reheat-header→circulators flow coeff
KCRV=6358.       % cold reheat header volume term (P_cr node)
KCT=10.526       % CT nozzle flow coeff
KCTFW=200.       % CT shaft friction-windage coeff (×NCTU^1.7)
KCTHD=32.67      % CT design isentropic drop (BTU/lbm)
KCTJ=10.56       % CT-CC shaft inertia
KCTK=1.29        % k for CT nozzles
KCTN=706.86      % rated CT speed (rad/s)
KCTV=707.        % CT inlet volume term (P_cti node)
KCV=51.66        % CT control valve flow coeff
KCXV=606.        % CT exhaust node volume (ft³)
KDA=.91194       % deaerator extraction flow coeff
KDAL=55.         % deaerator→FP suction static head (ft)
KDAR=55.147      % rated deaerator water density? (used in DWFP: KDAR/RDA)
KDAV=6818.       % deaerator storage volume term
KFHA=2.4         % feedwater header flow area (ft²)
KFHF=324.88      % feedwater header friction coeff
KFHL=1100.       % feedwater header length (ft)
KFPJ=160.        % FP shaft inertia
KFPFW=150.       % FP shaft friction-windage coeff (×OFPN^1.7)
KFPN=525.        % rated FP speed (rad/s)
KFPVW=21.        % rated FP volumetric flow (ft³/s)
KGV=.75367       % governor valve rated-flow coeff (FGVCR=KGV*PHS*OHPT)
KGVV=.3          % GV chest volume term (P_gv nodes)
KHPDA=3.946E-03  % HP-exhaust→deaerator extraction coeff (FHPDA=KHPDA*PHX)
KHPHD=105.57     % HP design isentropic drop (BTU/lbm)
KHPK=1.3         % k for HP nozzles
KHPN=7.48435E-02 % HP impulse nozzle flow coeff
KHPO=1.6442      % HP reaction stage flow coeff (exp 1.8)
KHPV=2.          % HP impulse-stage volume term (P_hpi node)
KHRV=7290.       % hot reheat header volume (ft³)
KHS=1.15177      % SX→HS flow coeff
KHSP=2415.       % rated throttle pressure (for optional pressure comp.)
KHSV=2000.       % main steam header volume term (P_hs node)
KHT=5.8244       % LP→heater extraction flow coeff
KHTC=14600.      % lumped heater shell energy capacity [! CSMP blurred 1.4E+04; FORTRAN 14600.]
KHXV=3000.       % HP exhaust node volume (ft³)
KIP=2.1139       % HR→IP flow coeff
KIPHD=158.79     % IP design isentropic drop
KIPV=6.75        % IP node volume term (P_ip)
KIV=9.8E-03      % IP extraction-point pressure coeff (PIV)
KLP=6.7159       % IP→LP flow coeff
KLPHD=390.4      % LP design isentropic drop
KLPI=1.007E-03   % LP extraction-point pressure coeff (PLPI)
KLPO=12.38       % LP exhaust flow coeff (exp 1.904)
KLPV=25.9        % LP node volume term (P_lp)
KPCCP=1.242      % helium cp (BTU/lbm·°F)
KPCG=517.        % rated He flow per loop (film-coeff normalizations)
KPCI=694.57*144*4/1545  % =259.0; He density coeff: ρ=KPCI/(T+460)
KPCK=1.66        % helium γ (cp/cv) for plenum/duct temp lag
KPCT=.4515       % weight for avg primary He temp TPC
KPLGV=15000.     % lower plenum gas volume (ft³)
KPT1=.709751 KPT2=.78 KPT3=.41141  % FP turbine valve/nozzle coeffs
KPTHD=375.7      % FP turbine design isentropic drop
KREB1=1.46884E-03 KREB2=3.23512E-03 % lumped delayed-neutron fractions β1,β2
KRED1=.52369 KRED2=2.40276E-02      % lumped decay constants Λ1,Λ2 (1/s)
KRELT=3.45E-04   % neutron lifetime used in listing [! Table A-1 says 3.45e-2 s;
                 %   BOTH listings say 3.45E-04 and Table 4-1 C1,C2 values check out
                 %   ONLY with 3.45E-04 → use 3.45E-04] [✓ss]
KREFC1=4890. KREFC2=4890.   % fuel heat capacities (zones 1,2)
KREMC1=1.44E+05 KREMC2=1.44E+05 % moderator heat capacities [! FORTRAN KREMC2 could
                 % read 3.44E+05 — CSMP clearly 144000 for both; use 1.44e5]
KREFM1=4614.3 KREFM2=4487.4 % fuel→moderator conductances (BTU/s·°F)
KREMG1=5382.9 KREMG2=5022.8 % moderator→gas film normalizations
KRETG1=.53 KRETG2=.47       % gas-temp averaging weights, zones 1,2
KREMW=3000.      % rated reactor power (MW)
KREQ=.55         % zone-1 power fraction
KREZ=.04         % control rod total worth (Δk)
KRH=40.211       % RH steam flow coeff
KRHC=2250.       % RH tube-metal heat capacity
KRHF=368.55      % rated RH steam flow
KRHG=.5          % RH gas-temp averaging weight
KRHGM=300.94     % RH gas→metal film normalization
KRHH=.43567      % RH steam enthalpy averaging weight
KRHMF=434.6      % RH metal→steam film normalization
KRHR=.4034       % RH steam density averaging weight
KRHV=245.        % RH steam volume (ft³)
KSGA=.9811       % SG tube flow area (ft², per SG)
KSGL=349.        % SG total tube length (ft)
KSGL13=175.94    % design economizer length (ft)
KSGM=54.86       % SG metal heat capacity per unit length
KSGW=369.8       % rated SG water flow (lbm/s) (=1109.4/3)
KSGR2=46.53      % rated economizer water density
KSG2F=34.        % economizer friction coeff (DWFP)
KSGFV=44.1332    % SG trim-valve friction coeff (DWFP, /ASGV²)
KSGGM2=7.9308 KSGGM4=6.7188 KSGGM6=6.0794 % gas→metal film normalizations (per ft)
KSGMF2=23.62 KSGMF4=36.253 KSGMF6=18.034  % metal→fluid film normalizations (per ft)
KSG2H=.49273     % economizer enthalpy averaging weight
KSG4F=13.2       % evaporator momentum coeff (WSG3)
KSG4H=.5         % evaporator enthalpy avg weight
KSG4R=.5241      % evaporator density avg weight
KSG4T=.5         % evaporator temp avg weight
KSG6F=7.80881    % superheater momentum coeff (FSG5)
KSG6H=.42382     % superheater enthalpy avg weight
KSG6P=.5         % superheater pressure avg weight
KSG6R=.46        % superheater density avg weight
KSXV=1000.       % SG-discharge node volume (ft³)
KUNG=32.2 KUNJ=778.
KUPGV=25000.     % upper plenum + outer duct gas volume (ft³)
KHPZ? — none
KCCP? see above
```

### Derived (INITIAL section)
```
KPT   = KPT1*KPT2*KPT3
KPT12 = (KPT1*KPT2)^2 ; KPT23=(KPT2*KPT3)^2 ; KPT31=(KPT3*KPT1)^2
KHP1  = ((1+KHPK)/2)^(KHPK/(1-KHPK))   % HP nozzle critical ratio = 0.5457
KHP2  = sqrt(2*((KHPK+1)/2)^((KHPK+1)/(KHPK-1))/(KHPK-1)) % = 4.412
KCT1  = ((1+KCTK)/2)^(KCTK/(1-KCTK))   % CT critical ratio = 0.5476
KCT2  = sqrt(2*((KCTK+1)/2)^((KCTK+1)/(KCTK-1))/(KCTK-1)) % = 4.482
KPCI  = 694.57*144*4/1545 = 259.0
AGV1  = 1/KGVY
PCD = 5.26E-4*HCD^2 - 4.4896E-2*HCD + 1.573   % = 1.125 psia [✓ss]
RCD = -6.7567E-5*HCD^2 - 3.6242E-3*HCD + 62.554 % = 61.92 lbm/ft³
```

### Function generators (linear interpolation tables)
```
HPZZZ  (governor valve ψ: x = ΔP/P_upstream, y = normalized flow):
 (0,0) (.01,.36) (.02,.46) (.03,.56) (.04,.64) (.05,.725) (.06,.8)
 (.07,.85) (.1,.94) (.45,.95) (1.,.95)
RODPOS (normalized rod reactivity vs insertion):
 (0,1.) (.1,.9816) (.2,.9273) (.3,.8455) (.4,.74255) (.5,.6) (.6,.4)
 (.7,.184) (.75,.116) (.8,.091) (.9,.0364) (1.,0.)
ENTHLP (LP extraction enthalpy vs P_lp psia):
 (19.9,1240.85) (41.7,1231.1) (62.1,1221.89) (81.6,1215.76) (86.1,1215.46)
```

### Initial conditions (100 % load) — INCON block
```
THTS=305.219  HDA=334.773  NFP=520.6    WFP=1109.4   HSG1=346.694
LSG13=175.888 USG2=549.413 TSG2M=599.82 RSG5=9.304   LSG15=257.715
TSG4M=720.6   USG6=1172.7  TSG6M=864.89 RSX=3.572    HSX=1426.26
PHS=2415.     PGV1=2308.62 PGV2=1776.53 PHPI=1748.33 HHX=1335.49
PCR=937.26    RHX=1.539    PCTI=906.84  NCT=707.83   TREF1=1413.5
TREM1=1079.5  TREF2=1710.42 TREM2=1429.4 CRE1=8.0107 CRE2=384.522
TRHGI=1332.29 TCCI=590.2   RCX=1.10414  HCX=1308.2   HRH=1427.08
TRHM=1014.13  HHR=1518.82  RHR=.64883   PIP=170.123  PLP=81.666
```
Timer: FINTIM=800, OUTDEL=PRDEL=20, DELMIN=1e-4, METHOD STIFF.

## 2. Dynamic equations (cleaned; ∫ denotes state integration)

### 2.1 Reactor power (prompt-jump point kinetics, 2 lumped delayed groups)
```
CRE1' = KREB1*CRE/KRELT - KRED1*CRE1
CRE2' = KREB2*CRE/KRELT - KRED2*CRE2
CRE   = (KRED1*CRE1 + KRED2*CRE2)*KRELT/(KREB1+KREB2-ZRE)   % algebraic flux (0–1)
ZRE   = ZREFT + ZREMT + ZREL
ZREFT = 3.01906E-9*TREF^2 - 3.037E-5*TREF + 7.91197E-3
ZREMT = 1.0185E-5*TREM - 1.0374E-2
ZREL  = interp(RODPOS, LRE) * KREZ
TREF  = (TREF1+TREF2)/2 ;  TREM = (TREM1+TREM2)/2
JRE   = KREMW*(CRE+CRED)          % MW
QRE   = JRE/1.05506E-3            % BTU/s
```

### 2.2 Reactor core thermal (2 axial zones; fuel→moderator→He)
```
QRE1 = KREQ*QRE ; QRE2 = QRE-QRE1
TREF1' = (QRE1-QREFM1)/KREFC1 ;  TREM1' = (QREFM1-QREMG1)/KREMC1
TREF2' = (QRE2-QREFM2)/KREFC2 ;  TREM2' = (QREFM2-QREMG2)/KREMC2
QREFM1 = KREFM1*(TREF1-TREM1) ;  QREFM2 = KREFM2*(TREF2-TREM2)
GRE   = 6*GCC ;  GRECP = GRE*KPCCP
OREG1 = KREMG1/(.1+.9*abs(KPCG/GCC)^.8) ;  OREG2 = OREG1*KREMG2/KREMG1
TREG1O = (OREG1*TREM1+(GRECP-KRETG1*OREG1)*TREGI)/(GRECP+OREG1*(1-KRETG1))
TREGO  = (OREG2*TREM2+(GRECP-KRETG2*OREG2)*TREG1O)/(GRECP+OREG2*(1-KRETG2))
TREG1 = KRETG1*TREGI +(1-KRETG1)*TREG1O
TREG2 = KRETG2*TREG1O+(1-KRETG2)*TREGO
QREMG1 = OREG1*(TREM1-TREG1) ;  QREMG2 = OREG2*(TREM2-TREG2)
TREGI = TCCO                      % upper plenum = compressor discharge
```

### 2.3 Helium plenums / ducts (1st-order lags, γ=KPCK)
```
TRHGI' = GRE*KPCK*(TREGO-TRHGI)/(KPLGV*RPLG) ;  RPLG = KPCI/(TRHGI+460)
TSG7G  = TRHGO                    % inner duct: SG gas inlet = RH gas outlet
TCCI'  = GRE*KPCK*(TSG1G-TCCI)/(RCC*KUPGV)   % [! FORTRAN char R/K blur; RCC physical]
```

### 2.4 Helium circulator (compressor + turbine + shaft)
```
TCCU = (TCCI+460)/KCCT ;  NCTU = NCT/KCTN
TPC  = KPCT*TCCI+(1-KPCT)*TRHGI ; RPC = KPCI/(TPC+460) ; RCC = KPCI/(TCCI+460)
OCC1 = KCC/(TCCU*RPC*KCCP)+0.049
GCCU = NCTU*(0.31315+sqrt(0.31315^2+0.015168*OCC1))/OCC1
GCC  = GCCU*KCCG/sqrt(TCCU)
PCC  = KCCP*(-0.049*GCCU^2+0.06263*GCCU*NCTU+0.015168*NCTU^2)  % Δp psi
ECC  = 0.81-1.25*(1-GCCU/NCTU)^2
XCC  = 144*PCC*GCC/(RCC*NCT*ECC)
TCCO = (TCCI+460)*(1+PCC/KCCP)^.4 + XCC*NCT*(1-ECC)/(KUNJ*KPCCP*GCC) - 460
% --- circulator turbine (steam) ---
HCR = HHX
RCR  = (PCR-4.33)/(1.2212*HCR-1013)
FCV  = KCV*ACV*sqrt(abs(PCR-PCTI)*RCR)*sign(PCR-PCTI)
FCB  = KCB*ACB*sqrt(abs(PCR-PCTO)*RCR)*sign(PCR-PCTO)
PCR'  = (FCR-3*(FCV+FCB))*(1.2212*HCR-1013)/KCRV
PCTI' = (FCV-FCT)*(1.2212*HCR-1013)/KCTV
RCTI = (PCTI-4.33)/(1.2212*HCR-1013)
X1=PCTO/PCTI:  OCT = 0 if X1>=1 ; 1 if X1<=KCT1 ;
               else KCT2*sqrt(X1^(2/KCTK)-X1^((KCTK+1)/KCTK))
FCT  = KCT*OCT*sqrt(PCTI*RCTI)
SCTI = -6.39612-0.107871*ln(PCTI)+1.20267*ln(HCR)+1.06722E-8*PCTI^2
HCTOI= -291.35+975.61*SCTI-8370/PCTO+0.110363*PCTO*SCTI  % [! 8370 not 837 — ✓ vs HCX]
HCTDI= HCR-HCTOI
ECT  = 0.85-2.2*(1-NCTU/sqrt(HCTDI/KCTHD))^2
HCTD = ECT*HCTDI ;  HCTO = HCR-HCTD
XCT  = 778*FCT*HCTD/NCT
NCT' = (XCT-XCC-KCTFW*NCTU^1.7)/KCTJ
% --- CT exhaust node (2-state, fit 12) ---
RCX' = (FCT+FCB-FRH)/KCXV
HCX' = (FCT*HCTO+FCB*HCR-FRH*HCX-(FCT+FCB-FRH)*(187.75+0.7734*HCX))/(0.7734*RCX*KCXV)
PCTO = 2.12+(1.2245*HCX-1014.36)*RCX
```

### 2.5 Reheat steam generator
```
RRH  = KRHR*RCX+(1-KRHR)*RHR
HRHO = (HRH-KRHH*HCX)/(1-KRHH)
FRH  = KRH*sqrt(abs(PCTO-PHR)*RRH)*(PCTO>PHR)
OPCHT= .03+.97*abs(KPCG/GCC)^.6
ORHG = KRHGM/OPCHT
TRHGO= ((GCC*KPCCP-ORHG*KRHG)*TRHGI+ORHG*TRHM)/(GCC*KPCCP+ORHG*(1-KRHG))
TRHG = KRHG*TRHGI+(1-KRHG)*TRHGO
QRHG = ORHG*(TRHG-TRHM)
TRH  = -1986.75+1.94611*HRH+(160.16-.0743*HRH)*RRH
QRH  = (TRHM-TRH)*KRHMF/(.035+.965*(KRHF/FRH)^.75)   % [! direction: resistance form]
HRH' = (FRH*(HCX-HRHO)+QRH)/(.781*RRH*KRHV)
TRHM'= (QRHG-QRH)/KRHC
```

### 2.6 Main steam generator (per SG; feed WSG1 = WFP/3)
Economizer (stations 1–3):
```
WSG1 = WFP/3
LSG13' = (WSG1-WSG3)/(KSGA*(RSG2-RSG3))
USG2'  = ((WSG1*(HSG1-USG2)-WSG3*(HSG3-USG2)+QSG2)/KSGA
          + RSG3*(HSG3-USG2)*LSG13')/(RSG2*LSG13)
TSG2M' = (QSG2G-QSG2)/(KSGM*LSG13) + ZSG15
ZSG15  = (TSG4M-TSG2M)*LSG13'/LSG15   % [! denominator: CSMP/FORTRAN show LSG15;
                                       %  physically LSG13 expected — verify numerically]
QSG2G = (TSG2G-TSG2M)*OSG2G ;  OSG2G = KSGGM2*LSG13/OPCHT
QSG2  = (TSG2M-TSG2)*OSG2   ;  OSG2  = KSGMF2*LSG13/(.035+.965*abs(KSGW/WSG1)^.8)
OSG2Y = OSG2G/(2*GCC*KPCCP)
TSG1G = ((1-OSG2Y)*TSG3G+2*OSG2Y*TSG2M)/(1+OSG2Y)   % gas outlet (→ TCCI lag)
TSG2G = (TSG1G+TSG3G)/2
HSG2 = USG2+11.7
HSG3 = (HSG2-KSG2H*HSG1)/(1-KSG2H)
RSG3 = -181.43+.9212*HSG3-1.2053E-3*HSG3^2+4.784E-7*HSG3^3
TSG3 = 526.55+14.491*RSG3-.2986*RSG3^2
PSG3 = 15014.-54.365*TSG3+.05334*TSG3^2
TSG2 = 91.9-7.155E-4*PSG3+.84175*HSG2
RSG2 = 72.237+3.2965E-4*PSG3-.047484*HSG2
```
Evaporator (3–5) & boundary flows:
```
OSG4P = PSG3-PSG5
WSG3  = sqrt(abs(OSG4P)*RSG4/(LSG35*KSG4F))*sign(OSG4P)*KSGW
RSG5' = ((WSG3-FSG5)/KSGA - LSG13'*(RSG3-RSG5))/(KSGL-LSG13)
        % [! header says continuity of evap&SH combined; verify denom (KSGL-LSG13)]
LSG15' = ((OSGU+RSG3?...))  % CSMP 03460:
LSG15' = ((OSGU+RSG3*(HSG3-USG4)*LSG13')/(RSG5*(HSG5-USG4)))   % [transcribe check]
   where OSGU = (RSG4*LSG35*DUSG4' form) — full lines:
   DLSG15 = (OSGU+RSG3*(HSG3-USG4)*DLSG13)/(RSG5*(HSG5-USG4))
   DUSG4  = KSG4H*DUSG2/(1-KSG2H)+(1-KSG4H)*(.52*RSG5-22.8)*DRSG5
   OSGU   = RSG4*LSG35*DUSG4-(WSG3*(HSG3-USG4)-FSG5*(HSG5-USG4)+QSG4)/KSGA
   % [! sign: FORTRAN 04420-04440: ZSG4=RSG4*LSG35*DUSG4-(WSG3*(HSG3-USG4)
   %    -FSG5*(HSG5-USG4)+QSG4)/KSGA ; DLSG15=(ZSG4+RSG3*(HSG3-USG4)*DLSG13)
   %    /(RSG5*(HSG5-USG4)) — with overall minus: verify signs during implementation
   %    against steady state (all D*=0).]
TSG4M' = (QSG4G-QSG4)/(KSGM*LSG35) + OSG37?   % CSMP 03510-3530:
   DTSG4M=(QSG4G-QSG4)/(KSGM*LSG35)+OSG37
   OSG37 = (TSG4M-TSG6M)*DLSG57/(LSG35+LSG57)   % [FORTRAN 04490: ZSG37=(TSG4M-TSG6M)
                                                 %  *DLSG57/(LSG35+LSG57)]
QSG4G = (TSG4G-TSG4M)*OSG4G ;  OSG4G = KSGGM4*LSG35/OPCHT
QSG4  = (TSG4M-TSG4)*OSG4   ;  OSG4  = KSGMF4*LSG35        % boiling: no flow dep.
OSG4Y = OSG4G/(2*GCC*KPCCP)
TSG3G = ((1-OSG4Y)*TSG5G+2*OSG4Y*TSG4M)/(1+OSG4Y)
TSG4G = (TSG5G+TSG3G)/2
% state relations evaporator:
TSG4 = KSG4T*TSG3+(1-KSG4T)*TSG5
RSG4 = 1/(KSG4R/RSG3+(1-KSG4R)/RSG5)
HSG4 = KSG4H*HSG3+(1-KSG4H)*HSG5
USG4 = HSG4-35
TSG5 = -.9921*RSG5^2+25.422*RSG5+531.66
HSG5 = 1252.5-22.8*RSG5+.26003*RSG5^2
PSG5 = 116060.-341.62*HSG5+.34883*HSG5^2-1.2017E-4*HSG5^3
LSG35 = LSG15-LSG13 ;  LSG57 = KSGL-LSG15 ;  DLSG57 = -DLSG15
```
Superheater (5–7):
```
OSG6P = PSG5-PSG7
FSG5  = sqrt(abs(OSG6P)*RSG6/(LSG57*KSG6F))*sign(OSG6P)*KSGW
USG6' = ((FSG5*(HSG5-HSG7)+QSG6)/KSGA+RSG5*(HSG5-USG6)*DLSG57)/(RSG6*LSG57)
TSG6M'= (QSG6G-QSG6)/(KSGM*LSG57)+ZSG37
QSG6G = (TSG6G-TSG6M)*OSG6G ;  OSG6G = KSGGM6*LSG57/OPCHT
QSG6  = (TSG6M-TSG6)*OSG6   ;  OSG6  = KSGMF6*LSG57/(.035+.965*abs(KSGW/FSG5)^.851)
OSG6Y = OSG6G/(2*GCC*KPCCP)
TSG5G = ((1-OSG6Y)*TSG7G+2*OSG6Y*TSG6M)/(1+OSG6Y)
TSG6G = (TSG7G+TSG5G)/2
HSG6 = USG6+99.6
HSG7 = (HSG6-KSG6H*HSG5)/(1-KSG6H)
TSG6 = (TSG7?+TSG5?)/2  % CSMP 03890: TSG6=(TSG7G+TSG5G)/2?? no:
TSG6 = (TSG7+TSG5)/2    % [! CSMP 03880 line: TSG6=(TSG7C+TSG5G)/2 smudged —
                        %   FORTRAN 04600: QSG6G=(TSG6G-TSG6M)*OSG6G etc.
                        %   TSG6 = fluid avg temp: from 04170: TSG5G form. Actually
                        %   FORTRAN 04600 block: TSG6=(TSG7G+TSG5G)/2? No —
                        %   verify: CSMP 03890 "TSG6=(TSG7G+TSG5G)/2." vs steam temp.
                        %   Steam avg temp should use TSG7 & TSG5. Resolve numerically.]
PSG6 = KSG6P*PSG5+(1-KSG6P)*PSG7
TSG7 = 2119.245+.23115*PSG6-1.01325E-5*PSG6^2-8.37951E-5*PSG6*HSG6
       -3.62587*HSG6+1.8637E-3*HSG6^2    % [CSMP uses PSG6&HSG6 in fit 9 first form:
       % TSG6=2119.245+.23115*PSG6-.101325E-04*PSG6**2-.837951E-04*PSG6*HSG6-... —
       % applied to average state; then:]
TSG7 = -1980.36+2.073*HSG7+(194.-.12462*HSG7)*RSG7-265.94124/RSG7
RSG7 = (PSG7-9.6564)/(1.25566*HSG7-1065.7512)
RSG6 = 1/(KSG6R/RSG5+(1-KSG6R)/RSG7)
% coupling to main steam header:
PSG7 = PSX ;  HSGO = HSG7 ;  FSGO = FSG5
```
[! NOTE: the CSMP superheater block defines both a fit-9 "first form" temperature
(from PSG6, HSG6 — average state → TSG6) and the second form (from HSG7, RSG7 →
TSG7). Lines 03930–03960: TSG6 via polynomial in PSG6,HSG6; TSG7 via
ρ-form. Implement exactly this way.]

### 2.7 SG discharge node + main steam header
```
RSX' = (3*FSGO-FHS)/KSXV
HSX' = (3*FSGO*HSGO-FHS*HSX-(3*FSGO-FHS)*(197.26+.7676*HSX))/(.7676*RSX*KSXV)
PSX  = 9.65+(1.25566*HSX-1065.75)*RSX
FHS  = KHS*sqrt(abs(PSX^2-PHS^2))*sign(PSX-PHS)
HHS  = HSX
PHS' = (FHS-FGV)*(1.25566*HHS-1065.75)/KHSV
RHS  = (PHS-9.65)/(1.25566*HHS-1065.75)
THS  = -1980.357+2.073*HHS+(193.99-.12462*HHS)*RHS-265.94/RHS
TSX  = -1980.357+2.073*HSX+(193.99-.12462*HSX)*RSX-265.94/RSX
```

### 2.8 Governor valves + HP turbine + cold reheat
```
% valve management: AGVM=AGV → (YGV1 wide-open count, YGV2 partial count, AGV2)
thresholds YHP(i) = cumsum(YGV(1:i))/KGVY = [.25 .5 .625 .75 .875 1.0]
if AGVM>=1: all open. Find step i: YHP(i-1)<=AGVM<YHP(i);
  YGV1 = KGVY*YHP(i-1) (# fully open) ; YGV2=YGV(i) ;
  AGV2 = (AGVM-YHP(i-1))/YGV2
(code lines CSMP 04640–05050 / FORTRAN 02830–03230 — implement verbatim)
OHPT = 1+(1426.4-HHS)*.00082
FGVCR= KGV*PHS*OHPT
OGVP1= (PHS-PGV1)/PHS ; OGVZ1=interp(HPZZZ,OGVP1) ; FGV1=FGVCR*OGVZ1*AGV1
OGVP2= (PHS-PGV2)/PHS ; OGVZ2=interp(HPZZZ,OGVP2) ; FGV2=FGVCR*OGVZ2*AGV2
FGV  = YGV1*FGV1+YGV2*FGV2
Y1=PHPI/PGV1 → OHP1 = 0 if ≥1 ; 1 if ≤KHP1 ; else KHP2*sqrt(Y1^(2/KHPK)-Y1^((KHPK+1)/KHPK))
Y2=PHPI/PGV2 → OHP2 likewise
FHP1 = KHPN*PGV1*OHP1*OHPT ;  FHP2 = KHPN*PGV2*OHP2*OHPT
PGV1' = (FGV1-FHP1)/KGVV ;  PGV2' = (FGV2-FHP2)/KGVV
PHPI' = (YGV1*FHP1+YGV2*FHP2-FHPO)/KHPV
FHPO = KHPO*sqrt(PHPI^1.8-PHX^1.8)
SGV1 = -5.14123-.105977*ln(PGV1)+1.02839*ln(HHS)+1.08325E-9*PGV1^2
SGV2 = likewise with PGV2
SGV  = (FGV1*YGV1*SGV1+FGV2*YGV2*SGV2)/FGV   (if FGV<=100: SGV=SGV2)
HHPOI= 18.3721+794.667*SGV-8333.1/PHX+.151913*SGV*PHX-1.220855E-4*PHX^2
HHPD = HHS-HHPOI ; EHP = .86-2.462*(1-NGN/sqrt(HHPD/KHPHD))^2 ; NGN=1
HHPO = HHS-EHP*HHPD
JHP  = FHPO*(HHS-HHPO)*1.054968E-3      % [FORTRAN: 1.05506D-03; 0.05% diff]
FHPDA= KHPDA*PHX
% cold reheat node:
RHX' = (FHPO-FHPDA-FCR)/KHXV
HHX' = ((FHPO-FHPDA)*HHPO-FCR*HHX-(FHPO-FHPDA-FCR)*(187.5+.774*HHX))/(.774*RHX*KHXV)
PHX  = 4.33+(1.2212*HHX-1013)*RHX
FCR  = KCR*sqrt(abs(PHX-PCR)*RHX)*sign(PHX-PCR)   % [✓ss: 209.8*sqrt(18.04*1.539)=1106]
```

### 2.9 Hot reheat header + IP/LP turbines
```
RHR' = (3*FRH-FIP)/KHRV
HHR' = (3*FRH*HRHO-FIP*HHR-(3*FRH-FIP)*(176.26+.781*HHR))/(.781*RHR*KHRV)
PHR  = 0.68+(1.1844*HHR-952.28)*RHR
THR  = -1986.75+1.94611*HHR+(160.16-.07403*HHR)*RHR
FIP  = KIP*sqrt(PHR^2-PIP^2)
PIP' = (FIP-FDA-FPT-FLP)/KIPV
PIV  = sqrt(PHR^2-KIV*FIP^2)
SIV  = -5.31039+1.05409*ln(HHR)-0.108697*ln(PIV)
HIPI = 307.5665*exp(.65658*SIV)*PIP^.0685543
HIPD = HHR-HIPI ; EIP=0.9-2*(1-NGN/sqrt(HIPD/KIPHD))^2 ; HIP=HHR-EIP*HIPD
FLP  = KLP*sqrt(PIP^2-PLP^2)
PLP' = (FLP-FHT-FLPO)/KLPV
PLPI = sqrt(PIP^2-KLPI*FLP^2)
SLPI = -5.81311+1.123279*ln(HIP)-.1093875*ln(PLPI)
HLPOI= 371.1376*exp(.55978*SLPI)*(PCD/1.125)^.0557
HLPD = HIP-HLPOI ; ELP=0.88-2*(1-NGN/sqrt(HLPD/KLPHD))^2 ; HLPO=HIP-ELP*HLPD
FLPO = KLPO*sqrt(PLP^1.904-PCD^1.904)
HLP  = interp(ENTHLP,PLP)*((THR+460)/1460)^.3333
JRT  = (FIP*(HHR-HIP)+FLP*(HIP-HLP)+FLPO*(HLP-HLPO))*1.054968E-3
JHPRT= JRT+JHP ;  JGN = EGN*JHPRT
```

### 2.10 Condensate + lumped LP heater + deaerator
```
OCPVW= WHT/RCD/KCPVW
LCP  = -183.98*OCPVW^2+29.466*OCPVW+905.7
HHTI = HCD+LCP/KCPE/778
THTS'= (FHT*(HLP-HHTS)-WHT*(HHT-HHTI))/KHTC
PHTS = 3.88817E-3*THTS^2-1.38773*THTS+136.661
THT  = .993*THTS ;  HHTS = .016*THTS+83.73 ;  HHT = 1.0186*THT-35.737
FHT  = KHT*sqrt(abs(PLP^2-PHTS^2))*(PLP>PHTS)
% deaerator:
PDA = (6.6822E-3*HDA-2.6448)*HDA+294.07
TDA = (-2.29387E-4*HDA+1.09583)*HDA+21.522
RDA = -(2.4637E-5*HDA+1.814E-2)*HDA+63.98
FDA = KDA*sqrt(abs(PIP^2-PDA^2))*(PIP>PDA)
WHT = WFP-FDA-FHPDA
HDA'= (WHT*(HHT-HDA)+FDA*(HIP-HDA)+FHPDA*(HHPO-HDA))
      /(KDAV*(RDA-.1851*(1.336E-2*HDA-2.645)))
      % [! both scans look like "RDA" inside dp/dh term; dp/dh must take HDA —
      %    p_sat(h) fit derivative = 1.33644e-2*h-2.6448. Use HDA.]
```

### 2.11 Feedwater pumping + header
```
PFPS = PDA+KDAL*RDA/144
OFPVW= WFP/RDA/KFPVW ;  OFPN = NFP/KFPN
LFP  = -3336.6*OFPVW^2+2615.2*OFPVW*OFPN+8598.45*OFPN^2   % ft
EFP  = .85-.52274*(1-OFPVW/OFPN)^2
PFP  = PFPS+LFP*RDA/144
HFP  = HDA+LFP/EFP/778
XFP  = LFP*WFP/EFP/NFP
% FP turbine:
FPT  = KPT*APT/sqrt(KPT31+(KPT23+KPT12)*APT^2)*PIP   % [✓ss: 44.84 lbm/s]
PPTI = FPT/KPT3
SPT  = -6.12483-.10885*ln(PPTI)+1.16605*ln(HIP)
HPTOI= 21.11+547.225*SPT-31/PCD+18.209*SPT*PCD-2.6*PCD^2
HPTD = HIP-HPTOI ; EPT=.806-3.91*(1-OFPN/sqrt(HPTD/KPTHD))^2 ; HPTO=HIP-EPT*HPTD
XPT  = FPT*(HIP-HPTO)*778/NFP
NFP' = (XPT-XFP-KFPFW*OFPN^1.7)/KFPJ
% feedwater header momentum (state WFP):
WFP' = (PFP-PSG3-OFPVW^2*(KSG2F*LSG13*KSGR2/(KSGL13*RSG2)
        +KDAR/RDA*(KFHF+KSGFV/ASGV^2)))
       /(LSG13/(3*KSGA)+KFHL/KFHA)*32.2*144
       - LSG13'*WFP/(LSG13+KFHL*KSGA*3/KFHA)
% feedwater enthalpy transport lag:
OFHH = (KFHL*KFHA*RDA+LSG13*RSG2*KSGA*3)/WFP/4
HSG1'= (HFP-HSG1)/OFHH
```

### 2.12 Outputs
```
Y = [NFP WFP PHS THS PHPI PCR PCTO NCT GCC CRE THR JGN]
```

## 3. Known transcription ambiguities to resolve numerically
1. ZSG15 denominator LSG15 vs LSG13 (economizer metal boundary term).
2. TSG6 average-temperature line (fit form vs gas-temp average) — resolve
   from steady-state consistency (TSG6M−TSG6 must give QSG6 matching He side).
3. Evaporator DLSG15/DUSG4/ZSG4 sign structure (transcribe again from images
   of CSMP 03440–03490 / FORTRAN 04340–04450 while implementing).
4. KCCT=1084 °R implies rated compressor-inlet T = 624 °F (Table 4-1 says 590 °F
   at 100 %) — KCCT may just be a normalization ≠ operating point. Keep 1084.
5. KREMC2: CSMP 144000 vs FORTRAN possibly 3.44e5 — using 1.44e5.
6. JHP/JRT constant: CSMP 1.054968e-3, FORTRAN 1.05506e-3 (0.05 %). Using CSMP.
7. HDA' denominator: HDA (not RDA) inside dp/dh (physical).
Resolution strategy: run steady-state residual check at 100 % load with Table 4-1
values; each ambiguity resolved by which variant zeroes the residuals.
