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
    if (LL_duty in [1,3]) then {[_unit] call LL_fnc_driverMenu};
    if (LL_duty >= 2) then {[_unit] call LL_fnc_pilotMenu};
    _unit addAction ["<t color='#63E6BE'>LIFELINE  /  Start new shift</t>",{
        [player,"shift",LL_shift select 2] remoteExecCall ["LL_fnc_request",2];
    },nil,6,true,true,"","_this == _target && {!isNil 'LL_shift'} && {LL_shift select 1 == 'end'}"];
    _unit addAction ["LIFELINE  /  Show or hide dispatch HUD",{
        LL_quiet = !(missionNamespace getVariable ["LL_quiet",false]);
    },nil,0.2,false,true,"","_this == _target"];
    _unit addAction ["LIFELINE  /  Take next call",{
        [player,"nextCall",LL_shift select 2] remoteExecCall ["LL_fnc_request",2];
    },nil,2,true,true,"","_this == _target && {!isNil 'LL_shift'} && {LL_shift select 1 in ['saved','lost']}"];
    _unit addAction ["LIFELINE  /  End shift for crew...",{
        if (diag_tickTime < (player getVariable ["LL_endUntil",-1])) then {
            [player,"standDown",LL_shift select 2] remoteExecCall ["LL_fnc_request",2];
            player setVariable ["LL_endUntil",-1];
        } else {
            player setVariable ["LL_endUntil",diag_tickTime+6];
            systemChat "Select End shift again within six seconds to stand down the whole crew.";
        };
    },nil,0.1,false,true,"","_this == _target && {!isNil 'LL_shift'} && {LL_shift select 1 in ['saved','lost']}"];
    _unit addAction ["LIFELINE  /  Recover empty fleet at base",{
        [player,"recover",LL_shift select 2] remoteExecCall ["LL_fnc_request",2];
    },nil,0.3,false,true,"","_this == _target && {vehicle _this == _this} && {!isNil 'LL_shift'} && {(_this distance2D LL_pad) min (_this distance2D LL_hospital) < 35}"];
    _unit createDiaryRecord ["Diary",["LIFELINE | Dispatch","Stay on duty as long as you like. Check Tasks and the map for each report. Choose an AI driver for road calls or request one beside a parked vehicle. Board as a passenger, choose Drive to pickup, load the patient and choose Drive to hospital. Use Stop here to pause and dismiss the driver while parked to take over.<br/><br/>Select AI before launch or request a pilot beside the parked helicopter. Board as a passenger, order Fly to pickup, then load the patient and order Fly to hospital. Dismiss the pilot while parked to fly manually. In Kavala use the hospital lift between the courtyard and rooftop. Fly to the blue landing zone and look for green smoke. Ground pickups are orange. Keep the vehicle clear of the patient.<br/><br/>Examine and stabilize for eight seconds. Prepare MEDEVAC and load within 12 m. Several medics can treat together. Passengers can use Treat aboard in transit. Solo pilots must land to treat. Return by helicopter to the green receiving pad on air calls. Ground calls go to the hospital. Park and admit from the vehicle.<br/><br/>Between calls you can take the next request or end the shift. Recover empty unassigned vehicles from base. All thresholds are fictional game mechanics."]];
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
