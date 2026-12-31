// One local recording per audible case. Late listeners join partway through.
if (!hasInterface) exitWith {};
private _playing = [];
private _file = getMissionPath "sfx\bp_monitor.ogg";
while {true} do {
    private _wanted = [];
    if (LL_tones && {LL_cuffVolume > 0} && {alive player} && {lifeState player != "INCAPACITATED"}) then {
        private _veh = vehicle player;
        {
            private _cycle = _x select 6 select 13;
            private _u = _x select 0;
            if (count _cycle > 0 && {serverTime < (_cycle select 1)} && {alive _u} && {
                if (_veh == player) then {vehicle _u == _u && {player distance _u <= 4}} else {vehicle _u == _veh}
            }) then {
                _wanted pushBack [_x select 1,_cycle select 0];
            };
        } forEach (LL_board select 0);
    };
    for "_i" from (count _playing-1) to 0 step -1 do {
        (_playing select _i) params ["_key","_sound"];
        if !(_key in _wanted) then {
            if (serverTime < (_key select 1)+LL_cuffDuration) then {stopSound _sound};
            _playing deleteAt _i;
        };
    };
    {
        private _key = _x;
        private _offset = 0 max (serverTime-(_key select 1));
        if (_offset < LL_cuffDuration && {_playing findIf {(_x select 0) isEqualTo _key} < 0}) then {
            private _sound = playSoundUI [_file,LL_cuffVolume,1,true,_offset,false];
            if (_sound >= 0) then {_playing pushBack [_key,_sound]};
        };
    } forEach _wanted;
    uiSleep 0.08;
};
