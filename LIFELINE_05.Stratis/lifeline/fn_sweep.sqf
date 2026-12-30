// Local rolling display. Only move columns crossed since the last frame.
disableSerialization;
params ["_d","_scale","_live","_v","_motion","_audible","_compress","_vent"];
private _state = _d getVariable "LL_sweep";
_state params ["_cols","_last","_index","_e","_p","_b","_prior"];
// Integer sample indices prevent rounding drift in long missions.
private _now = floor (diag_tickTime*60);
private _n = count _cols;
private _ticks = _now-_last;
if (_ticks < 1) exitWith {};
private _steps = _ticks min 12;
private _pr = 0;
private _elec = 0;
private _rr = 0;
private _flow = 0;
private _co2 = 0;
private _rhythm = "ASYS";
if (_live) then {
    _pr = _v select 0;
    _elec = _v select 7;
    _rr = _v select 4;
    _flow = (_v select 9)/100;
    _co2 = _v select 8;
    _rhythm = _v select 6;
    if (_vent) then {_rr = _rr max 14};
};
// Use elapsed sample time even if rendering is capped. Change pitch on
// warning, never cadence. No pulse means no beat, including during PEA.
private _elapsed = _ticks/60;
private _result = [_p,_pr,_elapsed] call LL_fnc_pulse;
if (_audible && {_result select 1}) then {
    private _pitch = if (_pr > 165 || {_v select 1 < 85}) then {0.82} else {0.76+0.004*(_v select 1)};
    playSoundUI [getMissionPath "sfx\beat.ogg",LL_toneVolume,_pitch,true];
};
_last = _now/60;
_e = (_e+_elec*_elapsed/60) mod 1;
_p = _result select 0;
_b = (_b+_rr*_elapsed/60) mod 1;
for "_i" from 1 to _steps do {
    private _back = (_steps-_i)/3600;
    private _vals = if (_live) then {[(1+_e-_elec*_back) mod 1,(1+_p-_pr*_back) mod 1,(1+_b-_rr*_back) mod 1,_rhythm,_flow,_co2,_last-60*_back,_motion] call LL_fnc_wave} else {[0,0,0]};
    if (_pr == 0) then {_vals set [1,if (_compress) then {0.15+0.15*sin ((_last-60*_back)*612)} else {0}]};
    private _col = _cols select _index;
    {
        private _value = _vals select _forEachIndex;
        private _y = ([0.265,0.505,0.708] select _forEachIndex) - (0.125*_value);
        private _prev = _prior select _forEachIndex;
        private _h = 0.0035 + abs (_prev-_y);
        _x ctrlSetPosition [0.5+(-0.615+0.81*_index/_n)*_scale,0.5+((_prev min _y)-0.49)*_scale,(0.81/_n+0.0004)*_scale,_h*_scale];
        _x ctrlCommit 0;
        _x ctrlShow _live;
        _prior set [_forEachIndex,_y];
    } forEach _col;
    _index = (_index+1) mod _n;
    {_x ctrlShow false} forEach (_cols select ((_index+3) mod _n));
};
_d setVariable ["LL_sweep",[_cols,_now,_index,_e,_p,_b,_prior]];
