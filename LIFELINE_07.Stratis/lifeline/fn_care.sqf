// Server completion. Interventions alter independent terms in the simulation.
params ["_actor","_r","_entry",["_limb",0]];
_entry params ["_op","_title","_seconds","_slot","_medic"];
if (_medic && {!(_actor getUnitTrait "Medic")}) exitWith {"Medic required"};
private _lineError = [_r,_op] call LL_fnc_lineCheck;
if (_lineError != "") exitWith {_lineError};
private _stock = +(_actor getVariable ["LL_stock",LL_supplies]);
if (_slot >= 0 && {_stock select _slot < 1}) exitWith {"Supply depleted"};
if (_slot == -2 && {!("FirstAidKit" in items _actor)}) exitWith {"No First Aid Kit"};
private _m = _r select 13;
private _s = _r select 6;
private _now = serverTime;
private _id = _r select 1;
private _body = _r select 0;
private _wasArrest = _r select 8;
private _ready = _r select 11;
if (_op == "arm" && {_ready select 1 > _now}) exitWith {"Already charged"};
if (_op == "resuscitate" && {_ready select 0 != _actor || {_ready select 1 <= _now}}) exitWith {"Charge unavailable"};
if (_slot >= 0) then {
    _stock set [_slot,(_stock select _slot)-1];
    _actor setVariable ["LL_stock",_stock,true];
};
if (_slot == -2) then {["kit",_actor] remoteExecCall ["LL_fnc_effect",owner _actor]};
// Public equipment follows the case across body replacements. No inventory
// or hidden injury data is needed to reconstruct the scene on late join.
private _gear = _s select 14;
if (_op in ["monitor","arm"]) then {_gear set [0,true]};
if (_op in (["examine","cuff","bandage","tourniquet","airway","seal","vent","oxygen","warm","cpr"] + LL_drugOps + LL_bagOps)) then {_gear set [1,true]};
if (_op == "bandage") then {_gear set [2,true]};
if (_op == "warm") then {_gear set [3,true]};
if (_op in LL_drugOps) then {_gear set [4,_now+25]};
private _tour = _m get "tour";
private _strap = _op == "bandage" || {_op == "tourniquet" && {_tour select _limb < 0}} || {_op == "loosen" && {_tour select _limb >= 0}};
private _dress = _m get "dressing";
if (_op in ["tourniquet","loosen","bandage"]) then {_title = _title+" / "+(LL_limbs select _limb)};
switch (_op) do {
    case "cuff": {_s set [13,[]]};
    case "monitor": {_s set [4,true]};
    case "bandage": {_dress set [_limb,(_dress select _limb)*0.16]};
    case "tourniquet": {if (_tour select _limb < 0) then {_tour set [_limb,_now]; _m set ["pain",(_m get "pain")+15]}};
    case "loosen": {_tour set [_limb,-1]};
    case "airway": {_m set ["airway",1]};
    case "seal": {_m set ["seal",1]};
    case "oxygen": {_m set ["gas",_now+90]};
    case "vent": {_m set ["vent",_now+28]};
    case "warm": {_m set ["warm",1]};
    case "fluid"; case "blood"; case "plasma": {
        private _i = LL_bagOps find _op;
        _m set ["line",[_i,LL_bags select _i select 2,2]];
    };
    case "pauseIV"; case "slowIV"; case "normalIV"; case "fastIV": {
        (_m get "line") set [2,LL_lineOps find _op];
    };
    case "discardIV": {_m set ["line",[]]};
    case "pain"; case "calm"; case "pressor"; case "stim"; case "damp": {
        private _i = LL_drugOps find _op;
        private _pending = _m get "pending";
        _pending set [_i,(_pending select _i)+1];
    };
    case "cpr": {_m set ["cpr",_now+22]};
    case "arm": {_r set [11,[_actor,_now+LL_readyTime]]};
    case "resuscitate": {
        _r set [11,[objNull,0]];
        if (_m get "rhythm" in ["VF","VT"]) then {
            _m set ["rhythm","SINUS"];
            _m set ["strain",0];
            _m set ["reserve",(_m get "reserve") max LL_recoveryReserve];
            if (_wasArrest) then {_m set ["post",1]};
            _r set [8,false];
        } else {
            // A failed discharge costs a small fraction, never grants reserve.
            _m set ["reserve",(_m get "reserve")*0.92];
        };
    };
    case "tag1"; case "tag2"; case "tag3"; case "tag4": {_s set [6,parseNumber (_op select [3,1])]};
};
if (_strap) then {["sfx",["velcro",_id,_body,_actor]] remoteExecCall ["LL_fnc_effect",0]};
[_r,0,_now] call LL_fnc_step;
if (_op in ["examine","monitor","cuff"]) then {[_r,_op == "examine",true] call LL_fnc_sample};
if (_s select 4 && {_wasArrest != (_r select 8)} && {!(_op in ["examine","monitor","cuff"])}) then {[_r] call LL_fnc_sample};
if (_op == "resuscitate") then {
    private _cue = if (!(_r select 8) && {(_ready select 1) > _now} && {_wasArrest}) then {"success"} else {"cancel"};
    ["sfx",[_cue,_id,_body,_actor]] remoteExecCall ["LL_fnc_effect",0];
};
if !(_op in ["examine","arm","tag1","tag2","tag3","tag4","cuff","monitor"]) then {
    private _events = _m get "events";
    _events pushBack [_now,_title];
    if (count _events > 48) then {_events deleteAt 0};
};
[_r,format ["%1    /    %2",_title,name _actor]] call LL_fnc_record;
_title + " completed"
