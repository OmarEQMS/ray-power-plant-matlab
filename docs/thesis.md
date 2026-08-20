# Thesis Notes — Ray (1976) HTGR Steam Power Plant Model

**Source:** Asok Ray, *"Mathematical Modeling and Digital Simulation of a Commercial Scale High Temperature Gas-Cooled Reactor (HTGR) Steam Power Plant"*, PhD Thesis, Dept. of Mechanical Engineering, Northeastern University, Boston, June 1976. Advisor: H. F. Bowman.
Local copy: `docs/pdfs/Ray, A.-Mathematical Modeling and Digital Simulation of a Commercial Scale HTGR-TesisD_1976.pdf` (PDF page = thesis page + 15).

Companion papers (same model, condensed):
- Ray & Bowman, *Digital Simulation of a Commercial Scale HTGR Steam Power Plant*, IEEE Trans. Nuclear Science 25(4), 1978, pp. 1068–1077 (`005RayBowman1978.pdf`).
- Ray & Bowman, *A Nonlinear Dynamic Model of a Once-through Steam Generator*, ASME J. Dyn. Sys. Meas. Control 98(3), 1976 (`001RayBowman1976.pdf`) — main steam generator detail.
- Ray, *Modeling of an HTGR Steam Power Plant*, Appl. Math. Modelling 3, 1979 (`009RayHTGR1979.pdf`).
- Ray, *Dynamic Modelling of Power Plant Turbines for Controller Design*, Appl. Math. Modelling 4, 1980 (`012RayTurbine1980.pdf`) — turbine detail.

---

## 1. The plant

1160 MW(e) HTGR steam unit formerly scheduled for **Fulton station, Philadelphia Electric Co.** (General Atomic design). Never built; model verified against design heat-balance data only (no field data exist).

- **Reactor:** 3000 MW(t), graphite-moderated, helium-cooled, fueled with coated microspheres of thorium + 93%-enriched uranium in carbonaceous binder. Inside a prestressed concrete reactor vessel (PCRV). Control by rod pairs; scram = full insertion in 25 s.
- **Helium loop (primary):** 6 identical loops. Six variable-speed single-stage axial **circulator compressors (CC)** discharge into common upper plenum (~600 °F). Helium flows *down* through core → lower plenum (~1350 °F) → per loop: **reheat steam generator (RH)** → unheated inner duct → **main steam generator (SG)** → unheated outer duct → circulator compressor → upper plenum.
- **Circulator drive:** each compressor driven by a single-stage impulse **steam turbine (CT)** fed by HP-turbine exhaust steam (cascaded arrangement). CT discharge steam feeds its reheat steam generator. CT speed regulated by the **turbine control valve (CV, area A_cv)**; CT pressure ratio maintained by a **bypass valve (CB, area A_cb)** shunting steam around the turbine.
- **Steam/water loop (secondary):** feedwater header → 6 once-through **main SGs** (counterflow shell-and-tube; He shell side, water/steam tube side; compressed water → superheated steam; 2400 psig, 950/1000 °F class) → main steam header (HS) → pair of **HP turbines** (4 throttle + 8 governor valves, DEH control, full-arc/partial-arc admission; <1% exhaust to deaerator) → cold reheat header (CR) → **circulator turbines** → **reheat SGs** → hot reheat header (HR) → pair of **IP turbines** (stop/intercept valves wide open) → two **LP turbines** per shaft (3 extraction stages each; ~10% of IP exhaust extracted for deaerator + feed-pump turbine) → condenser.
- **BOP:** two identical symmetric sets (each 580 MW(e), 3600 rpm turbo-generator: HP+IP+2×LP+synchronous generator on one shaft) coupled via the feedwater / main steam / cold reheat / hot reheat headers. Each set: surface condenser (2 single-pass divided water-box units; cooling water regulated for ~constant condenser pressure), condensate pumps (~constant speed), FW heater train (gland steam heater + drain cooler + 3 LP heaters + direct-contact deaerator, 2 stacked tanks: upper deaerates/mixes, lower stores saturated water), feedwater pumping unit (2 cascaded mechanically-coupled variable-speed centrifugal pumps driven by an auxiliary turbine on IP extraction steam, exhausting to condenser; speed via steam admission valve A_pt). Feed pumps discharge into common FW header (with trim valve A_sgv) feeding all six main SGs.
- Generator: coupled to network bus, AVR on DC exciter. **Not simulated** (constant synchronous speed assumed; App. F gives equations for future closed-loop work). Electrical power = turbine power × constant generator efficiency.

Component abbreviations (Ch.2 nomenclature): CB bypass valve, CC circulator compressor, CD condenser, CP condensate pump, CR cold reheat header, CT circulator turbine, CV circulator turbine admission valve, CX circulator turbine exhaust, DA deaerator, FH feedwater header (incl. trim valve), FP feed pump, GN generator, GV governor valves, HP high-pressure turbine, HR hot reheat header, HS main steam header, HT lumped LP heater, HX HP turbine exhaust, IP/LP turbines, PP pipe w/ check valve, PT feed pump turbine, RE reactor, RH reheat steam generator, RT "reheat turbine" (=IP+2LP lumped), SG main steam generator, SX main SG discharge.

## 2. Model at a glance

- Nonlinear, time-invariant, deterministic, continuous-time, **state-space, 40th order**, open loop. First-principles: PDEs lumped to ODEs; components modeled then interconnected per the model-solution ("causality") diagram, Fig. 2-5 (thesis p.24).
- **11 outputs, 5 inputs** (+1 optional trim-valve input A_sgv for low-load hydraulic stability).
- Simulated in IBM CSMP-III on IBM 370/158 (~200 s CPU per 800 s of plant time, 120 KB core). FORTRAN version used for linearization etc. Full listings in App. J **with all numerical parameter values**.
- Steady state verified vs design heat balance at 100/75/50 % load (Table 4-2). Linearized at 100/87.5/75/67.5/50 % (Tables 4-3..4-7 eigenvalues, 4-8..4-18 transfer functions at 100 %).

### Global assumptions (Ch. 3)
1. Lumped-parameter representation of distributed processes; uniform flow across any cross-section.
2. Negligible axial heat conduction (coolants, tube wall, core).
3. Unheated sections (pipes, ducts, blades) perfectly insulated; their stored thermal energy neglected during transients.
4. Negligible compressibility & flow inertia of primary (He) coolant. (He compressibility/inertia dynamics ~ms — ignored.)
5. Negligible velocity/gravity-head pressure drops in He and steam paths.
6. Deaerator condensation dynamics, turbine-blade heat transfer etc. neglected (macroscopic plant model).

### State variables X (thesis §3.3, pp. 42–44)
Naming: 1st letter = quantity (A area, C neutron conc., E efficiency, F steam flow, G He flow, H sp. enthalpy, J power, K constant, L length/head, N angular speed, O dummy, P pressure, Q heat flow, R density, S sp. entropy, T temperature, U sp. internal energy, W water flow, X torque); following letters = component.

| # | Symbol | Description | Unit (Table 4-1) |
|---|--------|-------------|------|
| 1 | C_re1 | 1st lumped delayed-neutron-group concentration | – |
| 2 | C_re2 | 2nd lumped delayed-neutron-group concentration | – |
| 3 | T_ref1 | Avg fuel temp, upper half core | °F |
| 4 | T_ref2 | Avg fuel temp, lower half core | °F |
| 5 | T_rem1 | Avg moderator temp, upper half core | °F |
| 6 | T_rem2 | Avg moderator temp, lower half core | °F |
| 7 | P_cr | Steam pressure upstream of CT bypass valve (cold reheat) | psia |
| 8 | P_cti | Steam pressure at CT inlet | psia |
| 9 | R_cx | Steam density at CT exhaust / RH inlet | lbm/ft³ |
| 10 | H_cx | Steam sp. enthalpy at CT exhaust | BTU/lbm |
| 11 | N_ct | Circulator turbine-compressor shaft speed | rad/s |
| 12 | T_cci | He temp at compressor inlet | °F |
| 13 | T_rhgi | He temp at reactor lower plenum (= RH gas inlet) | °F |
| 14 | L_sg13 | Economizer length (main SG) | ft |
| 15 | U_sg2 | Avg sp. internal energy, economizer water | BTU/lbm |
| 16 | T_sg2m | Avg tube-wall temp, economizer (mean radius) | °F |
| 17 | L_sg15 | Economizer+evaporator length | ft |
| 18 | T_sg4m | Avg tube-wall temp, evaporator | °F |
| 19 | R_sg5 | Sat. steam density at evaporator/superheater boundary | lbm/ft³ |
| 20 | U_sg6 | Avg sp. internal energy, superheater steam | BTU/lbm |
| 21 | T_sg6m | Avg tube-wall temp, superheater | °F |
| 22 | H_rh | Avg sp. enthalpy, reheat SG steam | BTU/lbm |
| 23 | T_rhm | Avg tube-wall temp, reheat SG | °F |
| 24 | R_sx | Steam density at main SG discharge | lbm/ft³ |
| 25 | H_sx | Steam sp. enthalpy at main SG discharge | BTU/lbm |
| 26 | P_hs | Main (throttle) steam pressure | psia |
| 27 | P_gv1 | Pressure downstream of wide-open governor valves | psia |
| 28 | P_gv2 | Pressure downstream of partially-open governor valves | psia |
| 29 | P_hpi | HP turbine impulse-stage pressure | psia |
| 30 | R_hx | Steam density at HP turbine exhaust | lbm/ft³ |
| 31 | H_hx | Steam sp. enthalpy at HP turbine exhaust | BTU/lbm |
| 32 | R_hr | Steam density at hot reheat header | lbm/ft³ |
| 33 | H_hr | Steam sp. enthalpy at hot reheat header | BTU/lbm |
| 34 | P_ip | Pressure at IP turbine extraction | psia |
| 35 | P_lp | Pressure at LP turbine lumped extraction | psia |
| 36 | T_hts | Saturated-water temp in lumped heater shell | °F |
| 37 | H_da | Sp. enthalpy of saturated water, deaerator storage tank | BTU/lbm |
| 38 | N_fp | Feedwater pump-turbine shaft speed | rad/s |
| 39 | W_fp | Feedwater flowrate | lbm/s |
| 40 | H_sg1 | Feedwater sp. enthalpy at main SG inlet | BTU/lbm |

State counts per subsystem: reactor 6, He circulation 7, main SG 8, reheat SG 2, HS+HP+CR 8, HR+IP/LP 4, condenser+FW heating 2, FW pumping+header 3. Total 40.

### Output variables Y (11)
1. W_fp (=x39), 2. N_fp (=x38), 3. P_hs (=x26), 4. T_hs main steam temperature, 5. P_hpi (=x29), 6. P_cr (=x7), 7. P_cto (CT exhaust pressure, from R_cx,H_cx), 8. N_ct (=x11), 9. T_hr hot reheat steam temperature, 10. C_re normalized neutron flux, 11. J_gn electrical power.

### Input variables U (normalized 0→1)
1. **A_gv** total governor valve area, 2. **L_re** control rod insertion, 3. **A_cv** circulator turbine control valve area, 4. **A_cb** circulator turbine bypass valve area, 5. **A_pt** feed pump turbine control valve area. (Optional 6: **A_sgv** main SG trim valve area — held 0.9 pu in Table 4-1.)

## 3. Subsystem models (Ch. 3 §3.1; equations in Tables 3-1..3-8, thesis pp. 46–53; schematics Figs 3-1..3-11, pp. 55–65)

### 3.1 Nuclear reactor (Table 3-1, Fig 3-1; App. A)
- Point kinetics with **prompt neutrons instantaneous** (prompt jump approximation) and 6 delayed groups **lumped into 2** (C_re1, C_re2). Normalized flux/power C_re is *algebraic*: `Q_re = K_remw*C_re/1.05506e-03`, `C_re = K_relt*(K_red1*C_re1 + K_red2*C_re2)/(K_reb1+K_reb2 - Z_re)`; `Ċ_re1 = K_reb1*C_re/K_rel1 − K_red1*C_re1`, `Ċ_re2 = K_reb2*C_re/K_rel2 − K_red2*C_re2` (symbols to confirm from App. A/J).
- Reactivity Z_re = Φ1(T_ref) + Φ2(T_rem) + Φ3(L_re): control-rod curve + fuel-temperature and moderator-temperature feedback (empirical curves, Figs A-1..A-3); T_ref=(T_ref1+T_ref2)/2, T_rem=(T_rem1+T_rem2)/2.
- Core thermal: cylindrical core, 2 axial zones (Fig 3-1); per zone fuel node & moderator node: `Ṫ_ref_i = (Q_rc_i − Q_refm_i)/K_rcf_i`, `Ṫ_rem_i = (Q_refm_i − Q_remg_i)/K_rcm_i` — fission heat into fuel, fuel→moderator, moderator→He. Q_rc1 = K_rcq*Q_re, Q_rc2 = Q_re − Q_rc1.
- He-side: algebraic (He thermal inertia in core negligible). Gas temps T_regi (inlet), T_reg1o, T_rego (outlet) from effectiveness-type relations with film coefficient ∝ (K_pcg/G_cc)^0.8 form: `G_recp = 6*K_pccp*G_cc`; `O_reg1 = K_remg1/[0.1+0.9(K_pcg/G_cc)^0.8]` etc. (exact from App. A + listing).

### 3.2 Helium circulation subsystem (Table 3-2, Fig 3-2; App. B, C)
7 states: P_cr, P_cti, R_cx, H_cx, N_ct, T_rhgi, T_cci.
- Valve flows (CV admission, CB bypass): incompressible-ish low-Mach valve equations `F_cv = K_cv*A_cv*sqrt(|P_cr−P_cti|*R_cr)*sgn(...)`, `F_cb = K_cb*A_cb*sqrt(|P_cr−P_cto|*R_cr)*sgn(...)`; CT nozzle flow compressible subsonic (App. B): `F_ct = K_ct*sqrt(P_cti*R_cti)*Φ(P_cti,P_cto,...)`.
- P_cr, P_cti from continuity at constant enthalpy (App. D): `Ṗ_cr = [F_cr −3(F_cv+F_cb)]*(∂P/∂R at H)/K_crv` style. R_cx,H_cx from continuity+energy; P_cto = f(R_cx,H_cx) via state relation (App. E).
- Shaft: `Ṅ_ct = [X_ct − X_cc − Φ(N_ct)]/K_ctj`; turbine torque X_ct = 778*F_ct*H_ctd/N_ct (work from isentropic drop × efficiency, App. B); compressor torque/power X_cc = 144*P_cc*G_cc/(R_cc*N_ct*E_cc)-ish (App. C).
- Compressor/He path: G_cc = Φ(N_ct, T_cci,...) from compressor characteristics (App. C); ΔP across compressor f(T_cci). T_cci is a state to break the algebraic loop with SG He-outlet temp T_sg1g (lumped He capacity of outer duct + part of upper plenum). T_rhgi (lower-plenum He temp) is a state = source temp for RH/SG, low-pass of reactor outlet: `Ṫ_rhgi = 6*G_cc*K_pck*(T_rego − T_rhgi)/K_plg_plenum`-ish.
- Cascade: 6 circulator loops assumed identical → per-loop steam flow = F_cr/3? (NOTE: factor 3 appears because F-flows are per BOP-set basis, i.e., 2 sets × 3 loops; confirm in App. J.)

### 3.3 Main steam generator (Table 3-3, Fig 3-3; ASME 1976 paper = detailed derivation)
Once-through, subcritical, counterflow. **Most critical component; source of low-load instability.** Three regions with **moving phase boundaries**:
- Node stations along tube: 1 feedwater entry (fixed), 2 economizer avg, 3 economizer/evaporator boundary (moving), 4 evaporator avg, 5 evaporator/superheater boundary (moving), 6 superheater avg, 7 outlet (fixed). ℓ17 = total tube length (const) = ℓ13+ℓ35+ℓ57.
- 8 states: L_sg13, U_sg2, T_sg2m, L_sg15, T_sg4m, R_sg5, U_sg6, T_sg6m.
- Economizer: mass+energy conservation with moving boundary; water enters at H_sg1 (state x40), leaves at saturation H_sg3 = f(P) (App. E). `L̇_sg13 = (W_sg1 − W_sg3)/[K_sga(R_sg2 − R_sg3)]`-type; `U̇_sg2, Ṫ_sg2m` from energy balances w/ heat from tube wall; wall gets heat from He (film coeff ∝ (K_pcg/G_cc)^0.6 gas side, ∝ (K_sgw/W)^0.8 water side).
- Evaporator: two-phase; states L_sg15, T_sg4m, R_sg5; sat. properties from P (App. E); boiling HTC ~ const.
- Superheater: length ℓ57 = ℓ17 − ℓ15 (algebraic); states U_sg6, T_sg6m; steam-side film ∝ (K_sgw/F)^0.8-ish (0.035+0.95(K_sgw/F_sg5)^0.851 form).
- Steam-side flows between regions from momentum/pressure-drop relations: `W_sg3 = K_sgw*sqrt(|(P_sg1−P_sg5)|R/(L*K)) ...` friction-dominated; He side counterflow with effectiveness relations; discharge: T_sg7, P_sg7→ P_sx, F_sgo, H_sgo outputs to SX node.
- Per-SG feed flow: `W_sg1 = W_fp/3` (each BOP set's W_fp feeds 3 SGs).
- Thermal transport delay in SG lumped into feedwater header model.

### 3.4 Reheat steam generator (Table 3-4, Fig 3-4)
Single-phase superheated steam, fixed length; like a superheater. 2 states: H_rh, T_rhm.
- `R_rh = K_rhr*R_cx + (1−K_rhr)*R_hr` (weighted avg of CT-exhaust and hot-reheat-header densities — accounts for long unheated pipe to HR header; pipe compressibility handled in HR model).
- Flow: `F_rh = K_rh*sqrt(|P_cto−P_hr|*R_rh)` if P_cto>P_hr else 0.
- Outlet enthalpy: `H_rho = (H_rh − K_rhh*H_cx)/(1−K_rhh)` (avg-state relation).
- He side: `O_rhg = K_rhgm/[0.03+0.97(K_pcg/G_cc)^0.6]`; T_rhgo, T_rhg effectiveness relations; `Q_rhg = O_rhg(T_rhg−T_rhm)`.
- Steam side: `T_rh = f(H_rh,R_rh)` (App. E); `Q_rh = K_rhmf(T_rhm−T_rh)/[0.035+0.965/(K_rhf/F_rh)^0.75]`.
- `Ḣ_rh = [F_rh(H_cx−H_rho) + Q_rh]/[K_rhv(R_rh − (∂P_rh/∂H_rh)_R)]`-type; `Ṫ_rhm = (Q_rhg−Q_rh)/K_rhc`.

### 3.5 Main steam header + HP turbine + cold reheat header (Table 3-5, Figs 3-5..3-8; App. B)
8 states: R_sx, H_sx, P_hs, P_gv1, P_gv2, P_hpi, R_hx, H_hx.
- SX node (SG discharge): continuity+energy → R_sx,H_sx → P_sx = f(R_sx,H_sx) (needed for SG hydraulics). Flow SG→HS: F_hs = K_hs*sqrt(P_sx²−P_hs²)-type, one-way (0 if P_sx≤P_hs).
- HS header: `Ṗ_hs = [(3F_sgo…)−F_gv]…/K_hsv` (continuity at const-H w/ ∂P/∂R).
- **Governor valves:** 8 valves, 2 lumped groups: wide-open (count Y_gv1) & partially-open (count Y_gv2, area A_gv2 each). Valve management program (Fig 3-8 flow chart) maps total demand A_gv∈[0,1] → (Y_gv1, Y_gv2, A_gv2); full-arc = all 8 partially open. Electrical analog Fig 4-2. Flows: valve flow f(P_hs→P_gv1/P_gv2), nozzle flow f(P_gv1/P_gv2→P_hpi); choked (sonic) vs subsonic branches per App. B: wide-open valves' nozzles choked below ~60 % rated flow; partially-open valves choke at the valve for small openings.
- `F_gv = Y_gv1*F_gv1 + Y_gv2*F_gv2`; impulse-stage: `F_hp1 = Φ(P_gv1,P_hpi,H_hs)`, `F_hp2 = Φ(P_gv2,P_hpi,H_hs)`; `Ṗ_gv1, Ṗ_gv2, Ṗ_hpi` from continuity.
- Entropy after mixing = flow-weighted avg of nozzle-set entropies (mixing irreversibility neglected).
- Reaction stages: flow `F_hpo = K_hpo*sqrt(P_hpi^1.8 − P_hx^1.8)/…` (Stodola-like, exponent ~1.8–2); stage efficiency E_hp = Φ(H_hpd, N_gn) (App. B); `J_hp = 1.05506e-03*F_hpo*(H_hs−H_hpo)`-ish HP power; H_hpda: <1 % of exhaust to deaerator (F_hpda = K_hpda*P_hx…).
- CR header: R_hx,H_hx states → P_hx; flow to circulators F_cr = K_cr*sqrt(P_hx²−P_cr²) one-way.

### 3.6 Hot reheat header + IP/LP ("reheat") turbines (Table 3-6, Fig 3-9)
4 states: R_hr, H_hr, P_ip, P_lp. IP + dual LP lumped as "reheat turbine (RT)".
- HR header: `Ṙ_hr = (3F_rh − F_ip)/K_hrv`; `Ḣ_hr` energy eqn; P_hr,T_hr = f(R_hr,H_hr).
- IP: `F_ip = K_ip*sqrt(P_hr²−P_ip²)`; extraction to DA & PT: F_da, F_pt; `Ṗ_ip = (F_ip−F_da−F_pt−F_lp)/K_ipv`; efficiency E_ip = Φ(N_gn,H_ipd).
- LP: `F_lp = K_lp*sqrt(P_ip²−P_lp²)`; heater extraction F_ht (3 extractions lumped at highest-pressure point; extraction enthalpy = flow-weighted avg via table lookup vs extraction pressure, App. E); exhaust `F_lpo = K_lpo*sqrt(P_lp^1.904 − P_cd^1.904)`; `Ṗ_lp = (F_lp−F_ht−F_lpo)/K_lpv`.
- RT power J_rt = 1.05506e-03*[F_ip(H_hr−H_ip) + F_lp(H_ip−H_lp) + F_lpo(H_lp−H_lpo)]; **J_gn = E_gn*(J_hp + J_rt)** (electrical power output, per set).

### 3.7 Condenser + FW heating (Table 3-7, Fig 3-10)
2 states: T_hts, H_da.
- Condenser: constant pressure/enthalpy (H_cd const; P_cd = f(H_cd)); structured so H_cd could be revived as a state.
- Ideal shell-water-level controllers assumed (net in=out instantaneously; free-integrator level states eliminated).
- Condensate pump: head-flow curve at rated speed (App. C): L_cp = Φ(W_ht/R_cd); H_hti = H_cd + L_cp/(778 K_cpe).
- Lumped LP heater (gland + drain cooler + 3 LP heaters): state T_hts (shell sat. temp); T_ht=0.993*T_hts (tube-water exit temp); P_hts,H_ht,H_hts = f(T) (App. E); extraction flow F_ht = K_ht*sqrt(P_lp²−P_hts²) one-way; `Ṫ_hts = [F_ht(H_lp−H_hts) − W_ht(H_ht−H_hti)]/K_hte`.
- Deaerator: state H_da; P_da=f(H_da); F_da = K_da*sqrt(P_ip²−P_da²) one-way; W_ht = W_fp − F_da − F_hpda; `Ḣ_da = [W_ht(H_ht−H_da) − F_da(H_ip−H_da)?? + F_hpda(H_hpo−H_da)]/[K_dav(R_da−∂P_da/∂H_da)]` (sign of F_da term: it *adds* energy F_da(H_ip−H_da); transcribe exactly from App. J). Transport delay LP-heater→DA neglected (DA is dominant low-pass).

### 3.8 FW pumping + header (Table 3-8, Fig 3-11; App. B, C, D)
3 states: N_fp, W_fp, H_sg1.
- Feed pump: suction P_fps = P_da + K_dal*R_da/144 (static head, NPSH); head & efficiency maps L_fp,E_fp = Φ(W_fp,R_da,N_fp) (homologous curves, App. C); P_fp = P_fps + L_fp*R_da/144-ish; H_fp = H_da + L_fp/(778E_fp); torque X_fp = L_fp*W_fp/(E_fp*N_fp).
- FP turbine: F_pt = K_pt*A_pt*P_ip/sqrt(K_pt1+(K_pt2+K_pt3)A_pt²)-form (App. J!); expansion to P_cd; efficiency Φ(H_ptd,N_fp); torque X_pt = 778F_pt(H_ip−H_pto)/N_fp.
- Speed: `Ṅ_fp = (X_pt − X_fp − Φ(N_fp))/K_fpj` (friction windage Φ).
- FW header: **W_fp is a state from flow inertia (momentum):** `Ẇ_fp = Φ(P_fp, P_sg3, L_sg13, L̇_sg13, R_sg2, R_da, A_sgv)` — incompressible acceleration between DA and the SG saturated-water boundary (App. D, J). Thermal transient: 1st-order lag `Ḣ_sg1 = (H_fp−H_sg1)/τ`, τ ≈ ¼ of pure transport delay, ∝ 1/W_fp: `Ḣ_sg1 = (H_fp−H_sg1)*Φ(R_da,L_sg13,R_sg2)`-form.

### 3.9 Numerical methods (Table 3-9; App. G)
- Steady state & linearization: modified Newton-Raphson + steepest descent.
- Eigenvalues: QR. Controllability/observability: Gram-Schmidt rank test. Transfer functions: Rosenbrock.
- **Integration: Fowler-Warten** (stiff; eigenvalue spread ~3000:1). → In MATLAB use `ode15s`/`ode23tb`.

## 4. Results (Ch. 4) — replication targets

### 4.1 Steady state (Table 4-1, thesis p. 81) — all 40 states + inputs at 5 loads
(Transcribed from scan; digits marked ? to verify vs App. J listing / IEEE paper.)

| State | 100 % | 87.5 % | 75 % | 67.5 % | 50 % |
|---|---|---|---|---|---|
| x1 C_re1 | 8.010e0 | 7.087e0 | 6.163e0 | 5.560e0 | 4.241e0 |
| x2 C_re2 | 3.845e2 | 3.402e2 | 2.958e2 | 2.687e2 | 2.036e2 |
| x3 T_ref1 °F | 1413 | 1341 | 1270 | 1226 | 1116 |
| x4 T_ref2 °F | 1710 | 1638 | 1570 | 1527 | 1421 |
| x5 T_rem1 °F | 1080 | 1045 | 1013 | 992.3 | 939.5 |
| x6 T_rem2 °F | 1429 | 1390 | 1354 | 1331 | 1272 |
| x7 P_cr psia | 937.3 | 821.1 | 704.2 | 633.9 | 469.8 |
| x8 P_cti psia | 906.9 | 751.1 | 616.5 | 544.6 | 394.8 |
| x9 R_cx lbm/ft³ | 1.104 | 0.9590 | 0.8212 | 0.7387 | 0.5471 |
| x10 H_cx BTU/lbm | 1308 | 1312 | 1313 | 1313 | 1312 |
| x11 N_ct rad/s | 707.8 | 634.1 | 553.7 | 504.8 | 387.5 |
| x12 T_cci °F | 590.2 | 576.7 | 561.7 | 552.2 | 528.8 |
| x13 T_rhgi °F | 1332 | 1301 | 1275 | 1258 | 1214 |
| x14 L_sg13 ft | 175.9 | 174.0 | 173.5 | 173.4 | 173.6 |
| x15 U_sg2 BTU/lbm | 549.4 | 537.9 | 526.7 | 520.1 | 504.3 |
| x16 T_sg2m °F | 599.8 | 589.4 | 579.0? | 572.8 | 558.1 |
| x17 L_sg15 ft | 257.7 | 259.0 | 261.?e0 | 262.9 | 264.1 |
| x18 T_sg4m °F | 720.6 | 712.4 | 704.? | 699.9 | 689.5 |
| x19 R_sg5 lbm/ft³ | 9.306 | 8.766 | 8.33? | 8.122 | 7.734 |
| x20 U_sg6 BTU/lbm | 1173 | 1176 | 1180 | 1182 | 1185 |
| x21 T_sg6m °F | 864.9 | 862.3 | 859.7 | 857.8 | 852.6 |
| x22 H_rh BTU/lbm | 1427 | 1430 | 1431 | 1432 | 1433 |
| x23 T_rhm °F | 1014 | 1006 | 996.9 | 991.2 | 975.9 |
| x24 R_sx lbm/ft³ | 3.572 | 3.514 | 3.463 | 3.436 | 3.383 |
| x25 H_sx BTU/lbm | 1426 | 1426 | 1426 | 1426 | 1426 |
| x26 P_hs psia | 2415 | 2415 | 2415 | 2415 | 2415 |
| x27 P_gv1 psia | 2309 | 2292 | 2286 | 2286 | 2286 |
| x28 P_gv2 psia | 1777 | 2053 | 2018 | 1294 | 1425 |
| x29 P_hpi psia | 1748 | 1515 | 1285 | 1148 | 832.2 |
| x30 R_hx lbm/ft³ | 1.539 | 1.350 | 1.167 | 1.056 | 0.7903 |
| x31 H_hx BTU/lbm | 1335 | 1334 | 1330 | 1327 | 1321 |
| x32 R_hr lbm/ft³ | 0.6489 | 0.5662 | 0.4840 | 0.4348 | 0.3207 |
| x33 H_hr BTU/lbm | 1519 | 1521 | 1523 | 1524 | 1527 |
| x34 P_ip psia | 170.1 | 149.5 | 128.6 | 115.9 | 85.97 |
| x35 P_lp psia | 81.67 | 72.04 | 62.17 | 56.18 | 41.86 |
| x36 T_hts °F | 305.2 | 296.5 | 286.7 | 280.1 | 262.1 |
| x37 H_da BTU/lbm | 334.8 | 324.4 | 312.8 | 305.1 | 283.3 |
| x38 N_fp rad/s | 520.6 | 495.5 | 473.4 | 461.8 | 440.2 |
| x39 W_fp lbm/s | 1109 | 970.7 | 832.1 | 748.8 | 554.7 |
| x40 H_sg1 BTU/lbm | 346.7 | 335.7 | 323.7 | 315.8 | 294.8 |
| u1 A_gv pu | 0.8955 | 0.7065 | 0.5864 | 0.5373 | 0.3730 |
| u2 L_re pu | 0.4002 | 0.4203 | 0.4403 | 0.4530 | 0.4850 |
| u3 A_cv pu | 1.016? | 0.5664 | 0.4266 | 0.3829 | 0.3392 |
| u4 A_cb pu | 0.07989 | 0.2943 | 0.4662 | 0.5433 | 0.6314 |
| u5 A_pt pu | 0.5028 | 0.4731 | 0.4724 | 0.4865 | 0.5872 |
| u6 A_sgv pu | 0.900 | 0.900 | 0.900 | 0.900 | 0.900 |

Note: flows (W_fp, F_*) and powers are **per BOP set** (2 sets); He flow G_cc is **per loop** (6 loops); "3" factors in equations = 3 SGs per BOP set.

### 4.2 Model vs heat balance (Table 4-2, p. 82) — validation targets (model | heat balance)
100 % load: He flow 517.4|517.7 lbm/s(per loop); He T comp-inlet 590.2|590.0 °F; He T reactor outlet 1333|1340 °F; **electrical power 588.5|580.0 MW(per set)**; norm. flux 0.9853|0.9800; FW flow 1109|1116 lbm/s; feed pump P 3195|3197 psia; main steam 2415|2415 psia, 950|950 °F; P_hpi 1748|1750 psia; HP exhaust 955.3|958.0 psia, 1335|1335 BTU/lbm; P_cr 937.3|940.0; P_cti 906.9|902.0; P_cto 650.9|651.0 psia; H_cx 1308|1306; CT flow 355.9|352.7 lbm/s; CB bypass flow 12.63|15.90 lbm/s; hot reheat 550.0|550.0 psia, 1000|1000 °F; IP flow 1106|1089 lbm/s; P_ip 170.1|170.0 psia; H_ip 1376|1376; P_lp ext 81.67|81.60 psia; H_lp 1216|1216; LP exhaust H 1032|1035; P_cd 1.125|1.125 psia; F_ht 183.9|184.5 lbm/s; T_ht 303.1|303.0 °F; P_hts 75.32|75.00 psia; T_da 362.7|363.0 °F; F_da 58.52|58.50 lbm/s; F_pt 44.84|45.00 lbm/s; H_pto 1079|1076.
75 %: elec 441.2|435.0 MW; He flow 410.8|408.4; flux 0.7581|0.7607; FW 832.1|836.8; steam 2415 psia/950 °F (const); P_hpi 1285|1290; hot reheat 412.8|414.0 psia/1000 °F; etc.
50 %: elec 291.3|290.0 MW; He flow 292.0|291.4; flux 0.5216|0.5200; FW 554.7|556.4; P_hpi 832.2|840.0; hot reheat 275.3|276.0 psia/1000 °F; etc.
(Plant runs **constant throttle pressure 2415 psia & 950 °F main steam, 1000 °F hot reheat** across 50–100 % load.)

### 4.3 Eigenvalues (Tables 4-3..4-7, pp. 83–87)
- 100 %: all 40 in LHP; smallest |Re| = 5.71171e-3 s⁻¹ (slowest mode), largest −16.6167? / −12.33 s⁻¹… (largest magnitude ≈ −16.6 s⁻¹); several complex pairs; spread ≈ 3000:1 → **stiff**.
- 87.5 %: stable; smallest −2.77267e-3; largest ≈ −12.48 ± 0.658j / −11.53.
- 75 %: stable; smallest −1.50080e-4 (nearly marginal!); largest ≈ −12.79.
- **67.5 %: UNSTABLE, one real eigenvalue +9.47577e-4**; largest ≈ −15.28.
- **50 %: UNSTABLE, +3.32617e-3**; largest ≈ −21.87.
- Instability associated with state H_sx (SG discharge enthalpy); driven by two-phase boiling heat transfer/pressure-drop feedback in the once-through SG interacting with rest of plant (§4.2.1). Largest eigenvalue tied to W_fp (momentum eq.), 2nd largest to R_hx.
- Fig 4-1: smallest eigenvalue crosses zero near ~70 % load; largest |eig| vs load is U-shaped (−16.6 @100 %, ≈−11.5 @87.5, −12.8 @75, −15.3 @67.5, −21.9 @50).
- Controllability: 40th-order linear models have 1 uncontrollable state (P_gv1, wide-open valve pressure — its "input" A_gv1 is physically constant); eliminating P_gv1 algebraically → **39th-order models completely controllable & observable**; removed eigenvalue ≈ −4.5.

### 4.4 Transfer functions (Tables 4-8..4-18, pp. 88–98)
Bode data (magnitude, dB, phase) at 24 frequencies 1e-5..1e5 rad/s, 100 % load, 39th-order model, for outputs {N_fp, W_fp, P_hs, P_hpi, P_cr, P_cto, N_ct, C_re, T_hs, T_hr, J_gn} vs inputs {A_gv, L_re, A_cv, A_cb, A_pt, A_sgv}. (Line-printer tables; use as optional validation of our linearization.)

### 4.5 Transient response tests (§4.5, Figs 4-4..4-35, pp. 102–133) — **the test cases**
All at 100 % load, open loop, nonlinear model. 12 plotted variables: N_fp, W_fp, P_hs, P_hpi, P_cr, P_cto, G_cc, N_ct, C_re, T_hs, T_hr, J_gn.
- **Case A (Figs 4-4..4-15):** −5 % step in A_gv (RUN 1) and +5 % step in L_re (RUN 2), applied at t=40 s, simulated to 800 s, printout every 20 s.
- **Case B (Figs 4-16..4-19):** −5 % A_gv, step at t=10 s, 200 s window, 5 s intervals (expanded view).
- **Case C (Figs 4-20..4-23):** +5 % L_re, t=10 s, 200 s window.
- **Case D (Figs 4-24..4-27):** −5 % A_cv, t=10 s, 200 s.
- **Case E (Figs 4-28..4-31):** −5 % A_cb, t=10 s, 200 s.
- **Case F (Figs 4-32..4-35):** −5 % A_pt, t=10 s, 200 s.
Physical behavior notes (§4.5.1): −5 % A_gv → P_hs rises (fast hydraulics), P_hpi abruptly drops then partially recovers; T_hs & T_hr rise (longer superheater residence); J_gn initially drops, then **exceeds** original value within minutes (higher steam temps → better efficiency); N_fp small dip → settles slightly lower (520.60→~520.33 rad/s); W_fp drops (1109.4→~1088 lbm/s); flux barely changes; G_cc & N_ct increase (higher P_cr/P_cto ratio). +5 % L_re → flux abruptly drops (prompt rod reactivity) then partially recovers (fuel temp feedback); T_hs, T_hr drop; J_gn decreases; N_fp →~509.7 rad/s; W_fp ends slightly higher (~1112 lbm/s); P_cto shows low-frequency oscillation; N_ct decreases. A_cv/A_cb/A_pt steps: reactor power & electrical power essentially unaffected.
- Figure printouts include numeric columns (time vs value) — usable as quantitative targets; re-read specific PDF pages (fig N on thesis page 98+N... Fig 4-4→p.102→PDF 117) when writing tests.

### 4.6 Transient endpoints (from figure printouts) — quantitative test targets
Initial steady state (100 % load) → final value. Case A observed at t=800 s (step at 40 s); Cases B–F: "STEADY STATE" row printed under each 200-s figure (final equilibrium, not t=200 s).

| Variable | t=0 | A/RUN1 (−5 % A_gv, 800 s) | A/RUN2 (+5 % L_re, 800 s) | B ss (−5 % A_gv) | C ss (+5 % L_re) | D ss (−5 % A_cv) | E ss (−5 % A_cb) | F ss (−5 % A_pt) |
|---|---|---|---|---|---|---|---|---|
| N_fp rad/s | 520.60 | 520.33 | 509.65 | 520.32 | 509.66 | 520.53 | 520.62 | 515.39 |
| W_fp lbm/s | 1109.4 | 1088.0 | 1112.2 | 1087.7 | 1112.3 | 1108.7 | 1108.3 | 1060.2 |
| P_hs psia | 2415.0 | 2457.5 | ~2285–2295 | 2457.8 | 2285.2 | 2415.4 | 2416.7 | 2417.9 |
| P_hpi psia | 1748.3 | 1720.6 | 1722.0 | 1720.2 | 1722.1 | 1749.2 | 1748.0 | 1690.4 |
| P_cr psia | 937.26 | 932.04 | 890.35 | 932.11 | 890.36 | 940.00 | 938.47 | 934.53 |
| P_cto psia | 650.84 | 640.96 | 641.54 | 640.80 | 641.57 | 650.52 | 650.64 | 629.59 |
| G_cc lbm/s | 517.39 | 524.91 | 498.84 | 525.17 | 498.82 | 517.50 | 518.83 | 543.39 |
| N_ct rad/s | 707.83 | 719.89 | 671.89 | 720.30 | 671.87 | 707.96 | 709.90 | 748.34 |
| C_re pu | 0.98515 | 0.98356 | 0.91124 | 0.98356 | 0.91124 | 0.98535 | 0.98583 | 0.98325 |
| T_hs °F | 950.01 | 995.29 | 783.17 | 996.53 | 783.08 | 951.00 | 953.56 | 1076.7 |
| T_hr °F | 1000.0 | 1020.2 | 900.27 | 1020.8 | 900.20 | 1000.4 | 1001.3 | 1058.4 |
| J_gn MW | 588.47 | 594.87 | 497.44 | 595.09 | 495.09 | 588.44 | 589.43 | 605.54 |

Shape notes: P_hpi RUN1 dips to ~1710 (min around t≈120 s? — undershoot then recovery); P_hs RUN1 rises monotone-ish with slight S; flux RUN2 prompt-drops to ~0.79 then recovers to 0.911; G_cc/N_ct RUN1 dip briefly then rise; Case F drives T_hs to 1076.7 °F (feedwater starvation → superheat rises strongly).

## 5. Conclusions (Ch. 5)
- Model achieves purpose: steady state matches heat balance 50–100 % load; "stability deteriorates monotonically with decreasing load; the (open-loop) plant tends to be unstable **below 75 % load**"; instability from coupled thermal-hydraulics of once-through SG + interconnections.
- Recommended future work: (1) adapt model for plant start-up; (2) sensitivity analyses of heat-transfer/fluid/thermo relations; (3) evaluate lumping inaccuracies. Controller design: linear multivariable techniques on the 39th-order controllable/observable models.

## 6. Appendices — detailed derivations

### App. A — Neutron kinetics & core thermal (pp. 137–146)
- Point kinetics, prompt-jump: n = [Σλᵢcᵢ]·ℓ/(β_t − ρ_t) (A-3); 6 delayed groups lumped to 2 by Skinner & Cohen closed form.
- 6-group data (Table A-1): βᵢ = [2.220e-4, 1.130e-3, 9.910e-4, 1.710e-3, 4.600e-4, 1.870e-4]; λᵢ = [1.252e-2, 3.193e-2, 1.228e-1, 3.122e-1, 1.132, 2.750] 1/s; β_t = 4.700e-3; **ℓ = 3.45e-2 s** (thermal HTGR — long lifetime).
- Lumping: aᵢ=βᵢ/β_t; α₁=Σaᵢλᵢ=0.3680; α₋₁=Σaᵢ/λᵢ=14.29; α₂=Σaᵢλᵢ²=0.9918; α₋₂=Σaᵢ/λᵢ²=542.4. X=½(α₁α₋₂−α₀α₋₁)/(α₀α₋₂−α₋₁²)=0.2740; Y=(α₁α₋₁−α₀²)/(α₀α₋₂−α₋₁²)=0.012594. Λ₁,₂ = X ± √(X²−Y); β₁,₂ = (β_t/2)[α₀ ∓ (α₁−α₀X)/√(X²−Y)].
- **2-group params: Λ₁ = 5.237e-1 1/s, Λ₂ = 2.403e-2 1/s (scan shows e-03 → verified arithmetically = 2.40e-2), β₁ = 1.465e-3, β₂ = 3.235e-3.**
- dC₁/dt = β₁n/ℓ − Λ₁C₁; dC₂/dt = β₂n/ℓ − Λ₂C₂. Consistency check vs Table 4-1 @100 %: n≈98.53 (percent-normalized!), C₁ = β₁n/(ℓΛ₁) = 7.99 ✓ (x1=8.010), C₂ = 384.5 ✓ (x2=384.5). **So n = C_re is in percent (0–100), C_re output normalized to 1.0 by /100 somewhere — confirm in listing.**
- Reactivity: ρ_t = ρ_c(L_re) [table lookup of Fig A-1: normalized reactivity 1→0 vs rod position 0→1, S-curve] + ρ_f + ρ_m; operating-range fits: **ρ_f = 3.019e-9·T_f² − 3.037e-5·T_f + 7.912e-3** (T_f in °F, negative-slope); **ρ_m = 1.019e-5·T_m − 1.037e-2** (positive-slope). T_f, T_m = average of the two axial zones. Rod worth scaling for ρ_c: in listing.
- Fig A-1 rod curve approx points: (0,1.0),(0.2,~0.92),(0.4,~0.72),(0.5,~0.55?),(0.6,~0.37),(0.8,~0.08),(1.0,0.0) — transcribe exact table from CSMP listing (AFGEN).
- Core thermal: power split zone1:zone2 = **55:45** fixed; heat path fuel→moderator→helium (radial); per-zone fuel & moderator energy balances (Table 3-1).

### App. B — Steam turbines (pp. 147–162)
- **Impulse (Rateau) stage nozzle flow** (ideal gas isentropic): F = C_d·A₂·√[k(2/(k+1))^((k+1)/(k−1))·p₀ρ₀]·Φ(p₀,p₂,k) (B-11); Φ = √[(2/(k−1))((k+1)/2)^((k+1)/(k−1))]·ξ^(1/k)·√(1−ξ^((k−1)/k)) for ξ=p₂/p₀ > critical; Φ = 1 (choked) for ξ ≤ (2/(k+1))^(k/(k−1)). **k = 1.3 for HP nozzles, k = 1.29 for CT nozzles** (critical ratio ≈ 0.5457 / 0.5479).
- **Reaction stages** (Stodola-type, from polytropic p/ρ^λ = const, λ = k/[k−η(k−1)]): **F = F*·√(p₁^μ − p₂^μ)/√(p₁*^μ − p₂*^μ)**, with **μ = [k(2−η)+η]/k** (B-28). For adiabatic pipe/valve (η=0): μ=2 → F ∝ √(p₁²−p₂²) (B-29), equivalent to orifice eq. F = C_d·A·√(2(p₁−p₂)ρ̄), ρ̄ ∝ (p₁+p₂)/2.
- **Stage efficiency:** η = a₀ − a₁(1 − N/√Γ)² (B-31); N = shaft-speed ratio (actual/design), Γ = isentropic-enthalpy-drop ratio (actual/design). Coefficients (a₀, a₁): **HP (0.86, 2.462); IP (0.9, 2.0); LP (0.88, 2.0); FP turbine (0.806, 3.91); He circulator turbine (0.85, 2.2)**. (For HP/IP/LP, N = 1 always — synchronous.)
- **Governor valve:** F ∝ ψ(P₂/P₁, ℓ)·κ(h₁)·P₁; ψ from table lookup of Fig B-2 (normalized flow vs normalized ΔP/P: rises steeply, ~0.5 @ ΔP/P=0.02, ~0.8 @ 0.05, ~0.93 @ 0.08, saturates ~0.97 by 0.12); **κ(h) = 1 + 8.2e-4·(1426.4 − h)** (inlet-enthalpy correction; 1426.4 = rated throttle h).
- Fig B-1: impulse-stage pressure ∝ flow (linear) — model matches heat-balance points.

### App. C — Pumps & compressors (pp. 163–168)
- **Centrifugal pump (booster+main FW pump combined; also condensate pump):**
  H = a₁(N/N₀)² + a₂(N/N₀)(Q/Q₀) + a₃(Q/Q₀)² [head]; η = a₀ − a₄(1 − (Q/Q₀)/(N/N₀))².
  **FW pump: a₀=0.85, a₁=8598., a₂=2615., a₃=−3336., a₄=0.5227** (H in ft? verify units in listing; Q volumetric).
  **Condensate pump (const speed): a₀=0.82, a₁=905.7, a₂=29.47, a₃=−184., a₄=0.**
- **He compressor (single-stage axial):** Δp/p = α₁ν² + α₂νγ + α₃γ², ν = (N/N₀)/√(T/T₀), γ = (G/G₀)·√(T/T₀) (since p≈p₀). Combined with loop friction Δp = K_f·G²/ρ (C-6) → closed form (C-7): **G/G₀ = (N/N₀)·[0.31315 + √(0.980603 + 0.015168·κ)]/κ, κ = 0.49 + K_f·(T/T₀)/(p·ρ)**. (α values folded in; K_f in listing.) **η_cc = 0.81 − 1.25·(1 − (G/G₀)(T/T₀)/(N/N₀))²** (C-8).
- **Shaft dynamics** (CT-CC and PT-FP): dN/dt = [X₁ − X₂ − f(N)]/I (C-9); X₁ = turbine torque = Δh·F·J/(η?·N) [scan ambiguous: for turbine, torque = η·Δh_s·F·J/N; VERIFY vs listing]; X₂ = H·W/(η·N) pump, = Δp·G/(ρ·η·N) compressor; **f(N) = 150(N/N₀)^1.7 pump-shaft, 200(N/N₀)^1.7 compressor-shaft** (friction-windage); Δh gain: H/(ηJ) pump, Δp/(ρηJ) compressor. J = 778 ft·lbf/BTU.

### App. D — Fluid-flow fundamentals (pp. 169–178)
- Lumped 2-state node (fixed volume): **ρ̇̄ = (F₁−F₂)/V** (D-13); **ḣ̄ = [F₁h₁ − F₂h₂ + Q̇ − (F₁−F₂)(h̄ − (∂p/∂ρ)_h)] / [V(ρ̄ − (∂p/∂h)_ρ)]** (D-14). Units: apply 144/778 conversions — e.g. at throttle state relation p = 9.656 + (1.25566h − 1065.75)ρ: (∂p/∂h)_ρ = (144/778)(1.25566ρ) [lbm/ft³], (∂p/∂ρ)_h = (144/778)(1.25566h − 1065.75) [BTU/lbm]. Used for (R,H) node pairs: (R_cx,H_cx), (R_sx,H_sx), (R_hx,H_hx), (R_hr,H_hr).
- Isenthalpic/isothermal/isentropic 1-state node: **ṗ̄ = (F₁−F₂)(∂p/∂ρ)_ξ/V** (D-15) — used for P_hs, P_cr, P_cti, P_gv1, P_gv2, P_hpi, P_ip, P_lp (hydraulic transients ≫ faster than thermal). Error analysis: pressure derivative slowed by factor 0.77–0.89 vs 2-state — acceptable.
- Momentum (incompressible pipe, uniform A): **(1/A)·d(Fℓ)/dt = p₁ − p₂ − f·|F|·F/ρ + gρ̄(z₁−z₂)** (D-22); d(Fℓ)/dt = ℓḞ + Fℓ̇ (feedwater line: ℓ varies with economizer boundary L_sg13). Flow resistances for sonic/compressible-subsonic from App. B steady relations.
- Modeling philosophy: nonlinear active R-L-C network analogy; C = volumes (capacitance nodes), L = flow inertance (only feedwater line retains it), R = steady-state pressure-drop laws between nodes.

### App. E — Thermodynamic state relations & empirical functions (pp. 179–185) — PROPERTY PACKAGE
Water/steam fits (p psia, T °F, h & u BTU/lbm, ρ lbm/ft³, s BTU/lbm·°R):
1. **Sat. water, condenser (CD):** p = 5.26e-4·h² − 4.489e-2·h + 1.573; ρ = −6.7567e-5·h² − 3.624e-3·h + 62.554.
2. **Sat. water, LP-heater shell (HT):** p = 3.888e-3·T² − 1.3877·T + 136.66.
3. **Subcooled water, LP-heater tube:** h = 1.0186·T − 35.737.
4. **Sat. water, deaerator (DA):** p = 6.6822e-3·h² − 2.6448·h + 294.07; ρ = 2.463e-5·h² + 1.814e-2·h − 63.98 [CHECK sign: ρ~44 @ h=335 → 2.463e-5·h²+1.814e-2·h−63.98 gives 2.76+6.08−63.98<0 — likely ρ = −2.463e-5h² + 1.814e-2h + 63.98? verify vs listing]; T = −2.29387e-4·h² + 1.0958·h + 21.52.
5. **Compressed water, SG economizer:** h = u + 11.7; T = 91.9 − 7.155e-4·p + 8.4175e-1·h; ρ = 72.237 + 3.296e-4·p − 4.748e-2·h.
6. **Sat. water, SG (boundary 3):** ρ = 4.784e-7·h³ − 1.2053e-3·h² + 9.212e-1·h − 181.43; T = −2.986e-1·ρ² + 1.4491e1·ρ + 526.55; p = 5.334e-2·T² − 54.365·T + 1.5014e4.
7. **Two-phase steam, SG evaporator:** u = h − 35.
8. **Sat. steam, SG (boundary 5):** T = −9.921e-1·ρ² + 2.5422e1·ρ + 531.66; h = 2.6003e-1·ρ² − 2.28e1·ρ + 1.2525e3; p = −1.2017e-4·h³ + 3.4883e-1·h² − 3.4162e2·h + 1.1606e5.
9. **Superheated steam, SG:** h = u + 99.6; T = 2.1192e3 + 2.3115e-1·p − 1.01325e-5·p² − 8.3795e-5·p·h − 3.62587·h + 1.8637e-3·h²; also T = −1.98036e3 + 2.073·h + (194. − 1.2462e-1·h)·ρ − 265.94/ρ; ρ = (p − 9.6564)/(1.25566·h − 1.06575e3).
10. **Superheated steam, HP inlet:** p = 9.6564 + (1.25566·h − 1.0657e3)·ρ; T as #9 second form; s = −5.14123 − 1.05977e-1·ln p + 1.0284·ln h + 1.083e-9·p².
11. **Superheated steam, HP exhaust / CT inlet:** h = 18.372 + 7.9466e2·s − 8.333e3/p + 1.519e-1·p·s − 1.221e-4·p²; p = 4.33 + (1.2212·h − 1013)·ρ; s = −6.396 − 1.0787e-1·ln p + 1.2027·ln h + 1.067e-8·p².
12. **Superheated steam, CT exhaust / RH:** h = −291.35 + 975.61·s − 8.37e2/p + 1.10363e-1·p·s; p = 2.12 + (1.2245·h − 1.0144e3)·ρ; T = −1.9868e3 + 1.9461·h + (1.6016e2 − 7.4e-2·h)·ρ.
13. **Superheated steam, IP inlet:** p = 0.68 + (1.1844·h − 952.28)·ρ; T = −1.9868e3 + 1.9461·h + (160.17 − 7.4e-2·h)·ρ; s = −5.3104 + 1.05409·ln h − 1.08697e-1·ln p.
14. **Superheated steam, IP exhaust / LP inlet:** h = 307.5665·exp(0.65658·s)·p^0.06855; s = −5.8131 + 1.12328·ln h − 1.09388e-1·ln p.
15. **Two-phase steam, LP exhaust:** h = 371.1376·exp(0.55978·s)·(p/1.125)^0.0557.
**Helium:** ideal gas, isobaric loop: ρ = 144·p₀/(R·(T+460)), **p₀ = 694.57 psia, R = 386.25 ft·lbf/(lbm·°R)**.
Empirical: LP-heater drain enthalpy h = 1.6e-2·T + 83.73 (T = shell sat. temp) [suspicious slope — verify]; LP extraction enthalpy lookup: p = [19.9 41.7 62.1 81.6 86.1] psia → h = [1240.9 1231.1 1221.9 1215.8 1215.5], corrected ×[(T_hr+460)/1460]^(1/3).

### App. F–I (skim/skip)
- **F** Generator equations (not simulated; J_gn = E_gn·(J_hp+J_rt)).
- **G** Numerical methods (Newton-Raphson + steepest descent steady state; QR eigenvalues; Gram-Schmidt controllability; Rosenbrock transfer functions; **Fowler-Warten stiff integrator** for CSMP runs).
- **H** Eigenvalue↔state association tables (used to trace instability to H_sx).
- **I** Controller design methods survey (modal, optimal, frequency-domain) — future work, not needed for replication.

### App. J — Program listings (CSMP-III §J.1 p.216; FORTRAN §J.2 p.227) — ALL K_… PARAMETER VALUES + AFGEN tables. TO TRANSCRIBE.

## 7. Open questions / discrepancies log (resolutions in model.md §5.5)
- §3.1.3 text lists economizer length as "L_sg12" once; state list & Table 4-1 use **L_sg13** (station 1→3). Use L_sg13. [RESOLVED]
- Output list items 3-4 in scan both read "Main (throttle) steam temperature" — item 3 is P_hs (pressure), item 4 T_hs (temperature). [RESOLVED]
- u3 A_cv = 1.016 pu at 100 % (slightly >1) — CONFIRMED: listing KCVA=1.016495.
- Uncertain digits in Table 4-1 at 75 % column (x16-x21) — absorbed by equilibrium trim; flagged in next_steps.md.
- Factor "3" vs "6": CONFIRMED from listing — steam-side flows per BOP set (×2 sets), He per loop (×6); GRE = 6·GCC; WSG1 = WFP/3; 3·(FCV+FCB), 3·FRH, 3·FSGO.
- KRELT: listings use 3.45e-4 (not Table A-1's 3.45e-2); reproduces Table 4-1 CRE1/CRE2 exactly. [RESOLVED]
- Λ₂ = 2.403e-2 (scan of App. A shows e-03; arithmetic + listing agree on e-02). [RESOLVED]
- App. E fit 12 constant is 8370/p (scan shows 8.37e2); verified against HCX steady state. [RESOLVED]
- Compressor closed-form constant is 0.031315 (=α₂/2), not 0.31315; C-7's "0.980603" is 0.031315². [RESOLVED]
- Reheater film term direction: (K_rhf/F_rh)^0.75 — decisive for the load-stability trend. [RESOLVED]
