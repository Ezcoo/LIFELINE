// Local chart pages. Poll only while viewing the selected patient.
disableSerialization;
params ["_d","_id","_body","_scale","_make","_page"];
private _before = allControls _d;
private _scope = _page == 7;
private _op = ["trends","listen"] select _scope;
private _sites = ["Heart","Right upper","Left upper","Right lower","Left lower"];
private _buttons = [];
private _columns = [];
private _markers = [];
private _axis = [];
private _log = controlNull;
private _width = 90;
private _limits = [[0,240],[0,100],[0,200],[0,60]];
private _status = ["RscText",-1,0.03,0.888,1.24,0.055,"Connecting...",_mint,_panel] call _make;
_status ctrlSetFontHeight (0.026*_scale);
_d setVariable ["LL_choice",0];
_d setVariable ["LL_reply",[]];
private _button = {
    params ["_i","_x0","_y0","_w","_h","_label"];
    private _b = ["RscButton",-1,_x0,_y0,_w,_h,_label,_white,_panel] call _make;
    _b ctrlSetFontHeight (0.026*_scale);
    _b setVariable ["LL_index",_i];
    _b ctrlAddEventHandler ["ButtonClick",{
        private _ctrl = _this select 0;
        (ctrlParent _ctrl) setVariable ["LL_choice",_ctrl getVariable "LL_index"];
    }];
    _buttons pushBack _b;
};
if (_scope) then {
    ["RscPicture",-1,0.072,0.117,0.556,0.742,"body.jpg",[1,1,1,1]] call _make;
    ["RscText",-1,0.037,0.13,0.215,0.045,"PATIENT R",_gold] call _make;
    ["RscText",-1,0.45,0.13,0.21,0.045,"PATIENT L",_gold] call _make;
    ["RscText",-1,0.675,0.12,0.59,0.06,"STETHOSCOPE",_mint] call _make;
    ["RscText",-1,0.675,0.19,0.59,0.05,"Choose a site to listen locally.",_white] call _make;
    {
        private _i = _forEachIndex;
        [_i,(_x select 0)-0.024,(_x select 1)-0.023,0.048,0.046,str (_i+1)] call _button;
        [_i,0.68,0.28+0.091*_i,0.58,0.073,format ["%1    /    %2",_i+1,toUpper (_sites select _i)]] call _button;
    } forEach [[0.359,0.326],[0.308,0.285],[0.4,0.285],[0.308,0.367],[0.4,0.367]];
    ["RscText",-1,0.675,0.77,0.59,0.05,"Compare both sides at the same level.",_gold] call _make;
    ["RscText",-1,0.675,0.82,0.59,0.05,"Repeat after moving or treating.",_white] call _make;
} else {
    ["RscText",-1,0.03,0.106,0.44,0.06,"OBSERVED VITALS",_mint] call _make;
    {[_forEachIndex,0.47+0.133*_forEachIndex,0.106,0.125,0.055,_x] call _button} forEach ["5 MIN","10 MIN","15 MIN"];
    ["RscText",-1,0.895,0.106,0.38,0.06,"CARE   /   AGE",_gold] call _make;
    _log = ["RscListbox",-1,0.90,0.18,0.37,0.675,"",_white,_panel] call _make;
    _log ctrlSetFontHeight (0.022*_scale);
    {
        private _i = _forEachIndex;
        private _top = 0.18+0.158*_i;
        private _color = [_mint,[0.39,0.83,1,1],[1,0.57,0.55,1],_white] select _i;
        ["RscText",-1,0.03,_top,0.84,0.15,"",_white,_panel] call _make;
        ["RscText",-1,0.035,_top+0.02,0.116,0.05,_x,_color] call _make;
        private _range = ["RscText",-1,0.035,_top+0.08,0.125,0.04,format ["0 - %1",(_limits select _i) select 1],_white] call _make;
        _range ctrlSetFontHeight (0.021*_scale);
        for "_j" from 0 to 4 do {
            ["RscText",-1,0.16+0.175*_j,_top,0.0015,0.15,"",_white,[1,1,1,0.13]] call _make;
        };
        ["RscText",-1,0.16,_top+0.075,0.70,0.0015,"",_white,[1,1,1,0.13]] call _make;
        private _row = [];
        for "_j" from 1 to _width do {
            private _dot = ["RscText",-1,0,0,0,0,"",_white,_color] call _make;
            _row pushBack _dot;
        };
        _columns pushBack _row;
    } forEach ["HR","SpO2","SYS","RR"];
    for "_j" from 0 to 4 do {
        private _tick = ["RscText",-1,0.117+0.175*_j,0.809,0.10,0.05,"",_white] call _make;
        _tick ctrlSetFontHeight (0.021*_scale);
        _axis pushBack _tick;
    };
    for "_j" from 1 to 48 do {
        _markers pushBack (["RscText",-1,0,0,0,0,"",_white,[1,0.78,0.39,0.47]] call _make);
    };
};
private _owned = (allControls _d)-_before;
{_x ctrlSetShadow 0} forEach _owned;
private _stamp = {
    private _sec = round _this;
    format ["%1m %2%3s",floor (_sec/60),["","0"] select (_sec mod 60 < 10),_sec mod 60]
};
private _paint = {
    params ["_at","_samples","_events","_span"];
    private _lanes = [_samples,_at,_span,_width] call LL_fnc_plot;
    {
        private _lane = _forEachIndex;
        private _max = (_limits select _lane) select 1;
        private _row = _columns select _lane;
        {
            private _dot = _row select _forEachIndex;
            _dot ctrlShow !(_x isEqualTo []);
            if !(_x isEqualTo []) then {
                private _high = (_x select 1) min _max;
                private _low = (_x select 0) min _max;
                private _y = 0.318+0.158*_lane-0.132*_high/_max;
                _dot ctrlSetPosition [0.5+(-0.49+0.70*_forEachIndex/_width)*_scale,0.5+(_y-0.49)*_scale,0.70/_width*_scale,(0.006+0.132*(_high-_low)/_max)*_scale];
                _dot ctrlCommit 0;
            };
        } forEach _x;
    } forEach _lanes;
    {_x ctrlSetText (if (_forEachIndex == 4) then {"NOW"} else {(_span*(1-_forEachIndex/4)) call _stamp})} forEach _axis;
    {_x ctrlShow false} forEach _markers;
    private _scroll = lbCurSel _log;
    lbClear _log;
    private _recent = _events select {_at-(_x select 0) <= _span};
    reverse _recent;
    {
        private _age = _at-(_x select 0);
        private _line = _markers select _forEachIndex;
        _line ctrlSetPosition [0.5+(0.21-0.70*_age/_span)*_scale,0.5-0.31*_scale,0.002*_scale,0.624*_scale];
        _line ctrlCommit 0;
        _line ctrlShow true;
        private _entry = format ["%1   %2",_age call _stamp,_x select 1];
        private _n = _log lbAdd _entry;
        _log lbSetTooltip [_n,_entry];
    } forEach _recent;
    if (_recent isEqualTo []) then {_log lbAdd "No procedures in window"};
    if (_scroll >= 0) then {_log lbSetCurSel _scroll};
    _status ctrlSetText (if (_samples findIf {_at-(_x select 0) <= _span} < 0) then {"No observations in this window. Examine the patient or connect the monitor."} else {"Gold lines mark procedures. Gaps mean no measurement. SYS updates with the cuff."});
};
private _sounds = [-1,-1];
private _stop = {
    {if (_x >= 0) then {stopSound _x}} forEach _sounds;
    _sounds = [-1,-1];
};
private _next = [0,0];
private _heard = diag_tickTime;
private _poll = 0;
private _choice = -1;
private _drawn = -1;
private _check = 0;
while {!isNull _d && {_d getVariable "LL_page" == _page} && {alive player}} do {
    private _now = diag_tickTime;
    if (_now >= _check) then {
        _check = _now+0.2;
        if ((LL_board select 0) findIf {_x select 1 == _id && {_x select 0 == _body} && {[player,_x] call LL_fnc_canTreat}} < 0) then {_d setVariable ["LL_page",0]};
    };
    if ((_d getVariable "LL_page") != _page) exitWith {};
    if (_choice != (_d getVariable "LL_choice")) then {
        _choice = _d getVariable "LL_choice";
        {_x ctrlSetTextColor (if ((_x getVariable "LL_index") == _choice) then {_mint} else {_white})} forEach _buttons;
        _drawn = -1;
        if (_scope) then {
            call _stop;
            _d setVariable ["LL_reply",[]];
            _poll = 0;
            _next = [0,0];
            _heard = _now;
        };
    };
    if (_now >= _poll) then {
        [player,_op,_id,_body,[_choice,0] select (!_scope)] remoteExecCall ["LL_fnc_request",2];
        _poll = _now+([4,0.75] select _scope);
    };
    private _reply = _d getVariable ["LL_reply",[]];
    if (_reply isEqualTo [] || {_reply select 2 != _op} || {_scope && {_reply select 3 != _choice}} || {serverTime-(_reply select 4) > ([10,2.5] select _scope)}) then {
        call _stop;
        _status ctrlSetText "Waiting for patient data...";
    } else {
        private _data = _reply select 5;
        if (_scope) then {
            _status ctrlSetText format ["LISTENING    /    %1    /    Private audio",_sites select _choice];
            {
                private _rate = _x;
                private _i = _forEachIndex;
                private _due = _now >= (_next select _i);
                if (_i == 0 && {_id in LL_beatClocks}) then {
                    private _beat = _d getVariable ["LL_scopeBeat",-1];
                    _due = _beat > _heard && {_now-_beat < 0.2};
                    if (_due) then {_heard = _beat};
                };
                if (_rate > 0 && {_due}) then {
                    private _period = 60/_rate;
                    private _file = ["heart",["breath","rough"] select (_data select 4)] select _i;
                    private _pitch = if (_i == 0) then {1} else {1 max (1.56/_period)};
                    private _handle = playSoundUI [getMissionPath ("sfx\"+_file+".ogg"),_data select (_i+2),_pitch,true,0,false];
                    _sounds set [_i,_handle];
                    _next set [_i,_now+_period];
                };
            } forEach (_data select [0,2]);
        } else {
            if (_drawn != _reply select 4) then {
                _drawn = _reply select 4;
                [_drawn,_data select 0,_data select 1,[300,600,900] select _choice] call _paint;
            };
        };
    };
    uiSleep ([0.15,0.015] select _scope);
};
call _stop;
if (!isNull _d) then {{ctrlDelete _x} forEach _owned};
