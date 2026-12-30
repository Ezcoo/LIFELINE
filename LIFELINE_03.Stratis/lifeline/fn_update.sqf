if (!isServer) exitWith {};
private _dirty = false;
while {count LL_beds > 0 && {serverTime >= (LL_beds select 0 select 2)}} do {
    private _bed = LL_beds deleteAt 0;
    LL_saved = LL_saved + 1;
    [west,1] call BIS_fnc_respawnTickets;
    _dirty = true;
    ["msg",format ["Case %1 recovered. +1 ticket. Bed available.",_bed select 0]] remoteExecCall ["LL_fnc_effect",0];
};
for "_i" from ((count LL_cases)-1) to 0 step -1 do {
    private _row = LL_cases select _i;
    _row params ["_unit","_id","_phase","_until","_stable","_label","_wounds","_exam","_arrest"];
    private _gone = _phase == "PLAYER" && {!isPlayer _unit};
    private _task = _row select 12;
    if (count _task > 0 && {vehicle _unit == _unit}) then {
        _task params ["_caller","_asset","_dispatcher"];
        if ((!isNull _asset || {!isNull _dispatcher}) && {!alive _asset || {!alive _dispatcher} || {!canMove _asset}}) then {
            _row set [12,[_caller,objNull,objNull]];
            _dirty = true;
            ["msg",format ["Case %1 needs reassignment.",_id]] remoteExecCall ["LL_fnc_effect",0];
        };
    };
    (_row select 11) params ["_operator","_readyUntil"];
    if (_readyUntil > 0 && {serverTime >= _readyUntil || {!alive _operator} || {lifeState _operator == "INCAPACITATED"}}) then {
        _row set [11,[objNull,0]];
        _dirty = true;
        if (alive _operator && {alive _unit} && {serverTime < _until}) then {
            ["msg",format ["Case %1 - Defibrillator reset. No charge spent.",_id]] remoteExecCall ["LL_fnc_effect",owner _operator];
        };
    };
    (_row select 10) params ["_rescuer","_motion"];
    if (_motion != "" && {alive _rescuer} && {vehicle _rescuer == _rescuer} && {isTouchingGround _rescuer}) then {
        _unit setVariable ["LL_onFoot",getPosATL _rescuer];
    };
    if (_motion != "" && {
        !alive _unit || {!alive _rescuer} || {vehicle _rescuer != _rescuer} ||
        {lifeState _rescuer == "INCAPACITATED"} || {attachedTo _unit != _rescuer} ||
        {surfaceIsWater getPosATL _rescuer} || {_arrest && {serverTime >= _until}}
    }) then {
        [_row] call LL_fnc_movePatient;
        _dirty = true;
    };
    // At most one arrest per untreated interval. Ignore dead units and disconnects.
    if (alive _unit && {!_gone} && {!_arrest} && {serverTime >= _until}) then {
        _until = _until + LL_arrestTime;
        _row set [3,_until];
        _row set [4,false];
        _row set [8,true];
        _row set [9,false];
        _dirty = true;
        ["sfx",["alert",_id,_unit]] remoteExecCall ["LL_fnc_effect",0];
        ["msg",format ["Case %1 in cardiac arrest. CPR needed.",_id]] remoteExecCall ["LL_fnc_effect",0];
    };
    if (!alive _unit || {_gone} || {serverTime >= _until}) then {
        LL_cases deleteAt _i;
        _dirty = true;
        if (_phase == "EVAC") then { LL_lost = LL_lost + 1 };
        if (alive _unit) then {
            if (_gone) then {deleteVehicle _unit} else {_unit setDamage 1};
        };
        if (_phase != "PLAYER" && {!isNull _unit}) then {
            [_unit] spawn {params ["_body"]; sleep 12; deleteVehicle _body};
        };
        ["msg",format ["Case %1 lost - %2. No refund.",_id,_label]] remoteExecCall ["LL_fnc_effect",0];
    };
};
if (_dirty || {([west] call BIS_fnc_respawnTickets) != (LL_board select 3)}) then {
    [] call LL_fnc_publish;
};
