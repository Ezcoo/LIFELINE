// Local dialog. Store the displayed IDs on the controls so stale clicks cannot
// silently select a different patient when the server removes a row.
disableSerialization;
if (!hasInterface || {dialog} || {!alive player} || {lifeState player == "INCAPACITATED"}) exitWith {};
if !(createDialog "LL_Dispatch") exitWith {systemChat "Dispatch screen unavailable."};
private _d = findDisplay 73030;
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
    _c ctrlSetFontHeight (0.032*_scale);
    if (_text != "") then {_c ctrlSetText _text};
    _c ctrlCommit 0;
    _c
};
["RscText",-1,0,0,1.30,0.98,"",_white,[0.02,0.05,0.075,0.98]] call _make;
["RscText",-1,0,0,1.30,0.008,"",_white,_mint] call _make;
private _title = ["RscText",-1,0.026,0.018,0.81,0.053,"LIFELINE    /    MEDEVAC DISPATCH",_mint] call _make;
_title ctrlSetFontHeight (0.042*_scale);
private _tickets = ["RscText",10,0.87,0.019,0.41,0.05] call _make;
["RscText",-1,0.025,0.078,0.615,0.042,"01    REQUESTS    /    GRID    /    STATUS",_mint] call _make;
private _calls = ["RscListbox",11,0.03,0.125,0.60,0.17,"",_white,_panel] call _make;
["RscText",-1,0.025,0.302,0.615,0.042,"02    TRANSPORT    /    FREE SEATS",_mint] call _make;
private _fleet = ["RscListbox",12,0.03,0.35,0.60,0.17,"",_white,_panel] call _make;
{_x ctrlSetFontHeight (0.026*_scale)} forEach [_calls,_fleet];
["RscText",-1,0.65,0.078,0.62,0.042,"03    LIVE MAP    /    PICKUP + TRANSPORT",_mint] call _make;
private _map = _d ctrlCreate ["RscMapControl",19];
_map ctrlSetPosition [0.5,0.5-0.365*_scale,0.62*_scale,0.395*_scale];
_map ctrlCommit 0;
_map ctrlMapSetPosition [];
[_map] call LL_fnc_dispatchMap;
[_d] call LL_fnc_progress;
private _focus = [];
private _info = ["RscText",13,0.025,0.529,1.25,0.045,"",_gold] call _make;
private _who = ["RscText",14,0.025,0.574,1.25,0.043] call _make;
private _route = ["RscText",15,0.025,0.617,1.25,0.043] call _make;
private _vehicle = ["RscText",16,0.025,0.66,1.25,0.043] call _make;
private _beds = ["RscText",17,0.03,0.715,1.24,0.055,"",_mint,_panel] call _make;
private _times = ["RscText",18,0.025,0.776,1.25,0.055] call _make;
private _assign = ["RscButton",20,0.03,0.865,0.30,0.075,"ASSIGN",_mint,_panel] call _make;
private _release = ["RscButton",21,0.35,0.865,0.29,0.075,"RELEASE",_white,_panel] call _make;
private _locate = ["RscButton",22,0.66,0.865,0.31,0.075,"LOCATE CASE",_gold,_panel] call _make;
private _close = ["RscButton",23,0.99,0.865,0.28,0.075,"CLOSE",_white,_panel] call _make;
_close ctrlAddEventHandler ["ButtonClick",{closeDialog 0}];
{
    _x ctrlAddEventHandler ["ButtonClick",{
        private _btn = _this select 0;
        private _screen = ctrlParent _btn;
        private _list = _screen displayCtrl 11;
        private _assets = _screen displayCtrl 12;
        if (lbCurSel _list < 0 || {lbCurSel _assets < 0}) exitWith {};
        private _id = _list lbValue (lbCurSel _list);
        if (_id != (_btn getVariable ["LL_case",-1])) exitWith {};
        private _idx = (LL_board select 0) findIf {(_x select 1) == _id};
        if (_idx < 0) exitWith {};
        private _row = LL_board select 0 select _idx;
        if (ctrlIDC _btn == 22) exitWith {
            private _pos = getPosATL (vehicle (_row select 0));
            closeDialog 0;
            [_pos,_id] spawn {
                params ["_pos","_id"];
                private _key = format ["LL_focus_%1_%2",_id,diag_frameNo];
                private _m = createMarkerLocal [_key,_pos];
                _m setMarkerTypeLocal "mil_pickup";
                _m setMarkerColorLocal "ColorOrange";
                _m setMarkerTextLocal format ["MEDEVAC #%1 - last position",_id];
                openMap true;
                sleep 0.2;
                mapAnimAdd [0.5,0.08,_pos];
                mapAnimCommit;
                waitUntil {sleep 0.2; !visibleMap};
                deleteMarkerLocal _m;
            };
        };
        private _assigning = ctrlIDC _btn == 20;
        private _asset = if (_assigning) then {
            (LL_board select 5) param [lbCurSel _assets,objNull]
        } else {_btn getVariable ["LL_asset",objNull]};
        if (!isNull _asset) then {
            [player,["release","assign"] select _assigning,_id,_asset] remoteExecCall ["LL_fnc_request",2];
        };
    }];
} forEach [_assign,_release,_locate];
private _ids = [];
while {!isNull _d && {alive player} && {lifeState player != "INCAPACITATED"}} do {
    LL_board params ["_rows","_saved","_lost","_stock","_occupied","_vehicles"];
    _tickets ctrlSetText format ["%1 TICKETS    /    %2 SAVED",_stock,_saved];
    _beds ctrlSetText format ["03    FIELD HOSPITAL    /    %1     +     %2 OF %3 BEDS FREE",mapGridPosition LL_hospital,LL_bedCount-count _occupied,LL_bedCount];
    _times ctrlSetText (if (_occupied isEqualTo []) then {"No patients recovering."} else {
        (_occupied apply {format ["#%1   %2 s to recovery",_x select 0,0 max ceil ((_x select 2)-serverTime)]}) joinString "      /      "
    });
    private _active = _rows select {count (_x select 12) > 0 && {!isNull (_x select 0)}};
    private _new = _active apply {_x select 1};
    if (_new isNotEqualTo _ids) then {
        private _old = if (lbCurSel _calls < 0) then {-1} else {_ids select (lbCurSel _calls)};
        lbClear _calls;
        {private _n = _calls lbAdd " "; _calls lbSetValue [_n,_x]} forEach _new;
        _ids = _new;
        if (count _ids > 0) then {_calls lbSetCurSel (0 max (_ids find _old))};
    };
    {
        private _u = _x select 0;
        private _priority = LL_tags select (_x select 6 select 6);
        private _status = if (vehicle _u != _u) then {"IN TRANSIT"} else {
            if (_x select 2 == "EVAC" && {_u distance LL_hospital <= LL_radius}) then {"AT HOSPITAL"} else {
                if (isNull (_x select 12 select 1)) then {"OPEN"} else {"ASSIGNED"}
            }
        };
        _calls lbSetText [_forEachIndex,format ["#%1    %2    /    %3    /    %4",_x select 1,_priority,mapGridPosition (vehicle _u),_status]];
        _calls lbSetColor [_forEachIndex,if ((_x select 6 select 6) == 1) then {_gold} else {_mint}];
    } forEach _active;
    {
        if (lbSize _fleet <= _forEachIndex) then {_fleet lbAdd " "};
        private _free = if (canMove _x) then {str ([_x,_rows,-1] call LL_fnc_seats)} else {"OUT"};
        _fleet lbSetText [_forEachIndex,format ["%1    /    %2",_x getVariable ["LL_callsign","Unavailable"],_free]];
    } forEach _vehicles;
    if (lbCurSel _fleet < 0) then {_fleet lbSetCurSel 0};
    private _v = _vehicles param [lbCurSel _fleet,objNull];
    _vehicle ctrlSetText (if (isNull _v) then {"Vehicle unavailable"} else {
        format ["Selected   %1    /    grid %2    /    %3",_v getVariable ["LL_callsign","Transport"],mapGridPosition _v,if (isNull driver _v) then {"No driver"} else {name driver _v}]
    });
    private _n = lbCurSel _calls;
    _locate ctrlEnable (_n >= 0);
    if (_n < 0) then {
        _info ctrlSetText "No active requests";
        _who ctrlSetText "Hold Request MEDEVAC beside a casualty to call for transport.";
        _route ctrlSetText "Prepare MEDEVAC also files a request automatically.";
        _assign ctrlEnable false;
        _release ctrlEnable false;
    } else {
        private _row = _active select _n;
        _row params ["_u","_id","_stage","_until","_stable","_label"];
        {_x setVariable ["LL_case",_id]} forEach [_assign,_release,_locate];
        (_row select 12) params ["_caller","_asset","_owner"];
        private _ground = vehicle _u == _u;
        _info ctrlSetText format ["#%1   %2    /    %3",_id,_label,[_row] call LL_fnc_summary];
        _who ctrlSetText format ["Requested by %1    /    %2",_caller,if (isNull _asset) then {"Unassigned"} else {
            format ["%1    /    assigned by %2",_asset getVariable ["LL_callsign","Local vehicle"],if (isNull _owner) then {"former player"} else {name _owner}]
        }];
        _route ctrlSetText format ["%1 m from you    /    %2 m to hospital    /    %3",round (player distance _u),round (_u distance LL_hospital),if (_stage != "EVAC") then {"Medic handoff needed"} else {if (!_ground) then {"Park inside hospital to admit"} else {if (_u distance LL_hospital > LL_radius) then {"Awaiting transport"} else {if (count _occupied >= LL_bedCount) then {"Waiting for bed"} else {"Check circulation"}}}}];
        _assign ctrlEnable (_ground && {isNull _asset} && {canMove _v} && {[_v,_rows,-1] call LL_fnc_seats > 0});
        _release setVariable ["LL_asset",_asset];
        _release ctrlEnable (_ground && {!isNull _asset} && {player == _owner || {player getUnitTrait "Medic"} || {driver _asset == player}});
    };
    private _selected = if (_n < 0) then {-1} else {_active select _n select 1};
    _map setVariable ["LL_selected",_selected];
    _map setVariable ["LL_transport",_v];
    // Frame the route only on selection changes, leaving manual pan and zoom alone.
    if (_focus isNotEqualTo [_selected,_v]) then {
        _focus = [_selected,_v];
        private _from = if (_n < 0) then {LL_pickup} else {getPosATL (vehicle (_active select _n select 0))};
        private _points = [_from,LL_hospital];
        if (_n >= 0) then {
            private _reserved = _active select _n select 12 select 1;
            if (alive _reserved) then {_points pushBack getPosATL _reserved};
        };
        if (alive _v) then {_points pushBack getPosATL _v};
        private _xs = _points apply {_x select 0};
        private _ys = _points apply {_x select 1};
        private _center = [((selectMin _xs)+(selectMax _xs))/2,((selectMin _ys)+(selectMax _ys))/2];
        private _span = 210 max ((selectMax _ys)-(selectMin _ys)) max (((selectMax _xs)-(selectMin _xs))*0.6);
        private _zoom = 0.01 max (1 min (1.45*_span*safeZoneH/(worldSize*0.395*_scale)));
        _map ctrlMapAnimAdd [0.28,_zoom,_center];
        ctrlMapAnimCommit _map;
    };
    uiSleep 0.25;
};
if (!isNull _d) then {_d closeDisplay 2};
