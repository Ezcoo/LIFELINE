private _h = LL_fleet select 1;
private _leg = _h getVariable ["LL_leg",""];
// LAND can finish while the pilot still has a move order. Park only after
// touchdown and keep the AI grounded until the next validated flight order.
private _pilot = _h getVariable ["LL_pilot",objNull];
if (isNull _pilot || {!alive _pilot} || {driver _h != _pilot} || {!local _h}) exitWith {};
private _park = {
    doStop _pilot;
    _pilot disableAI "MOVE";
    _h engineOn false;
    _h setVariable ["LL_leg","",true];
};
if (_leg == "") exitWith {
    if (isEngineOn _h && {isTouchingGround _h} && {vectorMagnitude velocity _h < 0.55}) then {
        _h engineOn false;
    };
};
private _near = _h distance2D (_h getVariable "LL_goal") < 14;
private _stopped = isTouchingGround _h && {vectorMagnitude velocity _h < 0.55};
// Hand off to the destination pad as soon as the skids clear the scene.
// A long flight must not depend on doMove surviving a previous LAND order.
private _approach = _h getVariable ["LL_approach",0];
if (!isTouchingGround _h && {(getPosATL _h select 2) > 10} && {serverTime >= _approach}) then {
    private _target = _h getVariable ["LL_targetPad",objNull];
    private _goal = _h getVariable "LL_goal";
    private _range = _h distance2D _goal;
    private _progress = _h getVariable ["LL_progress",[_range,serverTime]];
    _progress params ["_last","_since"];
    // Ignore vertical movement. Never restart a low-speed final approach.
    private _stuck = _range > 350 && {serverTime - _since >= 24} && {_last - _range < 25};
    if (_stuck) then {
        _h land "NONE";
        _pilot doMove (ASLToATL _goal);
    };
    if (_approach == 0 || {_stuck} || {(landAt _h) param [0,"None"] == "None"}) then {
        _h landAt [if (isNull _target) then {_goal} else {_target},"LAND"];
    };
    if (_approach == 0 || {_stuck} || {_last - _range >= 25}) then {
        _h setVariable ["LL_progress",[_range,serverTime]];
    };
    _h setVariable ["LL_approach",serverTime+8];
};
if (_near && {_stopped}) exitWith {
    call _park;
    ["msg",["Pilot / At pickup. Holding for the crew.","Pilot / At hospital. Admit the patient from your seat."] select (_leg == "flyHome")] remoteExecCall ["LL_fnc_effect",0];
};
if (_stopped && {serverTime > (_h getVariable "LL_depart")+40}) then {
    call _park;
    ["msg","Pilot / Check destination. Reissue the flight order or dismiss pilot."] remoteExecCall ["LL_fnc_effect",0];
};
