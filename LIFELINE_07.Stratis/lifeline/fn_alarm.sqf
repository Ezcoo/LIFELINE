// Client lifetime. Keep phase even while muted so reopening the chart never restarts a beat.
if (!hasInterface) exitWith {};
disableSerialization;
private _alarms = createHashMap;
private _channels = createHashMap;
private _alarm = getMissionPath "sfx\nopulse.ogg";
private _beat = getMissionPath "sfx\beat.ogg";
while {true} do {
    private _now = diag_tickTime;
    private _next = createHashMap;
    private _wanted = [];
    private _pending = [];
    private _display = findDisplay 74040;
    private _target = if (isNull _display) then {[]} else {_display getVariable ["LL_target",[]]};
    {
        private _rate = [_x,player,serverTime] call LL_fnc_monitorRate;
        _x params ["_body","_id"];
        if (_rate > 0) then {
            private _clock = LL_beatClocks getOrDefault [_id,[0,_now]];
            private _result = [_clock select 0,_rate,_now-(_clock select 1)] call LL_fnc_pulse;
            private _sample = _x select 6;
            _next set [_id,[_result select 0,_now]];
            if (_result select 1 && {_target isEqualTo [_id,_body]}) then {
                _display setVariable ["LL_scopeBeat",_now];
            };
            if (LL_audioMode != 2) then {
                private _alerts = [_sample select 2,_sample select 9,serverTime] call LL_fnc_warning;
                {
                    _x params ["_channel","_severity"];
                    _pending pushBack [format ["%1/%2/%3",_id,_body,_channel],_body,_channel,_severity];
                } forEach (_alerts select 2);
            };
            if (LL_audioMode != 2 && {LL_audioMode == 1 || {_target isEqualTo [_id,_body]}} && {_result select 1}) then {
                private _sat = _x select 6 select 2 select 1;
                private _pitch = if (_rate > 165 || {_sat < 85}) then {0.82} else {0.76+0.004*_sat};
                [_body,_beat,LL_toneVolume,LL_monitorRange,_pitch] call LL_fnc_patientSound;
            };
        };
        if (_rate == 0 && {LL_audioMode != 2} && {LL_alarmVolume > 0}) then {
            _wanted pushBack _id;
            private _source = vehicle _body;
            private _old = _alarms getOrDefault [_id,[]];
            // World emitters are stationary. Re-anchor after dragging or loading.
            if (_old isNotEqualTo [] && {(_old select 1) != _source ||
                {_source == _body && {getPosASL _body distance (_old select 2) > 1.5}}}) then {
                stopSound (_old select 0);
                _alarms deleteAt _id;
            };
            if !(_id in _alarms) then {
                private _handle = [_body,_alarm,LL_alarmVolume,LL_warningRange,1,0,true] call LL_fnc_patientSound;
                if (_handle >= 0) then {_alarms set [_id,[_handle,_source,getPosASL _body]]};
            };
        };
    } forEach (LL_board select 0);
    LL_beatClocks = _next;
    {
        if !(_x in _wanted) then {
            stopSound (_alarms get _x select 0);
            _alarms deleteAt _x;
        };
    } forEach (keys _alarms);
    ([_pending,_now,_channels] call LL_fnc_tonePlan) params ["_updated","_starts","_stops"];
    {stopSound _x} forEach _stops;
    _channels = _updated;
    {
        _x params ["_key","_body","_channel","_severity"];
        private _urgent = _severity == 2;
        private _clip = getMissionPath ("sfx\"+_channel+(["_warn.ogg","_critical.ogg"] select _urgent));
        private _handle = [_body,_clip,[LL_warningVolume,LL_criticalVolume] select _urgent,LL_warningRange] call LL_fnc_patientSound;
        (_channels get _key) set [2,_handle];
    } forEach _starts;
    uiSleep 0.03;
};
