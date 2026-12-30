// Server only. No suspending between validation, case transition and ticket change.
params ["_actor","_op",["_id",-1],["_veh",objNull]];
if (!isServer || {!alive _actor} || {side group _actor != west}) exitWith {};
private _tell = {
    ["msg",_this] remoteExecCall ["LL_fnc_effect",owner _actor];
};
private _announce = {
    [] call LL_fnc_publish;
    ["msg",_this] remoteExecCall ["LL_fnc_effect",0];
};
private _self = LL_cases findIf {(_x select 0) isEqualTo _actor};
if (_self >= 0 || {vehicle _actor != _actor}) exitWith {};
private _medic = _actor getUnitTrait "Medic";
if (_op in ["hit","exercise","drill"]) exitWith {
    if (_op != "hit" && {!LL_drill}) exitWith {};
    private _practice = _op == "drill";
    if (_practice && {!_medic || {_actor distance LL_pickup > 20} || {LL_cases findIf {(_x select 0) distance LL_pickup < 2.5 || {(_x select 2) == "TRAIN"}} >= 0}}) exitWith {
        "Medic required at pickup. Clear the cones and finish any open practice handoff." call _tell;
    };
    if (_practice && {count LL_cases >= LL_maxCases}) exitWith {"Case limit reached." call _tell};
    private _u = if (_practice) then {[LL_pickup] call LL_fnc_patient} else {_actor};
    if (!alive _u) exitWith {"Unable to create casualty." call _tell};
    LL_serial = LL_serial + 1;
    private _label = if (_practice) then {"Training casualty"} else {name _u};
    LL_cases pushBack [_u,LL_serial,if (_practice) then {"TRAIN"} else {"PLAYER"},serverTime+LL_bleedTime,false,_label];
    if (!_practice) then {["down",_actor] remoteExecCall ["LL_fnc_effect",owner _actor]};
    format ["Case %1 - %2 down at %3. Medic needed.",LL_serial,_label,mapGridPosition _u] call _announce;
};
if (lifeState _actor == "INCAPACITATED") exitWith {};
if (_op == "shuttle" && {LL_drill}) exitWith {
    if (_actor distance LL_hospital < 35) then {["shuttle",_actor] remoteExecCall ["LL_fnc_effect",owner _actor]};
};
private _index = LL_cases findIf {(_x select 1) == _id};
if (_index < 0) exitWith {"Case already closed." call _tell};
private _r = LL_cases select _index;
_r params ["_u","_number","_stage","_deadline","_stable","_label"];
if (!alive _u || {serverTime >= _deadline}) exitWith {"Patient lost." call _tell};
if (_op in ["load","unload"]) exitWith {
    if (_stage != "EVAC" || {!local _u} || {isNull _veh} || {!alive _veh} ||
        {!(_veh isKindOf "LandVehicle" || {_veh isKindOf "Helicopter"})} ||
        {_actor distance _veh > LL_loadRange} || {abs speed _veh > 2} ||
        {((getPosATL _veh) select 2) > 2}) exitWith {"Use a stationary, grounded transport nearby." call _tell};
    if (_op == "load") then {
        if (vehicle _u != _u || {_actor distance _u > 4} || {_u distance _veh > LL_loadRange} ||
            {_veh emptyPositions "Cargo" < 1}) exitWith {"Check distance and free cargo seats." call _tell};
        // Arma sometimes refuses to seat a ragdoll. Seat a fresh stand-in before
        // incapacitating it and replace the old body only after confirming cargo.
        private _seated = [getPosATL _u,_u,_veh] call LL_fnc_patient;
        if (!alive _seated || {vehicle _seated != _veh}) exitWith {
            if (!isNull _seated) then {deleteVehicle _seated};
            "Loading failed. Park nearby with a free cargo seat and retry." call _tell;
        };
        _seated setDamage (damage _u);
        _r set [0,_seated];
        deleteVehicle _u;
        [] call LL_fnc_publish;
        format ["Case %1 loaded.",_id] call _tell;
    } else {
        if (vehicle _u != _veh) exitWith {};
        unassignVehicle _u;
        moveOut _u;
        if (vehicle _u == _u) then {
            _u setPosATL (_actor getPos [1.6,getDir _actor + 90]);
            _u setUnconscious true;
            format ["Case %1 unloaded on your right.",_id] call _tell;
        } else {"Unloading failed." call _tell};
    };
};
if (_actor distance _u > 4 || {vehicle _u != _u}) exitWith {"Move beside the unloaded patient." call _tell};
if (_op == "treat") exitWith {
    if (_stable) exitWith {"Patient already stabilized." call _tell};
    if !("FirstAidKit" in items _actor) exitWith {"You need a First Aid Kit. Check the supply box." call _tell};
    _r set [4,true];
    _r set [3,serverTime + LL_stableTime];
    ["kit",_actor] remoteExecCall ["LL_fnc_effect",owner _actor];
    format ["Case %1 stabilized. %2 seconds of support.",_id,LL_stableTime] call _announce;
};
if (!_medic) exitWith {"Medic required." call _tell};
switch (_op) do {
    case "convert": {
        if (_stage == "EVAC") exitWith {};
        if (([west] call BIS_fnc_respawnTickets) < 1) exitWith {"No tickets available. Revive in place or recover a ticket." call _tell};
        if (_stage == "PLAYER" && {!isPlayer _u}) exitWith {};
        private _proxy = [getPosATL _u,_u] call LL_fnc_patient;
        if (!alive _proxy || {!local _proxy} || {!alive _u}) exitWith {
            if (!isNull _proxy) then {deleteVehicle _proxy};
            "Handoff failed. Original case retained." call _tell;
        };
        // Keep the original deadline, name, care and case number, including for drills.
        _r set [0,_proxy];
        _r set [2,"EVAC"];
        [west,-1] call BIS_fnc_respawnTickets;
        if (_stage == "TRAIN") then {deleteVehicle _u} else {
            ["base",_u] remoteExecCall ["LL_fnc_effect",owner _u];
        };
        format ["Case %1 transferred to AI. -1 ticket. Load and deliver to the field hospital.",_id] call _announce;
    };
    case "revive": {
        if (!_stable || {_stage != "PLAYER"}) exitWith {};
        LL_cases deleteAt _index;
        ["revive",_u] remoteExecCall ["LL_fnc_effect",owner _u];
        format ["Case %1 returned to duty. No ticket spent.",_id] call _announce;
    };
    case "admit": {
        if (_stage != "EVAC" || {!_stable} || {_u distance LL_hospital > LL_radius}) exitWith {
            "Unload and stabilize inside the green hospital circle." call _tell;
        };
        LL_cases deleteAt _index;
        LL_saved = LL_saved + 1;
        [west,1] call BIS_fnc_respawnTickets;
        deleteVehicle _u;
        format ["Case %1 admitted. +1 ticket. Total recovered: %2.",_id,LL_saved] call _announce;
    };
};
