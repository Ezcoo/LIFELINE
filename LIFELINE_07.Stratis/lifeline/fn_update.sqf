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
        if (alive _operator && {alive _unit}) then {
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
        {surfaceIsWater getPosATL _rescuer}
    }) then {
        [_row] call LL_fnc_movePatient;
        _dirty = true;
    };
    private _survives = alive _unit && {!_gone};
    if (_survives) then {
        private _now = serverTime;
        private _dt = _now - (_row select 3);
        _row set [3,_now];
        _survives = [_row,0 max (_dt min 2),_now] call LL_fnc_step;
        if (_arrest != (_row select 8)) then {_dirty = true};
        if (!_arrest && {_row select 8} && {!(_row select 6 select 4)}) then {
            ["sfx",["alert",_id,_unit]] remoteExecCall ["LL_fnc_effect",0];
        };
        private _model = _row select 13;
        if (_model get "rxDirty" && {_now-(_model get "rxTime") >= 1}) then {
            _dirty = true;
            _model set ["rxDirty",false];
            _model set ["rxTime",_now];
        };
        private _s = _row select 6;
        if ([_row,_now] call LL_fnc_cuffCycle) then {_dirty = true};
        if (_s select 4 && {_arrest != (_row select 8) || {_now-(_s select 0) >= 2}}) then {
            [_row] call LL_fnc_sample;
            _dirty = true;
        };
    };
    if (!_survives) then {
        [_row,"Lost"] call LL_fnc_review;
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
if (LL_seatLocks isNotEqualTo []) then {[] call LL_fnc_seatLocks};
[] call LL_fnc_jobs;
if (_dirty || {([west] call BIS_fnc_respawnTickets) != (LL_board select 3)}) then {
    [] call LL_fnc_publish;
};
