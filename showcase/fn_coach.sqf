if (LL_live) exitWith {[] call LL_fnc_liveHUD};
// Local presentation reads the replicated course. Late joiners start at the current goal.
disableSerialization;
if (isNil "LL_course") exitWith {};
LL_course params ["_level","_state","_id","_done","_crew"];
([_level] call LL_fnc_lessons) params ["_name","_rank","_brief","_steps"];
private _last = missionNamespace getVariable ["LL_lastLesson",[-1,[]]];
private _new = if (_last select 0 == _id) then {_done-(_last select 1)} else {[]};
private _hide = missionNamespace getVariable ["LL_hideCoach",false];
private _heading = ["MILITARY   /   ALTIS AIRPORT","CIVILIAN   /   KAVALA"] select LL_scenario;
private _goal = _name;
private _text = _brief;
private _foot = "Scroll at the orange cones and select Start guided call.";
private _number = 0;
private _color = "#73ead1";
private _total = count _steps;
private _near = player distance LL_pickup < 20;
private _back = if (_near) then {"Scroll to Start guided call."} else {"Get out and scroll to Return to pickup."};
private _complete = [];
{
    if (_x select 0 in _done) then {
        _number = _number+1;
        if (_x select 0 in _new) then {_complete pushBack (_x select 1)};
    };
} forEach _steps;
if ("team" in _new) then {_complete pushBack "Two responders working on the same patient"};
if (_complete isNotEqualTo []) then {
    systemChat ("LIFELINE   /   Confirmed   +   "+(_complete joinString "   +   "));

    LL_lastCheck = [_complete select 0,diag_tickTime+3];
};
// A completion and next objective often arrive together. Delay the prompt
// until the acknowledgement clears. Do not replay old completions on join.
private _pending = _steps findIf {!((_x select 0) in _done)};
private _current = if (_state == "active" && {_pending >= 0}) then {[_id,_pending]} else {[]};
private _old = missionNamespace getVariable ["LL_currentGoal",[]];
if (hasInterface && {!_hide}) then {
    if (_complete isNotEqualTo []) then {
        playSoundUI [getMissionPath "sfx\step_done.ogg",0.48,1,true];
    };
    if (_current isNotEqualTo [] && {_old isNotEqualTo _current}) then {
        LL_promptAt = diag_tickTime + ([0,3] select (_complete isNotEqualTo []));
    };
    if (_current isNotEqualTo [] && {(missionNamespace getVariable ["LL_promptAt",-1]) >= 0} && {diag_tickTime >= LL_promptAt} && {diag_tickTime >= ((missionNamespace getVariable ["LL_lastCheck",["",-1]]) select 1)}) then {
        playSoundUI [getMissionPath "sfx\step_new.ogg",0.42,1,true];
        LL_promptAt = -1;
    };
};
if (_current isEqualTo [] || {_hide}) then {LL_promptAt = -1};
LL_currentGoal = _current;
LL_lastLesson = [_id,+_done];
switch (_state) do {
    case "ready": {
        _goal = "Three calls. Rising difficulty.";
        _text = "Begin with a bleeding wound, manage a chest injury, then face cardiac arrest. Every slot is a medic. Game simulation only. Play solo or treat the SAME patient simultaneously with teammates.";
        _foot = _back+"   /   Call 1   +   First pickup";
    };
    case "lost"; case "retry": {
        _goal = ["Restart requested","Patient lost"] select (_state == "lost");
        _text = "Retry this call without losing earlier passes. Review Case debrief after a loss. Split tasks between medics or use the solo route.";
        _foot = _rank+"   /   "+_back;
        _color = "#ffc17b";
    };
    case "passed": {
        _heading = format ["CALL  %1 / 3    +    RECOVERED",_level+1];
        _goal = "Ticket returned   /   +1";
        if (_level < 2) then {
            private _next = [_level+1] call LL_fnc_lessons;
            _text = "Next   /   "+(_next select 0)+". "+(_next select 2);
            _foot = _back;
        } else {
            _goal = "All three calls complete";
            _text = "You brought every case home. Try again with two medics working together, or build your own mission. Open the map diary under Mission makers for the programmer guide.";
            _foot = "github.com/Ezcoo/LIFELINE   /   "+_back;
        };
    };
    case "active": {
        private _i = _steps findIf {!((_x select 0) in _done)};
        if (_i < 0) exitWith {};
        (_steps select _i) params ["_key","_title","_detail"];
        _heading = _rank+"   /   "+toUpper _name;
        _goal = _title;
        _text = _detail;
        if (_number == 0) then {_text = _brief+" "+_text};
        _foot = format ["%1 / %2 confirmed    +    %3 responders    +    %4 tickets",_number,_total,_crew,LL_board select 3];
        if ("team" in _done) then {_foot = _foot+"   /   Team care confirmed"};
        if (_key == "saved") then {_foot = "Beds in use   /   "+str count (LL_board select 4)+" of "+str LL_bedCount};
        private _idx = (LL_board select 0) findIf {_x select 1 == _id};
        if (_idx >= 0) then {
            private _r = LL_board select 0 select _idx;
            private _u = _r select 0;
            if (_key == "arrival" && {vehicle _u == _u}) then {
                _goal = "Bring the patient inside";
                _text = "Drag or carry the patient into the green hospital circle, then put them down. You can also reassign transport and reload.";
            };
            if (_key == "assign" && {_r select 10 select 1 != ""}) then {_text = "Put down the patient, then use MEDEVAC dispatch to assign your transport again."};
            private _s = _r select 6;
            if (_key == "cabin") then {_foot = format ["%1 m from pickup   /   50 m required",round (vehicle _u distance2D LL_pickup)]};
            if (_key == "arrival") then {_foot = format ["%1 m to hospital   /   25 m radius",round (vehicle _u distance2D LL_hospital)]};
            if (_s select 4 && {count (_s select 2) >= 7} && {_s select 2 select 0 == 0} && {!(_key in ["cpr","pulse"])}) then {
                _goal = "No pulse   /   "+(_s select 2 select 6);
                _text = "Reopen DEFIB. Use CPR and breathing support. For VF charge and use the charge. Resume the route once the pulse returns.";
                _color = "#ff907e";
            };
        };
    };
};
private _bar = "";
for "_i" from 1 to _total do {_bar = _bar + (if (_i <= _number) then {"<t color='#73ead1'>| </t>"} else {"<t color='#778995'>| </t>"})};
private _tick = missionNamespace getVariable ["LL_lastCheck",["",-1]];
private _ack = if (diag_tickTime < _tick select 1) then {"+ Confirmed   /   "+(_tick select 0)} else {""};
private _dialog = findDisplay 74040;
if (!isNull _dialog) then {
    private _strip = _dialog displayCtrl 8820;
    _strip ctrlShow (!_hide);
    if (!isNull _strip && {!_hide}) then {
        private _line = if (_ack != "") then {_ack} else {"NEXT   /   "+_goal+"    -    "+_text};
        _strip ctrlSetText _line;
        _strip ctrlSetTooltip _line;
        _strip ctrlSetFontHeight (0.023*LL_coachScale);
        if (ctrlTextWidth _strip > 1.27*LL_coachScale) then {
            _strip ctrlSetFontHeight ((0.023*LL_coachScale*1.27*LL_coachScale/(ctrlTextWidth _strip)) max (0.017*LL_coachScale));
            if (ctrlTextWidth _strip > 1.27*LL_coachScale) then {_strip ctrlSetText ("NEXT   /   "+_goal+"    -    Hover for details")};
        };
    };
};
if (dialog || {_hide}) exitWith {if (missionNamespace getVariable ["LL_coachVisible",false]) then {hintSilent ""; LL_coachVisible = false}};
LL_coachVisible = true;
hintSilent parseText format ["<t align='left' color='%1' size='0.95'>%2</t><br/><t align='left' size='1.22'>%3</t><br/><br/><t align='left' size='1'>%4</t><br/><br/><t color='#ffc17b' size='0.91'>%5</t><br/>%6<br/><t size='0.85' color='#bde6ec'>%7</t>",_color,_heading,_goal,_text,_ack,_bar,_foot];
