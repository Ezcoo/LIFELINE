// Pure case rules used by the local menu and by the server before spending stock.
// [command, label, hold-action icon, seconds, medic only]
params ["_row"];
_row params ["_u","_id","_stage","_deadline","_stable","_label","_wounds","_exam","_arrest","_cpr"];
private _options = [];
if (_arrest && {!_cpr}) then {
    _options pushBack ["cpr","Perform CPR","revive",8,false];
};
if (!_exam) exitWith {
    _options pushBack ["examine","Examine patient","search",3,false];
    _options
};
if ("bleed" in _wounds) then {
    _options pushBack ["bandage","Control bleeding (1 First Aid Kit)","revive",4,false];
};
if ("air" in _wounds) then {
    _options pushBack ["airway","Support airway (1 airway kit)","reviveMedic",5,true];
};
if (_arrest && {_cpr} && {_wounds isEqualTo []}) then {
    if ((_row select 11 select 1) > 0) then {
        _options pushBack ["resuscitate","Use charge","reviveMedic",0.5,true];
    } else {
        _options pushBack ["arm","Charge defibrillator","reviveMedic",LL_chargeTime,true];
    };
};
_options
