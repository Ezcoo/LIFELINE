// Append to initServer.sqf in a disposable build. Exercise the native AI driving both legs.
[] spawn {
    waitUntil {sleep 0.1; time > 0.5};
    private _check = {diag_log format ["LLCOURSE %1 %2",["FAIL","PASS"] select (_this select 0),_this select 1]};
    private _med = (createGroup west) createUnit ["B_medic_F",[14400,16098,0],[],0,"CAN_COLLIDE"];
    _med setUnitTrait ["Medic",true];
    _med disableAI "PATH";
    _med allowDamage false;
    [_med,LL_testMode mod 2,3,true,true] call LL_fnc_choose;
    [alive driver (LL_fleet select 1) && {LL_fleet findIf {isNull driver _x} < 0},"mixed pilots and drivers"] call _check;
    LL_plannedAir = false;
    LL_mix = [false,true,false];
    [_med] call LL_fnc_paramedic;
    [_med] call LL_fnc_driverMenu;
    LL_testMedic = _med;
    LL_crew = {[LL_testMedic]};
    private _v = LL_fleet select ([0,2] select (LL_scenario == 0 && {LL_testMode mod 4 == 0}));
    diag_log format ["DRIVEPROBE initial %1 %2 %3 %4 %5 %6",LL_withDriver,typeOf _v,driver _v,_v getVariable "LL_driver",velocity _v,LL_opsSide];
    _med setPosATL LL_spawn;
    sleep 2;
    [alive driver _v,"AI driver ready"] call _check;
    if (isNull driver _v) then {
        diag_log format ["DRIVEPROBE lost driver %1 %2",_v getVariable "LL_driver",crew _v];
        [_med,"driverOn",0,_v] call LL_fnc_handle;
    };
    _med moveInCargo _v;
    LL_shift set [5,0];
    waitUntil {sleep 0.2; LL_cases isNotEqualTo []};
    private _r = LL_cases select 0;
    private _id = _r select 1;
    private _m = _r select 13;
    _m set ["inj",[0,0,0,0,0,0]];
    _m set ["limbs",[0,0,0,0]];
    _m set ["volume",98];
    _m set ["oxygen",98];
    private _site = [[14600,16300,0],[3590,12715,0]] select LL_scenario;
    private _az = 215;
    if (LL_scenario == 1) then {
        private _road = (_site nearRoads 40) select 0;
        _site = getPosATL _road;
        _az = _road getDir (roadsConnectedTo _road select 0);
    };
    LL_incident set [4,_site];
    (_r select 0) setPosATL _site;
    [_site,_az,"Land_Wreck_Car_F"] call LL_fnc_scene;
    private _signals = {
        params ["_expected","_label"];
        if (LL_scenario == 1) then {
            [_v getVariable ["LL_emergency",-1] == _expected && {(_v animationSourcePhase "lights_em_hide" > 0.5) == (_expected > 0)},_label] call _check;
        } else {
            [isNil {_v getVariable "LL_emergency"},"military unchanged "+_label] call _check;
        };
    };
    [0,"quiet at base"] call _signals;
    private _leg = {
        params ["_op"];
        [_med,_op,_id,_v] call LL_fnc_handle;
        [_v getVariable ["LL_drive",""] == _op,"order "+_op] call _check;
        private _exam = false;
        for "_i" from 0 to 209 do {
            sleep 1;
            if (_i == 1) then {[2,"lights and siren "+_op] call _signals};
            if (_i mod 8 == 0) then {diag_log format ["DRIVEPROBE %1 %2 %3 %4 %5 %6",_op,_i,getPosATL _v,speed _v,currentCommand driver _v,_v getVariable "LL_route"]};
            if (_v getVariable ["LL_drive",""] == "") exitWith {};
            if (!_exam && {_op == "driveHome"} && {abs speed _v > 6}) then {
                _exam = true;
                [[_med,_r] call LL_fnc_canTreat,"passenger treatment on the road"] call _check;
                [_med,"examine",_id,_r select 0] call LL_fnc_handle;
            };
        };
        sleep 3;
        diag_log format ["DRIVEPROBE stop %1 %2 %3 %4",getPosATL _v,speed _v,driver _v,LL_shift];
    };
    [_med,"driveHome",_id,_v] call LL_fnc_handle;
    [_v getVariable ["LL_drive",""] == "","reject return without patient"] call _check;
    [_med,"driveOut",_id,_v] call LL_fnc_handle;
    [_med,"driveStop",_id,_v] call LL_fnc_handle;
    [_v getVariable ["LL_drive",""] == "","manual stop"] call _check;
    sleep 1;
    [0,"stop cancels signals"] call _signals;
    ["driveOut"] call _leg;
    [1,"scene lights only"] call _signals;
    if (_v distance2D _site > 22) exitWith {[false,"pickup parking"] call _check;diag_log "LLCOURSE FINISHED"};
    moveOut _med;
    _med setPosATL (_v getPos [6,getDir _v+90]);
    (_r select 0) setPosATL (_v getPos [5,getDir _v+90]);
    [_r,true,true] call LL_fnc_sample;
    private _examAt = _r select 6 select 7;
    sleep 10;
    [_med,"convert",_id] call LL_fnc_handle;
    [_med,"load",_id,_v] call LL_fnc_handle;
    [vehicle (_r select 0) == _v,"patient loaded"] call _check;
    _med moveInCargo _v;
    sleep 1;
    ["driveHome"] call _leg;
    [0,"quiet at hospital"] call _signals;
    [(_r select 6 select 7) > _examAt,"exam completed during transport"] call _check;
    [[_med,_r select 0,_v] call LL_fnc_canAdmitFrom,"parked at receiver"] call _check;
    [_med,"admit",_id,_v] call LL_fnc_handle;
    [count LL_beds == 1,"hospital bed occupied"] call _check;
    [_med,"driverOff",_id,_v] call LL_fnc_handle;
    sleep 1;
    [isNull driver _v,"release driver"] call _check;
    [_med,"driverOn",_id,_v] call LL_fnc_handle;
    [alive driver _v,"request driver"] call _check;
    diag_log "LLCOURSE FINISHED";
};
