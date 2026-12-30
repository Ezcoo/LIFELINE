if (!hasInterface) exitWith {};
waitUntil {sleep 0.1; !isNull player && {!isNil "LL_board"}};
LL_showUntil = diag_tickTime + 14;
LL_nearCargo = [];
player createDiaryRecord ["Diary",["LIFELINE | Field guide",
    "SOLO: Select a medic. Use the scroll menu to spawn a casualty between the orange cones. Look at them and hold the displayed action key to stabilize, then prepare MEDEVAC.<br/><br/>LOAD: Hold Load near a parked truck or helicopter. Drive north along the runway to the green hospital marker. Park on the square H, get out and use Unload in your scroll menu. Stand clear with open ground on your right.<br/><br/>ADMIT: Look at the unloaded patient and hold Admit. Only a medic can hand off or admit. Treatment needs one First Aid Kit. Kits are in supply boxes by both stations.<br/><br/>MULTIPLAYER: A teammate can simulate a wound. Prepare MEDEVAC to send them to base and leave a patient, or stabilize and return them to duty. Use the case board for timers."]];
systemChat "LIFELINE  /  Open the scroll menu at pickup. See Map > Briefing for the field guide.";
private _bound = objNull;
private _installed = [];
private _hadHint = false;
while {true} do {
    if (!isNull player && {alive player}) then {
        if (_bound != player) then {
            _bound = player;
            [player] call LL_fnc_bind;
        };
        LL_board params ["_rows","_saved","_lost","_tickets"];
        private _keep = [];
        private _keys = _rows apply {[_x select 0,_x select 1,_x select 2,_x select 4,player]};
        {
            _x params ["_key","_ids","_off"];
            _key params ["_u","_id","_stage","_stable","_observer"];
            if (_key in _keys) then {_keep pushBack _x} else {
                if (!isNull _u) then {{[_u,_x] call BIS_fnc_holdActionRemove} forEach _ids};
                if (_off >= 0 && {!isNull _observer}) then {_observer removeAction _off};
            };
        } forEach _installed;
        _installed = _keep;
        private _cargo = [];
        private _lines = [];
        {
            _x params ["_u","_id","_stage","_until","_stable","_label"];
            if (!isNull _u) then {
                private _key = _keys select _forEachIndex;
                if ((_installed findIf {(_x select 0) isEqualTo _key}) < 0) then {
                    private _ids = if (_u == player) then {[]} else {[_x] call LL_fnc_actions};
                    private _off = if (_stage == "EVAC") then {[_u,_id,_label] call LL_fnc_transport} else {-1};
                    _installed pushBack [_key,_ids,_off];
                };
                private _aboard = vehicle _u != _u;
                if (_aboard && {player distance vehicle _u < LL_loadRange}) then {_cargo pushBack _id};
                if (diag_tickTime < LL_showUntil || {player distance vehicle _u < 15}) then {
                    private _care = if (_stable) then {"STABLE"} else {"BLEEDING"};
                    private _status = if (_aboard) then {"IN TRANSIT"} else {if (_stage == "EVAC") then {"EVAC"} else {"DOWN"}};
                    _lines pushBack format ["#%1   %2%3%4   /   %5   /   %6 s",_id,_label,toString [10],_status,_care,0 max ceil (_until-serverTime)];
                };
            };
        } forEach _rows;
        LL_nearCargo = _cargo;
        if (_lines isNotEqualTo [] || {diag_tickTime < LL_showUntil}) then {
            private _step = "";
            if (LL_drill) then {
                if (_rows isEqualTo []) then {
                    _step = if (player distance LL_hospital < 35) then {"Scroll > Return to pickup"} else {
                        if (player getUnitTrait "Medic") then {"At the cones, scroll to spawn a practice casualty."} else {"With a medic nearby, scroll to simulate a wound."}
                    };
                };
                if (_cargo isNotEqualTo []) then {_step = "Park on the square H, get out and scroll to unload."};
                if (lifeState player == "INCAPACITATED") then {_step = "Awaiting a medic. Use Respawn to give up."};
            };
            hintSilent format ["LIFELINE    /    %1 tickets\nRecovered %2    |    Lost after handoff %3\n\n%4\n%5",_tickets,_saved,_lost,_lines joinString "\n\n",_step];
            _hadHint = true;
        } else {
            if (_hadHint) then {hintSilent ""; _hadHint = false};
        };
    };
    sleep 0.35;
};
