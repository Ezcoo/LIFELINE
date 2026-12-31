// Local chart and training review. The case ID and body must both match.
disableSerialization;
params [["_id",-1],["_body",objNull]];
if (!hasInterface || {dialog} || {!alive player} || {lifeState player == "INCAPACITATED"}) exitWith {};
if !(createDialog "LL_Medical") exitWith {systemChat "Chart unavailable"};
private _d = findDisplay 74040;
private _mint = [0.39,0.91,0.75,1];
private _gold = [1,0.78,0.39,1];
private _white = [0.93,0.96,1,1];
private _panel = [0.075,0.13,0.17,1];
private _scale = (safeZoneW / 1.38) min (safeZoneH / 1.06);
private _make = {
    params ["_class","_id","_x0","_y0","_w","_h",["_text",""],["_fg",_white],["_bg",[0,0,0,0]]];
    private _c = _d ctrlCreate [_class,_id];
    _c ctrlSetPosition [0.5+(_x0-0.65)*_scale,0.5+(_y0-0.49)*_scale,_w*_scale,_h*_scale];
    _c ctrlSetBackgroundColor _bg;
    _c ctrlSetTextColor _fg;
    if (_class != "RscPicture") then {_c ctrlSetFontHeight (0.032*_scale)};
    if (_text != "") then {_c ctrlSetText _text};
    _c ctrlCommit 0;
    _c
};
["RscText",-1,0,0,1.30,0.98,"",_white,[0.02,0.05,0.075,0.98]] call _make;
["RscText",-1,0,0,1.30,0.008,"",_white,_mint] call _make;

private _close = ["RscButton",30,1.08,0.024,0.19,0.055,"CLOSE",_white,_panel] call _make;
_close ctrlAddEventHandler ["ButtonClick",{closeDialog 0}];
private _title = ["RscText",31,0.025,0.02,1.03,0.065,"LIFELINE    /    CASE DEBRIEF",_mint] call _make;
_title ctrlSetFontHeight (0.042*_scale);
if (_id == -2) exitWith {
    _title ctrlSetText "LIFELINE    /    MEDICAL GUIDE";
    _d setVariable ["LL_page",5];
    [_d] call LL_fnc_progress;
    [_d,_id,_body,_scale,_make] call LL_fnc_guide;
    if (!isNull _d) then {_d closeDisplay 2};
};
if (_id < 0) exitWith {
    private _cases = ["RscListbox",32,0.03,0.105,0.60,0.205,"",_white,_panel] call _make;
    private _inj = ["RscListbox",33,0.65,0.105,0.62,0.205,"",_gold,_panel] call _make;
    ["RscText",-1,0.03,0.32,1.22,0.05,"SIMULATION HISTORY     /     Time since injury",_mint] call _make;
    private _plot = ["RscListbox",34,0.03,0.38,1.24,0.235,"",_white,_panel] call _make;
    ["RscText",-1,0.03,0.63,1.22,0.05,"TEAM ACTIONS",_mint] call _make;
    private _events = ["RscListbox",35,0.03,0.69,1.24,0.245,"",_white,_panel] call _make;
    private _data = +(LL_board select 6);
    reverse _data;
    {_cases lbAdd (_x select 0)} forEach _data;
    _cases lbSetCurSel 0;
    private _last = -1;
    while {!isNull _d && {alive player} && {lifeState player != "INCAPACITATED"}} do {
        private _i = lbCurSel _cases;
        if (_i >= 0 && {_i != _last}) then {
            _last = _i;
            {
                private _box = _x;
                lbClear _box;
                {_box lbAdd _x} forEach (_data select _i select (_forEachIndex+1));
            } forEach [_inj,_plot,_events];
        };
        uiSleep 0.2;
    };
    if (!isNull _d) then {_d closeDisplay 2};
};
_d setVariable ["LL_target",[_id,_body]];
_d setVariable ["LL_page",0];
_d setVariable ["LL_site",-1];
_title ctrlSetPosition [0.5-0.626*_scale,0.5-0.47*_scale,0.202*_scale,0.06*_scale];
_title ctrlSetFontHeight (0.022*_scale);
_title ctrlCommit 0;
_close ctrlSetPosition [0.5+0.52*_scale,0.5-0.466*_scale,0.105*_scale,0.055*_scale];
_close ctrlSetFontHeight (0.022*_scale);
_close ctrlCommit 0;
private _tabs = [];
{
    private _tab = ["RscButton",70+_forEachIndex,0.231+0.116*_forEachIndex,0.024,0.111,0.055,_x,_white,_panel] call _make;
    _tab ctrlSetFontHeight (0.021*_scale);
    _tab ctrlAddEventHandler ["ButtonClick",{
        private _ctrl = _this select 0;
        (ctrlParent _ctrl) setVariable ["LL_page",ctrlIDC _ctrl-70];
    }];
    _tabs pushBack _tab;
} forEach ["CHART","BODY","MONITOR","DEFIB","MEDS","GUIDE","TRENDS","SCOPE"];
[_d] call LL_fnc_progress;
private _common = allControls _d;
private _obs = ["RscText",40,0.025,0.092,0.79,0.05,"",_mint] call _make;
["RscText",-1,0.83,0.092,0.44,0.05,"INTERVENTIONS",_mint] call _make;
private _numbers = [];
{
    private _x0 = 0.03 + (_forEachIndex mod 3)*0.26;
    private _y0 = 0.15 + floor (_forEachIndex/3)*0.115;
    ["RscText",-1,_x0,_y0,0.245,0.042,"  "+_x,_mint,_panel] call _make;
    private _c = ["RscText",50+_forEachIndex,_x0,_y0+0.042,0.245,0.063,"  --",_white,_panel] call _make;
    _c ctrlSetFontHeight (0.043*_scale);
    _numbers pushBack _c;
} forEach ["HR   /   bpm","SpO2   /   %","BP   /   mmHg","RR   /   min","TEMP   /   C","RHYTHM"];
private _exam = ["RscText",41,0.025,0.39,0.78,0.045,"",_mint] call _make;
private _signs = [];
for "_i" from 0 to 5 do {
    _signs pushBack (["RscText",60+_i,0.03+(_i mod 2)*0.39,0.444+floor (_i/2)*0.051,0.383,0.048,"",_white,_panel] call _make);
};
private _logHeader = ["RscText",-1,0.025,0.606,0.77,0.046,"TEAM LOG",_mint] call _make;
private _events = ["RscListbox",42,0.03,0.66,0.77,0.18,"",_white,_panel] call _make;
private _list = ["RscListbox",43,0.83,0.15,0.44,0.545,"",_white,_panel] call _make;
private _detail = ["RscText",44,0.825,0.70,0.46,0.055,"",_gold] call _make;
private _device = ["RscText",45,0.825,0.76,0.46,0.075,"",_mint,_panel] call _make;
private _progress = ["RscText",46,0.025,0.865,0.78,0.075,"",_gold] call _make;
private _start = ["RscButton",47,0.83,0.865,0.44,0.075,"START",_mint,_panel] call _make;
{
    if (!((_x select 0) in LL_rxOps) && {!(_x select 4) || {player getUnitTrait "Medic"}}) then {
        private _n = _list lbAdd (_x select 1);
        _list lbSetData [_n,_x select 0];
        if (_x select 0 in ["examine","monitor"]) then {_list lbSetColor [_n,_mint]};
        if (_x select 0 in ["arm","resuscitate"]) then {_list lbSetColor [_n,_gold]};
    };
} forEach LL_catalog;
_list lbSetCurSel 0;
_start ctrlAddEventHandler ["ButtonClick",{
    private _d = ctrlParent (_this select 0);
    (_d getVariable "LL_target") params ["_id","_body"];
    private _box = _d displayCtrl 43;
    private _job = player getVariable ["LL_job",[]];
    if (count _job > 0) exitWith {[player,"interrupt",_job select 0] remoteExecCall ["LL_fnc_request",2]};
    if (lbCurSel _box >= 0) then {
        private _op = _box lbData (lbCurSel _box);
        if (_op in ["bandage","tourniquet","loosen"]) exitWith {_d setVariable ["LL_page",1]};
        [player,_op,_id,_body] remoteExecCall ["LL_fnc_request",2];
    };
}];
private _chart = (allControls _d) - _common;
private _old = [];
while {!isNull _d && {alive player}} do {
    private _rows = LL_board select 0;
    private _idx = _rows findIf {(_x select 1) == _id && {(_x select 0) == _body}};
    if (_idx < 0) exitWith {};
    private _r = _rows select _idx;
    if !([player,_r] call LL_fnc_canTreat) exitWith {};
    (_r select 6) params ["_at","_examData","_v","_prev","_live","_history","_tag","_checked"];
    _title ctrlSetText format ["#%1   /   %2",_id,LL_tags select _tag];
    private _page = _d getVariable "LL_page";
    if (_page > 0) then {
        {_x ctrlShow false} forEach _chart;
        { _x ctrlSetTextColor (if (_forEachIndex == _page) then {_mint} else {_white}) } forEach _tabs;
        switch (_page) do {
            case 6; case 7: {[_d,_id,_body,_scale,_make,_page] call LL_fnc_diagnostics};
            case 5: {[_d,_id,_body,_scale,_make] call LL_fnc_guide};
            case 4: {[_d,_id,_body,_scale,_make] call LL_fnc_pharmacy};
            default {[_d,_page,_id,_body,_scale,_make] call LL_fnc_devices};
        };
        if (!isNull _d) then {{_x ctrlShow true} forEach _chart};
    } else {
    { _x ctrlSetTextColor (if (_forEachIndex == 0) then {_mint} else {_white}) } forEach _tabs;
    _logHeader ctrlSetText format ["TEAM LOG    /    %1",_r select 5];
    _obs ctrlSetText "VITALS    /    No readings";
    if (count _v > 0) then {
        {
            private _val = _v select _x;
            private _str = if (_val isEqualType "") then {_val} else {str _val};
            if (_x == 2) then {_str = format ["%1/%2",_val,_v select 3]};
            if (_x < 6 && {count _prev > 0}) then {
                private _delta = if (_x == 5) then {(parseNumber _val)-(parseNumber (_prev select _x))} else {_val-(_prev select _x)};
                if (_delta != 0) then {_str = _str + (if (_delta > 0) then {"  +"} else {"  -"})};
            };
            (_numbers select _forEachIndex) ctrlSetText ("  "+_str);
        } forEach [0,1,2,4,5,6];
    };
    private _bpAge = floor (serverTime - ((_r select 6) select 9));
    if (_at >= 0) then {_obs ctrlSetText format ["%1   /   %2 s ago     BP   /   %3 s ago",["SPOT","LIVE"] select _live,0 max floor (serverTime-_at),0 max _bpAge]};
    _exam ctrlSetText (if (_checked < 0) then {"PHYSICAL EXAM    /    Not assessed"} else {format ["EXAM    /    %1 s ago    /    Pain response   %2",0 max floor (serverTime-_checked),_r select 6 select 12]});
    {
        (_signs select _forEachIndex) ctrlSetText format [" %1   /   %2",_x,_examData param [_forEachIndex,"--"]];
    } forEach ["Response","Skin","Airway","Chest","Limb","Head"];
    if (_old isNotEqualTo _history) then {
        _old = +_history;
        lbClear _events;
        private _items = +_history;
        reverse _items;
        {_events lbAdd _x} forEach _items;
    };
    private _job = player getVariable ["LL_job",[]];
    private _busy = count _job > 0;
    if (lbCurSel _list < 0) then {_list lbSetCurSel 0};
    private _op = _list lbData (lbCurSel _list);
    private _entry = LL_catalog select (LL_careOps find _op);
    private _slot = _entry select 3;
    private _stock = player getVariable ["LL_stock",LL_supplies];
    private _left = if (_slot == -2) then {{_x == "FirstAidKit"} count items player} else {if (_slot < 0) then {-1} else {_stock select _slot}};
    _detail ctrlSetText format ["%1 s    /    %2",_entry select 2,if (_left < 0) then {"Reusable"} else {format ["%1 remaining",_left]}];
    (_r select 11) params ["_operator","_expires"];
    private _armed = _expires > serverTime;
    _device ctrlSetText (if (_armed) then {format [" READY   %1 s   /   %2",ceil (_expires-serverTime),name _operator]} else {format [" DEFIB   /   %1 charges",_stock select 1]});
    _progress ctrlSetText (if (_busy) then {format ["#%1    %2    /    %3 s",_job select 0,_job select 1,0 max ceil ((_job select 2)-serverTime)]} else {"Select an action. Stay within reach until complete."});
    _start ctrlSetText (if (_busy) then {"INTERRUPT"} else {if (_op in ["bandage","tourniquet","loosen"]) then {"SELECT LIMB"} else {"START"}});
    _start ctrlEnable (_busy || {_left != 0 && {_op != "arm" || {!_armed && {_stock select 1 > 0}}} && {_op != "resuscitate" || {_armed && {_operator == player}}}});
    uiSleep 0.15;
    };
};
if (!isNull _d) then {_d closeDisplay 2};
