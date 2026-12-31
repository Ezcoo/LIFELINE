// -1 no signal, 0 continuous alarm, positive measured pulse drives beeps.
params ["_row","_listener","_now"];
private _s = _row select 6;
if (!(_s select 4) || {_now-(_s select 0) >= 6} || {count (_s select 2) < 10} ||
    {([_row select 0,_listener,LL_warningRange] call LL_fnc_audioRoute) == 0}) exitWith {-1};
_s select 2 select 0
