// Shared dispatch status. Never display unsampled readings or the injury profile.
disableSerialization;
if (isNil "LL_shift") exitWith {};
LL_shift params ["_n","_state","_id","_saved","_lost","_until"];
private _remaining = ceil (0 max (_until-serverTime));
private _site = markerPos "ll_pickup";
private _destination = [LL_destination,"Kavala Hospital / west courtyard"] select (LL_scenario == 1);
private _goal = switch (_state) do {
    case "ready": {format ["Crew to transport. First call in %1 s",_remaining]};
    case "respond": {format ["Respond to %1  /  %2 m. Examine patient.",mapGridPosition _site,round (player distance2D _site)]};
    case "care": {"Stabilize pulse, bleeding, SpO2 (90+) and systolic BP (80+)."};
    case "observe": {format ["Maintain stability for %1 s",_remaining]};
    case "clear": {"Stable for transfer. Use Prepare MEDEVAC."};
    case "transport": {format ["Evacuate to %1  /  %2 m",_destination,round (player distance2D LL_hospital)]};
    case "bed": {"Admitted. Awaiting hospital recovery."};
    case "end": {"Shift complete. Scroll to start a new shift."};
    default {format ["Patient %1. Next call in %2 s.",_state,_remaining]};
};
private _chart = findDisplay 74040;
if (!isNull _chart) then {
    private _strip = _chart displayCtrl 8820;
    _strip ctrlSetText ("DISPATCH    /    "+_goal);
    _strip ctrlSetFontHeight (0.023*LL_coachScale);
};
if (dialog) exitWith {if (missionNamespace getVariable ["LL_coachVisible",false]) then {hintSilent ""; LL_coachVisible = false}};
LL_coachVisible = true;
hintSilent parseText format ["<t color='#73ead1'>LIVE DISPATCH    /    %1 OF 5</t><br/><br/><t size='1.1'>%2</t><br/><br/><t color='#bde6ec'>%3 recovered    /    %4 lost</t>",_n,_goal,_saved,_lost];
