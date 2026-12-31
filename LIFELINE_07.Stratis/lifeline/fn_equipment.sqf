// Visual replicas use case IDs, never proxy IDs. Each observer owns one local
// set. Reconcile from the current public board, including after a late join.
params ["_rows","_viewer"];
private _keep = [];
{
    _x params ["_body","_id"];
    if (LL_gearRange > 0 && {alive _body} && {!isNull _viewer} && {_viewer distance _body <= LL_gearRange}) then {
        private _s = _x select 6;
        (_s select 14) params ["_device","_kit","_bandage","_heat","_injection"];
        private _line = (_s select 11) param [2,[]];
        private _blood = (_line param [0,-1]) == 1;
        private _carrier = _x select 10 select 0;
        private _vehicle = vehicle _body;
        private _aboard = _vehicle != _body;
        private _mode = if (_aboard) then {2} else {[0,1] select (!isNull _carrier)};
        private _anchor = [_body,_carrier,_vehicle] select _mode;
        // The large device stays visible. Loose supplies travel in the kit.
        private _items = [];
        if (_device) then {_items pushBack "Land_Defibrillator_F"};
        if (_mode == 0) then {
            if (_kit) then {_items pushBack "Land_FirstAidKit_01_open_F"};
            if (_bandage) then {_items pushBack "Land_Bandage_F"};
            if (_blood) then {_items pushBack "Land_BloodBag_F"};
            if (_heat) then {_items pushBack "Land_HeatPack_F"};
            if (_injection > serverTime) then {_items pushBack "MedicalGarbage_01_Injector_F"};
        } else {
            if (_kit && {!_aboard || {!_device}}) then {_items pushBack "Land_FirstAidKit_01_closed_F"};
        };
        if (_items isNotEqualTo []) then {
            _keep pushBack _id;
            private _signature = [_body,_anchor,_mode,_items];
            private _old = LL_gear getOrDefault [_id,[]];
            private _changed = _old isEqualTo [] || {(_old select 0) isNotEqualTo _signature} ||
                {(_old select 1) findIf {isNull _x} >= 0};
            if (_changed) then {
                if (_old isNotEqualTo []) then {{deleteVehicle _x} forEach (_old select 1)};
                private _props = [];
                {
                    private _obj = createSimpleObject [_x,getPosASL _body,true];
                    if (!isNull _obj) then {
                        _obj disableCollisionWith _body;
                        if (_viewer != _body) then {_obj disableCollisionWith _viewer};
                        if (_anchor != _body) then {_obj disableCollisionWith _anchor};
                        _props pushBack _obj;
                    };
                } forEach _items;
                _old = [_signature,_props,[]];
                LL_gear set [_id,_old];
            };
            [_old] call LL_fnc_placeGear;
        };
    };
} forEach _rows;
{
    if !(_x in _keep) then {
        private _gone = LL_gear deleteAt _x;
        {deleteVehicle _x} forEach (_gone select 1);
    };
} forEach (keys LL_gear);
