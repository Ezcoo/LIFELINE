// Actions are local to the observer. The server independently validates completion.
params ["_row","_targetObject"];
_row params ["_u","_id","_stage","_until","_stable","_label"];
private _onboard = _targetObject != _u;
if ((_row select 10 select 1) != "") exitWith {[]};
private _ids = [];
private _hold = {
    params ["_op","_title","_icon","_seconds",["_extra","true"]];
    private _condition = "alive _target && {alive _this} && {_this != _target} && {vehicle _target == _target} && {vehicle _this == _this} && {_this distance _target < 3.8} && {lifeState _this != 'INCAPACITATED'} && {" + _extra + "}";
    private _progress = "alive _target && {alive _caller} && {vehicle _target == _target} && {_caller distance _target < 3.8} && {lifeState _caller != 'INCAPACITATED'}";
    if (_onboard) then {
        _condition = "alive _target && {alive _this} && {vehicle _this == _target} && {lifeState _this != 'INCAPACITATED'} && {driver _target != _this || {abs speed _target <= 2 && {isTouchingGround _target}}} && {" + _extra + "}";
        _progress = "alive _target && {alive _caller} && {vehicle _caller == _target} && {lifeState _caller != 'INCAPACITATED'} && {driver _target != _caller || {abs speed _target <= 2 && {isTouchingGround _target}}}";
    };
    private _image = "\a3\ui_f\data\IGUI\Cfg\holdactions\holdAction_" + _icon + "_ca.paa";
    _ids pushBack ([
        _targetObject,format ["LL %1  /  %2",_id,_title],_image,_image,_condition,_progress,
        {
            params ["_target","_caller","_action","_args"];
            _args params ["_op","_id","_body"];
            if (_op == "arm") then {
                [_caller,"charge",_id,_body] remoteExecCall ["LL_fnc_request",2];
            };
        },{},
        {
            params ["_target","_caller","_action","_args"];
            _args params ["_op","_id","_body"];
            private _veh = objNull;
            if (_op in ["arm","resuscitate"]) then {_veh = _body};
            if (_op == "load") then {
                private _near = (nearestObjects [_target,["LandVehicle","Helicopter"],LL_loadRange]) select {
                    alive _x && {_x emptyPositions "Cargo" > 0} && {abs speed _x < 2}
                };
                private _rows = LL_board select 0;
                private _idx = _rows findIf {(_x select 1) == _id};
                if (_idx >= 0) then {
                    _veh = (_rows select _idx select 12) param [1,objNull];
                    if (isNull _veh) then {
                        _veh = (_near select {[_x,_rows,_id] call LL_fnc_seats > 0}) param [0,objNull];
                    };
                };
            };
            // A completed action from before the handoff cannot affect the proxy.
            if ((LL_board select 0) findIf {(_x select 0) == _body && {(_x select 1) == _id} && {vehicle _body == _target}} >= 0) then {
                [_caller,_op,_id,_veh] remoteExecCall ["LL_fnc_request",2];
            };
        },{
            params ["_target","_caller","_action","_args"];
            _args params ["_op","_id","_body"];
            if (_op == "arm") then {
                [_caller,"cancelCharge",_id,_body] remoteExecCall ["LL_fnc_request",2];
            };
        },[_op,_id,_u],_seconds,7,false,false
    ] call BIS_fnc_holdActionAdd);
};
{
    _x params ["_op","_title","_icon","_seconds","_medicOnly"];
    if (_op != "resuscitate" || {(_row select 11 select 0) == player}) then {
        [_op,_title,_icon,_seconds,if (_medicOnly) then {"_this getUnitTrait 'Medic'"} else {"true"}] call _hold;
    };
} forEach ([_row] call LL_fnc_options);
if (_onboard) exitWith {_ids};
if (_stage != "EVAC") then {
    ["request","Request MEDEVAC","connect",1.5,format ["(LL_board select 0) findIf {(_x select 1) == %1 && {(_x select 12) isEqualTo []}} >= 0",_id]] call _hold;
};
if (_stage != "EVAC") then {
    ["convert","Prepare MEDEVAC (-1 ticket)","reviveMedic",5,"_this getUnitTrait 'Medic'"] call _hold;
    if (_stable && {_stage == "PLAYER"}) then {
        ["revive","Return to duty","revive",5,"_this getUnitTrait 'Medic'"] call _hold;
    };
} else {
    ["load","Load patient (assigned or nearest)","connect",2,"count (nearestObjects [_target,['LandVehicle','Helicopter'],LL_loadRange]) > 0"] call _hold;
    ["drag","Drag patient","revive",1.5] call _hold;
    ["carry","Carry patient","reviveMedic",3] call _hold;
    if (_stable) then {
        ["admit","Admit to hospital","reviveMedic",4,"_this getUnitTrait 'Medic' && {_target distance LL_hospital <= LL_radius}"] call _hold;
    };
};
_ids
