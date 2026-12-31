// Bound to the local player so patients inside vehicles need not be targetable.
params ["_u","_id","_label"];
player addAction [
    format ["<t color='#63E6BE'>LL %1  /  Unload %2</t>",_id,_label],
    {
        params ["_target","_caller","_action","_args"];
        _args params ["_u","_id"];
        [_caller,"unload",_id,vehicle _u] remoteExecCall ["LL_fnc_request",2];
    },[_u,_id],6,false,true,"",
    format ["_target == _this && {vehicle _this == _this} && {%1 in LL_nearCargo}",_id]
]
