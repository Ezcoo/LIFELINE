// Run once per local life. Vehicle casualties use normal Arma damage.
params ["_unit"];
if (_unit getVariable ["LL_bound",false]) exitWith {};
_unit setVariable ["LL_bound",true];
if (LL_drill) then {
    for "_n" from 1 to 5 do {
        if (_unit canAdd "FirstAidKit") then {_unit addItem "FirstAidKit"};
    };
    _unit addAction ["<t color='#63E6BE'>LIFELINE  /  Spawn practice casualty</t>",{
        [player,"drill"] remoteExecCall ["LL_fnc_request",2];
    },nil,1.8,false,true,"","_this == _target && {vehicle _this == _this} && {_this getUnitTrait 'Medic'} && {_this distance LL_pickup < 20}"];
    _unit addAction ["LIFELINE  /  Simulate my wound",{
        [player,"exercise"] remoteExecCall ["LL_fnc_request",2];
    },nil,0.2,false,true,"","_this == _target && {vehicle _this == _this} && {count allPlayers > 1}"];
    _unit addAction ["LIFELINE  /  Return to pickup",{
        [player,"shuttle"] remoteExecCall ["LL_fnc_request",2];
    },nil,0.5,false,true,"","_this == _target && {vehicle _this == _this} && {_this distance LL_hospital < 35}"];
};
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
            [_u,"hit"] remoteExecCall ["LL_fnc_request",2];
        };
    };
    _value min 0.85
}];
