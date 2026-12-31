// Manual cycles are owned by the responder's job. Automatic cycles end
// one period after the previous measurement, not one period after inflation.
params ["_r","_now"];
private _s = _r select 6;
if (!(_s select 4) || {_s select 9 < 0}) exitWith {false};
private _cycle = _s select 13;
if (_cycle isEqualTo []) exitWith {
    private _due = (_s select 9) + (LL_cuffPeriod max LL_cuffDuration);
    if (_now < _due-LL_cuffDuration) exitWith {false};
    _s set [13,[_due-LL_cuffDuration,_due,false]];
    true
};
if (_cycle select 2 || {_now < (_cycle select 1)}) exitWith {false};
_s set [13,[]];
[_r,false,true] call LL_fnc_sample;
true
