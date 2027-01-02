params ["_unit"];
private _common = "_target == _this && {!isNil 'LL_shift'} && {_this distance (LL_board select 5 select 1) < 14}";
{
    _x params ["_op","_label","_show","_priority"];
    private _condition = if (_op in ["flyOut","flyHome"]) then {
        "!isNil 'LL_shift' && {private _h = vehicle player; _h isKindOf 'Helicopter' && {alive driver _h} && {!isPlayer (driver _h)} && {"+_show+"}}"
    } else {
        _common+" && {private _h = LL_board select 5 select 1; private _ai = _h getVariable ['LL_pilot',objNull]; "+_show+"}"
    };
    _unit addAction ["<t color='#97D9FF'>PILOT  /  "+_label+"</t>",{
        [player,_this select 3,LL_shift select 2] remoteExecCall ["LL_fnc_request",2];
    },_op,_priority,false,true,"",_condition];
} forEach [
    ["pilotOn","Request AI pilot","isNull driver _h && {isTouchingGround _h}",2],
    ["pilotOff","Dismiss AI pilot","!isNull _ai && {isTouchingGround _h} && {_h getVariable ['LL_leg',''] == ''}",0.4],
    ["flyOut","Fly to pickup","LL_airCall && {(LL_shift select 1) in ['respond','care','observe','clear','loading']} && {_h distance2D (LL_incident select 3) > 14} && {_h getVariable ['LL_leg',''] == '' || {serverTime >= _h getVariable ['LL_retry',0]}}",7],
    ["flyHome","Fly to hospital","(!LL_airCall || {(LL_shift select 1) in ['transport','lost','saved','end']}) && {_h distance2D LL_pad > 14} && {_h getVariable ['LL_leg',''] == '' || {serverTime >= _h getVariable ['LL_retry',0]}}",7]
];
if (LL_scenario != 1) exitWith {};
_unit addAction ["LIFELINE  /  Hospital lift  -  roof or courtyard",{
    private _roof = (getPosASL player select 2) > 30;
    private _slot = player getVariable ["LL_slot",0];
    private _pos = [LL_roofDoor,[3730,12998,0]] select _roof;
    player setPosATL (_pos vectorAdd [((_slot mod 3)-1)*1.6,2*floor (_slot/3),0]);
    player setDir (player getDir ([LL_pad,LL_vehiclePos] select _roof));
},nil,2,false,true,"","_this == _target && {vehicle _this == _this} && {LL_moving == ''} && {isTouchingGround _this} && {(_this distance2D LL_hospital < 13) || {_this distance2D LL_pad < 16 && {(getPosASL _this select 2) > 36}}}"];
