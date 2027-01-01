// Bind to the medic so the same orders work from cargo and crew seats.
params ["_unit"];
// Resolve the occupied vehicle at action time, even if the fleet was still
// synchronizing when the medic spawned. The server validates the live target.
_unit addAction ["<t color='#97D9FF'>DRIVER / Drive to pickup</t>",{
    private _medic = _this select 1;
    [_medic,"driveOut",LL_shift select 2,vehicle _medic] remoteExecCall ["LL_fnc_request",2];
},nil,7,false,true,"","!isNil 'LL_shift' && {!LL_airCall} && {(LL_shift select 1) in ['respond','care','observe','clear','loading']} && {private _car = vehicle player; _car isKindOf 'LandVehicle' && {alive driver _car} && {!isPlayer (driver _car)} && {(_car getVariable ['LL_drive','']) == ''} && {_car distance2D (LL_incident select 4) >= 11}}"];
{
    if !(_x isKindOf "LandVehicle") then {continue};
    private _index = _forEachIndex;
    private _name = (_x getVariable ["LL_callsign","Transport"]) splitString "/" select 0;
    {
        _x params ["_op","_label","_show","_priority"];
        private _test = format ["_target == _this && {!isNil 'LL_shift'} && {private _v = LL_board select 5 select %1; private _ai = _v getVariable ['LL_driver',objNull]; private _moving = _v getVariable ['LL_drive',''] != ''; alive _v && {_this distance _v < 14} && {vehicle _this in [_this,_v]} && {%2}}",_index,_show];
        _unit addAction ["<t color='#97D9FF'>"+_name+" / "+_label+"</t>",{
            (_this select 3) params ["_op","_index"];
            [player,_op,LL_shift select 2,LL_board select 5 select _index] remoteExecCall ["LL_fnc_request",2];
        },[_op,_index],_priority,false,true,"",_test];
    } forEach [
        ["driverOn","Request AI driver","isNull driver _v && {abs speed _v < 2}",2],
        ["driverOff","Dismiss AI driver","alive _ai && {!_moving} && {abs speed _v < 2}",0.4],
        ["driveHome","Drive to hospital","alive _ai && {!_moving} && {vehicle _this == _v} && {LL_airCall || {LL_shift select 1 in ['transport','lost','saved','end']}} && {_v distance2D LL_hospital > LL_radius}",7],
        ["driveStop","Stop here","alive _ai && {_moving} && {vehicle _this == _v}",5]
    ];
} forEach (LL_board select 5);
