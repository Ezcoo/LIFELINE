// Server-owned AI only. Leave the survival clock and all treatment flags alone.
params ["_row",["_actor",objNull],["_mode",""]];
if (!isServer) exitWith {};
private _body = _row select 0;
if (_mode == "") exitWith {
    _row set [10,[objNull,""]];
    if (isNull _body) exitWith {};
    private _old = attachedTo _body;
    detach _body;
    _body enableAI "ANIM";
    if (alive _body) then {
        if (!isNull _old) then {
            // Leave extra clearance if the rescuer has just mounted a vehicle.
            private _range = if (vehicle _old == _old) then {1.6} else {5};
            _body setPosATL (_old getPos [_range,getDir _old + 90]);
        };
        _body switchMove "";
        _body setUnconscious true;
    };
};
private _carry = _mode == "carry";
_row set [10,[_actor,_mode]];
_body setUnconscious false;
_body disableAI "ANIM";
if (_carry) then {
    // Keep the casualty aligned with the rescuer's shoulders on uneven ground.
    _body attachTo [_actor,LL_carryOffset,"LeftShoulder"];
    _body setDir LL_carryYaw;
    _body switchMove "AinjPfalMstpSnonWnonDf_carried_dead";
} else {
    _body attachTo [_actor,[0,1.15,0.05]];
    _body setDir 180;
    _body switchMove "AinjPpneMrunSnonWnonDb_still";
};
