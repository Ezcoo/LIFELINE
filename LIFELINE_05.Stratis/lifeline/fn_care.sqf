// Server completion. Interventions alter independent terms in the simulation.
params ["_actor","_r","_entry",["_limb",0]];
_entry params ["_op","_title","_seconds","_slot","_medic"];
if (_medic && {!(_actor getUnitTrait "Medic")}) exitWith {"Medic required"};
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
private _tour = _m get "tour";
private _dress = _m get "dressing";
if (_op in ["tourniquet","loosen","bandage"]) then {_title = _title+" / "+(LL_limbs select _limb)};
switch (_op) do {
    case "monitor": {_s set [4,true]};
    case "bandage": {_dress set [_limb,(_dress select _limb)*0.16]};
    case "tourniquet": {if (_tour select _limb < 0) then {_tour set [_limb,_now]; _m set ["pain",(_m get "pain")+15]}};
    case "loosen": {_tour set [_limb,-1]};
    case "airway": {_m set ["airway",1]};
    case "seal": {_m set ["seal",1]};
    case "oxygen": {_m set ["gas",_now+90]};
    case "vent": {_m set ["vent",_now+28]};
    case "fluid": {_m set ["fluid",(_m get "fluid")+16]};
    case "blood": {_m set ["blood",(_m get "blood")+20]};
    case "warm": {_m set ["warm",1]};
    case "pain": {_m set ["drug",(_m get "drug")+1]};
    case "cpr": {_m set ["cpr",_now+22]};
    case "arm": {_r set [11,[_actor,_now+LL_readyTime]]};
    case "resuscitate": {
        _r set [11,[objNull,0]];
        if (_m get "rhythm" in ["VF","VT"]) then {
            _m set ["rhythm","SINUS"];
            _m set ["strain",0];
            _m set ["reserve",(_m get "reserve") max 45];
            _r set [8,false];
        } else {
            _m set ["reserve",5 max ((_m get "reserve")-12)];
        };
    };
    case "tag1"; case "tag2"; case "tag3"; case "tag4": {_s set [6,parseNumber (_op select [3,1])]};
};
[_r,0,_now] call LL_fnc_step;
if (_op in ["examine","monitor","cuff"]) then {[_r,_op == "examine",true] call LL_fnc_sample};
if (_op == "resuscitate") then {
    private _cue = if (!(_r select 8) && {(_ready select 1) > _now} && {_wasArrest}) then {"success"} else {"cancel"};
    ["sfx",[_cue,_id,_body,_actor]] remoteExecCall ["LL_fnc_effect",0];
};
[_r,format ["%1    /    %2",_title,name _actor]] call LL_fnc_record;
_title + " completed"
