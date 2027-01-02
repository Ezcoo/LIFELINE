// Disposable dedicated-server integration test. Live landAt flights using the actual dispatch route.
[] spawn {
    waitUntil {sleep 0.1; time > 0.5};
    private _check = {diag_log format ["LLCOURSE %1 %2",["FAIL","PASS"] select (_this select 0),_this select 1]};
    private _med = (createGroup west) createUnit ["B_medic_F",[14400,16098,0],[],0,"CAN_COLLIDE"];
    _med setUnitTrait ["Medic",true];
    _med disableAI "PATH";
    _med allowDamage false;
    [_med,LL_testMode mod 2,2,true] call LL_fnc_choose;
    [_med] call LL_fnc_paramedic;
    [_med] call LL_fnc_pilotMenu;
    LL_testMedic = _med;
    LL_crew = {[LL_testMedic]};
    private _h = LL_fleet select 1;
    private _p = driver _h;
    _med setPosATL LL_spawn;
    sleep 3;
    diag_log format ["AIRPROBE pad %1 heli %2 driver %3 crew %4",getPosASL LL_homePad,getPosASL _h,_p,getPosASL _med];
    [alive _p && {isTouchingGround _h} && {[_h] call LL_fnc_atReceiver},"ready on pad"] call _check;
    if (isNull _p) exitWith {diag_log "LLCOURSE FINISHED"};
    _med moveInCargo _h;
    LL_shift set [5,0];
    waitUntil {sleep 0.2; LL_cases isNotEqualTo []};
    private _lz = LL_incident select 3;
    diag_log format ["AIRPROBE route %1 m",_h distance2D _lz];
    private _r = LL_cases select 0;
    private _id = _r select 1;
    private _m = _r select 13;
    _m set ["inj",[0,0,0,0,0,0]];
    _m set ["limbs",[0,0,0,0]];
    _m set ["volume",98];
    _m set ["oxygen",98];
    private _leg = {
        params ["_op"];
        private _startRange = _h distance2D LL_homePad;
        [_med,_op,_id] call LL_fnc_handle;
        [_h getVariable ["LL_leg",""] == _op,"order "+_op] call _check;
        for "_i" from 0 to 410 do {
            sleep 1;
            if (_i mod 10 == 0) then {diag_log format ["AIRPROBE %1 %2 %3 %4 %5 %6",_op,_i,getPosASL _h,speed _h,[driver _h,currentCommand driver _h,isEngineOn _h],landAt _h]};
            if (_h getVariable ["LL_leg",""] == "") exitWith {};
            if (_op == "flyHome" && {_i == 45}) then {
                [_startRange - (_h distance2D LL_homePad) > 100,"closing on hospital after takeoff"] call _check;
            };
            if (_i == 20 && {_op == "flyHome"}) then {
                [!isTouchingGround _h && {[_med,_r] call LL_fnc_canTreat},"passenger treatment in flight"] call _check;
                [_med,"examine",_id,_r select 0] call LL_fnc_handle;
            };
        };
        diag_log format ["AIRPROBE stop %1 %2 %3 %4",getPosASL _h,isTouchingGround _h,driver _h,LL_shift];
    };
    ["flyOut"] call _leg;
    if (_h distance2D _lz > 12) exitWith {[false,"pickup landing"] call _check;diag_log "LLCOURSE FINISHED"};
    moveOut _med;
    _med setPosATL (_lz vectorAdd [6,2,0]);
    (_r select 0) setPosATL (_lz vectorAdd [6,0,0]);
    [_r,true,true] call LL_fnc_sample;
    private _touchdown = getPosASL _h;
    private _held = true;
    for "_second" from 1 to 45 do {
        sleep 1;
        if (_second == 5) then {[_med,"examine",_id,_r select 0] call LL_fnc_handle};
        if (_second == 15) then {_h engineOn true};
        if (!isTouchingGround _h || {_h distance2D _touchdown > 2}) then {_held = false};
    };
    [_held && {!isEngineOn _h} && {!(_p checkAIFeature "MOVE")},"parked through treatment and engine restart"] call _check;
    [_med,"convert",_id] call LL_fnc_handle;
    // Exercise the local prop pass that runs on a listen server. Use a copy
    // of the chart to avoid changing actual monitor or treatment state.
    private _gearPass = {
        private _row = +_r;
        private _sample = +(_r select 6);
        _sample set [14,[_this,true,false,false,0]];
        _row set [6,_sample];
        [[_row],_med] call LL_fnc_equipment;
    };
    true call _gearPass;
    [_id in LL_gear,"ground equipment present"] call _check;
    [_med,"load",_id,_h] call LL_fnc_handle;
    {
        _x call _gearPass;
        [!(_id in LL_gear) && {attachedObjects _h findIf {typeOf _x in ["Land_Defibrillator_F","Land_FirstAidKit_01_closed_F"]} < 0},"gear stowed in AI helicopter"] call _check;
    } forEach [true,false];
    [vehicle (_r select 0) == _h,"patient loaded"] call _check;
    _med moveInCargo _h;
    sleep 3;
    [isTouchingGround _h && {!isEngineOn _h},"boarding does not launch"] call _check;
    ["flyHome"] call _leg;
    [LL_flown && {[_med,_r select 0,_h] call LL_fnc_canAdmitFrom},"landed at receiver"] call _check;
    [_med,"admit",_id,_h] call LL_fnc_handle;
    [count LL_beds == 1,"hospital bed occupied"] call _check;
    [_med,"pilotOff",_id] call LL_fnc_handle;
    sleep 1;
    [isNull driver _h,"release pilot"] call _check;
    [_med,"pilotOn",_id] call LL_fnc_handle;
    [alive driver _h,"request pilot"] call _check;
    diag_log "LLCOURSE FINISHED";
};
