// Check approach and vehicle progress on the existing half-second server tick.
{
    private _v = _x;
    private _op = _v getVariable ["LL_drive",""];
    private _d = _v getVariable ["LL_driver",objNull];
    private _mode = _v getVariable ["LL_emergency",0];
    if (_op == "" && {_mode == 0}) then {continue};
    if (!alive _d || {driver _v != _d}) then {
        [_v,0] call LL_fnc_emergency;
        _v setVariable ["LL_drive","",true];
        continue
    };
    private _route = _v getVariable "LL_route";
    _route params ["_id","_goal","_last","_since","_tries"];
    // A parked scene can outlive its call. A return without a patient is quiet.
    if (_op == "" || {_mode == 2 && {_op == "driveHome"}}) then {
        if (LL_cases findIf {_x select 1 == _id && {vehicle (_x select 0) == _v || {_op == "" && {vehicle (_x select 0) == (_x select 0)}}}} < 0) then {
            [_v,0] call LL_fnc_emergency;
        };
    };
    if (_op == "") then {continue};
    private _home = _op == "driveHome";
    private _dist = _v distance2D _goal;
    private _scene = false;
    private _stop = {
        [_v,[0,1] select _scene] call LL_fnc_emergency;
        doStop _d;
        _d forceSpeed 0;
        _v setVariable ["LL_drive","",true];
        ["msg",(_v getVariable "LL_callsign")+" / "+_this] remoteExecCall ["LL_fnc_effect",0];
    };
    if (!canMove _v || {crew _v findIf {_x in (call LL_crew)} < 0} || {!_home && {LL_cases findIf {_x select 1 == _id && {vehicle (_x select 0) == (_x select 0)}} < 0}}) then {
        "Trip cancelled." call _stop;
        continue
    };
    // Aim inside direct loading range. If scenery blocks the last few metres,
    // hold nearby so a medic can still approach on foot.
    if (_dist <= ([LL_loadRange-0.5,LL_radius-2] select _home) || {!_home && {_dist < 18} && {serverTime-_since > 5}}) then {
        _scene = !_home;
        (["At pickup. Holding for the crew.","At hospital. Admit the patient once parked."] select _home) call _stop;
        continue
    };
    _v limitSpeed (if (_dist < 38) then {14} else {if (_dist < 75) then {30} else {65}});
    if (_v distance2D _last > 3) then {
        _route set [2,getPosATL _v];
        _route set [3,serverTime];
        _route set [4,0];
    } else {
        if (serverTime-_since > 18) then {
            if (_tries >= 2) then {
                "Path blocked. Reissue the order or dismiss the driver and take over." call _stop;
            } else {
                _d doMove _goal;
                _route set [3,serverTime];
                _route set [4,_tries+1];
            };
        };
    };
} forEach LL_fleet;
