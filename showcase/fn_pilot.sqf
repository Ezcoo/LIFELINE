// Server only. objNull is reserved for initial crew creation during layout.
params ["_actor","_op","_id"];
if (!isServer || {!LL_live} || {LL_duty < 2}) exitWith {};
private _h = LL_fleet select 1;
if (!alive _h) exitWith {};
private _initial = isNull _actor;
private _tell = {if (!_initial) then {["msg",_this] remoteExecCall ["LL_fnc_effect",owner _actor]}};
if (!_initial && {!(_actor getUnitTrait "Medic") || {_actor distance _h > 14} || {_id != LL_shift select 2} || {lifeState _actor == "INCAPACITATED"}}) exitWith {};
private _pilot = _h getVariable ["LL_pilot",objNull];
private _parked = isTouchingGround _h && {vectorMagnitude velocity _h < 0.55};
if (_op == "pilotOn") exitWith {
    if (!isNull driver _h || {!_initial && {!_parked}}) exitWith {"Park with the pilot seat empty." call _tell};
    private _g = createGroup [LL_opsSide,true];
    private _p = _g createUnit [["B_Helipilot_F","C_man_pilot_F"] select LL_scenario,getPosATL _h,[],0,"CAN_COLLIDE"];
    if (isNull _p) exitWith {"Pilot unavailable." call _tell};
    _p allowDamage false;
    _p setSkill 1;
    _p disableAI "RADIOPROTOCOL";
    _g setBehaviourStrong "CARELESS";
    _g setCombatMode "BLUE";
    _p assignAsDriver _h;
    _p moveInDriver _h;
    if (driver _h != _p) exitWith {deleteVehicle _p; "Pilot seat unavailable." call _tell};
    _p disableAI "MOVE";
    _h setVariable ["LL_pilot",_p,true];
    "Pilot standing by. Board as a passenger to give flight orders." call _tell;
};
if (isNull _pilot || {driver _h != _pilot} || {!alive _pilot}) exitWith {};
if (_op == "pilotOff") exitWith {
    if (!_parked || {_h getVariable ["LL_leg",""] != ""}) exitWith {"Wait for the helicopter to stop." call _tell};
    _h setVariable ["LL_pilot",objNull,true];
    _h deleteVehicleCrew _pilot;
    "Pilot dismissed. The controls are yours." call _tell;
};
if (vehicle _actor != _h || {!local _h} || {!canMove _h}) exitWith {"Board the operational helicopter first." call _tell};
private _home = _op == "flyHome";
private _idx = LL_cases findIf {_x select 1 == _id};
private _active = _idx >= 0 && {LL_airCall};
private _loaded = _active && {vehicle (LL_cases select _idx select 0) == _h};
if (!_home && {!_active || {_loaded}}) exitWith {"No open air pickup." call _tell};
if (_home && {_active && {!_loaded}}) exitWith {"Load the patient before departing." call _tell};
private _pad = if (_home) then {LL_homePad} else {LL_landing};
if (isNull _pad || {_parked && {_h distance2D _pad < 12}}) exitWith {"Already at the pad or no destination." call _tell};
if (_h getVariable ["LL_leg",""] != "" && {serverTime < (_h getVariable ["LL_retry",0])}) exitWith {"Flight already underway." call _tell};
_pilot enableAI "MOVE";
_h flyInHeight 105;
_h land "NONE";
// A parked AI cancels a landing request before its engine starts.
// Start the flight first. The server hands off to landAt once airborne.
_h engineOn true;
_pilot doMove getPosATL _pad;
_h setVariable ["LL_targetPad",_pad];
_h setVariable ["LL_approach",0];
_h setVariable ["LL_progress",[_h distance2D _pad,serverTime]];
_h setVariable ["LL_leg",_op,true];
_h setVariable ["LL_retry",serverTime+30,true];
_h setVariable ["LL_goal",getPosASL _pad];
_h setVariable ["LL_depart",serverTime];
["msg",["Pilot / Departing for pickup.","Pilot / Returning to hospital. Treat aboard is available."] select _home] remoteExecCall ["LL_fnc_effect",0];
