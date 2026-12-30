// Called from the local case board, including on JIP. One sound per ready case.
// Both sound commands loop the entire OGG at pitch 1 from offset 0. No fixed
// restart interval. The waitUntil below only checks when to stop playback.
params ["_row"];
_row params ["_body","_id"];
(_row select 11) params ["_medic","_expires"];
if (!hasInterface || {LL_deviceVolume <= 0} || {_id in LL_readySounds} ||
    {serverTime >= _expires} || {!alive _body} || {!alive _medic}) exitWith {};
private _source = vehicle _body;
private _cabin = _source != _body;
if (_cabin && {vehicle player != _source}) exitWith {};
if (!_cabin && {player distance _body > LL_deviceRange}) exitWith {};
private _path = getMissionPath "sfx\alert.ogg";
private _sound = if (_cabin || {_body == player}) then {
    playSoundUI [_path,LL_deviceVolume,1,true,0,true]
} else {
    playSound3D [_path,_body,false,(getPosASL _body) vectorAdd [0,0,0.5],LL_deviceVolume,1,LL_deviceRange,0,true,true]
};
if (_sound < 0) exitWith {};
LL_readySounds set [_id,_sound];
[_id,_sound,_body,_source,_medic,_expires] spawn {
    params ["_id","_sound","_body","_source","_medic","_expires"];
    waitUntil {
        uiSleep 0.04;
        serverTime >= _expires || {!alive player} || {!alive _body} || {!alive _medic} ||
        {lifeState _medic == "INCAPACITATED"} || {vehicle _body != _source} ||
        {_source != _body && {vehicle player != _source}} ||
        {(LL_readySounds getOrDefault [_id,-1]) != _sound} ||
        {((LL_board select 0) findIf {(_x select 1) == _id && {(_x select 0) == _body} && {(_x select 11 select 1) == _expires}}) < 0}
    };
    if ((LL_readySounds getOrDefault [_id,-1]) == _sound) then {
        stopSound _sound;
        LL_readySounds deleteAt _id;
    };
};
