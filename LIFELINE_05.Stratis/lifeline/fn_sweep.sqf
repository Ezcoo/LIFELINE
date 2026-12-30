// Local rolling display. Only move columns crossed since the last frame.
disableSerialization;
params ["_d","_scale","_live","_v","_motion","_audible","_compress","_vent"];
private _state = _d getVariable "LL_sweep";
_state params ["_cols","_last","_index","_e","_p","_b","_prior","_tone","_alarm"];
private _now = diag_tickTime;
private _n = count _cols;
private _steps = floor ((_now-_last)*60);
if (_steps < 1) exitWith {};
if (_steps > 12) then {_steps = 12; _last = _now-0.2};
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
private _alarmOn = _live && {_pr == 0 || {_v select 1 < 85} || {_pr > 165}};
private _sound = getMissionPath "sfx\beat.ogg";
if (_alarmOn && {_now >= _alarm} && {_audible}) then {
    playSoundUI [_sound,LL_toneVolume,0.65,true];
    _alarm = _now+1.4;
};
for "_i" from 1 to _steps do {
    _last = _last+1/60;
    _e = (_e+_elec/3600) mod 1;
    private _oldP = _p;
    _p = (_p+_pr/3600) mod 1;
    _b = (_b+_rr/3600) mod 1;
    if (_p < _oldP && {_audible} && {!_alarmOn} && {_now-_tone > 0.20}) then {
        playSoundUI [_sound,LL_toneVolume,0.76+0.004*(_v select 1),true];
        _tone = _now;
    };
    private _vals = if (_live) then {[_e,_p,_b,_rhythm,_flow,_co2,_last,_motion] call LL_fnc_wave} else {[0,0,0]};
    if (_pr == 0) then {_vals set [1,if (_compress) then {0.15+0.15*sin (_last*612)} else {0}]};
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
_d setVariable ["LL_sweep",[_cols,_last,_index,_e,_p,_b,_prior,_tone,_alarm]];
