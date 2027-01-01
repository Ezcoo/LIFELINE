if (!hasInterface) exitWith {};
waitUntil {sleep 0.1; !isNull player && {!isNil "LL_board"}};
[] spawn LL_fnc_alarm;
[] spawn LL_fnc_cuffAudio;
LL_showUntil = diag_tickTime + 14;
LL_nearCargo = [];
LL_admitCargo = [];
LL_moving = "";
waitUntil {sleep 0.1; !isNull findDisplay 46};
[findDisplay 46,true] call LL_fnc_progress;
(findDisplay 46) displayAddEventHandler ["KeyDown",{
    params ["_display","_key","_shift","_ctrl"];
    if (_key != 32 || {!_shift} || {!_ctrl} || {dialog}) exitWith {false};
    [] spawn LL_fnc_console;
    true
}];
player createDiaryRecord ["Diary",["LIFELINE | Dispatch",
    "Hold Request MEDEVAC beside a casualty or let Prepare MEDEVAC file it automatically. Scroll to MEDEVAC dispatch or press Ctrl + Shift + D. Select a case and a vehicle, then Assign. A teammate must drive or fly it. Release before switching vehicles. Unloading frees the assignment.<br/><br/>Hospital beds fill on admission. Keep waiting patients stable. A ticket returns when a bed clears."]];
private _forcedBefore = false;
private _sprintBefore = false;
player createDiaryRecord ["Diary",["LIFELINE | Field guide",
    "At the cones spawn a practice casualty. Aim at them and open Patient chart. Use the Body, Monitor and Defib tabs for instruments. Select Physical exam and press Start. The monitor refreshes every two seconds. BP cycles every 30 seconds. Repeat the exam to update physical findings. Use the tag entries to set priority in dispatch. Close the chart for Request and Prepare MEDEVAC.<br/><br/>Carry or load the patient. Open the chart aboard from the scroll menu. Drivers must park. Park inside the green circle. A medic aboard or beside the vehicle can admit a patient with circulation. Recovery returns a ticket. Scroll to Case debrief after the field case closes. All physiology and timings are fictional game rules."]];
systemChat "LIFELINE  /  Scroll to Medical guide or open GUIDE in the patient chart.";
player createDiaryRecord ["Diary",["LIFELINE | Meds",
    "Open MEDS for the shared medication and infusion panel. Select a compound and press Give. Cyan bars show active exposure. A pending amount may still be taking effect. Multiple doses can overlap. Check the monitor and repeat physical exams.<br/><br/>Mount one bag at a time. Select a flow rate, pause or discard. Flow continues through transport. With finite supplies, refill near a crate. Names are real. Levels, timing and interactions use fictional game rules."]];
player createDiaryRecord ["Diary",["LIFELINE | Instruments",
    "Open Patient chart and select Body, Monitor or Defib. Body shows the last exam. Choose the patient's left or right limb before local care. Re-examine to refresh.<br/><br/>Connect activates routine beats within 36 metres and warnings within 72 metres, or in the same vehicle. A continuous alarm means no measured pulse. AUTO plays the pulse on all tabs of this chart. ALL keeps nearby pulses audible with charts closed. Alerts take turns and overlap only when their repeat windows are too short. Two repetitions mean warning, three mean critical. Yellow values warn, red values are critical. Visual alerts remain active on MUTE. MUTE silences your monitor and cuff. Monitor audio can be muted separately from the ready tone. Defib shows the charge owner and time left. The simulation uses fictional game signals."]];
player createDiaryRecord ["Diary",["LIFELINE | Moving patients",
    "After Prepare MEDEVAC, aim at the patient and hold Load patient within 12 m of a parked transport. The ambulance van uses its two stretchers. If farther away, drag or carry closer and scroll to Load patient.<br/><br/>During transport, match the patient number on the case board to the hold action. Passengers can work while moving. The driver or pilot must park on the ground first."]];
private _bound = objNull;
private _installed = [];
private _hadHint = false;
while {true} do {
    if (!isNull player && {alive player}) then {
        if (_bound != player) then {
            _bound = player;
            LL_moving = "";
            [player] call LL_fnc_bind;
        };
        LL_board params ["_rows","_saved","_lost","_tickets"];
        private _idx = _rows findIf {(_x select 10 select 0) == player};
        private _motion = if (_idx < 0) then {""} else {_rows select _idx select 10 select 1};
        if (_motion != LL_moving) then {
            if (_motion == "") then {
                player forceWalk _forcedBefore;
                player allowSprint _sprintBefore;
                if (vehicle player == player && {lifeState player != "INCAPACITATED"}) then {player switchMove ""};
            } else {
                if (LL_moving == "") then {
                    _forcedBefore = isForcedWalk player;
                    _sprintBefore = isSprintAllowed player;
                };
                // Vanilla shoulder carry has directional runs, but no walking cycle.
                player allowSprint false;
                player forceWalk (_forcedBefore || {_motion == "drag"});
                player switchMove (if (_motion == "carry") then {"AcinPercMstpSrasWrflDnon"} else {"AcinPknlMstpSrasWrflDnon"});
            };
            LL_moving = _motion;
        };
        private _keep = [];
        // Reinstall only when a case changes body, vehicle or available treatments.
        // Dispatch changes must not cancel an in-progress treatment or charge.
        private _keys = _rows apply {[_x select 0,_x select 1,_x select 2,_x select 4,player,vehicle (_x select 0),_x select 10]};
        {
            _x params ["_key","_ids","_off"];
            _key params ["_u","_id","_stage","_stable","_observer","_actionObject"];
            if (_key in _keys) then {_keep pushBack _x} else {
                if (!isNull _actionObject) then {{[_actionObject,_x] call BIS_fnc_holdActionRemove} forEach _ids};
                if (!isNull _observer) then {{_observer removeAction _x} forEach _off};
            };
        } forEach _installed;
        _installed = _keep;
        private _cargo = [];
        private _admissions = [];
        private _lines = [];
        {
            _x params ["_u","_id","_stage","_until","_stable","_label"];
            if (!isNull _u) then {
                // Voice setup belongs to the body, not the changing treatment menu.
                // Each observer (including JIP) silences each AI only once.
                if (_stage != "PLAYER" && {!isPlayer _u} && {!(_u getVariable ["LL_voiceSet",false])}) then {
                    if (isClass (configFile >> "CfgVoice" >> "NoVoice") && {speaker _u != "NoVoice"}) then {
                        _u setSpeaker "NoVoice";
                    };
                    _u setVariable ["LL_voiceSet",true];
                };
                if ((_x select 11 select 1) > serverTime) then {[_x] call LL_fnc_readyTone};
                private _key = _keys select _forEachIndex;
                if ((_installed findIf {(_x select 0) isEqualTo _key}) < 0) then {
                    private _ids = if (_u == player) then {[]} else {[_x,_key select 5] call LL_fnc_actions};
                    private _off = if (_stage == "EVAC") then {[_u,_id,_label] call LL_fnc_transport} else {[]};
                    _installed pushBack [_key,_ids,_off];
                };
                private _aboard = vehicle _u != _u;
                if (_aboard && {player distance vehicle _u <= LL_loadRange}) then {
                    _cargo pushBack _id;
                    if ([player,_u,vehicle _u] call LL_fnc_canAdmitFrom) then {_admissions pushBack _id};
                };
                if (diag_tickTime < LL_showUntil || {player distance vehicle _u < 15}) then {
                    private _care = [_x] call LL_fnc_summary;
                    private _status = if (_aboard) then {"IN TRANSIT"} else {if (_stage == "EVAC") then {"EVAC"} else {"DOWN"}};
                    if ((_x select 10 select 1) != "") then {_status = toUpper (_x select 10 select 1)};
                    _lines pushBack format ["#%1   %2%3%4   /   %5",_id,_label,toString [10],_status,_care];
                };
            };
        } forEach _rows;
        LL_nearCargo = _cargo;
        LL_admitCargo = _admissions;
        if (!dialog && {_lines isNotEqualTo [] || {diag_tickTime < LL_showUntil}}) then {
            private _step = "";
            if (LL_drill) then {
                if (_rows isEqualTo []) then {
                    _step = if (player distance LL_hospital < 35) then {"Scroll > Return to pickup"} else {
                        if (player getUnitTrait "Medic") then {"At the cones, scroll to spawn a practice casualty."} else {"With a medic nearby, scroll to simulate a wound."}
                    };
                };
                if (_cargo isNotEqualTo []) then {
                    _step = if (vehicle player == player) then {"At hospital, admit from the parked vehicle or unload."} else {"Scroll for Patient chart. Drivers must park. Admit from the parked vehicle at the square H."};
                };
                if (LL_moving != "") then {_step = "Scroll to load directly or put down the patient."};
                if (lifeState player == "INCAPACITATED") then {_step = "Awaiting a medic. Use Respawn to give up."};
            };
            private _supplies = "";
            if (player getUnitTrait "Medic") then {
                _supplies = if (LL_unlimitedSupplies) then {"\nUnlimited treatment supplies"} else {
                    private _stock = player getVariable ["LL_stock",LL_supplies];
                    format ["\nAirways %1   /   Charges %2   /   FAK %3",_stock select 0,_stock select 1,{_x == "FirstAidKit"} count items player]
                };
            };
            hintSilent format ["LIFELINE  0.7    /    %1 tickets\nRecovered %2    |    Lost %3%6\nBeds occupied %7 / %8\n\n%4\n%5",_tickets,_saved,_lost,_lines joinString "\n\n",_step,_supplies,count (LL_board select 4),LL_bedCount];
            _hadHint = true;
        } else {
            if (_hadHint) then {hintSilent ""; _hadHint = false};
        };
    };
    [LL_board select 0,player] call LL_fnc_equipment;
    sleep 0.35;
};
