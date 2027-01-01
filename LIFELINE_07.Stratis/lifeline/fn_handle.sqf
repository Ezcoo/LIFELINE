// Server only. No suspending between validation, case transition and ticket change.
params ["_actor","_op",["_id",-1],["_veh",objNull],["_limb",0]];
if (!isServer || {!alive _actor} || {side group _actor != west}) exitWith {};
private _tell = {
    ["msg",_this] remoteExecCall ["LL_fnc_effect",owner _actor];
};
private _announce = {
    [] call LL_fnc_publish;
    ["msg",_this] remoteExecCall ["LL_fnc_effect",0];
};
private _self = LL_cases findIf {(_x select 0) isEqualTo _actor};
if (_op in ["listen","trends"]) exitWith {
    if (_self >= 0 || {!(_limb in [0,1,2,3,4])}) exitWith {};
    private _i = LL_cases findIf {_x select 1 == _id && {_x select 0 == _veh}};
    if (_i < 0) exitWith {};
    private _case = LL_cases select _i;
    if !([_actor,_case] call LL_fnc_canTreat) exitWith {};
    private _key = "LL_poll_"+_op;
    if (serverTime < (_actor getVariable [_key,-1])) exitWith {};
    _actor setVariable [_key,serverTime+([0.16,1.5] select (_op == "trends"))];
    private _model = _case select 13;
    private _data = if (_op == "listen") then {
        [_case,_limb,serverTime] call LL_fnc_acoustic
    } else {[_model get "samples",_model get "events"]};
    ["diagnostics",[_id,_veh,_op,_limb,serverTime,_data]] remoteExecCall ["LL_fnc_effect",owner _actor];
};
if (_op in ["request","assign","release"]) exitWith {
    if (_self < 0 && {lifeState _actor != "INCAPACITATED"}) then {
        [_actor,_op,_id,_veh] call LL_fnc_dispatch;
    };
};
if (_op == "interrupt") exitWith {
    private _j = LL_jobs findIf {(_x select 0) == _actor && {(_x select 1 select 1) == _id}};
    if (_j >= 0) then {
        private _job = LL_jobs deleteAt _j;
        _actor setVariable ["LL_job",[],true];
        if (_job select 3 select 0 == "cuff") then {
            (_job select 1 select 6) set [13,[]];
            [] call LL_fnc_publish;
        };
        if (_job select 3 select 0 == "arm") then {["sfx",["cancel",_id,_job select 2,_actor]] remoteExecCall ["LL_fnc_effect",0]};
    };
};
private _moving = LL_cases findIf {(_x select 10 select 0) == _actor};
if (_op == "boarded") exitWith {
    if (_moving >= 0 && {!isNull _veh}) then {
        [LL_cases select _moving,objNull,"",_veh] call LL_fnc_movePatient;
        [] call LL_fnc_publish;
    };
};
if (_op == "drop") exitWith {
    if (_moving >= 0) then {
        [LL_cases select _moving] call LL_fnc_movePatient;
        [] call LL_fnc_publish;
    };
};
if (_op == "loadMoving" && {_moving < 0 || {LL_cases select _moving select 1 != _id}}) exitWith {};
if (_moving >= 0 && {!(_op in ["hit","loadMoving"])}) exitWith {"Put down your patient first." call _tell};
if (_self >= 0 || {vehicle _actor != _actor && {_op != "admit"} && {!(_op in LL_careOps)}}) exitWith {};
private _medic = _actor getUnitTrait "Medic";
if (_op in ["hit","exercise","drill","arrestDrill"]) exitWith {
    if (_op != "hit" && {!LL_drill}) exitWith {};
    private _practice = _op in ["drill","arrestDrill"];
    if (_practice && {!_medic || {_actor distance LL_pickup > 20} || {LL_cases findIf {(_x select 0) distance LL_pickup < 2.5 || {(_x select 2) == "TRAIN"}} >= 0}}) exitWith {
        "Medic required at pickup. Clear the cones and finish any open practice handoff." call _tell;
    };
    if (_practice && {count LL_cases >= LL_maxCases}) exitWith {"Case limit reached." call _tell};
    private _u = if (_practice) then {[LL_pickup] call LL_fnc_patient} else {_actor};
    if (!alive _u) exitWith {"Unable to create casualty." call _tell};
    LL_serial = LL_serial + 1;
    private _label = if (_practice) then {"Training casualty"} else {name _u};
    private _arrest = _op == "arrestDrill";
    private _zone = if (_op == "hit") then {_id} else {-1};
    LL_cases pushBack ([LL_serial,_u,if (_practice) then {"TRAIN"} else {"PLAYER"},_label,_arrest,_zone] call LL_fnc_model);
    if (!_practice) then {["down",_actor] remoteExecCall ["LL_fnc_effect",owner _actor]};
    // Starting the drill is silent. A later change into arrest is handled by fn_update.
    format ["Case %1 - %2 down at %3. Medic needed.",LL_serial,_label,mapGridPosition _u] call _announce;
};
if (lifeState _actor == "INCAPACITATED") exitWith {};
if (_op == "supply") exitWith {
    if (LL_unlimitedSupplies) exitWith {};
    if (!_medic || {((_actor nearObjects ["Box_NATO_Support_F",5]) findIf {_x getVariable ["LL_depot",false]}) < 0}) exitWith {
        "Medic must stand near a marked supply crate." call _tell;
    };
    _actor setVariable ["LL_stock",+LL_supplies,true];
    "Medic supplies replenished. Take First Aid Kits from the crate." call _tell;
};
if (_op == "shuttle" && {LL_drill}) exitWith {
    if (_actor distance LL_hospital < 35) then {["shuttle",_actor] remoteExecCall ["LL_fnc_effect",owner _actor]};
};
private _index = LL_cases findIf {(_x select 1) == _id};
if (_index < 0) exitWith {"Case already closed." call _tell};
private _r = LL_cases select _index;
_r params ["_u","_number","_stage","_lastTick","_stable","_label"];
if (!alive _u) exitWith {"Patient condition changed. Check the board." call _tell};
if (_op == "loadMoving" && {attachedTo _u != _actor}) exitWith {"Patient position changed." call _tell};
if ((_r select 10 select 1) != "" && {_op != "loadMoving"}) exitWith {"Set the patient down first." call _tell};
if (_op in ["drag","carry"]) exitWith {
    if (_stage != "EVAC" || {!local _u} || {vehicle _u != _u} || {_actor distance _u > 4} ||
        {!isNull attachedTo _u} || {surfaceIsWater getPosATL _actor}) exitWith {"Get beside the unloaded patient on land." call _tell};
    [_r,_actor,_op] call LL_fnc_movePatient;
    [] call LL_fnc_publish;
    "Scroll to Load patient directly or Put down patient." call _tell;
};
if (_op in LL_careOps) exitWith {
    if (_veh != _u || {!([_actor,_r] call LL_fnc_canTreat)}) exitWith {"Get beside the patient or ride together. Drivers must park." call _tell};
    if (LL_jobs findIf {(_x select 0) == _actor} >= 0) exitWith {"Finish or interrupt your current procedure." call _tell};
    if !(_limb in [0,1,2,3]) exitWith {};
    private _entry = LL_catalog select (LL_careOps find _op);
    _entry params ["_key","_title","_duration","_slot","_needsMedic"];
    if (_needsMedic && {!_medic}) exitWith {"Medic required." call _tell};
    if (([_actor,_slot] call LL_fnc_supplyCount) == 0) exitWith {"Out of supplies." call _tell};
    private _lineError = [_r,_op] call LL_fnc_lineCheck;
    if (_lineError != "") exitWith {_lineError call _tell};
    if (_op in (LL_bagOps+LL_lineOps) && {LL_jobs findIf {(_x select 1 select 1) == _id && {(_x select 3 select 0) in (LL_bagOps+LL_lineOps)}} >= 0}) exitWith {"The infusion line is being adjusted." call _tell};
    private _ready = _r select 11;
    if (_op == "arm" && {([_actor,1] call LL_fnc_supplyCount) == 0 || {_ready select 1 > serverTime} || {LL_jobs findIf {(_x select 1 select 1) == _id && {_x select 3 select 0 == "arm"}} >= 0}}) exitWith {"Check charge and batteries." call _tell};
    if (_op == "resuscitate" && {(_ready select 0) != _actor || {(_ready select 1) <= serverTime}}) exitWith {"No charge available to you." call _tell};
    if (_op == "arm") then {
        // Charging deploys the device even without a monitor connection.
        (_r select 6 select 14) set [0,true];
        [] call LL_fnc_publish;
        ["sfx",["charge",_id,_u,_actor]] remoteExecCall ["LL_fnc_effect",0];
    };
    if (_op == "cuff" && {count (_r select 6 select 13) > 0}) exitWith {"Cuff already cycling." call _tell};
    private _start = serverTime;
    private _end = _start+_duration;
    if (_op == "cuff") then {
        (_r select 6) set [13,[_start,_end,true]];
        [] call LL_fnc_publish;
    };
    LL_jobs pushBack [_actor,_r,_u,_entry,_end,vehicle _u,isPlayer _actor,_limb];
    _actor setVariable ["LL_job",[_id,_title,_end,_start,_op,_u],true];
};
if (_op in ["load","loadMoving","unload"]) exitWith {
    if (_stage != "EVAC" || {!local _u} || {isNull _veh} || {!alive _veh} ||
        {!(_veh isKindOf "LandVehicle" || {_veh isKindOf "Helicopter"})} ||
        {_actor distance _veh > LL_loadRange} || {abs speed _veh > 2} ||
        {((getPosATL _veh) select 2) > 2}) exitWith {"Use a stationary, grounded transport nearby." call _tell};
    if (_op != "unload") then {
        private _task = _r select 12;
        private _reserved = _task select 1;
        if (!isNull _reserved && {_reserved != _veh}) exitWith {"Bring the assigned vehicle or release it in dispatch." call _tell};
        if (([_veh,LL_cases,_id] call LL_fnc_seats) < 1) exitWith {"No free patient seat or stretcher." call _tell};
        if (vehicle _u != _u || {_actor distance _u > 4} || {_u distance _veh > LL_loadRange}) exitWith {"Check the assignment, distance and free cargo seats." call _tell};
        // Arma sometimes refuses to seat a ragdoll. Seat a fresh stand-in before
        // incapacitating it and replace the old body only after confirming cargo.
        private _seat = ([_veh] call LL_fnc_cargoSlots) param [0,-1];
        if (_seat < 0) exitWith {"No free passenger seat." call _tell};
        private _seated = [getPosATL _u,_u,_veh,_seat] call LL_fnc_patient;
        if (!alive _seated || {vehicle _seated != _veh} || {(fullCrew _veh) findIf {(_x select 0) == _seated && {(_x select 2) == _seat}} < 0}) exitWith {
            if (!isNull _seated) then {if (vehicle _seated == _veh) then {_veh deleteVehicleCrew _seated} else {deleteVehicle _seated}};
            "Loading failed. Park nearby with a free cargo seat and retry." call _tell;
        };
        _seated setDamage (damage _u);
        LL_seatLocks pushBack [_veh,_seat,_seated,-1,0,false];
        [] call LL_fnc_seatLocks;
        if (_op == "loadMoving") then {
            detach _u;
            _r set [10,[objNull,""]];
        };
        _r set [0,_seated];
        _task set [1,_veh];
        if (isNull (_task select 2)) then {_task set [2,_actor]};
        deleteVehicle _u;
        [] call LL_fnc_publish;
        format ["Case %1 loaded.",_id] call _tell;
    } else {
        if (vehicle _u != _veh) exitWith {};
        unassignVehicle _u;
        moveOut _u;
        if (vehicle _u == _u) then {
            [] call LL_fnc_seatLocks;
            _u setPosATL (_actor getPos [1.6,getDir _actor + 90]);
            _u setUnconscious true;
            _r set [12,[_r select 12 select 0,objNull,objNull]];
            [] call LL_fnc_publish;
            format ["Case %1 unloaded on your right.",_id] call _tell;
        } else {"Unloading failed." call _tell};
    };
};
private _direct = _op == "admit" && {vehicle _u != _u};
if (_direct && {!([_actor,_u,_veh] call LL_fnc_canAdmitFrom)}) exitWith {
    "A medic must be in or beside the parked transport inside the hospital circle." call _tell;
};
if (!_direct && {vehicle _actor != _actor || {_actor distance _u > 4} || {vehicle _u != _u} || {_op == "admit" && {!isNull _veh}}}) exitWith {"Move beside the unloaded patient." call _tell};
if (!_medic) exitWith {"Medic required." call _tell};
switch (_op) do {
    case "convert": {
        if (_stage == "EVAC") exitWith {};
        if (([west] call BIS_fnc_respawnTickets) < 1) exitWith {"No tickets available. Revive in place or recover a ticket." call _tell};
        if (_stage == "PLAYER" && {!isPlayer _u}) exitWith {};
        // A drill patient already is a server-owned casualty. Replacing it here
        // would replay the initial fall and discard its settled pose.
        private _proxy = if (_stage == "TRAIN") then {_u} else {[getPosATL _u,_u] call LL_fnc_patient};
        if (!alive _proxy || {!local _proxy} || {!alive _u}) exitWith {
            if (_proxy != _u && {!isNull _proxy}) then {deleteVehicle _proxy};
            "Handoff failed. Original case retained." call _tell;
        };
        // Keep the original model, name, care and case number, including for drills.
        _r set [0,_proxy];
        _r set [2,"EVAC"];
        [_r,"MEDEVAC handoff / "+name _actor] call LL_fnc_record;
        if ((_r select 12) isEqualTo []) then {_r set [12,[name _actor,objNull,objNull]]};
        [west,-1] call BIS_fnc_respawnTickets;
        if (_stage == "PLAYER") then {
            ["base",_u] remoteExecCall ["LL_fnc_effect",owner _u];
        };
        format ["Case %1 ready for evacuation at %2. -1 ticket. See MEDEVAC dispatch.",_id,mapGridPosition _proxy] call _announce;
    };
    case "revive": {
        if (!_stable || {_stage != "PLAYER"} || {!(_r select 7)}) exitWith {"Not cleared for duty. Reassess or evacuate." call _tell};
        [_r,"Returned to duty"] call LL_fnc_review;
        LL_cases deleteAt _index;
        ["revive",_u] remoteExecCall ["LL_fnc_effect",owner _u];
        format ["Case %1 returned to duty. No ticket spent.",_id] call _announce;
    };
    case "admit": {
        if (_stage != "EVAC" || {_r select 8} || {!_direct && {_u distance LL_hospital > LL_radius}}) exitWith {
            "Admission requires circulation and a patient in the green circle." call _tell;
        };
        if (count LL_beds >= LL_bedCount) exitWith {
            format ["Hospital full. Keep treating. Next bed in %1 s.",ceil (0 max ((LL_beds select 0 select 2)-serverTime))] call _tell;
        };
        LL_cases deleteAt _index;
        [_r,"Admitted"] call LL_fnc_review;
        LL_beds pushBack [_id,_label,serverTime + LL_recoveryTime];
        if (_direct) then {
            _veh deleteVehicleCrew _u;
            [] call LL_fnc_seatLocks;
        } else {deleteVehicle _u};
        format ["Case %1 admitted. Beds occupied %2/%3. Recovery in %4 s.",_id,count LL_beds,LL_bedCount,LL_recoveryTime] call _announce;
    };
};
