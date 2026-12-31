// Subpages of the patient chart. Reuse its coordinate system and keep the same case.
disableSerialization;
params ["_d","_page","_id","_body","_scale","_make"];
private _before = allControls _d;
private _cyan = [0.29,0.82,1,1];
private _red = [1,0.39,0.34,1];
private _dark = [0.012,0.033,0.048,1];
private _buttons = [];
private _action = {
    params ["_op","_label","_x0","_y0","_width",["_color",_mint]];
    private _c = ["RscButton",-1,_x0,_y0,_width,0.075,_label,_color,_panel] call _make;
    _c ctrlSetFontHeight (0.029*_scale);
    _c setVariable ["LL_op",_op];
    _c ctrlAddEventHandler ["ButtonClick",{
        private _ctrl = _this select 0;
        private _display = ctrlParent _ctrl;
        (_display getVariable "LL_target") params ["_case","_patient"];
        private _key = _ctrl getVariable "LL_op";
        private _site = _display getVariable "LL_site";
        [player,_key,_case,_patient,0 max _site] remoteExecCall ["LL_fnc_request",2];
    }];
    _buttons pushBack [_c,LL_catalog select (LL_careOps find _op)];
};
private _foot = ["RscText",-1,0.025,0.883,0.94,0.065,"",_gold] call _make;
private _stop = ["RscButton",-1,0.99,0.885,0.28,0.065,"INTERRUPT",_red,_panel] call _make;
_stop ctrlAddEventHandler ["ButtonClick",{
    private _job = player getVariable ["LL_job",[]];
    if (count _job > 0) then {[player,"interrupt",_job select 0] remoteExecCall ["LL_fnc_request",2]};
}];
private _status = ["RscText",-1,0.026,0.091,1.24,0.049,"",_mint] call _make;
private _regions = [];
private _fields = [];
private _tempText = controlNull;
private _bpTime = controlNull;
private _yellow = [1,0.9,0.14,1];
private _paint = {
    params ["_ctrl","_state","_fg","_bg"];
    if (_state != 0) then {
        private _critical = abs _state == 2;
        _fg = [_yellow,_red] select _critical;
        _bg = [[0.14,0.105,0.015,1],[0.18,0.03,0.035,1]] select _critical;
        if (_state > 0) then {
            _bg = _fg;
            _fg = _dark;
        };
    };
    _ctrl ctrlSetTextColor _fg;
    _ctrl ctrlSetBackgroundColor _bg;
};
private _mute = controlNull;
private _bar = controlNull;
private _readout = controlNull;
private _rhythmText = controlNull;
private _lastLive = false;
if (_page == 1) then {
    private _pic = ["RscPicture",-1,0.0825,0.15,0.53,0.707,"body.jpg",[1,1,1,1]] call _make;
    {
        _x params ["_x0","_y0","_name"];
        private _c = ["RscButton",100+_forEachIndex,_x0,_y0,0.159,0.055,_name,_white,_panel] call _make;
        _c ctrlSetFontHeight (0.026*_scale);
        _c ctrlAddEventHandler ["ButtonClick",{
            private _ctrl = _this select 0;
            (ctrlParent _ctrl) setVariable ["LL_site",ctrlIDC _ctrl-100];
        }];
        _regions pushBack _c;
    } forEach [[0.055,0.37,"R ARM"],[0.48,0.37,"L ARM"],[0.105,0.66,"R LEG"],[0.43,0.66,"L LEG"],[0.45,0.20,"HEAD"],[0.055,0.27,"CHEST"]];
    ["RscText",-1,0.695,0.15,0.572,0.055,"  FIELD SURVEY   /   Patient sides",_mint,_panel] call _make;
    for "_i" from 0 to 5 do {
        _fields pushBack (["RscText",-1,0.695,0.213+_i*0.055,0.572,0.051,"",_white,_dark] call _make);
    };
    _readout = ["RscText",-1,0.695,0.553,0.572,0.057,"",_gold] call _make;
    ["examine","EXAMINE",0.695,0.622,0.276] call _action;
    ["bandage","DRESSING",0.99,0.622,0.277] call _action;
    ["tourniquet","TOURNIQUET",0.695,0.705,0.276] call _action;
    ["loosen","REMOVE TQ",0.99,0.705,0.277] call _action;
    ["RscText",-1,0.69,0.786,0.60,0.07,"Other interventions are in Chart.",_white] call _make;
} else {
    private _channels = [3,3,3,1] select _page;
    private _colors = [_mint,_cyan,_gold];
    for "_i" from 0 to _channels-1 do {
        private _y = 0.15+_i*0.20;
        ["RscText",-1,0.03,_y,0.82,0.192,"",_white,_dark] call _make;
        for "_j" from 1 to 15 do {
            ["RscText",-1,0.035+_j*0.0506,_y,0.001,0.192,"",_white,[0.08,0.16,0.19,1]] call _make;
        };
        for "_j" from 1 to 3 do {
            ["RscText",-1,0.035,_y+_j*0.048,0.81,0.001,"",_white,[0.08,0.16,0.19,1]] call _make;
        };
        ["RscText",-1,0.04,_y,0.41,0.04,["II    ECG","PLETH","CO2"] select _i,_colors select _i] call _make;
        ["RscText",-1,0.865,_y,0.405,0.045,["  ECG   /   bpm","  SpO2   /   %","  EtCO2   /   mmHg"] select _i,_colors select _i,_panel] call _make;
        private _val = ["RscText",-1,0.865,_y+0.045,0.405,0.093,"",_colors select _i,_dark] call _make;
        _val ctrlSetFontHeight (0.078*_scale);
        _fields pushBack _val;
        private _width = [0.405,0.184] select (_i == 2);
        _fields pushBack (["RscText",-1,0.865,_y+0.138,_width,0.054,"",_white,_panel] call _make);
        if (_i == 2) then {
            _tempText = ["RscText",-1,1.049,_y+0.138,0.221,0.054,"",_white,_panel] call _make;
        };
    };
    private _cols = [];
    for "_j" from 1 to 172 do {
        private _col = [];
        for "_i" from 0 to _channels-1 do {
            private _c = ["RscText",-1,0,0,0.001,0.001,"",_white,_colors select _i] call _make;
            _c ctrlShow false;
            _col pushBack _c;
        };
        _cols pushBack _col;
    };
    _d setVariable ["LL_sweep",[_cols,floor (diag_tickTime*60),0,0,0,0,[0.265,0.505,0.708]]];
    if (_page == 2) then {
        ["monitor","CONNECT",0.03,0.77,0.22] call _action;
        ["cuff","CYCLE BP",0.26,0.77,0.205] call _action;
        _readout = ["RscText",-1,0.48,0.77,0.288,0.075,"",_white,_panel] call _make;
        _bpTime = ["RscText",-1,0.768,0.77,0.252,0.075,"",_white,_panel] call _make;
        _bpTime ctrlSetFontHeight (0.027*_scale);
        _mute = ["RscButton",-1,1.035,0.77,0.235,0.075,"",_cyan,_panel] call _make;
        _mute ctrlSetTooltip "AUTO: pulse on every chart tab. ALL: pulse even when closed. Both keep warnings. MUTE: silence monitor and cuff locally.";
        _mute ctrlAddEventHandler ["ButtonClick",{LL_audioMode = (LL_audioMode+1) mod 3}];
    } else {
        _readout = ["RscText",-1,0.03,0.365,1.24,0.099,"",_gold,_panel] call _make;
        _readout ctrlSetFontHeight (0.05*_scale);
        ["RscText",-1,0.03,0.475,1.24,0.026,"",_white,_panel] call _make;
        _bar = ["RscText",-1,0.03,0.475,0.001,0.026,"",_white,_gold] call _make;
        _rhythmText = ["RscText",-1,0.03,0.515,1.24,0.063,"",_white] call _make;
        ["monitor","CONNECT",0.03,0.61,0.29] call _action;
        ["cpr","CPR",0.34,0.61,0.29] call _action;
        ["arm","CHARGE",0.65,0.61,0.29,_gold] call _action;
        ["resuscitate","USE CHARGE",0.96,0.61,0.31,_red] call _action;
        ["vent","VENTILATE",0.03,0.715,0.29] call _action;
        ["oxygen","OXYGEN",0.34,0.715,0.29] call _action;
        ["RscText",-1,0.65,0.715,0.62,0.075,"Only the charging medic can discharge.",_white] call _make;
    };
};
private _owned = (allControls _d) - _before;
// Set once on the device controls, leaving shared navigation and Body untouched.
if (_page in [2,3]) then {
    {_x ctrlSetShadow 0} forEach _owned;
};
private _next = 0;
private _live = false;
private _v = [];
private _compress = false;
private _vent = false;
private _motion = 0;
while {!isNull _d && {_d getVariable "LL_page" == _page} && {alive player}} do {
    if (diag_tickTime >= _next) then {
        _next = diag_tickTime+0.13;
        private _rows = LL_board select 0;
        private _idx = _rows findIf {(_x select 1) == _id && {(_x select 0) == _body}};
        if (_idx < 0 || {!([player,_rows select _idx] call LL_fnc_canTreat)}) exitWith {_d setVariable ["LL_page",0]};
        private _r = _rows select _idx;
        (_r select 6) params ["_at","_exam","_values","_prev","_linked","_log","_tag","_checked","_limbs","_bpAt","_support"];
        _v = _values;
        _live = _linked && {count _v >= 10} && {serverTime-_at < 6};
        _motion = 1 min (abs speed (vehicle _body)/70);
        _compress = (_support param [0,0]) > serverTime;
        _vent = (_support param [1,0]) > serverTime;
        private _job = player getVariable ["LL_job",[]];
        private _busy = count _job > 0;
        private _site = _d getVariable "LL_site";
        private _stock = player getVariable ["LL_stock",LL_supplies];
        (_r select 11) params ["_owner","_until"];
        private _armed = _until > serverTime;
        _stop ctrlEnable _busy;
        _foot ctrlSetText (if (_busy) then {format ["#%1    /    %2    /    %3 s",_job select 0,_job select 1,0 max ceil ((_job select 2)-serverTime)]} else {
            if (_page == 1) then {"Choose a limb to target a procedure. Examine to refresh."} else {format ["%1    /    %2    /    %3",_r select 5,LL_tags select _tag,if (_live) then {"Connected"} else {"No live signal"}]}
        });
        {
            _x params ["_button","_entry"];
            _entry params ["_key","_name","_duration","_slot","_medic"];
            private _ok = !_busy && {!_medic || {player getUnitTrait "Medic"}};
            if (_slot >= 0) then {_ok = _ok && {_stock select _slot > 0}};
            if (_slot == -2) then {_ok = _ok && {"FirstAidKit" in items player}};
            if (_key in ["tourniquet","bandage","loosen"]) then {_ok = _ok && {_site in [0,1,2,3]}};
            if (_key == "arm") then {_ok = _ok && {!_armed && {_stock select 1 > 0}}};
            if (_key == "resuscitate") then {_ok = _ok && {_armed && {_owner == player}}};
            if (_key == "cuff") then {_ok = _ok && {(_r select 6 select 13) isEqualTo []}};
            if (_key == "monitor") then {_ok = _ok && {!_linked}};
            _button ctrlEnable _ok;
        } forEach _buttons;
        if (_page == 1) then {
            _status ctrlSetText (if (_checked < 0) then {"BODY    /    No examination recorded"} else {format ["BODY    /    Exam %1 s ago    /    %2    /    %3",floor (serverTime-_checked),_exam select 0,_exam select 1]});
            private _names = LL_limbs + ["Head","Chest"];
            private _findings = if (_checked < 0) then {[]} else {_limbs + [_exam select 5,_exam select 3]};
            {
                private _i = _forEachIndex;
                private _text = _findings param [_i,"--"];
                private _color = if (_text in ["Bleeding","Oozing","Scalp bruising","No rise","Uneven rise"]) then {_gold} else {_white};
                _x ctrlSetTextColor _color;
                _x ctrlSetBackgroundColor (if (_site == _i) then {[0.08,0.39,0.38,1]} else {_panel});
                (_fields select _i) ctrlSetText format [" %1  %2    /    %3",["  ",">"] select (_site == _i),_names select _i,_text];
                (_fields select _i) ctrlSetTextColor _color;
            } forEach _regions;
            _readout ctrlSetText (if (_site < 0) then {"  Select a body region"} else {format ["  %1    /    %2",_names select _site,_findings param [_site,"--"]]});
        } else {
            if (_lastLive && {!_live}) then {
                {{_x ctrlShow false} forEach _x} forEach ((_d getVariable "LL_sweep") select 0);
            };
            _lastLive = _live;
            private _warning = if (_live) then {[_v,_bpAt,serverTime] call LL_fnc_warning} else {
                [0,["MONITOR OFFLINE","SIGNAL LOST"] select _linked,[]]
            };
            _warning params ["_level","_alert"];
            private _flash = [_warning,diag_tickTime] call LL_fnc_monitorFlash;
            [_fields select 0,_flash select 0,_mint,_dark] call _paint;
            [_fields select 1,_flash select 1,_white,_panel] call _paint;
            _status ctrlSetTextColor (if (_live) then {[_mint,_yellow,_red,_red] select _level} else {_gold});
            _status ctrlSetText format ["%1    /    %2    %3",["","","MONITOR","DEFIB"] select _page,if (_alert == "") then {"LIVE"} else {_alert},if (_motion > 0.25) then {"   MOTION ARTIFACT"} else {""}];
            (_fields select 0) ctrlSetText (if (_live) then {format [" %1",if (_v select 6 == "VF") then {"--"} else {str (_v select 7)}]} else {" --"});
            (_fields select 1) ctrlSetText (if (_live) then {format ["  %1    /    Pulse %2",_v select 6,_v select 0]} else {"  No signal"});
            if (_page == 2) then {
                (_fields select 2) ctrlSetText (if (_live && {_v select 0 > 0}) then {format [" %1",_v select 1]} else {" --"});
                (_fields select 3) ctrlSetText (if (_live) then {format ["  Flow    %1%2",_v select 9,"%"]} else {"  --"});
                (_fields select 4) ctrlSetText (if (_live) then {format [" %1",_v select 8]} else {" --"});
                (_fields select 5) ctrlSetText (if (_live) then {format ["  RR   %1",_v select 4]} else {"  --"});
                _tempText ctrlSetText (if (_live) then {format ["  %1 C",_v select 5]} else {""});
                _readout ctrlSetText (if (_bpAt >= 0) then {format [" BP   %1/%2",_v select 2,_v select 3]} else {" BP   -- / --"});
                private _cycle = _r select 6 select 13;
                _bpTime ctrlSetText (if (count _cycle > 0) then {
                    format [" Cycling  %1 s",0 max ceil ((_cycle select 1)-serverTime)]
                } else {
                    if (_bpAt >= 0) then {format [" %1 s ago",floor (serverTime-_bpAt)]} else {""}
                });
                [_fields select 2,_flash select 2,_cyan,_dark] call _paint;
                [_fields select 5,_flash select 3,_white,_panel] call _paint;
                [_readout,_flash select 4,_white,_panel] call _paint;
                _mute ctrlSetText (["AUTO","ALL","MUTE"] select LL_audioMode);
            } else {
                private _charging = _busy && {_job select 0 == _id} && {_job select 1 == "Charge defibrillator"};
                private _fraction = if (_armed) then {(_until-serverTime)/LL_readyTime} else {if (_charging) then {1-((_job select 2)-serverTime)/LL_chargeTime} else {0}};
                _readout ctrlSetText (if (_armed) then {format ["  READY    /    %1 s    /    %2",ceil (_until-serverTime),name _owner]} else {if (_charging) then {"  CHARGING"} else {format ["  STANDBY    /    %1 charges",_stock select 1]}});
                _bar ctrlSetPosition [0.5-0.62*_scale,0.5-0.015*_scale,1.24*_scale*(0.001 max (1 min _fraction)),0.026*_scale];
                _bar ctrlCommit 0;
                _rhythmText ctrlSetText format ["CPR    %1 s      /      Ventilation    %2 s      /      Oxygen    %3 s",0 max ceil ((_support param [0,0])-serverTime),0 max ceil ((_support param [1,0])-serverTime),0 max ceil ((_support param [2,0])-serverTime)];
            };
        };
    };
    if (_page > 1) then {[_d,_scale,_live,_v,_motion,_id,_compress,_vent] call LL_fnc_sweep};
    uiSleep (if (_page == 1) then {0.09} else {0.015});
};
if (!isNull _d) then {
    _d setVariable ["LL_sweep",nil];
    {ctrlDelete _x} forEach _owned;
};
