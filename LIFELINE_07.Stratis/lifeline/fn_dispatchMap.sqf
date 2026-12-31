// Local draw commands keep the sidebar map current without mission-wide markers.
disableSerialization;
params ["_map"];
_map ctrlAddEventHandler ["Draw",{
    params ["_ctrl"];
    private _id = _ctrl getVariable ["LL_selected",-1];
    private _v = _ctrl getVariable ["LL_transport",objNull];
    private _calls = (LL_board select 0) select {count (_x select 12) > 0 && {alive (_x select 0)}};
    private _chosen = _calls findIf {(_x select 1) == _id};
    private _gold = [1,0.65,0.08,1];
    private _blue = [0.04,0.27,0.74,1];
    private _green = [0.02,0.42,0.22,1];
    if (_chosen >= 0) then {
        private _row = _calls select _chosen;
        private _u = _row select 0;
        private _loc = getPosATL (vehicle _u);
        private _asset = _row select 12 select 1;
        if (isNull _asset) then {_asset = _v};
        if (alive _asset && {vehicle _u == _u}) then {_ctrl drawLine [getPosATL _asset,_loc,_blue]};
        _ctrl drawLine [_loc,LL_hospital,_green];
    };
    _ctrl drawIcon [getText (configFile >> "CfgMarkers" >> "b_med" >> "icon"),_green,LL_hospital,23,23,0,"HOSPITAL",2,0.029,"RobotoCondensedBold","right"];
    {
        if (alive _x) then {
            private _pos = getPosATL _x;
            private _size = if (_x == _v) then {25} else {17};
            private _name = (_x getVariable ["LL_callsign","Transport"]) splitString "/";
            private _icon = if (_x isKindOf "Helicopter") then {"b_air"} else {"b_motor_inf"};
            _ctrl drawIcon [getText (configFile >> "CfgMarkers" >> _icon >> "icon"),_blue,_pos,_size,_size,0,_name select 0,2,0.026,"RobotoCondensedBold","left"];
        };
    } forEach (LL_board select 5);
    {
        private _pos = getPosATL (vehicle (_x select 0));
        private _number = _x select 1;
        private _selected = _number == _id;
        private _color = if (_x select 6 select 6 == 1) then {[0.88,0.06,0.05,1]} else {_gold};
        if (_selected) then {_ctrl drawEllipse [_pos,LL_radius,LL_radius,0,_color,""]};
        private _size = if (_selected) then {23} else {15};
        _ctrl drawIcon [getText (configFile >> "CfgMarkers" >> "mil_pickup" >> "icon"),_color,_pos,_size,_size,0,format ["#%1",_number],2,0.033,"RobotoCondensedBold","right"];
    } forEach _calls;
}];
