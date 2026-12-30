// Only accept a request from the machine that owns the actual player.
if (!isServer || {!isRemoteExecuted} || {isNil "LL_cases"}) exitWith {};
params [["_actor",objNull,[objNull]],["_op","",[""]],["_id",-1,[0]],["_vehicle",objNull,[objNull]]];
if (isNull _actor || {!isPlayer _actor} || {owner _actor != remoteExecutedOwner}) exitWith {};
[_actor,_op,_id,_vehicle] call LL_fnc_handle;
