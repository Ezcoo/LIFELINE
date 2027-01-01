// One incident at a time for solo crews. Only transitions are replicated.
// The server owns the decks, the observation clock and the medical model.
params [["_new",false]];
if (!isServer || {!LL_live}) exitWith {};
if (_new) exitWith {
    private _sites = [
        [[14400,16100,0],[14600,16300,0],[14750,16450,0],[14800,16350,0],[14600,16150,0],[14550,16100,0],[14650,16700,0],[14700,16700,0],[14450,16000,0]],
        [[3410,13040,0],[3473,12988,0],[3314,13002,0],[3410,12600,0],[3590,12715,0],[3510,12688,0],[3448,12793,0],[3410,13078,0],[3520,12556,0],[3517,12977,0]]
    ] select LL_scenario;
    LL_sites = _sites call BIS_fnc_arrayShuffle;
    // Simulated external bleeding, airway, chest, head and exposure.
    LL_profiles = [
        [0.48,0,0,0,0.28],[0,0.51,0,0.12,0],[0,0,0.59,0,0.22],
        [0.32,0.44,0,0,0],[0.39,0,0.47,0.14,0.26]
    ] call BIS_fnc_arrayShuffle;
    private _tickets = [LL_opsSide] call BIS_fnc_respawnTickets;
    if (LL_serial > 0 && {_tickets < LL_initialTickets}) then {
        [LL_opsSide,LL_initialTickets-_tickets] call BIS_fnc_respawnTickets;
    };
    LL_shift = [0,"ready",LL_serial,0,0,serverTime+12];
    publicVariable "LL_shift";
};
LL_shift params ["_number","_state","_id","_saved","_lost","_until"];
if (_state == "end") exitWith {};
if (_state in ["ready","saved","lost"]) exitWith {
    if (serverTime < _until) exitWith {};
    private _site = LL_sites select 0;
    private _u = [_site] call LL_fnc_patient;
    if (isNull _u) exitWith {};
    LL_sites deleteAt 0;
    LL_serial = LL_serial+1;
    private _r = [LL_serial,_u,"TRAIN",format ["Incident %1",LL_serial],false,-1] call LL_fnc_model;
    private _m = _r select 13;
    (LL_profiles deleteAt 0) params ["_flow","_air","_chest","_head","_cold"];
    _flow = _flow*(0.85+random 0.3);
    private _limbs = [0,0,0,0];
    _limbs set [floor random 4,_flow];
    _m set ["inj",[_flow,0,_air,_chest,_head,_cold]];
    _m set ["limbs",_limbs];
    _m set ["temp",36.7-_cold*4];
    _m set ["volume",92+random 6];
    _m set ["trace",[]];
    _m set ["lastTrace",-100];
    [_r,0,serverTime] call LL_fnc_step;
    _r set [12,["Operations",objNull,objNull]];
    LL_cases pushBack _r;
    LL_stableSince = -1;
    LL_beforeRecovery = LL_saved;
    LL_shift = [_number+1,"respond",LL_serial,_saved,_lost,0];
    "ll_pickup" setMarkerPos _site;
    "ll_pickup" setMarkerText format ["CALL %1   /   PATIENT",_number+1];
    "ll_pickup" setMarkerAlpha 1;
    [] call LL_fnc_publish;
    publicVariable "LL_shift";
    ["msg",format ["Operations / New call at grid %1. One casualty.",mapGridPosition _site]] remoteExecCall ["LL_fnc_effect",0];
};
private _next = _state;
private _deadline = 0;
private _idx = LL_cases findIf {_x select 1 == _id};
if (_idx < 0) then {
    if (LL_beds findIf {_x select 0 == _id} >= 0) then {
        _next = "bed";
    } else {
        // Count only completed recoveries. A missing case alone is not a rescue.
        if (LL_saved > LL_beforeRecovery) then {
            _saved = _saved+1;
            _next = "saved";
        } else {
            _lost = _lost+1;
            _next = "lost";
        };
        _deadline = serverTime+20;
        if (_number == 5) then {_next = "end"};
    };
} else {
    private _r = LL_cases select _idx;
    if (_r select 2 == "EVAC") then {
        _next = "transport";
    } else {
        if (_r select 7) then {
            private _m = _r select 13;
            (_m get "vitals") params ["_hr","_o","_bp"];
            _next = "care";
            if (!(_r select 8) && {_hr > 0} && {_o >= 90} && {_bp >= 80} && {_m get "external" < 0.1}) then {
                if (LL_stableSince < 0) then {LL_stableSince = serverTime};
                _deadline = LL_stableSince+8;
                _next = ["observe","clear"] select (serverTime >= _deadline);
            } else {
                LL_stableSince = -1;
            };
        };
    };
};
if (_next != _state) then {
    if (_next in ["transport","bed","lost","saved","end"]) then {"ll_pickup" setMarkerAlpha 0};
    LL_shift = [_number,_next,_id,_saved,_lost,_deadline];
    publicVariable "LL_shift";
};
