// Native tasks are local views of the current replicated call, including on JIP.
params ["_state","_id","_goal",["_viewer",player]];
private _task = _viewer getVariable ["LL_activeTask",taskNull];
private _old = _viewer getVariable ["LL_taskId",-1];
if (_state == "ready") exitWith {
    if (!isNull _task) then {_viewer removeSimpleTask _task; _viewer setVariable ["LL_activeTask",taskNull]};
};
if (_state in ["saved","lost","end"]) exitWith {
    if (!isNull _task && {_old == _id} && {_state != "end"} && {!taskCompleted _task}) then {
        _task setTaskState (["Failed","Succeeded"] select (_state == "saved"));
        if (_state == "saved") then {playSoundUI [getMissionPath "sfx\step_done.ogg",0.48,1,true]};
    };
};
LL_incident params ["","_title","_report","_lz","_site","","_region"];
if (_id != _old || {isNull _task}) then {
    if (!isNull _task) then {_viewer removeSimpleTask _task};
    _task = _viewer createSimpleTask [format ["LL_%1",_id]];
    _viewer setVariable ["LL_taskId",_id];
    _viewer setVariable ["LL_activeTask",_task];
    _viewer setVariable ["LL_taskState",""];
    _task setSimpleTaskType "heal";
    _viewer setCurrentTask _task;
    playSoundUI [getMissionPath "sfx\step_new.ogg",0.55,1,true];
};
if (_viewer getVariable ["LL_taskState",""] == _state) exitWith {};
_viewer setVariable ["LL_taskState",_state];
private _pos = markerPos "ll_pickup";
if (_state == "respond" && {LL_airCall}) then {_pos = _lz};
if (_state in ["transport","bed"]) then {_pos = call LL_fnc_receiver};
_task setSimpleTaskDestination _pos;
private _type = ["Ground","Air rescue"] select LL_airCall;
private _objective = switch (_state) do {
    case "respond": {"Reach the scene and examine the casualty."};
    case "observe": {"Keep the patient stable for eight seconds."};
    case "transport": {"Continue care on the way back. Park and admit from the vehicle."};
    default {_goal};
};
private _route = if (LL_airCall) then {
    format ["Land at grid %1, clear of the smoke. Carry the patient to the aircraft. Fly to %3 at %2. With AI selected, order each flight from a passenger seat.",mapGridPosition _lz,mapGridPosition LL_pad,LL_padName]
} else {
    format ["Take the patient to %1 at %2.",LL_destination,mapGridPosition LL_hospital]
};
_task setSimpleTaskDescription [format ["%1 near %2. %3<br/><br/>Patient grid %4. %5<br/><br/>%6",_title,_region,_report,mapGridPosition _site,_route,_objective],format ["%1 #%2 / %3",_type,_id,_title],_type];
