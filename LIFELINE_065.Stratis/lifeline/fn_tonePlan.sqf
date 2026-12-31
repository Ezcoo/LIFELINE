// Per-listener, per-case state. Schedule both notes here so a new sample can cancel the second.
params ["_mode","_open","_level","_now","_state"];
if (_mode == 2 || {_level == 3}) exitWith {[false,0,[]]};
private _pulse = _open || {_mode == 1};
_state params [["_prior",0],["_due",0],["_second",-1],["_last",-10]];
if (_level == 0) exitWith {[_pulse,0,[_prior,_due,-1,_last]]};
private _pitch = 0;
if (_level > _prior) then {_due = _due min (_last+1)};
if (_now >= _due) then {
    _pitch = 1.45;
    _last = _now;
    _due = _now + ([10,4] select (_level == 2));
    _second = _now + 0.19;
} else {
    if (_second >= 0 && {_now >= _second}) then {
        if (_now-_second < 0.25) then {_pitch = 1.85};
        _second = -1;
    };
};
[_pulse,_pitch,[_level,_due,_second,_last]]
