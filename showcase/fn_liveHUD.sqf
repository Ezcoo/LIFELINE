disableSerialization;
if (isNil "LL_shift" || {isNil "LL_incident"} || {isNil "LL_stats"} || {isNil "LL_airCall"}) exitWith {};
LL_shift params ["_n","_state","_id","_saved","_lost","_until"];
if (_state != "ready" && {LL_incident param [0,-1] != _id}) exitWith {};
private _remaining = ceil (0 max (_until-serverTime));
private _site = markerPos "ll_pickup";
private _to = call LL_fnc_receiver;
private _heading = ["GROUND","AIR RESCUE"] select LL_airCall;
private _detail = "";
private _clock = "";
if (_state != "ready") then {
    _heading = format ["%1   /   %2   /   %3",_heading,_n,LL_incident select 6];
    _detail = LL_incident select 1;
    _clock = format ["%1 min on call",(((serverTime-(LL_incident select 5)) max 0)/60) toFixed 1];
};
private _goal = switch (_state) do {
    case "ready": {if (_remaining == 0) exitWith {"Operations is locating the caller."}; format ["Crew on duty. First call in %1 s",_remaining]};
    case "respond": {
        private _p = if (LL_airCall) then {LL_incident select 3} else {_site};
        if (player distance2D _p < 55) then {"Locate and examine the casualty."} else {
            format ["%1 %2   /   %3 m   /   %4 deg",["Pickup","LZ"] select LL_airCall,mapGridPosition _p,round (player distance2D _p),round (player getDir _p)]
        }
    };
    case "care": {"Stabilize pulse, bleeding, SpO2 (90+) and systolic BP (80+)."};
    case "observe": {format ["Maintain stability for %1 s",_remaining]};
    case "clear": {"Stable for transfer. Use Prepare MEDEVAC."};
    case "loading": {["Load the patient into transport.","Load the patient into the helicopter."] select LL_airCall};
    case "transport": {
        if ([vehicle player] call LL_fnc_atReceiver && {isTouchingGround vehicle player}) then {"Park and admit from the vehicle."} else {
            format ["%1    /    %2 m    /    %3 deg",[LL_destination,LL_padName] select LL_airCall,round (player distance2D _to),round (player getDir _to)]
        }
    };
    case "bed": {"Admitted. Awaiting hospital recovery."};
    case "end": {"Off duty. Scroll to start another shift."};
    default {if (_remaining == 0) exitWith {"Operations is locating the caller."}; format ["Patient %1. Next call in %2 s. Scroll to end shift.",_state,_remaining]};
};
[_state,_id,_goal] call LL_fnc_task;
private _chart = findDisplay 74040;
if (!isNull _chart) then {
    private _strip = _chart displayCtrl 8820;
    _strip ctrlSetText ("DISPATCH    /    "+_goal);
    _strip ctrlSetFontHeight (0.023*LL_coachScale);
};
if (dialog || {missionNamespace getVariable ["LL_quiet",false]}) exitWith {
    if (missionNamespace getVariable ["LL_coachVisible",false]) then {hintSilent ""; LL_coachVisible = false};
};
LL_coachVisible = true;
private _extra = "";
if (_state == "respond") then {
    _extra = (LL_incident select 2) + (if (LL_airCall) then {" Green smoke on approach."} else {""});
};
if (LL_duty in [1,3] && {!LL_airCall} && {_state in ["respond","transport"]}) then {
    private _v = vehicle player;
    if (alive (_v getVariable ["LL_driver",objNull])) then {
        private _home = _state == "transport";
        private _goalPos = if (_home) then {LL_hospital} else {_site};
        if (_v distance2D _goalPos > ([LL_loadRange,LL_radius] select _home)) then {
            if (_v getVariable ["LL_drive",""] == "") then {
                _extra = ["Scroll to Drive to pickup.","Scroll to Drive to hospital. Use Treat aboard on the way."] select _home;
            } else {
                _extra = ["Driver en route. Use Stop here to pause.","Returning to hospital. Scroll to Treat aboard."] select _home;
            };
        };
    };
};
if (LL_duty >= 2 && {LL_airCall} && {_state in ["respond","transport"]}) then {
    private _h = LL_board select 5 select 1;
    private _ai = _h getVariable ["LL_pilot",objNull];
    if (alive _ai && {driver _h == _ai}) then {
        private _home = _state == "transport";
        private _dest = if (_home) then {LL_pad} else {LL_incident select 3};
        if (_h distance2D _dest > 14 && {_h getVariable ["LL_leg",""] == ""}) then {
            _extra = if (vehicle player == _h) then {
                ["Scroll to PILOT / Fly to pickup.","Scroll to PILOT / Fly to hospital. Use Treat aboard in flight."] select _home
            } else {
                if (LL_scenario == 1 && {player distance2D LL_hospital < 13}) then {"Take the hospital lift to the roof."} else {"AI pilot ready. Board as a passenger."}
            };
        };
        if (vehicle player == _h && {_h getVariable ["LL_leg",""] == "flyHome"}) then {_extra = "AI pilot returning. Scroll to Treat aboard."};
    };
};
if (_state in ["saved","lost","end"]) then {
    _heading = "SHIFT REPORT";
    _clock = "";
    _detail = format ["%1 air / %2 ground recoveries",LL_stats select 0,LL_stats select 1];
    _extra = format ["Best streak   /   %1",LL_stats select 3];
};
hintSilent parseText format ["<t color='#73ead1'>%1</t><br/><t size='1.15'>%2</t><br/><t color='#bde6ec' size='0.91'>%3</t><br/><br/>%4<br/><br/><t color='#ffc17b'>%5</t><br/><t size='0.9'>%6 recovered    /    %7 lost</t>",_heading,_detail,_extra,_goal,_clock,_saved,_lost];
