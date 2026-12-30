// Actions are local to the observer. The server independently validates completion.
params ["_row"];
_row params ["_u","_id","_stage","_until","_stable","_label"];
private _ids = [];
private _hold = {
    params ["_op","_title","_icon","_seconds",["_extra","true"]];
    private _condition = "alive _target && {alive _this} && {_this != _target} && {vehicle _target == _target} && {vehicle _this == _this} && {_this distance _target < 3.8} && {lifeState _this != 'INCAPACITATED'} && {" + _extra + "}";
    private _progress = "alive _target && {alive _caller} && {vehicle _target == _target} && {_caller distance _target < 3.8} && {lifeState _caller != 'INCAPACITATED'}";
    private _image = "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_" + _icon + "_ca.paa";
    _ids pushBack ([
        _u,format ["LL %1  /  %2",_id,_title],_image,_image,_condition,_progress,
        {},{},
        {
            params ["_target","_caller","_action","_args"];
            _args params ["_op","_id"];
            private _veh = objNull;
            if (_op == "load") then {
                private _near = (nearestObjects [_target,["LandVehicle","Helicopter"],LL_loadRange]) select {
                    alive _x && {_x emptyPositions "Cargo" > 0} && {abs speed _x < 2}
                };
                _veh = _near param [0,objNull];
            };
            // A completed action from before the handoff cannot affect the proxy.
            if ((LL_board select 0) findIf {(_x select 0) == _target && {(_x select 1) == _id}} >= 0) then {
                [_caller,_op,_id,_veh] remoteExecCall ["LL_fnc_request",2];
            };
        },{},[_op,_id],_seconds,7,false,false
    ] call BIS_fnc_holdActionAdd);
};
if (!_stable) then {["treat","Stabilize (1 First Aid Kit)","revive",4] call _hold};
if (_stage != "EVAC") then {
    ["convert","Prepare MEDEVAC (-1 ticket)","reviveMedic",5,"_this getUnitTrait 'Medic'"] call _hold;
    if (_stable && {_stage == "PLAYER"}) then {
        ["revive","Return to duty","revive",5,"_this getUnitTrait 'Medic'"] call _hold;
    };
} else {
    ["load","Load into nearest vehicle","connect",2,"count (nearestObjects [_target,['LandVehicle','Helicopter'],LL_loadRange]) > 0"] call _hold;
    if (_stable) then {
        ["admit","Admit to hospital (+1 ticket)","reviveMedic",4,"_this getUnitTrait 'Medic' && {_target distance LL_hospital <= LL_radius}"] call _hold;
    };
};
_ids
