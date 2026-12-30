params ["_row"];
_row params ["_u","_id","_stage","_until","_stable","_label","_wounds","_exam","_arrest","_cpr"];
if (_stable) exitWith {"STABLE"};
private _items = [];
if (_arrest) then {_items pushBack (if (_cpr) then {"ARREST / CPR given"} else {"ARREST / CPR needed"})};
if (!_exam) then {_items pushBack "Examine"} else {
    if ("bleed" in _wounds) then {_items pushBack "Bleeding"};
    if ("air" in _wounds) then {_items pushBack "Airway"};
    if (_arrest && {_cpr} && {_wounds isEqualTo []}) then {
        (_row select 11) params ["_medic","_expires"];
        _items pushBack (if (_expires > serverTime) then {
            format ["READY %1 s / %2",LL_readyTime min ceil (_expires-serverTime),if (_medic == player) then {"Use charge"} else {name _medic}]
        } else {"Charge defibrillator"});
    };
};
_items joinString " + "
