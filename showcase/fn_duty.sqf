// Authenticated crew requests quote the current case to reject stale controls.
params ["_actor","_op","_id"];
if (!isServer || {!LL_live} || {!(_actor getUnitTrait "Medic")} || {_id != LL_shift select 2}) exitWith {};
if (_op == "recover") exitWith {
    if (vehicle _actor != _actor || {(_actor distance2D LL_pad) min (_actor distance2D LL_hospital) > 35}) exitWith {};
    private _count = 0;
    {
        _x params ["_class","_pos","_az","_name","_textures"];
        private _v = LL_fleet select _forEachIndex;
        if (!isNull _v && {(crew _v - [_v getVariable ["LL_pilot",objNull],_v getVariable ["LL_driver",objNull]]) isNotEqualTo [] || {isEngineOn _v} || {vectorMagnitude velocity _v > 0.5}}) then {continue};
        if (allPlayers findIf {_x != _actor && {_x distance2D _v < 20}} >= 0) then {continue};
        if (LL_cases findIf {(_x select 12) param [1,objNull] == _v && {!isNull _v}} >= 0) then {continue};
        if ((nearestObjects [_pos,["Man","LandVehicle","Air"],[5,10] select (_class isKindOf "Helicopter")]) - [_v] isNotEqualTo []) then {continue};
        if (isNull _v || {!alive _v}) then {
            if (!isNull _v) then {deleteVehicle _v};
            _v = createVehicle [_class,_pos,[],0,"CAN_COLLIDE"];
            {_v setObjectTextureGlobal [_forEachIndex,_x]} forEach _textures;
            _v setVariable ["LL_callsign",_name,true];
            LL_fleet set [_forEachIndex,_v];
        };
        _v lock 0;
        _v setDir _az;
        _v setPosATL _pos;
        _v setDamage 0;
        _v setFuel 1;
        _v allowDamage false;
        _count = _count+1;
    } forEach LL_parking;
    [] call LL_fnc_publish;
    ["msg",format ["%1 vehicles returned and serviced. Clear parking areas and release assignments first.",_count]] remoteExecCall ["LL_fnc_effect",owner _actor];
};
if (!(LL_shift select 1 in ["saved","lost"])) exitWith {};
if (_op == "standDown") then {LL_shift set [1,"end"]};
LL_shift set [5,0];
publicVariable "LL_shift";
