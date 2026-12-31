// Same local reader for the scroll menu and chart. No access to hidden injuries.
disableSerialization;
params ["_d","_id","_body","_scale","_make"];
private _before = allControls _d;
private _topics = [] call LL_fnc_topics;
private _nav = ["RscListbox",310,0.03,0.16,0.366,0.63,"",_white,_panel] call _make;
["RscText",-1,0.026,0.096,0.37,0.05,"FIELD REFERENCE",_mint] call _make;
private _heading = ["RscText",-1,0.414,0.09,0.86,0.062,"",_mint] call _make;
_heading ctrlSetFontHeight (0.04*_scale);
private _cards = [];
for "_i" from 0 to 2 do {
    private _y = 0.16+0.216*_i;
    ["RscText",-1,0.42,_y,0.85,0.198,"",_white,_panel] call _make;
    ["RscText",-1,0.42,_y,0.005,0.198,"",_white,if (_i == 0) then {_mint} else {[0.25,0.52,0.62,1]}] call _make;
    private _lines = [];
    for "_j" from 0 to 3 do {
        private _line = ["RscText",-1,0.438,_y+0.006+_j*0.046,0.818,0.046,"",if (_j == 0) then {_gold} else {_white}] call _make;
        _lines pushBack _line;
    };
    _cards pushBack _lines;
};
private _counter = ["RscText",-1,0.025,0.8,0.37,0.045,"",_mint] call _make;
private _prev = ["RscButton",311,0.03,0.858,0.175,0.07,"PREV",_white,_panel] call _make;
private _next = ["RscButton",312,0.22,0.858,0.176,0.07,"NEXT",_mint,_panel] call _make;
["RscText",-1,0.414,0.813,0.857,0.054,"Game mechanics only. Not a clinical reference.",_gold] call _make;
private _status = ["RscText",-1,0.414,0.872,0.855,0.06,"",_white] call _make;
{
    _x ctrlAddEventHandler ["ButtonClick",{
        private _c = _this select 0;
        private _list = (ctrlParent _c) displayCtrl 310;
        _list lbSetCurSel ((lbCurSel _list)+([-1,1] select (ctrlIDC _c == 312)));
    }];
} forEach [_prev,_next];
{_nav lbAdd format [" %1   %2",if (_forEachIndex < 9) then {"0"+str (_forEachIndex+1)} else {str (_forEachIndex+1)},_x select 0]} forEach _topics;
_nav lbSetCurSel (missionNamespace getVariable ["LL_lastTopic",0]);
private _owned = (allControls _d)-_before;
private _last = -1;
while {!isNull _d && {_d getVariable "LL_page" == 5} && {alive player} && {lifeState player != "INCAPACITATED"}} do {
    if (_id >= 0 && {(LL_board select 0) findIf {(_x select 1) == _id && {(_x select 0) == _body} && {[player,_x] call LL_fnc_canTreat}} < 0}) exitWith {_d setVariable ["LL_page",0]};
    private _i = lbCurSel _nav;
    if (_i >= 0 && {_i != _last}) then {
        _last = _i;
        LL_lastTopic = _i;
        (_topics select _i) params ["_short","_title","_sections"];
        _heading ctrlSetText _title;
        _prev ctrlEnable (_i > 0);
        _next ctrlEnable (_i < count _topics-1);
        _counter ctrlSetText format ["TOPIC   %1   /   %2",_i+1,count _topics];
        {
            private _controls = _cards select _forEachIndex;
            {
                private _c = _controls select _forEachIndex;
                private _size = 0.031*_scale;
                _c ctrlSetFontHeight _size;
                _c ctrlSetText _x;
                private _width = ctrlTextWidth _c;
                if (_width > 0.79*_scale) then {_c ctrlSetFontHeight (_size*0.79*_scale/_width)};
            } forEach _x;
        } forEach _sections;
    };
    private _job = player getVariable ["LL_job",[]];
    _status ctrlSetText (if (count _job > 0) then {format ["#%1    %2    /    %3 s",_job select 0,_job select 1,0 max ceil ((_job select 2)-serverTime)]} else {
        if (_id >= 0) then {"Patient simulation continues while you read."} else {"Select a topic or use Prev and Next."}
    });
    uiSleep 0.1;
};
if (!isNull _d) then {{ctrlDelete _x} forEach _owned};
