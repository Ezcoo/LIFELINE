// One playback slot per listener. Rebuild due times from live channels only.
// An overdue warning eventually beats another critical repeat.
params ["_pending","_now","_state"];
_state params ["_due","_active","_until"];
private _next = createHashMap;
private _best = [];
private _score = 1e30;
{
    _x params ["_key","_body","_channel","_severity"];
    private _old = _due getOrDefault [_key,[_now,_severity]];
    private _at = _old select 0;
    if (_severity > (_old select 1)) then {_at = _now};
    _next set [_key,[_at,_severity]];
    private _rank = _at - ([0,3] select (_severity == 2));
    if (_at <= _now && {_rank < _score}) then {_best = _x; _score = _rank};
} forEach _pending;
if (_active != "" && {(_next getOrDefault [_active,[]]) isNotEqualTo (_due getOrDefault [_active,[]])}) then {
    _active = "";
    _until = _now+0.24;
};
if (_now < _until) exitWith {[_next,_active,_until,[]]};
if (_best isEqualTo []) exitWith {[_next,"",_now,[]]};
_best params ["_key","_body","_channel","_severity"];
private _critical = _severity == 2;
_next set [_key,[_now+([10,4] select _critical),_severity]];
// 0.96 / 1.44 second mono clips followed by a 240 ms quiet gap.
[_next,_key,_now+([1.2,1.68] select _critical),_best]
