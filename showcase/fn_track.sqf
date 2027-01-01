// Only successful server transitions call this function. Completion is shared.
params ["_id","_key",["_actor",objNull]];
if (!isServer || {LL_course select 2 != _id} || {LL_course select 1 != "active"}) exitWith {};
private _done = LL_course select 3;
private _dirty = (_done pushBackUnique _key) >= 0;
if (!isNull _actor) then {
    if ((LL_responders pushBackUnique _actor) >= 0) then {
        LL_course set [4,count LL_responders];
        _dirty = true;
    };
};
if (_key == "saved") then {LL_course set [1,"passed"]};
if (_dirty) then {publicVariable "LL_course"};
