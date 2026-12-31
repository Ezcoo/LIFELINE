// Only disclose hidden data after the field case has closed.
params ["_r","_outcome"];
if (!LL_drill) exitWith {};
private _m = _r select 13;
private _inj = [];
{
    if (_forEachIndex > 0 && {_x > 0}) then {_inj pushBack format ["%1    %2 / 100",LL_injuries select _forEachIndex,round (_x*100)]};
} forEach (_m get "inj");
{if (_x > 0) then {_inj pushBack format ["%1    %2 / 100",LL_limbs select _forEachIndex,round (_x*100)]}} forEach (_m get "limbs");
[_r,_outcome] call LL_fnc_record;
_m set ["lastTrace",-100];
[_r,0,serverTime] call LL_fnc_step;
LL_reports pushBack [format ["#%1    %2    /    %3",_r select 1,_r select 5,_outcome],_inj,+(_m get "trace"),+(_m get "history")];
if (count LL_reports > 5) then {LL_reports deleteAt 0};
