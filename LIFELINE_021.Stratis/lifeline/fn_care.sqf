// Called unscheduled from the server handler. Return [changed,feedback].
params ["_actor","_row","_op"];
if (!isServer) exitWith {[false,"Server only."]};
_row params ["_u","_id","_stage","_deadline","_stable","_label","_wounds","_exam","_arrest","_cpr"];
private _vehicle = vehicle _actor;
private _ground = _vehicle == _actor;
if (_ground && {vehicle _u != _u || {_actor distance _u > 4}}) exitWith {[false,"Get beside the unloaded patient."]};
if (!_ground && {vehicle _u != _vehicle || {!alive _vehicle} || {driver _vehicle == _actor && {abs speed _vehicle > 2 || {!isTouchingGround _vehicle}}}}) exitWith {
    [false,"Ride with this patient. Drivers must park before giving care."];
};
private _options = [_row] call LL_fnc_options;
// Preview the exact same preconditions on hold start. The server spends a
// charge and changes the case only when the resuscitation hold completes.
private _preview = _op == "charge";
if (_preview) then {_op = "resuscitate"};
private _idx = _options findIf {(_x select 0) == _op};
if (_idx < 0) exitWith {[false,"Care changed. Check the case board."]};
if ((_options select _idx select 4) && {!(_actor getUnitTrait "Medic")}) exitWith {[false,"Medic required."]};
if (_op == "examine") exitWith {
    _row set [7,true];
    [true,[_row] call LL_fnc_summary]
};
if (_op == "cpr") exitWith {
    _row set [9,true];
    _row set [3,_deadline + LL_cprBonus];
    [true,format ["CPR complete. +%1 seconds. Continue care.",LL_cprBonus]]
};
private _slot = ["airway","resuscitate"] find _op;
private _stock = +(_actor getVariable ["LL_stock",LL_supplies]);
if (_slot >= 0 && {_stock select _slot <= 0}) exitWith {[false,"Out of supplies. Refill at a supply crate."]};
if (_preview) exitWith {[true,""]};
if (_op == "bandage" && {!("FirstAidKit" in items _actor)}) exitWith {[false,"First Aid Kit needed. Check the supply crate."]};
if (_slot >= 0) then {
    _stock set [_slot,(_stock select _slot)-1];
    _actor setVariable ["LL_stock",_stock,true];
} else {
    ["kit",_actor] remoteExecCall ["LL_fnc_effect",owner _actor];
};
switch (_op) do {
    case "airway": {_wounds = _wounds - ["air"]};
    case "bandage": {_wounds = _wounds - ["bleed"]};
    case "resuscitate": {_arrest = false};
};
_row set [6,_wounds];
_row set [8,_arrest];
if (!_arrest && {_wounds isEqualTo []}) exitWith {
    _row set [4,true];
    _row set [3,serverTime + LL_stableTime];
    [true,format ["Stable for %1 seconds.",LL_stableTime]]
};
if (!_arrest) then {_row set [3,_deadline + LL_partialBonus]};
[true,[_row] call LL_fnc_summary]
