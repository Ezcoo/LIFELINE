// Bucket by measurement time, preserving excursions and skipping gaps.
// Each lane holds [min,max] or [] in each column. Cuff time is independent.
params ["_points","_now","_window","_width"];
private _lanes = [];
for "_i" from 0 to 3 do {
    private _lane = [];
    for "_j" from 1 to _width do {_lane pushBack []};
    _lanes pushBack _lane;
};
{
    private _point = _x;
    {
        private _at = _point select ([0,5] select (_forEachIndex == 2));
        private _age = _now-_at;
        if (_at >= 0 && {_age >= 0} && {_age <= _window}) then {
            private _idx = 0 max (_width-1-floor (_width*_age/_window));
            private _val = _point select (_forEachIndex+1);
            private _cell = _x select _idx;
            if (_cell isEqualTo []) then {_x set [_idx,[_val,_val]]} else {
                _cell set [0,_val min (_cell select 0)];
                _cell set [1,_val max (_cell select 1)];
            };
        };
    } forEach _lanes;
} forEach _points;
_lanes
