if (LL_live) exitWith {[] call LL_fnc_liveTick};
if (LL_course select 1 != "active") exitWith {};
LL_course params ["_level","","_id","_done"];
private _idx = LL_cases findIf {_x select 1 == _id};
if (_idx < 0) exitWith {
    if ("admit" in _done) then {
        if (LL_beds findIf {_x select 0 == _id} < 0) then {[_id,"saved"] call LL_fnc_track};
    } else {
        LL_course set [1,"lost"];
        publicVariable "LL_course";
    };
};
private _r = LL_cases select _idx;
private _task = _r select 12;
if ("assign" in _done && {!("load" in _done)} && {count _task < 2 || {isNull (_task select 1)}}) then {
    _done deleteAt (_done find "assign");
    publicVariable "LL_course";
};
private _m = _r select 13;
if ("bleed" in _done && {!("convert" in _done)} && {_m get "external" >= 0.1}) then {
    {private _pos = _done find _x; if (_pos >= 0) then {_done deleteAt _pos}} forEach ["bleed","check"];
    publicVariable "LL_course";
};
if (selectMax (_m get "delivered") > 0) then {[_id,"flow"] call LL_fnc_track};
if (_level == 2 && {!(_r select 8)}) then {[_id,"pulse"] call LL_fnc_track};
private _u = _r select 0;
if (vehicle _u != _u) then {[_id,"load"] call LL_fnc_track};
if ("cabin" in _done && {vehicle _u distance2D LL_hospital <= LL_radius} && {vehicle _u == _u || {isTouchingGround vehicle _u && {vectorMagnitude velocity vehicle _u < 0.55}}}) then {
    [_id,"arrival"] call LL_fnc_track;
};
