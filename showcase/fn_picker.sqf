// Local startup. Reopen after Escape, but never override a confirmed route.
disableSerialization;
if (!hasInterface) exitWith {};
waitUntil {uiSleep 0.1; !isNull player && {!isNull findDisplay 46} && {!isNil "LL_scenario"} && {time > 0}};
player allowDamage false;
while {LL_scenario < 0} do {
    if (!dialog && {createDialog "LL_ScenarioPicker"}) then {
        private _d = findDisplay 74041;
        private _s = (safeZoneW/1.26) min (safeZoneH/0.98);
        private _navy = [0.018,0.043,0.069,0.99];
        private _panel = [0.062,0.115,0.16,1];
        private _mint = [0.42,0.94,0.79,1];
        private _white = [0.94,0.98,1,1];
        private _muted = [0.72,0.81,0.87,1];
        private _make = {
            params ["_class","_id","_x0","_y0","_w","_h","_text","_font","_color",["_bg",[0,0,0,0]]];
            private _c = _d ctrlCreate [_class,_id];
            _c ctrlSetPosition [0.5+(_x0-0.58)*_s,0.5+(_y0-0.44)*_s,_w*_s,_h*_s];
            _c ctrlSetBackgroundColor _bg;
            _c ctrlSetTextColor _color;
            _c ctrlSetFontHeight (_font*_s);
            _c ctrlSetShadow 0;
            _c ctrlSetText _text;
            _c ctrlCommit 0;
            if (ctrlTextWidth _c > (_w-0.016)*_s && {_text != ""}) then {
                _c ctrlSetFontHeight (_font*_s*(_w-0.016)*_s/(ctrlTextWidth _c));
            };
            _c
        };
        ["RscText",-1,0,0,1.16,0.88,"",0.03,_white,_navy] call _make;
        ["RscText",-1,0,0,1.16,0.008,"",0.03,_white,_mint] call _make;
        ["RscText",-1,0.04,0.036,1.08,0.044,"LIFELINE    /    FIRST RESPONSE                                      ALTIS     +     1 - 6 PLAYERS",0.026,_mint] call _make;
        ["RscText",-1,0.036,0.085,1.08,0.078,"Choose your team and shift",0.055,_white] call _make;
        ["RscText",-1,0.04,0.166,1.08,0.048,"First confirmation sets the team and mode for everyone.",0.028,_muted] call _make;
        {
            _x params ["_label","_location","_kit","_note"];
            private _i = _forEachIndex;
            private _left = 0.04+0.55*_i;
            ["RscText",-1,_left,0.248,0.53,0.293,"",0.03,_white,_panel] call _make;
            ["RscText",110+_i,_left,0.248,0.53,0.006,"",0.03,_white,_muted] call _make;
            private _button = ["RscButton",100+_i,_left+0.014,0.27,0.502,0.073,_label,0.033,_white,_navy] call _make;
            _button ctrlAddEventHandler ["ButtonClick",{
                private _c = _this select 0;
                (ctrlParent _c) setVariable ["LL_choice",ctrlIDC _c-100];
            }];
            ["RscText",-1,_left+0.016,0.36,0.496,0.051,_location,0.032,_white] call _make;
            ["RscText",-1,_left+0.016,0.414,0.496,0.044,_kit,0.026,_muted] call _make;
            ["RscText",-1,_left+0.016,0.47,0.496,0.047,_note,0.026,[_muted,[1,0.77,0.35,1]] select _i] call _make;
        } forEach [
            ["MILITARY","Altis Airport","Combat medics  /  Field hospital","Base game"],
            ["CIVILIAN","Kavala Hospital","Paramedics  /  Ambulance van","Requires Laws of War DLC"]
        ];
        {
            private _b = ["RscButton",130+_forEachIndex,0.04+0.273*_forEachIndex,0.566,0.261,0.068,_x,0.029,_white,_panel] call _make;
            _b ctrlAddEventHandler ["ButtonClick",{
                private _c = _this select 0;
                (ctrlParent _c) setVariable ["LL_mode",ctrlIDC _c-130];
            }];
        } forEach ["TRAINING","GROUND","AIR RESCUE","MIXED"];
        private _info = ["RscText",-1,0.04,0.646,1.08,0.047,"",0.025,_muted] call _make;
        private _pilot = ["RscButton",140,0.367,0.704,0.313,0.06,"PILOT    /    PLAYER",0.028,_white,_panel] call _make;
        _pilot ctrlAddEventHandler ["ButtonClick",{
            private _d = ctrlParent (_this select 0);
            _d setVariable ["LL_ai",!(_d getVariable ["LL_ai",false])];
        }];
        private _driver = ["RscButton",141,0.04,0.704,0.313,0.06,"DRIVER / PLAYER",0.028,_white,_panel] call _make;
        _driver ctrlAddEventHandler ["ButtonClick",{
            private _d = ctrlParent (_this select 0);
            _d setVariable ["LL_driveAI",!(_d getVariable ["LL_driveAI",false])];
        }];
        private _status = ["RscText",-1,0.04,0.767,0.64,0.05,"Select Military or Civilian above.",0.027,_mint] call _make;
        private _ok = ["RscButton",120,0.695,0.718,0.425,0.095,"CONFIRM SELECTION",0.03,_mint,_panel] call _make;
        _ok ctrlEnable false;
        _ok ctrlAddEventHandler ["ButtonClick",{
            private _button = _this select 0;
            private _d = ctrlParent _button;
            private _choice = _d getVariable ["LL_choice",-1];
            if (_choice in [0,1] && {LL_scenario < 0}) then {
                _button ctrlEnable false;
                _d setVariable ["LL_sent",diag_tickTime];
                [player,"selectTeam",_choice,objNull,_d getVariable ["LL_mode",0],_d getVariable ["LL_ai",false],_d getVariable ["LL_driveAI",false]] remoteExecCall ["LL_fnc_request",2];
            };
        }];
        while {!isNull _d && {LL_scenario < 0}} do {
            private _choice = _d getVariable ["LL_choice",-1];
            private _mode = _d getVariable ["LL_mode",0];
            {
                private _b = _d displayCtrl (130+_forEachIndex);
                _b ctrlSetTextColor ([_white,_mint] select (_mode == _forEachIndex));
                _b ctrlSetText ((["",">  "] select (_mode == _forEachIndex))+_x);
            } forEach ["TRAINING","GROUND","AIR RESCUE","MIXED"];
            _driver ctrlShow (_mode in [1,3]);
            private _drive = _d getVariable ["LL_driveAI",false];
            _driver ctrlSetText (["DRIVER  /  PLAYER","DRIVER  /  AI"] select _drive);
            _driver ctrlSetTextColor ([_white,_mint] select _drive);
            _pilot ctrlShow (_mode >= 2);
            private _ai = _d getVariable ["LL_ai",false];
            _pilot ctrlSetText (["PILOT  /  PLAYER","PILOT  /  AI"] select _ai);
            _pilot ctrlSetTextColor ([_white,_mint] select _ai);
            _info ctrlSetText (["Three guided calls of increasing difficulty. Follow the instructor.","Road calls near base. Click DRIVER to switch between player and AI.","Long-range rescue. Click PILOT to switch between player and AI.","Road and air calls. Click DRIVER and PILOT to choose each separately."] select _mode);
            private _sent = diag_tickTime-(_d getVariable ["LL_sent",-10]) < 3;
            {
                private _on = _choice == _forEachIndex;
                private _b = _d displayCtrl (100+_forEachIndex);
                _b ctrlSetTextColor ([_white,_mint] select _on);
                _b ctrlSetText ((["","[ SELECTED ]    "] select _on)+_x);
                (_d displayCtrl (110+_forEachIndex)) ctrlSetBackgroundColor ([_panel,_mint] select _on);
            } forEach ["MILITARY","CIVILIAN"];
            _ok ctrlEnable (_choice >= 0 && {!_sent});
            if (_choice >= 0) then {_status ctrlSetText (if (_sent) then {"Waiting for server..."} else {["Military selected   /   Altis Airport","Civilian selected   /   Kavala"] select _choice})};
            uiSleep 0.08;
        };
        if (!isNull _d) then {_d closeDisplay 1};
    };
    uiSleep 0.15;
};
waitUntil {uiSleep 0.1; !isNil "LL_duty" && {!isNil "LL_live"} && {!isNil "LL_board"} && {!isNil "LL_course"} && {LL_scenario == 0 || {!isNil "LL_paramedics" && {!isNull LL_paramedics}}}};
[] call LL_fnc_route;
private _slot = player getVariable ["LL_slot",0];
player setPosATL (LL_spawn vectorAdd [((_slot mod 3)-1)*1.6,2*floor (_slot/3),0]);
player setDir (player getDir (if (LL_duty == 2) then {LL_pad} else {LL_vehiclePos}));
systemChat format ["LIFELINE   /   %1   /   %2",LL_unitName,LL_destination];
[] spawn LL_fnc_client;
