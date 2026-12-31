if (!isServer || {!isNil "LL_cases"}) exitWith {};
LL_cases = [];
LL_seatLocks = [];
LL_reports = [];
LL_jobs = [];
LL_beds = [];
LL_serial = 0;
LL_saved = 0;
LL_lost = 0;
LL_group = createGroup [west,false];
LL_group setBehaviourStrong "CARELESS";
[] call LL_fnc_layout;
[west,LL_initialTickets] call BIS_fnc_respawnTickets;
[] call LL_fnc_publish;
diag_log format ["LIFELINE server ready, %1 tickets. Pickup %2, hospital %3", [west] call BIS_fnc_respawnTickets, LL_pickup,LL_hospital];
[] spawn {
    while {true} do {
        // Keep case mutation unscheduled, as with incoming remoteExecCall requests.
        isNil { [] call LL_fnc_update; nil };
        sleep 0.5;
    };
};
