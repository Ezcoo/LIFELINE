// Append to initServer.sqf only in an empty, disposable server test build.
[] spawn {
    waitUntil {sleep 0.1; time > 0.5};
    private _med = (createGroup west) createUnit ["B_medic_F",[1606,5303,0],[],0,"CAN_COLLIDE"];
    _med disableAI "PATH";
    _med setUnitTrait ["Medic",true];
    private _truck = nearestObject [LL_pickup,"B_Truck_01_transport_F"];
    private _heli = nearestObject [LL_pickup,"B_Heli_Transport_01_F"];
    _med addEventHandler ["GetInMan",{
        params ["_rescuer","_role","_veh"];
        diag_log format ["LLTEST GetInMan %1 %2",typeOf _veh,_role];
        [_rescuer,"boarded",-1,_veh] call LL_fnc_handle;
    }];
    diag_log format ["LLTEST audio %1",fileExists "sfx\ready.ogg"];
    [_med,"drill"] call LL_fnc_handle;
    [_med,"convert",1] call LL_fnc_handle;
    sleep 1;
    private _row = LL_cases select 0;
    private _expiry = _row select 3;
    {
        private _p = _row select 0;
        _med setPosATL (_p getPos [1.5,180]);
        [_med,_x,1] call LL_fnc_handle;
        sleep 0.7;
        diag_log format ["LLTEST %1 attached %2",_x,attachedTo _p == _med];
        private _ride = if (_x == "carry") then {_heli} else {_truck};
        _med moveInCargo _ride;
        sleep 1;
        private _new = _row select 0;
        diag_log format ["LLTEST %1 boarded %2 replaced %3 released %4 state %5 unchanged %6 pos %7",_x,vehicle _med == _ride,isNull _p,isNull attachedTo _new,lifeState _new,_expiry == (_row select 3),getPosATL _new];
        moveOut _med;
        sleep 0.4;
    } forEach ["drag","carry"];
    private _ground = getPosATL (_row select 0);
    _truck setPosATL [1610,5400,0];
    _heli setPosATL (_ground getPos [9,90]);
    _med setPosATL (_ground getPos [1.5,180]);
    sleep 1;
    [_med,"load",1,_heli] call LL_fnc_handle;
    sleep 1;
    diag_log format ["LLTEST reload %1 tickets %2",vehicle (_row select 0) == _heli,[west] call BIS_fnc_respawnTickets];
    [_med,"unload",1,_heli] call LL_fnc_handle;
    sleep 1;
    diag_log format ["LLTEST unload %1 %2",vehicle (_row select 0) == (_row select 0),lifeState (_row select 0)];
};
