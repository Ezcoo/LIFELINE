// Shared by the server and treatment controls. -1 means no stock limit.
params ["_unit","_slot"];
if (LL_unlimitedSupplies || {_slot == -1}) exitWith {-1};
if (_slot == -2) exitWith {{"FirstAidKit" == _x} count items _unit};
(_unit getVariable ["LL_stock",LL_supplies]) select _slot
