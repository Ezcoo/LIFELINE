if (!isServer) exitWith {};
private _dirty = false;
for "_i" from ((count LL_cases)-1) to 0 step -1 do {
    private _row = LL_cases select _i;
    _row params ["_unit","_id","_phase","_until","_stable","_label"];
    private _gone = _phase == "PLAYER" && {!isPlayer _unit};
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
