// Server-owned AI only. Leave the survival clock and all treatment flags alone.
params ["_row",["_actor",objNull],["_mode",""],["_mounted",objNull]];
if (!isServer) exitWith {};
private _body = _row select 0;
if (_mode == "") exitWith {
    private _old = _row select 10 select 0;
    if (!isNull _old && {vehicle _old != _old}) then {_mounted = vehicle _old};
    _row set [10,[objNull,""]];
    if (isNull _body) exitWith {};
    detach _body;
    _body enableAI "ANIM";
    if (alive _body) then {
        if (!isNull _mounted) exitWith {
            // A carried animation can survive detach when the rescuer changes
            // seats. Restore a clean incapacitated body on the boarding side.
            private _pos = _body getVariable ["LL_onFoot",getPosATL _body];
            private _empty = _pos findEmptyPosition [0,6,"B_Soldier_F"];
            if (_empty isNotEqualTo [] && {!surfaceIsWater _empty}) then {_pos = _empty};
            private _fresh = [_pos,_body] call LL_fnc_patient;
            if (alive _fresh) then {
                _fresh setDamage (damage _body);
                _fresh setUnconscious true;
                _row set [0,_fresh];
                deleteVehicle _body;
            } else {
                _body setPosATL _pos;
                _body switchMove "Unconscious";
                _body setUnconscious true;
            };
            if (!isNull _old) then {
                ["msg","Patient set down outside. Use Load to bring them aboard."] remoteExecCall ["LL_fnc_effect",owner _old];
            };
        };
        // An empty switchMove resets to standing even when lifeState is
        // already INCAPACITATED. Enter the ground pose in the detach frame.
        private _ground = if (isNull _old) then {
            _body getVariable ["LL_onFoot",getPosATL _body]
        } else {_old getPos [1.6,getDir _old + 90]};
        _body setPosATL _ground;
        _body switchMove "Unconscious";
        _body setUnconscious true;
    };
};
private _carry = _mode == "carry";
_body setVariable ["LL_onFoot",getPosATL _actor];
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
