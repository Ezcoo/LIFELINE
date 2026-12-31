// These effects must run on the player's machine, including the listen host.
if (!isRemoteExecuted || {remoteExecutedOwner != 2}) exitWith {};
params ["_mode","_arg"];
if (_mode == "seatLock") exitWith {
    _arg params ["_veh","_seat","_lock"];
    if (local _veh) then {_veh lockCargo [_seat,_lock]};
};
if (!hasInterface) exitWith {};
if (_mode == "diagnostics") exitWith {
    private _display = findDisplay 74040;
    if (!isNull _display && {(_display getVariable ["LL_target",[]]) isEqualTo (_arg select [0,2])}) then {
        _display setVariable ["LL_reply",_arg];
    };
};
if (_mode == "sfx") exitWith {_arg call LL_fnc_sfx};
if (_mode == "msg") exitWith { systemChat ("LIFELINE  /  " + _arg) };
if (_arg != player || {!local _arg} || {!alive _arg}) exitWith {};
switch (_mode) do {
    case "kit": {_arg removeItem "FirstAidKit"};
    case "down": {
        _arg setVariable ["LL_pending",0];
        _arg setUnconscious true;
    };
    case "shuttle": {_arg setPosATL (LL_spawn getPos [random 2,random 360])};
    case "base";
    case "revive": {
        if (_mode == "base") then {
            cutText ["MEDEVAC HANDOFF    /    Returning to base","BLACK FADED",0];
            _arg setPosATL (LL_base getPos [random 2,random 360]);
        };
        _arg setDamage 0;
        _arg setUnconscious false;
        _arg setVariable ["LL_pending",0];
        if (_mode == "base") then {
            [] spawn {sleep LL_returnDelay; cutText ["Reinforced at the field hospital","BLACK IN",1]};
        };
    };
};
