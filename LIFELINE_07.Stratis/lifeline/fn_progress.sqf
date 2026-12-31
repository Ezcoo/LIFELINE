// Create before the tab controls so tab cleanup never removes this strip.
disableSerialization;
params ["_display",["_hud",false]];
private _scale = (safeZoneW / 1.38) min (safeZoneH / 1.06);
private _width = (if (_hud) then {0.64} else {1.24})*_scale;
private _left = 0.5-_width/2;
private _top = if (_hud) then {safeZoneY+safeZoneH-0.13*_scale} else {0.5+0.464*_scale};
private _h = 0.012*_scale;
private _track = _display ctrlCreate ["RscText",-1];
private _fill = _display ctrlCreate ["RscText",-1];
_track ctrlSetBackgroundColor [0.11,0.22,0.26,1];
_fill ctrlSetBackgroundColor [0.35,0.93,0.73,1];
private _caption = controlNull;
private _parts = [_track,_fill];
if (_hud) then {
    _caption = _display ctrlCreate ["RscText",-1];
    _caption ctrlSetBackgroundColor [0.02,0.05,0.075,0.94];
    _caption ctrlSetFontHeight (0.03*_scale);
    _parts pushBack _caption;
};
{_x ctrlShow false} forEach _parts;
[_display,_hud,_left,_top,_width,_h,_track,_fill,_caption,_parts] spawn {
    disableSerialization;
    params ["_d","_hud","_x0","_y0","_width","_h","_track","_fill","_caption","_parts"];
    private _shown = false;
    while {!isNull _d && {!isNull _track}} do {
        private _job = player getVariable ["LL_job",[]];
        private _visible = count _job >= 4 && {alive player} && {!_hud || {!dialog && {!visibleMap}}};
        if (_visible) then {
            _job params ["_id","_title","_end","_start"];
            private _fraction = (0 max ((serverTime-_start)/((_end-_start) max 0.01))) min 1;
            if (!_shown) then {
                _track ctrlSetPosition [_x0,_y0,_width,_h];
                _track ctrlCommit 0;
                if (_hud) then {
                    _caption ctrlSetPosition [_x0,_y0-4*_h,_width,4*_h];
                    _caption ctrlCommit 0;
                };
            };
            _fill ctrlSetPosition [_x0,_y0,_width*_fraction,_h];
            _fill ctrlCommit 0;
            if (_hud) then {_caption ctrlSetText format ["  #%1    %2    /    %3%4",_id,_title,floor (_fraction*100),"%"]};
        };
        if (_shown != _visible) then {{_x ctrlShow _visible} forEach _parts; _shown = _visible};
        uiSleep (if (_visible) then {0.035} else {0.10});
    };
};
