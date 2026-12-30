// Replicate a compact snapshot only on a change. Clients also receive it on JIP.
// Row: [unit, unique case number, PLAYER/TRAIN/EVAC, expires at, treated, name].
LL_board = [LL_cases apply {+_x}, LL_saved, LL_lost, [west] call BIS_fnc_respawnTickets];
publicVariable "LL_board";
