params ["_unit"];
_unit allowDamage false;
_unit addAction ["<t color='#63E6BE'>LIFELINE  /  Treat aboard</t>",{
    private _rows = LL_board select 0;
    private _idx = _rows findIf {vehicle (_x select 0) == vehicle player && {[player,_x] call LL_fnc_canTreat}};
    if (_idx < 0) exitWith {systemChat "Drivers must park on the ground. Stay seated to treat."};
    private _row = _rows select _idx;
    [_row select 1,_row select 0] spawn LL_fnc_medical;
},nil,8,false,true,"","_target == _this && {vehicle _this != _this} && {(LL_board select 0) findIf {vehicle (_x select 0) == vehicle player} >= 0}"];
if (LL_live) exitWith {
    _unit addAction ["<t color='#63E6BE'>LIFELINE  /  Start new shift</t>",{
        [player,"shift",LL_shift select 2] remoteExecCall ["LL_fnc_request",2];
    },nil,6,true,true,"","_this == _target && {!isNil 'LL_shift'} && {LL_shift select 1 == 'end'}"];
    _unit createDiaryRecord ["Diary",["LIFELINE | Live dispatch","Respond to five calls. Operations files each request. Use the orange map marker or MEDEVAC dispatch to locate the patient. Vehicle assignment is optional. Examine, stabilize for eight seconds and prepare MEDEVAC. Multiple medics can work together. Load directly within 12 m or move the patient closer. Use Treat aboard during evacuation. Solo drivers must park to treat.<br/><br/>Admit inside the green circle. Only recovery counts. With finite supplies, refill at the hospital crate. All thresholds are fictional game mechanics."]];
};
_unit addAction ["LIFELINE  /  Show or hide instructor",{
    LL_hideCoach = !(missionNamespace getVariable ["LL_hideCoach",false]);
    if (LL_hideCoach) then {hintSilent "";systemChat "Instructor hidden. Use Show or hide instructor to bring it back."};
},nil,0.2,false,true,"","_this == _target"];
_unit addAction ["<t color='#63E6BE'>LIFELINE  /  Start guided call</t>",{
    [player,"lesson",LL_course select 2] remoteExecCall ["LL_fnc_request",2];
},nil,8,true,true,"","_this == _target && {vehicle _this == _this} && {_this distance LL_pickup < 20} && {LL_course select 1 != 'active'}"];
_unit addAction ["LIFELINE  /  Return to pickup",{
    [player,"returnLesson"] remoteExecCall ["LL_fnc_request",2];
},nil,5,false,true,"","_this == _target && {vehicle _this == _this} && {_this distance LL_pickup > 20} && {LL_course select 1 != 'active' || {'admit' in (LL_course select 3)}}"];
_unit addAction ["LIFELINE  /  Restart call...",{
    if (LL_course select 2 == (player getVariable ["LL_confirmId",-1]) && {diag_tickTime < (player getVariable ["LL_confirmUntil",-1])}) then {
        [player,"retry",LL_course select 2] remoteExecCall ["LL_fnc_request",2];
        player setVariable ["LL_confirmUntil",-1];
    } else {
        player setVariable ["LL_confirmUntil",diag_tickTime+6];
        player setVariable ["LL_confirmId",LL_course select 2];
        systemChat "Restart affects the whole team. Select Restart call again within 6 seconds to confirm.";
    };
},nil,0.1,false,true,"","_this == _target && {vehicle _this == _this} && {LL_course select 1 == 'active'} && {!('admit' in (LL_course select 3))}"];
_unit createDiaryRecord ["Diary",["LIFELINE | Mission makers","Build your own evacuation route. Get the vanilla mission source and programmer guide at <a href='https://github.com/Ezcoo/LIFELINE'>github.com/Ezcoo/LIFELINE</a>.<br/><br/>Start with the base mission. Set pickup, hospital and beds in fn_config.sqf. Replace fn_layout.sqf for your terrain. Keep both initialization scripts and merge description.ext registrations. Disable LL_drill for live operations. See README for the full integration path."]];
_unit createDiaryRecord ["Diary",["LIFELINE | Three calls","Each call is harder. Start at the orange cones. Every slot is a medic. Two medics can treat the SAME patient simultaneously. Split the exam and monitor, breathing and fluids, or CPR and charging. Only the charging operator can discharge. Solo drivers can stop, remain seated and choose Treat aboard. All treatments and effects are fictional game mechanics.<br/><br/>In a normal mission a stable player can return to duty in the field. Prepare MEDEVAC sends the player to base and an AI inherits the case. Here the patient is already AI. Recovery returns a ticket after 15 seconds. Calls reset training supplies and tickets."]];
