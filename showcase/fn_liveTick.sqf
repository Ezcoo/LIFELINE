// Server only. Issue one call at a time so a solo pilot can also treat.
params [["_new",false]];
if (!isServer || {!LL_live}) exitWith {};
if (_new) exitWith {
    LL_usedSites = [];
    LL_plannedAir = nil;
    LL_witnessGroup = missionNamespace getVariable ["LL_witnessGroup",grpNull];
    if (isNull LL_witnessGroup) then {LL_witnessGroup = createGroup [civilian,false]};
    LL_deck = [];
    LL_airCall = LL_duty == 2;
    LL_incident = [];
    LL_stats = [0,0,0,0]; // air saves, ground saves, current streak, best streak
    LL_shift = [0,"ready",LL_serial,0,0,serverTime+12];
    {publicVariable _x} forEach ["LL_stats","LL_airCall","LL_incident","LL_shift"];
};
if (LL_duty in [1,3]) then {[] call LL_fnc_driveTick};
if (LL_duty >= 2) then {[] call LL_fnc_flight};
LL_shift params ["_number","_state","_id","_saved","_lost","_until"];
if (_state == "end") exitWith {};
if (_state in ["ready","saved","lost"]) exitWith {
    if (serverTime < _until || {(call LL_crew) isEqualTo []}) exitWith {};
    if (LL_deck isEqualTo []) then {
        // Report, witness account, scene object, simulated injuries. Keep diagnoses private.
        LL_deck = [
            ["Sudden collapse","A colleague went down beside their equipment. No response to voice.","Land_Pallet_MilBoxes_F",[0,0,0,0,0.12],true],
            ["Rollover","Driver thrown clear. The vehicle is on its side.","Land_Wreck_Offroad_F",[0.46,0,0.35,0,0.12]],
            ["Roadside rescue","A passerby found the driver beside a wreck.","Land_Wreck_Car_F",[0.4,0,0,0.15,0.25]],
            ["Worksite accident","A worker was pinned under a shifting load.","Land_Pallet_MilBoxes_F",[0.32,0.43,0,0,0]],
            ["Vehicle fire","One survivor made it out before the cab burned.","Land_Wreck_Truck_F",[0,0.48,0,0.09,0]],
            ["Hard impact","A passenger is conscious but struggling to speak.","Land_Wreck_Car2_F",[0,0,0.58,0,0.16]],
            ["Missing crew","Search party reports a survivor beside abandoned cargo.","Land_Pallet_MilBoxes_F",[0.38,0,0,0,0.46]]
        ] call BIS_fnc_arrayShuffle;
    };
    // Start new crews with a perfusing patient.
    if (_number == 0 && {count (LL_deck select 0) > 4}) then {LL_deck pushBack (LL_deck deleteAt 0)};
    if (isNil "LL_plannedAir") then {
        // Each block of three mixed calls includes both transport types.
        if (_number mod 3 == 0) then {LL_mix = [true,false,selectRandom [true,false]] call BIS_fnc_arrayShuffle};
        LL_plannedAir = [false,false,true,LL_mix select (_number mod 3)] select LL_duty;
    };
    private _location = [LL_plannedAir] call LL_fnc_findSite;
    if (_location isEqualTo []) exitWith {};
    _location params ["_site","_lz","_az"];
    private _u = [_site] call LL_fnc_patient;
    if (isNull _u) exitWith {};
    LL_airCall = LL_plannedAir;
    LL_plannedAir = nil;
    LL_usedSites pushBack _site;
    if (count LL_usedSites > 10) then {LL_usedSites deleteAt 0};
    LL_serial = LL_serial+1;
    (LL_deck deleteAt 0) params ["_title","_report","_prop","_inj",["_arrest",false]];
    private _near = nearestLocations [_site,["NameCityCapital","NameCity","NameVillage","NameLocal"],3500];
    private _region = if (_near isEqualTo []) then {"Altis"} else {text (_near select 0)};
    LL_incident = [LL_serial,_title,_report,_lz,_site,serverTime,_region];
    LL_contact = false;
    LL_flown = false;
    LL_takeoff = [];
    LL_signalled = false;
    LL_waved = false;
    LL_graceUntil = serverTime+([120,360] select LL_airCall);
    LL_transitRate = [0.55,0.18] select LL_airCall;
    "ll_admission" setMarkerAlpha ([0.25,0] select LL_airCall);
    "ll_hospital" setMarkerAlpha ([1,0.42] select LL_airCall);
    if (LL_duty >= 2) then {
        "ll_air_admit" setMarkerAlpha ([0,0.28] select LL_airCall);
        "ll_station" setMarkerText ([toUpper LL_padName,toUpper LL_padName+" / LAND & ADMIT"] select LL_airCall);
    };
    [_site,_az,_prop] call LL_fnc_scene;
    private _r = [LL_serial,_u,"TRAIN",_title,_arrest,-1] call LL_fnc_model;
    private _m = _r select 13;
    _inj params ["_flow","_air","_chest","_head","_cold"];
    _chest = _chest*(0.9+random 0.2);
    _air = _air*(0.9+random 0.2);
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
    publicVariable "LL_airCall";
    publicVariable "LL_incident";
    [] call LL_fnc_publish;
    publicVariable "LL_shift";
    ["msg",format ["%1 / %2 near %3, grid %4. %5",["Ground","Air Rescue"] select LL_airCall,_title,_region,mapGridPosition _site,_report]] remoteExecCall ["LL_fnc_effect",0];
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
        private _streak = 0;
        if (_next == "saved") then {
            private _slot = [1,0] select LL_airCall;
            LL_stats set [_slot,(LL_stats select _slot)+1];
            _streak = (LL_stats select 2)+1;
        };
        LL_stats set [2,_streak];
        LL_stats set [3,_streak max (LL_stats select 3)];
        publicVariable "LL_stats";
        [] call LL_fnc_scene;
        // A service with unlimited calls must never exhaust its ability to transfer.
        if (([LL_opsSide] call BIS_fnc_respawnTickets) < 1) then {
            [LL_opsSide,1] call BIS_fnc_respawnTickets;
        };
        _deadline = serverTime+45;
    };
} else {
    private _r = LL_cases select _idx;
    private _u = _r select 0;
    private _v = vehicle _u;
    if (!LL_contact) then {
        private _range = 1e6;
        {_range = _range min (_x distance2D _u)} forEach (call LL_crew);
        if (_range < 750 && {LL_airCall} && {!LL_signalled}) then {
            LL_signalled = true;
            ["msg","Rescue flight, green smoke is out. Land on the blue LZ marker, clear of the casualty."] remoteExecCall ["LL_fnc_effect",0];
            private _smoke = createVehicle ["SmokeShellGreen",getPosATL _u vectorAdd [3,0,0],[],0,"CAN_COLLIDE"];
            LL_scene pushBack _smoke;
        };
        if (_range < 130 && {!isNull LL_witness} && {!LL_waved}) then {
            LL_waved = true;
            LL_witness playActionNow "GestureHi";
        };
        if (_range < 65 || {_r select 7}) then {LL_contact = true};
    };
    if (_r select 2 == "EVAC") then {
        if (LL_airCall && {!LL_flown} && {_v isKindOf "Helicopter"}) then {
            if (isTouchingGround _v) then {
                LL_takeoff = [];
            } else {
                if (LL_takeoff isEqualTo []) then {LL_takeoff = getPosATL _v};
                if (_v distance2D LL_takeoff > 200) then {LL_flown = true};
            };
        };
        _next = ["loading","transport"] select (_v != _u);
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
    if (_next in ["transport","bed"]) then {
        "ll_pickup" setMarkerAlpha 0;
        if (LL_airCall) then {"ll_lz" setMarkerAlpha 0};
    };
    if (_next == "loading") then {
        "ll_pickup" setMarkerPos getPosATL (LL_cases select _idx select 0);
        "ll_pickup" setMarkerAlpha 1;
    };
    LL_shift = [_number,_next,_id,_saved,_lost,_deadline];
    publicVariable "LL_shift";
};
