// Use the van's own beacons and the same siren channel and JIP key as its driver actions.
// Modes: 0 off, 1 scene lights, 2 emergency driving. Only send changes.
params ["_v","_mode"];
if (!isServer || {isNull _v} || {!(_v isKindOf "C_Van_02_medevac_F")}) exitWith {};
if (_v getVariable ["LL_emergency",-1] == _mode) exitWith {};
_v setVariable ["LL_emergency",_mode];
_v animateSource ["lights_em_hide",[0,1] select (_mode > 0)];
private _sound = _mode == 2;
[_v,"CustomSoundController1",[0,1] select _sound,[0.4,0.2] select _sound] remoteExec ["BIS_fnc_setCustomSoundController",0,"CustomSoundController1:"+netId _v];
