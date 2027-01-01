// Preserve player choice within each phase. Block only transitions that
// could skip an objective or make it impossible to complete later.
params ["_op","_id",["_asset",objNull]];
if (_op in ["hit","exercise","drill","arrestDrill"]) exitWith {"Use Start guided call at the cones."};
if (LL_live) exitWith {
    if (LL_airCall && {_op in ["load","loadMoving","assign"]} && {!(_asset isKindOf "Helicopter")}) exitWith {"Air rescue requires a helicopter. Select one in dispatch."};
    if (LL_airCall && {_op == "admit"} && {!LL_flown}) exitWith {"Fly the patient to the marked receiving pad first."};
    if (_op != "convert") exitWith {""};
    if (LL_shift select 2 != _id || {LL_shift select 1 != "clear"}) exitWith {"Examine and stabilize before handoff. Check the dispatch strip."};
    ""
};
LL_course params ["_level","_state","_current","_done"];
if (_state != "active" || {_current != _id}) exitWith {""};
if (_op == "resuscitate" && {_level == 2} && {!("cpr" in _done)}) exitWith {"Complete CPR first in this drill. Recharge if the timer expires."};
if (_op in ["convert","load","loadMoving"] && {"assign" in _done} && {!("load" in _done)}) then {
    [] call LL_fnc_courseTick;
};
if (_op in ["load","loadMoving"] && {!("assign" in _done)}) exitWith {"Reassign a vehicle in MEDEVAC dispatch."};
if (_op == "convert") exitWith {
    private _steps = ([_level] call LL_fnc_lessons) select 3;
    private _i = _steps findIf {!((_x select 0) in _done)};
    if (_i >= 0 && {(_steps select _i select 0) != "convert"}) then {
        "Before handoff / "+(_steps select _i select 1)
    } else {""}
};
if (_op in ["unload","admit"] && {!("cabin" in _done)}) exitWith {"Complete the onboard care objective first. Stay seated and open Patient chart."};

""
