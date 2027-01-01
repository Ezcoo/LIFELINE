// Patient-specific therapy panel. Only the server starts jobs or mutates stock.
disableSerialization;
params ["_d","_id","_body","_scale","_make"];
private _before = allControls _d;
private _cyan = [0.30,0.82,1,1];
private _red = [1,0.49,0.42,1];
private _ink = [0.012,0.033,0.048,1];
private _action = {
    params ["_op","_label","_x0","_y0","_w","_color"];
    private _btn = ["RscButton",-1,_x0,_y0,_w,0.064,_label,_color,_panel] call _make;
    _btn ctrlSetFontHeight (0.027*_scale);
    _btn setVariable ["LL_rx",_op];
    _btn ctrlAddEventHandler ["ButtonClick",{
        private _ctrl = _this select 0;
        private _screen = ctrlParent _ctrl;
        (_screen getVariable "LL_target") params ["_case","_patient"];
        private _key = _ctrl getVariable "LL_rx";
        if (_key == "interrupt") exitWith {
            private _job = player getVariable ["LL_job",[]];
            if (count _job > 0) then {[player,"interrupt",_job select 0] remoteExecCall ["LL_fnc_request",2]};
        };
        if (_key == "give") then {_key = LL_drugOps select (_screen getVariable ["LL_drug",0])};
        [player,_key,_case,_patient] remoteExecCall ["LL_fnc_request",2];
    }];
    _btn
};
private _header = ["RscText",-1,0.024,0.09,1.25,0.055,"",_white,_panel] call _make;
["RscText",-1,0.024,0.154,0.62,0.05,"MEDICATIONS    /    Game units",_mint] call _make;
["RscText",-1,0.68,0.154,0.58,0.05,"INFUSION    /    Shared line",_mint] call _make;
["RscText",-1,0.652,0.165,0.003,0.66,"",_white,_panel] call _make;
private _rowsUI = [];
{
    private _y = 0.214+_forEachIndex*0.077;
    private _pick = ["RscButton",210+_forEachIndex,0.028,_y,0.274,0.065,_x select 1,_white,_panel] call _make;
    _pick ctrlSetFontHeight (0.024*_scale);
    _pick ctrlAddEventHandler ["ButtonClick",{
        private _c = _this select 0;
        (ctrlParent _c) setVariable ["LL_drug",ctrlIDC _c-210];
    }];
    private _detail = ["RscText",-1,0.312,_y,0.32,0.043,"",_white,_ink] call _make;
    _detail ctrlSetFontHeight (0.024*_scale);
    ["RscText",-1,0.312,_y+0.048,0.32,0.016,"",_white,_panel] call _make;
    private _bar = ["RscText",-1,0.312,_y+0.048,0.001,0.016,"",_white,_cyan] call _make;
    _rowsUI pushBack [_pick,_detail,_bar,_y];
} forEach LL_drugs;
private _drug = ["RscText",-1,0.024,0.607,0.606,0.048,"",_mint] call _make;
private _hint = ["RscText",-1,0.024,0.657,0.612,0.054,"",_white] call _make;
_hint ctrlSetFontHeight (0.028*_scale);
private _give = ["give","GIVE",0.028,0.729,0.60,_mint] call _action;
private _products = [];
{
    _products pushBack ([_x select 0,_x select 1,0.685+_forEachIndex*0.198,0.214,0.19,_cyan] call _action);
} forEach LL_bags;
// Reservoir and tubing. Fill is the actual remaining fraction, also while paused.
["RscText",-1,0.733,0.31,0.077,0.014,"",_white,_white] call _make;
["RscText",-1,0.692,0.324,0.16,0.205,"",_white,_panel] call _make;
["RscText",-1,0.759,0.529,0.026,0.028,"",_white,_white] call _make;
["RscText",-1,0.77,0.557,0.004,0.032,"",_white,_cyan] call _make;
private _fill = ["RscText",-1,0.7,0.34,0.144,0.18,"",_white,_cyan] call _make;
for "_i" from 1 to 4 do {
    ["RscText",-1,0.696,0.52-0.037*_i,0.029,0.004,"",_white,_white] call _make;
};
private _details = [];
for "_i" from 0 to 4 do {
    _details pushBack (["RscText",-1,0.87,0.31+0.056*_i,0.403,0.052,"",if (_i == 0) then {_cyan} else {_white},_ink] call _make);
};
private _rates = [];
{
    _rates pushBack ([LL_lineOps select _forEachIndex,_x,0.685+_forEachIndex*0.148,0.606,0.14,_white] call _action);
} forEach ["PAUSE","SLOW","NORMAL","FAST"];
private _discard = ["discardIV","DISCARD",0.685,0.729,0.18,_red] call _action;
private _totals = ["RscText",-1,0.877,0.726,0.393,0.071,"",_white,_ink] call _make;
_totals ctrlSetFontHeight (0.026*_scale);
private _overlap = ["RscText",-1,0.027,0.805,1.244,0.041,"",_gold,_panel] call _make;
_overlap ctrlSetFontHeight (0.025*_scale);
private _extra = ["RscText",-1,0.027,0.846,1.244,0.037,"",_gold,_panel] call _make;
_extra ctrlSetFontHeight (0.025*_scale);
private _status = ["RscText",-1,0.024,0.885,0.99,0.065,"",_white] call _make;
private _stop = ["interrupt","INTERRUPT",1.02,0.885,0.25,_red] call _action;
private _owned = (allControls _d)-_before;
while {!isNull _d && {_d getVariable "LL_page" == 4} && {alive player}} do {
    private _rows = LL_board select 0;
    private _idx = _rows findIf {(_x select 1) == _id && {(_x select 0) == _body}};
    if (_idx < 0 || {!([player,_rows select _idx] call LL_fnc_canTreat)}) exitWith {_d setVariable ["LL_page",0]};
    private _r = _rows select _idx;
    (_r select 6) params ["_at","_exam","_v"];
    (_r select 6 select 11) params ["_active","_pending","_line","_total","_pairs"];
    private _selected = _d getVariable ["LL_drug",0];
    private _item = LL_drugs select _selected;
    private _job = player getVariable ["LL_job",[]];
    private _busy = count _job > 0;
    private _can = !_busy && {player getUnitTrait "Medic"};
    _header ctrlSetText (if (_at < 0) then {" No readings   /   Examine or connect the monitor"} else {
        format [" Pulse %1    /    O2 %2%3    /    RR %4    /    %5s ago        BP %6/%7    /    %8s ago",_v select 0,_v select 1,"%",_v select 4,0 max floor (serverTime-_at),_v select 2,_v select 3,0 max floor (serverTime-(_r select 6 select 9))]
    });
    {
        _x params ["_pick","_detail","_bar","_y"];
        private _i = _forEachIndex;
        private _a = _active select _i;
        private _count = [player,8+_i] call LL_fnc_supplyCount;
        _pick ctrlSetText ((LL_drugs select _i select 1) + (if (_count < 0) then {""} else {format ["   x%1",_count]}));
        _pick ctrlSetBackgroundColor (if (_i == _selected) then {[0.08,0.39,0.38,1]} else {_panel});
        _detail ctrlSetText format [" Active %1  /  Pending %2",_a,_pending select _i];
        _bar ctrlSetPosition [0.5-0.338*_scale,0.5+(_y+0.048-0.49)*_scale,0.32*_scale*(1 min (_a/150)),0.016*_scale];
        _bar ctrlSetBackgroundColor (if (_a > 100) then {_gold} else {_cyan});
        _bar ctrlCommit 0;
    } forEach _rowsUI;
    _drug ctrlSetText format ["%1    /    %2",_item select 1,_item select 2];
    _hint ctrlSetText (_item select 5);
    _give ctrlSetText format ["GIVE   %1    /    4 s",toUpper (_item select 1)];
    _give ctrlEnable (_can && {([player,8+_selected] call LL_fnc_supplyCount) != 0});
    private _mounted = count _line > 0;
    {
        private _i = _forEachIndex;
        private _left = [player,[5,6,13] select _i] call LL_fnc_supplyCount;
        _x ctrlSetText ((LL_bags select _i select 1) + (if (_left < 0) then {""} else {format ["  x%1",_left]}));
        _x ctrlEnable (_can && {!_mounted} && {_left != 0});
    } forEach _products;
    private _texts = [" Line free"," Select a bag"," to start flow.","",""];
    private _rate = -1;
    _fill ctrlShow _mounted;
    if (_mounted) then {
        _line params ["_type","_remaining","_mode"];
        _rate = _mode;
        private _bag = LL_bags select _type;
        private _fraction = _remaining/(_bag select 2);
        private _height = 0.185*_fraction;
        _fill ctrlSetPosition [0.5+0.05*_scale,0.5+(0.03-_height)*_scale,0.144*_scale,_height*_scale];
        _fill ctrlSetBackgroundColor ([_cyan,_red,_gold] select _type);
        _fill ctrlCommit 0;
        _texts = [" "+(_bag select 1),format [" %1%2 remaining",ceil (100*_fraction),"%"],format [" %1 units left",_remaining toFixed 1],[" Paused"," Slow"," Normal"," Fast"] select _mode,if (_mode == 0) then {" Flow stopped"} else {format [" %1 s to empty",ceil (_remaining/(LL_rates select _mode))]}];
    };
    {_x ctrlSetText (_texts select _forEachIndex)} forEach _details;
    {
        _x ctrlEnable (_can && {_mounted} && {_rate != _forEachIndex});
        _x ctrlSetBackgroundColor (if (_rate == _forEachIndex) then {[0.08,0.39,0.38,1]} else {_panel});
    } forEach _rates;
    _discard ctrlEnable (_can && {_mounted});
    _totals ctrlSetText format [" In   C %1   B %2   P %3",_total select 0,_total select 1,_total select 2];
    _overlap ctrlSetText (if (_pairs isEqualTo []) then {" No active pairs detected    /    Pending doses are still taking effect."} else {" Interactions    /    "+((_pairs select [0,2]) joinString "    /    ")});
    _extra ctrlSetText (if (count _pairs > 2) then {" "+((_pairs select [2,2]) joinString "    /    ")} else {" Simulated effects only"});
    _stop ctrlEnable _busy;
    _status ctrlSetText (if (_busy) then {format ["#%1    %2    /    %3 s",_job select 0,_job select 1,0 max ceil ((_job select 2)-serverTime)]} else {
        if (player getUnitTrait "Medic") then {"Simulated units   /   C crystalloid    B blood    P plasma"} else {"Observer   /   Medic controls required"}
    });
    uiSleep 0.2;
};
if (!isNull _d) then {{ctrlDelete _x} forEach _owned};
