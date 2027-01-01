// Server only. The caller must quote the previous ID, including on retry.
params ["_actor","_op","_previous"];
LL_course params ["_level","_state","_id","_done"];
if (_id != _previous || {vehicle _actor != _actor} || {!(_actor getUnitTrait "Medic")}) exitWith {};
if (_op == "retry") exitWith {
    if (_state != "active" || {"admit" in _done}) exitWith {};
    private _index = LL_cases findIf {_x select 1 == _id};
    if (_index < 0) exitWith {};
    private _r = LL_cases deleteAt _index;
    private _u = _r select 0;
    detach _u;
    if (vehicle _u == _u) then {deleteVehicle _u} else {(vehicle _u) deleteVehicleCrew _u};
    [] call LL_fnc_seatLocks;
    [] call LL_fnc_jobs;
    LL_course set [1,"retry"];
    publicVariable "LL_course";
    [] call LL_fnc_publish;
};
if (_state == "active" || {_actor distance LL_pickup > 20}) exitWith {};
if (_state == "passed") then {_level = (_level+1) mod 3};
private _u = [LL_pickup] call LL_fnc_patient;
if (isNull _u) exitWith {};
// Bring an empty training vehicle back between calls. Never move an occupied vehicle.
private _truck = LL_fleet select 0;
if (isNull _truck || {(crew _truck) isEqualTo [] && {(!canMove _truck || {_truck distance2D LL_pickup > 12})}}) then {
    if (!isNull _truck) then {deleteVehicle _truck};
    _truck = createVehicle [LL_ambulanceClass,LL_vehiclePos,[],0,"CAN_COLLIDE"];
    _truck setDir LL_vehicleDir;
    _truck setPosATL LL_vehiclePos;

    _truck setVariable ["LL_callsign",LL_unitName,true];
    LL_fleet set [0,_truck];
};
_truck allowDamage false;
{
    _x setVariable ["LL_stock",+LL_supplies,true];
} forEach allPlayers;
private _balance = [LL_opsSide] call BIS_fnc_respawnTickets;
if (_balance < LL_initialTickets) then {[LL_opsSide,LL_initialTickets-_balance] call BIS_fnc_respawnTickets};
LL_serial = LL_serial+1;
private _label = ["Tanner","Vega","Cross"] select _level;
private _r = [LL_serial,_u,"TRAIN",_label,_level == 2,-1] call LL_fnc_model;
private _m = _r select 13;
private _profiles = [
    [[0.35,0,0,0,0,0],[0,0.35,0,0],96,98,36.8,38],
    [[0,0,0,0.54,0,0],[0,0,0,0],76,87,36.5,73],
    [[0.47,0,0,0,0,0.36],[0,0,0.47,0],86,87,35.2,62]
];
private _profile = _profiles select _level;
{_m set [_x,_profile select _forEachIndex]} forEach ["inj","limbs","volume","oxygen","temp","pain"];
_m set ["side",0];
_m set ["lastTrace",-100];
_m set ["trace",[]];
[_r,0,serverTime] call LL_fnc_step;
LL_cases pushBack _r;
LL_course = [_level,"active",LL_serial,[],0];
LL_responders = [];
[] call LL_fnc_publish;
publicVariable "LL_course";
