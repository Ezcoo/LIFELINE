// Playback is local and transient. Only LL_fnc_effect accepts server events.
// The server never sends sound filenames or remote execution handles.
params ["_cue","_id","_body",["_medic",objNull]];
if (!hasInterface || {isNull player}) exitWith {};
if (_cue == "success" && {_id in LL_readySounds}) then {
    stopSound (LL_readySounds get _id);
    LL_readySounds deleteAt _id;
};
private _active = LL_charging getOrDefault [_id,[]];
if (_active isNotEqualTo []) then {
    _active params ["_handle","_owner","_until"];
    if (_cue == "success" || {_cue == "cancel" && {_owner == _medic}}) then {
        if (diag_tickTime < _until) then {stopSound _handle};
        LL_charging deleteAt _id;
    };
};
if (_cue == "cancel" || {!alive player} || {isNull _body}) exitWith {};
private _source = vehicle _body;
private _cabin = _source != _body;
private _same = _cabin && {vehicle player == _source};
// No stationary sound left behind by a moving aircraft. Cabin cues stay aboard.
if (_cabin && {!_same}) exitWith {};
if (!_same && {player distance _body > LL_deviceRange}) exitWith {};
// A fastening sound is local to the work area, independent of monitor mute.
if (_cue == "velcro") exitWith {
    if (LL_velcroVolume <= 0) exitWith {};
    private _file = getMissionPath "sfx\velcro.ogg";
    if (_same || {_medic == player} || {_body == player}) then {
        playSoundUI [_file,LL_velcroVolume,1,true];
    } else {
        if (vehicle player == player && {player distance _body <= 6}) then {
            playSound3D [_file,_body,false,(getPosASL _body) vectorAdd [0,0,0.3],LL_velcroVolume,1,6,0,true];
        };
    };
};
private _clip = switch (_cue) do {
    case "charge": {"charge"};
    case "alert": {"alert"};
    case "success": {"confirm"};
    default {""};
};
if (_clip == "") exitWith {};
if (_cue == "charge" && {_active isNotEqualTo []} && {diag_tickTime < (_active select 2)}) exitWith {};
if (LL_deviceVolume > 0) then {
    private _path = getMissionPath ("sfx\" + _clip + ".ogg");
    private _sound = if (_same || {_body == player}) then {
        playSoundUI [_path,LL_deviceVolume,1,true]
    } else {
        playSound3D [_path,_body,false,(getPosASL _body) vectorAdd [0,0,0.5],LL_deviceVolume,1,LL_deviceRange,0,true]
    };
    if (_cue == "charge" && {_sound >= 0}) then {
        private _record = [_sound,_medic,diag_tickTime + 5.32];
        LL_charging set [_id,_record];
        [_id,_record,_body,_source] spawn {
            params ["_id","_record","_body","_source"];
            _record params ["_sound","_medic","_until"];
            waitUntil {
                sleep 0.1;
                diag_tickTime >= _until || {!alive _body} || {!alive _medic} ||
                {vehicle _body != _source} || {lifeState _medic == "INCAPACITATED"} ||
                {(LL_charging getOrDefault [_id,[]]) isNotEqualTo _record}
            };
            if ((LL_charging getOrDefault [_id,[]]) isEqualTo _record) then {
                if (diag_tickTime < _until) then {stopSound _sound};
                LL_charging deleteAt _id;
            };
        };
    };
};
// Just the treating medic hears the short recovery pulse, once and without a loop.
if (_cue == "success" && {_medic == player} && {LL_pulseVolume > 0}) then {
    [_medic,_body] spawn {
        params ["_medic","_body"];
        sleep 0.55;
        if (player == _medic && {alive _medic} && {alive _body}) then {
            playSoundUI [getMissionPath "sfx\pulse.ogg",LL_pulseVolume,1,true];
        };
    };
};
