// Advance one short simulation interval. Never use an expiry timer for survival.
params ["_r","_dt","_now"];
private _m = _r select 13;
(_m get "inj") params ["_ext","_hidden","_obstruction","_chest","_head","_cold"];
private _volume = _m get "volume";
private _o = _m get "oxygen";
private _t = _m get "temp";
private _pain = _m get "pain";
private _reserve = _m get "reserve";
private _arrest = _r select 8;
private _tour = _m get "tour";
private _prolonged = _tour findIf {_x >= 0 && {_now-_x > 100}} >= 0;
private _external = 0;
private _bleeds = [];
{
    private _flow = _x * ((_m get "dressing") select _forEachIndex) * ([1,0] select ((_tour select _forEachIndex) >= 0));
    _external = _external + _flow;
    _bleeds pushBack _flow;
} forEach (_m get "limbs");
_m set ["bleeds",_bleeds];
private _loss = (_external*0.36 + _hidden*0.23) * (1 + (0 max (35-_t))*0.16);
// During arrest, slow ongoing simulated bleeding so there is still volume
// to work with during an extended rescue. Do not repair the injury.
if (_arrest) then {_loss = _loss * 0.25};
private _effects = [_r,_dt] call LL_fnc_kinetics;
_effects params ["_input","_morphine","_midazolam","_drug","_doxapram","_burden","_pressure","_amiodarone","_norepinephrine"];
_input params ["_fluid","_blood","_plasma"];
// Each bag changes volume, dilution and retained excess differently.
private _gain = _fluid*0.8 + _blood + _plasma*0.94;
private _raw = _volume - _loss*_dt + _gain;
private _excess = 0 max ((_m get "excess") - 0.055*_dt + (0 max (_raw-106)));
_m set ["excess",_excess];
_volume = 0 max (106 min _raw);
private _dilution = 0 max ((_m get "dilution")+_fluid*0.28-_blood*0.42+_plasma*0.07-_dt*0.009);
_m set ["dilution",_dilution];
private _warm = _m get "warm";
_t = 29 max (37 min (_t+_dt*(0.016*_warm-(1-_warm)*(0.0015+_cold*0.027+_loss*0.01))));
_pain = 0 max (100 min (_pain+_dt*(0.028+0.12*([0,1] select _prolonged)-0.78*_morphine)));
private _air = _obstruction*(1-0.88*(_m get "airway"));
private _lung = _chest*(1-0.82*(_m get "seal"));
// Residual respiratory load lags behind a seal or the end of an infusion.
private _loadTarget = 1 min (_lung*0.78 + _excess*0.035);
private _lungs = _m get "lungLoad";
_lungs = _lungs + (_loadTarget-_lungs)*(1 min (_dt/38));
_m set ["lungLoad",_lungs];
private _post = 0 max ((_m get "post")-_dt/120);
_m set ["post",_post];
(_m get "debts") params ["_brain","_heart","_tissue"];
private _shock = _m get "shock";
private _gas = [0,1] select ((_m get "gas") > _now);
private _vent = [0,1] select ((_m get "vent") > _now);
private _compress = (_m get "cpr") > _now;
private _drive = 0 max (_air*46 + _lung*36 + _lungs*10 + _post*4 + _head*18 + _drug*10 + _excess*0.88 - _doxapram*9);
// Fatigue builds under sustained respiratory load and recedes under support.
private _fatigue = 0 max (1 min ((_m get "fatigue")+_dt*((_drive-14)*0.00032-_vent*0.032)));
_m set ["fatigue",_fatigue];
private _target = 99 - _fatigue*12 - _drive + _gas*16*(1-_air*0.8) + _vent*24 - (0 max (65-_volume))*0.33;
if (_arrest) then {_target = _target - ([65,16] select _compress)};
_o = 0 max (100 min (_o+_dt*((-0.78 max (1.25 min ((_target-_o)*0.065))))));
private _debt = (0 max (100-_volume)) + _dilution;
private _hypoxia = 0 max (96-_o);
private _chill = 0 max (36-_t);
private _hr = round (24 max (238 min (74+_debt*1.12+_pain*0.31+_hypoxia*0.68-_chill*6-_drug*8+_doxapram*28-(_norepinephrine*5)-_amiodarone*20)));
private _bp = round (0 max (119-_debt*1.15-_chill*4+_pressure+_pain*0.1));
private _rr = round (2 max (14-_fatigue*11+_hypoxia*0.4+_pain*0.09+_debt*0.14-_drug*7-_head*8+_doxapram*9));
// Compensation can mask deteriorating circulation until sustained debt
// weakens the response. Drug pressure alone cannot restore oxygen delivery.
private _comp = (1 min (_debt/40))*(1-_shock);
_hr = round (24 max (238 min (_hr+_comp*10-_heart*18+_post*9)));
_bp = round (0 max (_bp+_comp*8-_shock*17-_heart*8-_post*12));
_rr = round (2 max (_rr+_shock*6-_brain*7+_lungs*3));
private _stress = (0 max (88-_o))*0.049 + (0 max (87-_bp))*0.034 + _chill*0.12 + _head*0.42 + ([0,0.24] select _prolonged);
// Short stress spikes should not immediately change the rhythm. Bound the
// positive rate, keep recovery responsive, and stop accumulating VT in arrest.
_stress = _stress + _heart*0.21 + _shock*0.18 + _lungs*0.08;
private _load = _stress + _burden - 0.44;
private _rate = if (_load > 0) then {
    (0.58 / (LL_vtBuildTime max 1)) * (1 min (_load/1.6))
} else {_load*0.018};
if (_arrest) then {_rate = -0.02};
private _strain = 0 max (1 min ((_m get "strain")+_dt*_rate));
_m set ["strain",_strain];
if (!_arrest) then {
    if (_strain > 0.58) then {_m set ["rhythm","VT"]};
    if (_strain < 0.27 || {_m get "rhythm" != "VT"}) then {
        private _irritability = _strain + _heart*0.34 + _post*0.29 + _hypoxia*0.003;
        private _pattern = "SINUS";
        if (_irritability > 0.19) then {_pattern = "PVC"};
        if (_irritability > 0.39) then {
            _pattern = "AF";
            _hr = round (24 max (238 min (_hr+9+11*sin (_now*93)+7*sin (_now*163))));
            _bp = 0 max (_bp-6);
        };
        _m set ["rhythm",_pattern];
    };
    if (_m get "rhythm" == "VT") then {_hr = 182; _bp = 0 max (_bp-17); _stress = _stress+0.32};
};
if (_arrest) then {
    // Reserve continues to fall. CPR reduces the whole loss, even with multiple injuries.
    private _severity = 0.75 + 0.25*(1 min (_stress/3));
    private _drain = (LL_arrestReserve / (LL_arrestTime max 1))*_severity;
    if (_compress) then {_drain = _drain * LL_cprDrain};
    _reserve = _reserve - _dt*_drain;
} else {
    // Extreme vitals accelerate collapse but cannot bypass the reserve model.
    private _critical = _bp < 45 || {_o < 48} || {_t < 31};
    private _deficit = _stress - 0.24;
    private _change = if (_critical || {_deficit > 0}) then {
        private _weight = if (_critical) then {1} else {1 min (_deficit/1.5)};
        -_weight * (90-LL_arrestReserve) / (LL_collapseTime max 1)
    } else {-_deficit};
    _reserve = 100 min (_reserve+_dt*_change);
    if (_reserve <= LL_arrestReserve) then {
        _reserve = LL_arrestReserve;
        _arrest = true;
        _m set ["rhythm",if (_bp < 55 || {_o < 58}) then {"PEA"} else {"VF"}];
    };
};
if (_arrest && {_reserve <= LL_arrestReserve/3}) then {_m set ["rhythm","ASYS"]};
if (_arrest && {_m get "rhythm" in ["PEA","ASYS"]} && {_reserve > 0} && {_compress} && {_bp > 64} && {_o > 68} && {_t > 32}) then {
    _arrest = false;
    _m set ["post",1];
    _reserve = _reserve max LL_recoveryReserve;
    _m set ["strain",0];
    _m set ["rhythm","SINUS"];
};
private _electrical = switch (_m get "rhythm") do {
    case "PEA": {42};
    case "ASYS"; case "VF": {0};
    default {_hr};
};
private _perfusion = if (_arrest) then {[0,0.24] select _compress} else {1 min (_bp/105)};
// Integrate only elapsed time, including partial flow from compressions.
private _delivery = _perfusion * (1 min (_o/96)) * (0.45 max (1-_dilution/80)) * (1 min (_volume/75));
private _integrate = {
    params ["_level","_threshold","_rise","_clear"];
    private _gap = _threshold-_delivery;
    0 max (1 min (_level+_dt*_gap*([_clear,_rise] select (_gap > 0))))
};
_brain = [_brain,0.68,0.019,0.027] call _integrate;
_heart = [_heart,0.63,0.014,0.018] call _integrate;
_tissue = [_tissue,0.80,0.011,0.023] call _integrate;
_m set ["debts",[_brain,_heart,_tissue]];
private _targetShock = 1 min (_tissue*0.72+_heart*0.28+(0 max (0.72-_delivery))*0.55);
_m set ["shock",_shock+(_targetShock-_shock)*(1 min (_dt/30))];
private _co2 = round (_perfusion*(0 max (37+_fatigue*16+_drug*6-(_rr-18)*0.38-_vent*7)));
if (_arrest) then {_hr = 0; _bp = 0; _rr = 0};
_m set ["volume",_volume];
_m set ["oxygen",_o];
_m set ["temp",_t];
_m set ["pain",_pain];
_m set ["reserve",_reserve];
_m set ["external",_external];
_m set ["vitals",[_hr,round _o,_bp,round (_bp*0.64),_rr,_t toFixed 1,_m get "rhythm",_electrical,_co2,round (_perfusion*100)]];
_r set [8,_arrest];
// Invalidate incompatible findings immediately, including between monitor samples.
// Do not create an exam, refresh its timestamp or infer recovery without reassessment.
if (_arrest && {_r select 7}) then {
    private _sample = _r select 6;
    (_sample select 1) set [0,"Unresponsive"];
    (_sample select 1) set [3,"No rise"];
    _sample set [12,"None"];
};
_r set [4,!_arrest && {_post < 0.35} && {_brain < 0.3} && {_shock < 0.32} && {_bp >= 88} && {_o >= 90} && {_reserve > 55} && {_loss < 0.04} && {_head < 0.35} && {_t >= 35} && {_stress < 0.24} && {_drive < 9} && {_drug < 0.35} && {_burden < 0.3} && {_excess < 3} && {(_m get "line") isEqualTo []} && {(_m get "pending") findIf {_x > 0.05} < 0} && {_tour findIf {_x >= 0} < 0} && {_m get "rhythm" == "SINUS"} && {_cold < 0.3 || {_warm > 0}}];
if (_now-(_m get "lastTrace") >= 10) then {
    _m set ["lastTrace",_now];
    private _trace = _m get "trace";
    _trace pushBack format ["+%1s    %2    HR %3    O2 %4    BP %5    RR %6    T %7    Reserve %8",round (_now-(_m get "start")),_m get "rhythm",_hr,round _o,_bp,_rr,_t toFixed 1,round _reserve];
    if (count _trace > 60) then {_trace deleteAt 1};
};
_reserve > 0
