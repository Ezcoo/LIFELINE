// Run once per local life. Vehicle casualties use normal Arma damage.
params ["_unit"];
if (_unit getVariable ["LL_bound",false]) exitWith {};
_unit setVariable ["LL_bound",true];
if (LL_medicAnimations) then {[_unit] spawn LL_fnc_medicMotion};
_unit addEventHandler ["GetInMan",{
    params ["_rescuer","_role","_vehicle"];
    if (local _rescuer && {LL_moving != ""}) then {
        [_rescuer,"boarded",-1,_vehicle] remoteExecCall ["LL_fnc_request",2];
    };
}];
_unit addAction ["<t color='#97D9FF'>LIFELINE  /  Medical guide</t>",{
    [-2] spawn LL_fnc_medical;
},nil,0.35,false,true,"","_this == _target && {lifeState _this != 'INCAPACITATED'}"];
if (LL_drill) then {
    _unit addAction ["LIFELINE  /  Case debrief",{
        [] spawn LL_fnc_medical;
    },nil,0.5,false,true,"","_this == _target && {count (LL_board select 6) > 0}"];
    for "_n" from 1 to 5 do {
        if (_unit canAdd "FirstAidKit") then {_unit addItem "FirstAidKit"};
    };
    _unit addAction ["<t color='#63E6BE'>LIFELINE  /  Spawn practice casualty</t>",{
        [player,"drill"] remoteExecCall ["LL_fnc_request",2];
    },nil,1.8,false,true,"","_this == _target && {vehicle _this == _this} && {_this getUnitTrait 'Medic'} && {_this distance LL_pickup < 20}"];
    _unit addAction ["LIFELINE  /  Practice cardiac arrest",{
        [player,"arrestDrill"] remoteExecCall ["LL_fnc_request",2];
    },nil,1.6,false,true,"","_this == _target && {vehicle _this == _this} && {_this getUnitTrait 'Medic'} && {_this distance LL_pickup < 20}"];
    _unit addAction ["LIFELINE  /  Simulate my wound",{
        [player,"exercise"] remoteExecCall ["LL_fnc_request",2];
    },nil,0.2,false,true,"","_this == _target && {vehicle _this == _this} && {count allPlayers > 1}"];
    _unit addAction ["LIFELINE  /  Return to pickup",{
        [player,"shuttle"] remoteExecCall ["LL_fnc_request",2];
    },nil,0.5,false,true,"","_this == _target && {vehicle _this == _this} && {_this distance LL_hospital < 35}"];
};
_unit addAction ["<t color='#63E6BE'>LIFELINE  /  Load patient (assigned or nearest)</t>",{
    params ["_target","_caller"];
    private _rows = LL_board select 0;
    private _idx = _rows findIf {(_x select 10 select 0) == _caller};
    if (_idx < 0) exitWith {};
    private _row = _rows select _idx;
    private _veh = [_caller,_row,_rows] call LL_fnc_loadTarget;
    if (isNull _veh) exitWith {systemChat "LIFELINE  /  No parked transport with a free passenger seat nearby."};
    [_caller,"loadMoving",_row select 1,_veh] remoteExecCall ["LL_fnc_request",2];
},nil,13,true,true,"","_this == _target && {LL_moving != ''} && {vehicle _this == _this} && {count (nearestObjects [_this,['LandVehicle','Helicopter'],LL_loadRange]) > 0}"];
_unit addAction ["<t color='#63E6BE'>LIFELINE  /  Put down patient</t>",{
    [player,"drop"] remoteExecCall ["LL_fnc_request",2];
},nil,12,true,true,"","_this == _target && {LL_moving != ''}"];
_unit addAction ["LIFELINE  /  Refill medic supplies",{
    [player,"supply"] remoteExecCall ["LL_fnc_request",2];
},nil,1.2,false,true,"","!LL_unlimitedSupplies && {_this == _target} && {_this getUnitTrait 'Medic'} && {vehicle _this == _this} && {(_this nearObjects ['Box_NATO_Support_F',5]) findIf {_x getVariable ['LL_depot',false]} >= 0}"];
_unit addAction ["<t color='#63E6BE'>LIFELINE  /  MEDEVAC dispatch</t>",{
    [] spawn LL_fnc_console;
},nil,0.6,false,true,"","_this == _target && {lifeState _this != 'INCAPACITATED'}"];
_unit addAction ["LIFELINE  /  Case board",{
    LL_showUntil = diag_tickTime + 10;
},nil,0.4,false,true,"","_this == _target"];
_unit addEventHandler ["HandleDamage",{
    params ["_u","_selection","_value"];
    if (!local _u || {!isPlayer _u} || {vehicle _u != _u} || {!alive _u} ||
        {lifeState _u == "INCAPACITATED"}) exitWith {_value};
    if (_value >= LL_damageThreshold && {_selection in ["","head","body","face_hub","neck","chest","diaphragm","abdomen","pelvis"]}) then {
        if (diag_tickTime >= (_u getVariable ["LL_pending",0])) then {
            _u setVariable ["LL_pending",diag_tickTime + 3];
            // Report a coarse hit zone. Whole-body hits use the server's mixed profile.
            private _zone = switch (toLower _selection) do {
                case "head"; case "face_hub"; case "neck": {1};
                case "body"; case "chest"; case "diaphragm": {2};
                case "abdomen"; case "pelvis": {0};
                default {-1};
            };
            [_u,"hit",_zone] remoteExecCall ["LL_fnc_request",2];
        };
    };
    _value min 0.85
}];
