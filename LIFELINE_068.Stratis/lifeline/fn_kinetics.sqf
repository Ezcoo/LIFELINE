// Fictional game units, one compartment for uptake and one for active exposure.
// Called once per physiology step. A zero-length step only refreshes derived data.
params ["_r","_dt"];
private _m = _r select 13;
private _line = _m get "line";
private _total = _m get "delivered";
private _input = [0,0,0];
if (count _line > 0 && {_dt > 0}) then {
    _line params ["_type","_left","_rate"];
    private _amount = _left min (_dt*(LL_rates select _rate));
    _input set [_type,_amount];
    _total set [_type,(_total select _type)+_amount];
    _line set [1,_left-_amount];
    if (_left-_amount <= 0.0001) then {
        [_r,(LL_bags select _type select 1)+" bag finished"] call LL_fnc_record;
        _line = [];
        _m set ["line",[]];
    };
};
private _uptake = _m get "pending";
private _active = _m get "active";
private _flow = 0.18 max (1 min ((_m get "volume")/80));
if (_r select 8) then {_flow = 0.15};
private _clear = _flow*(0.45 max (1 min (((_m get "temp")-29)/7)));
{
    private _i = _forEachIndex;
    private _q = _uptake select _i;
    private _a = _active select _i;
    private _in = _q min (_dt*_flow*(_x select 3)*_q);
    _q = _q-_in;
    _a = _a + _in - _dt*_clear*(_x select 4)*_a;
    _uptake set [_i,if (_q < 0.001) then {0} else {_q}];
    _active set [_i,if (_a < 0.005 && {_q < 0.001}) then {0} else {_a}];
} forEach LL_drugs;
_active params ["_morphine","_midazolam","_norepinephrine","_doxapram","_amiodarone"];
private _sedation = _morphine + 0.8*_midazolam + 1.65*_morphine*_midazolam;
private _drive = _doxapram/(1+0.9*_midazolam);
private _strain = 0.23*_norepinephrine + 0.18*_doxapram + 1.42*_norepinephrine*_doxapram - 0.76*_amiodarone;
private _pressure = (23*_norepinephrine*_flow)/(1+_amiodarone) - 9*_morphine - 14*_midazolam - 12*_amiodarone;
private _pairs = [];
{
    _x params ["_a","_b"];
    if (_active select _a > 0.12 && {_active select _b > 0.12}) then {
        _pairs pushBack format ["%1 + %2",LL_drugs select _a select 1,LL_drugs select _b select 1];
    };
} forEach [[0,1],[2,3],[4,2],[3,1]];
// Only replicate instrument estimates, not the underlying circulation or injuries.
private _snap = [_active apply {round (_x*100)},_uptake apply {round (_x*100)},+_line,_total apply {round (_x*10)/10},_pairs];
private _s = _r select 6;
if (_snap isNotEqualTo (_s select 11)) then {
    _s set [11,_snap];
    _m set ["rxDirty",true];
};
[_input,_morphine,_midazolam,_sedation,_drive,_strain,_pressure,_amiodarone,_norepinephrine]
