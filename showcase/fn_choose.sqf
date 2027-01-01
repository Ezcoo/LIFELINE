// Called on the server after the existing player ownership check.
// This transition does not suspend. Only the first valid confirmation wins.
params ["_actor","_choice",["_mode",0]];
if (!isServer || {!(_mode in [0,1])} || {!alive _actor} || {side group _actor != west} || {!(_choice in [0,1])} || {LL_scenario != -1}) exitWith {};
LL_live = _mode == 1;
publicVariable "LL_live";
LL_scenario = _choice;
[] call LL_fnc_server;
