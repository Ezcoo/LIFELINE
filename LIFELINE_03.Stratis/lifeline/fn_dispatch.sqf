// Called only by the authenticated server handler. No sleeps between check and commit.
params ["_actor","_op","_id","_asset"];
private _tell = {["msg",_this] remoteExecCall ["LL_fnc_effect",owner _actor]};
private _announce = {
    [] call LL_fnc_publish;
    ["msg",format ["MEDEVAC #%1  /  %2",_id,_this]] remoteExecCall ["LL_fnc_effect",0];
};
private _idx = LL_cases findIf {(_x select 1) == _id};
if (_idx < 0) exitWith {"Case closed." call _tell};
private _row = LL_cases select _idx;
private _u = _row select 0;
if (!alive _u || {serverTime >= (_row select 3)} || {vehicle _u != _u}) exitWith {"Patient unavailable or already loaded." call _tell};
private _task = _row select 12;
if (_op == "request") exitWith {
    if (count _task > 0) exitWith {"Already on dispatch." call _tell};
    if (vehicle _actor != _actor || {_actor distance _u > 4}) exitWith {"Stand beside the patient." call _tell};
    _row set [12,[name _actor,objNull,objNull]];
    format ["Pickup requested by %1 at %2.",name _actor,mapGridPosition _u] call _announce;
};
if (_task isEqualTo []) exitWith {"Request MEDEVAC first." call _tell};
_task params ["_caller","_current","_dispatcher"];
if (_op == "release") exitWith {
    if (isNull _current || {_current != _asset}) exitWith {"Assignment changed." call _tell};
    if (_actor != _dispatcher && {!(_actor getUnitTrait "Medic")} && {_actor != driver _current}) exitWith {"Only the dispatcher, driver or a medic can release." call _tell};
    _row set [12,[_caller,objNull,objNull]];
    format ["Transport released by %1.",name _actor] call _announce;
};
if (!isNull _current) exitWith {"Already assigned. Release first." call _tell};
if (!(_asset in LL_fleet) || {!alive _asset} || {!canMove _asset}) exitWith {"Select an operational fleet vehicle." call _tell};
if ([_asset,LL_cases,_id] call LL_fnc_seats < 1) exitWith {"No unreserved cargo seats." call _tell};
_row set [12,[_caller,_asset,_actor]];
format ["%1 assigned by %2. Pickup %3.",_asset getVariable ["LL_callsign","Transport"],name _actor,mapGridPosition _u] call _announce;
