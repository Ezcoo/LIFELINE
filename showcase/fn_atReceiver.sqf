// Do not accept the street beneath the roof, or a rooftop delivery on a ground call.
params ["_unit"];
private _pos = call LL_fnc_receiver;
if (_unit distance2D _pos > LL_radius) exitWith {false};
if (LL_live && {LL_airCall} && {LL_scenario == 1}) exitWith {
    abs ((getPosASL _unit select 2)-38.39) < 2.5
};
_unit distance _pos <= LL_radius
