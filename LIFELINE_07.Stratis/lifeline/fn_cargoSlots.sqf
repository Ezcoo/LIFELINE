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
// Patient animations identify the van's two stretcher indices even when
// both are occupied. Never fall back to a medic or co-driver position.
private _stretchers = [];
{
    if ((toLower _x) find "patient_van_02_medevac_" == 0) then {_stretchers pushBack _forEachIndex};
} forEach getArray (configOf _veh >> "cargoAction");
if (_stretchers isEqualTo []) then {_slots} else {_stretchers select {_x in _slots}}
