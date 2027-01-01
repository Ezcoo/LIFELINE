// Join an active cycle at its current position after moving or entering a vehicle.
if (!hasInterface) exitWith {};
private _playing = createHashMap;
private _file = getMissionPath "sfx\bp_monitor_1.ogg";
while {true} do {
    private _wanted = [];
    {
        private _cycle = _x select 6 select 13;
        _x params ["_body","_id"];
        if (LL_audioMode != 2 && {LL_cuffVolume > 0} && {_cycle isNotEqualTo []} && {serverTime < (_cycle select 1)} &&
            {([_body,player,LL_cuffRange] call LL_fnc_audioRoute) > 0}) then {
            private _start = _cycle select 0;
            private _offset = 0 max (serverTime-_start);
            private _source = vehicle _body;
            if (_offset < LL_cuffDuration) then {
                _wanted pushBack _id;
                private _old = _playing getOrDefault [_id,[]];
                if (_old isNotEqualTo [] && {(_old select 1) != _source || {(_old select 3) != _start} ||
                    {_source == _body && {getPosASL _body distance (_old select 2) > 1.5}}}) then {
                    stopSound (_old select 0);
                    _playing deleteAt _id;
                };
                if !(_id in _playing) then {
                    private _sound = [_body,_file,LL_cuffVolume,LL_cuffRange,1,_offset] call LL_fnc_patientSound;
                    if (_sound >= 0) then {_playing set [_id,[_sound,_source,getPosASL _body,_start]]};
                };
            };
        };
    } forEach (LL_board select 0);
    {
        if !(_x in _wanted) then {
            private _old = _playing deleteAt _x;
            if (serverTime < (_old select 3)+LL_cuffDuration) then {stopSound (_old select 0)};
        };
    } forEach (keys _playing);
    uiSleep 0.08;
};
