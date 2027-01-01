// Bound to the local player so patients inside vehicles need not be targetable.
params ["_u","_id","_label"];
private _unload = player addAction [
    format ["<t color='#63E6BE'>LL %1  /  Unload %2</t>",_id,_label],
    {
        params ["_target","_caller","_action","_args"];
        _args params ["_u","_id"];
        [_caller,"unload",_id,vehicle _u] remoteExecCall ["LL_fnc_request",2];
    },[_u,_id],6,false,true,"",
    format ["_target == _this && {vehicle _this == _this} && {%1 in LL_nearCargo}",_id]
];
private _admit = player addAction [
    format ["<t color='#63E6BE'>LL %1  /  Admit %2 from vehicle</t>",_id,_label],
    {
        params ["_target","_caller","_action","_args"];
        _args params ["_patient","_case","_transport"];
        [_caller,"admit",_case,_transport] remoteExecCall ["LL_fnc_request",2];
    },[_u,_id,vehicle _u],7,false,true,"",
    format ["_target == _this && {%1 in LL_admitCargo}",_id]
];
[_unload,_admit]
