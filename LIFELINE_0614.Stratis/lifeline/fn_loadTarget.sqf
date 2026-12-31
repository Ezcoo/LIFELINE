// Both ground and hands-full actions honor dispatch before picking a nearby vehicle.
params ["_actor","_row","_rows"];
private _assigned = (_row select 12) param [1,objNull];
if (!isNull _assigned) exitWith {_assigned};
private _u = _row select 0;
private _near = nearestObjects [_actor,["LandVehicle","Helicopter"],LL_loadRange];
private _i = _near findIf {
    alive _x && {abs speed _x <= 2} && {(getPosATL _x select 2) <= 2} &&
    {_u distance _x <= LL_loadRange} && {[_x,_rows,_row select 1] call LL_fnc_seats > 0}
};
if (_i < 0) exitWith {objNull};
_near select _i
