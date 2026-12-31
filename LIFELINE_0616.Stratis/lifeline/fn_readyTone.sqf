// Called from the local case board, including on JIP. One sound per ready case.
// The original 260 ms cadence is baked into one continuous 20-second clip.
// Avoid engine loop gaps. A late listener starts at the corresponding offset.
params ["_row"];
_row params ["_body","_id"];
(_row select 11) params ["_medic","_expires"];
if (!hasInterface || {LL_deviceVolume <= 0} || {_id in LL_readySounds} ||
    {serverTime >= _expires} || {!alive _body} || {!alive _medic}) exitWith {};
private _source = vehicle _body;
private _cabin = _source != _body;
if (_cabin && {vehicle player != _source}) exitWith {};
if (!_cabin && {player distance _body > LL_deviceRange}) exitWith {};
private _path = getMissionPath "sfx\ready.ogg";
private _offset = 0 max (LL_readyTime - (_expires - serverTime));
private _anchor = getPosASL _body;
private _sound = if (_cabin || {_body == player}) then {
    playSoundUI [_path,LL_deviceVolume,1,true,_offset,false]
} else {
    playSound3D [_path,_body,false,(getPosASL _body) vectorAdd [0,0,0.5],LL_deviceVolume,1,LL_deviceRange,_offset,true,false]
};
if (_sound < 0) exitWith {};
LL_readySounds set [_id,_sound];
[_id,_sound,_body,_source,_medic,_expires,_anchor] spawn {
    params ["_id","_sound","_body","_source","_medic","_expires","_anchor"];
    waitUntil {
        uiSleep 0.04;
        serverTime >= _expires || {!alive player} || {!alive _body} || {!alive _medic} ||
        {lifeState _medic == "INCAPACITATED"} || {vehicle _body != _source} ||
        {_source == _body && {getPosASL _body distance _anchor > 1.5}} ||
        {_source != _body && {vehicle player != _source}} ||
        {(LL_readySounds getOrDefault [_id,-1]) != _sound} ||
        {((LL_board select 0) findIf {(_x select 1) == _id && {(_x select 0) == _body} && {(_x select 11 select 1) == _expires}}) < 0}
    };
    if ((LL_readySounds getOrDefault [_id,-1]) == _sound) then {
        stopSound _sound;
        LL_readySounds deleteAt _id;
    };
};
