// One local alarm covers any connected patient in reach or in the same cabin.
// Use measured pulse, never electrical rate or a synthetic compression wave.
params ["_rows","_listener","_enabled","_now"];
if (!_enabled || {!alive _listener} || {lifeState _listener == "INCAPACITATED"}) exitWith {false};
private _vehicle = vehicle _listener;
_rows findIf {
    private _body = _x select 0;
    private _s = _x select 6;
    alive _body && {_s select 4} && {_now-(_s select 0) < 6} &&
    {count (_s select 2) >= 10} && {_s select 2 select 0 == 0} && {
        if (_vehicle == _listener) then {
            vehicle _body == _body && {_body distance _listener <= 4}
        } else {vehicle _body == _vehicle}
    }
} >= 0
