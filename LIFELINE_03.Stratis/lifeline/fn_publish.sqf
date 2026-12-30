// Replicate a compact snapshot only on a change. Clients also receive it on JIP.
// [body,id,stage,deadline,stable,name,injuries,examined,arrest,CPR given,[rescuer,mode],[medic,readyUntil],[] or [requester,vehicle,dispatcher]].
// Withhold injury details until the team has examined this patient.
LL_board = [LL_cases apply {
    private _snapshot = +_x;
    if !(_snapshot select 7) then {_snapshot set [6,[]]};
    _snapshot
}, LL_saved, LL_lost, [west] call BIS_fnc_respawnTickets,+LL_beds,+LL_fleet];
publicVariable "LL_board";
