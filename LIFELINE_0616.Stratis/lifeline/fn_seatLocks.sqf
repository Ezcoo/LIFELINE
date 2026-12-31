// Server tracks only seats acquired by LIFELINE. The vehicle owner applies
// lockCargo globally. Reconcile ownership changes and unexpected passenger exits.
if (!isServer) exitWith {};
for "_i" from (count LL_seatLocks-1) to 0 step -1 do {
    private _entry = LL_seatLocks select _i;
    _entry params ["_veh","_seat","_patient","_lastOwner","_retry"];
    if (isNull _veh) then {
        LL_seatLocks deleteAt _i;
    } else {
        private _keep = alive _patient && {alive _veh} && {vehicle _patient == _veh} &&
            {(fullCrew _veh) findIf {(_x select 0) == _patient && {(_x select 2) == _seat}} >= 0};
        private _owner = owner _veh;
        if (_keep != (_entry select 5) || {_owner != _lastOwner} ||
            {diag_tickTime >= _retry && {(_veh lockedCargo _seat) != _keep}}) then {
            if (local _veh) then {
                _veh lockCargo [_seat,_keep];
            } else {
                ["seatLock",[_veh,_seat,_keep]] remoteExecCall ["LL_fnc_effect",_veh];
            };
            _entry set [3,_owner];
            _entry set [4,diag_tickTime+1];
            _entry set [5,_keep];
        };
        if (!_keep && {!(_veh lockedCargo _seat)}) then {LL_seatLocks deleteAt _i};
    };
};
