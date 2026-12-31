// One active procedure per responder. Validate proximity continuously and spend supplies only on completion.
for "_i" from (count LL_jobs-1) to 0 step -1 do {
    (LL_jobs select _i) params ["_a","_r","_body","_entry","_end","_vehicle","_human","_limb"];
    private _id = _r select 1;
    private _valid = (!_human || {isPlayer _a}) && {(_r select 0) == _body} && {vehicle _body == _vehicle} &&
        {LL_cases findIf {(_x select 1) == _id} >= 0} && {[_a,_r] call LL_fnc_canTreat} &&
        {LL_cases findIf {(_x select 0) == _a || {(_x select 10 select 0) == _a}} < 0};
    if (!_valid || {serverTime >= _end}) then {
        LL_jobs deleteAt _i;
        private _msg = "Interrupted";
        if (_valid) then {
            _msg = [_a,_r,_entry,_limb] call LL_fnc_care;
            [] call LL_fnc_publish;
        } else {
            if (_entry select 0 == "cuff") then {
                (_r select 6) set [13,[]];
                [] call LL_fnc_publish;
            };
            if (_entry select 0 == "arm") then {["sfx",["cancel",_id,_body,_a]] remoteExecCall ["LL_fnc_effect",0]};
        };
        if (!isNull _a) then {
            _a setVariable ["LL_job",[],true];
            ["msg",format ["Case %1 / %2",_id,_msg]] remoteExecCall ["LL_fnc_effect",owner _a];
        };
    };
};
