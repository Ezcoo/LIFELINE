// Apply on the unit owner and keep the medic trait across changes of side.
params ["_unit"];
if (!local _unit || {LL_scenario == 0}) exitWith {};
[_unit] joinSilent LL_paramedics;
_unit setUnitTrait ["Medic",true];
removeAllWeapons _unit;
removeVest _unit;
removeBackpack _unit;
removeHeadgear _unit;
removeGoggles _unit;
private _nv = hmd _unit;
if (_nv != "") then {_unit unlinkItem _nv; _unit removeItem _nv};
removeUniform _unit;
_unit forceAddUniform "U_C_Paramedic_01_F";
_unit addBackpack "B_AssaultPack_blk";
_unit addItem "Medikit";
_unit addHeadgear "H_Cap_red";
