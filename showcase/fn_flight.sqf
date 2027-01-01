// A LAND order holds indefinitely. Only a new order may depart.
private _h = LL_fleet select 1;
private _leg = _h getVariable ["LL_leg",""];
if (_leg == "") exitWith {};
private _near = _h distance2D (_h getVariable "LL_goal") < 14;
private _stopped = isTouchingGround _h && {vectorMagnitude velocity _h < 0.55};
private _approach = _h getVariable ["LL_approach",0];
if (local _h && {!isTouchingGround _h} && {getPos _h select 2 > 10} && {_h distance2D (_h getVariable "LL_goal") < 1300} && {serverTime >= _approach}) then {
    private _target = _h getVariable ["LL_targetPad",objNull];
    if (_approach == 0 || {(landAt _h) param [0,"None"] == "None"}) then {
        _h landAt [if (isNull _target) then {_h getVariable "LL_goal"} else {_target},"LAND"];
    };
    _h setVariable ["LL_approach",serverTime+8];
};
if (_near && {_stopped}) exitWith {
    _h setVariable ["LL_leg","",true];
    ["msg",["Pilot / At pickup. Holding for the crew.","Pilot / At hospital. Admit the patient from your seat."] select (_leg == "flyHome")] remoteExecCall ["LL_fnc_effect",0];
};
if (_stopped && {serverTime > (_h getVariable "LL_depart")+40}) then {
    _h setVariable ["LL_leg","",true];
    ["msg","Pilot / Check destination. Reissue the flight order or dismiss pilot."] remoteExecCall ["LL_fnc_effect",0];
};
