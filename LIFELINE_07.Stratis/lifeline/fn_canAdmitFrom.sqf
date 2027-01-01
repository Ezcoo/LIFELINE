// Same eligibility on the server and in the local action list.
params ["_actor","_patient","_vehicle"];
alive _actor && {_actor getUnitTrait "Medic"} && {lifeState _actor != "INCAPACITATED"} &&
{alive _patient} && {alive _vehicle} && {_vehicle != _patient} &&
{vehicle _patient == _vehicle} && {_vehicle getCargoIndex _patient >= 0} &&
{vehicle _actor == _vehicle || {vehicle _actor == _actor && {_actor distance _vehicle <= LL_loadRange}}} &&
{_vehicle distance2D LL_hospital <= LL_radius} && {isTouchingGround _vehicle} &&
{vectorMagnitude velocity _vehicle < 0.55}
