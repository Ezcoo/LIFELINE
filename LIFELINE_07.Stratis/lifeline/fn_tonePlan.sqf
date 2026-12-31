// Per patient and measurement: [severity, window start, handle, clip end].
// A release stays pending until played. Repeats keep the original 4s / 10s clock.
params ["_pending","_now","_previous"];
private _next = createHashMap;
private _start = [];
private _stop = [];
private _waiting = [];
private _end = -10;
{
    _x params ["_key","_body","_channel","_severity"];
    if !(_key in _next) then {
        private _old = _previous getOrDefault [_key,[]];
        if (_old isEqualTo [] || {_old select 0 != _severity}) then {
            _old = [_severity,_now,-1,-10];
        };
        _next set [_key,_old];
        private _urgent = _severity == 2;
        private _duration = [0.96,[1.44,1.53] select (_channel == "bp")] select _urgent;
        private _period = [10,4] select _urgent;
        private _finish = _old select 3;
        if (_finish > _end) then {_end = _finish};
        if (_now >= (_old select 1) && {_now >= _finish}) then {
            private _due = _old select 1;
            // Skip missed windows after a long frame stall, never replay a backlog.
            private _deadline = _due + (1+floor ((_now-_due)/_period))*_period;
            _waiting pushBack [_deadline,-_severity,_forEachIndex,_duration];
        };
    };
} forEach _pending;
{
    _y params ["_level","_due","_handle","_finish"];
    if (_handle >= 0 && {_now < _finish} && {
        !(_x in _next) || {(_next get _x) select 0 != _level}
    }) then {_stop pushBack _handle};
} forEach _previous;
if (_waiting isEqualTo []) exitWith {[_next,_start,_stop]};
_waiting sort true;
// Test every deadline in order. Spend spare time on gaps, then compress
// start spacing only when back-to-back clips would miss a deadline.
private _launch = _end+0.24;
private _total = 0;
{
    _x params ["_deadline","_priority","_index","_length"];
    _total = _total+_length;
    private _slack = _deadline-_end-_total;
    private _spacing = _slack / (_forEachIndex+1);
    _launch = _launch min (_end+_spacing);
} forEach _waiting;
if (_now >= _launch) then {
    (_waiting select 0) params ["_deadline","_priority","_index","_length"];
    private _item = _pending select _index;
    _next set [_item select 0,[_item select 3,_deadline,-1,_now+_length]];
    _start pushBack _item;
};
[_next,_start,_stop]
