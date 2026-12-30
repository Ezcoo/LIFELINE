params ["_row"];
_row params ["_u","_id","_stage","_until","_stable","_label","_wounds","_exam","_arrest","_cpr"];
if (_stable) exitWith {"STABLE"};
private _items = [];
if (_arrest) then {_items pushBack (if (_cpr) then {"ARREST / CPR given"} else {"ARREST / CPR needed"})};
if (!_exam) then {_items pushBack "Examine"} else {
    if ("bleed" in _wounds) then {_items pushBack "Bleeding"};
    if ("air" in _wounds) then {_items pushBack "Airway"};
    if (_arrest && {_cpr} && {_wounds isEqualTo []}) then {_items pushBack "Resuscitate"};
};
_items joinString " + "
