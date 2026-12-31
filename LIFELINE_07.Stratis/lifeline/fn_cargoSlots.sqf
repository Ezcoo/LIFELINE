// Use physical indices, not ordinal positions in the cargo list. Exclude
// assigned passengers as well as crew and locks owned by any system.
// Firing-from-vehicle positions use turret paths and cannot reliably
// hold an unconscious proxy under a cargo lock. Leave them to passengers.
params ["_veh"];
private _slots = [];
{
    _x params ["_occupant","_role","_index","_turret","_ffv",["_assigned",objNull]];
    if (!_ffv && {_index >= 0} && {isNull _occupant} && {isNull _assigned} && {!(_veh lockedCargo _index)}) then {
        _slots pushBackUnique _index;
    };
} forEach fullCrew [_veh,"cargo",true];
_slots
