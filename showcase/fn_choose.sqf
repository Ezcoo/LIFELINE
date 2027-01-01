// Called on the server after the existing player ownership check.
// This transition does not suspend. Only the first valid confirmation wins.
params ["_actor","_choice",["_mode",0],["_ai",false,[false]],["_drive",false,[false]]];
if (!isServer || {!(_mode in [0,1,2,3])} || {!alive _actor} || {side group _actor != west} || {!(_choice in [0,1])} || {LL_scenario != -1}) exitWith {};
LL_duty = _mode; // 0 guided, 1 ground, 2 air, 3 mixed
publicVariable "LL_duty";
LL_withPilot = _ai && {_mode >= 2};
LL_withDriver = _drive && {_mode in [1,3]};
LL_live = _mode > 0;
publicVariable "LL_live";
LL_scenario = _choice;
[] call LL_fnc_server;
