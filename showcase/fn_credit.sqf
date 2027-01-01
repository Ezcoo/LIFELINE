if (LL_live) exitWith {};
// Called after fn_care accepts the operation, never from a UI click.
params ["_r","_actor","_op","_limb","_wasArrest"];
_r params ["_body","_id"];
if (_id != LL_course select 2) exitWith {};
private _m = _r select 13;
private _done = LL_course select 3;
private _key = switch (_op) do {
    case "examine": {if ("bleed" in _done && {"exam" in _done}) then {"check"} else {"exam"}};
    case "monitor"; case "warm"; case "seal"; case "pain": {_op};
    case "cpr": {if (_wasArrest) then {"cpr"} else {""}};
    case "bandage"; case "tourniquet": {
        if ((_m get "limbs") select _limb > 0 && {_m get "external" < 0.1}) then {"bleed"} else {""}
    };
    case "tag1"; case "tag2"; case "tag3"; case "tag4": {"tag"};
    case "oxygen"; case "vent": {"air"};
    default {""};
};
if (_op == "loosen") then {[] call LL_fnc_courseTick};
if (_key != "") then {[_id,_key,_actor] call LL_fnc_track};
if (LL_course select 0 == 2 && {_wasArrest} && {!(_r select 8)}) then {[_id,"pulse",_actor] call LL_fnc_track};
private _allowed = [["cuff"],["vent","oxygen"],["examine"]] select (LL_course select 0);
if (_op in _allowed && {vehicle _body != _body} && {vehicle _actor == vehicle _body} && {vehicle _body distance2D LL_pickup >= 50}) then {
    [_id,"cabin",_actor] call LL_fnc_track;
};
if (LL_jobs findIf {(_x select 1 select 1) == _id && {_x select 0 != _actor} && {[_x select 0,_r] call LL_fnc_canTreat}} >= 0) then {
    [_id,"team",_actor] call LL_fnc_track;
};
