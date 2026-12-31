// Each client renders one copy. Never rebroadcast a sound from a client.
params ["_body","_file","_volume","_range",["_pitch",1],["_offset",0],["_loop",false]];
if (_volume <= 0) exitWith {-1};
switch ([_body,player,_range] call LL_fnc_audioRoute) do {
    case 1: {playSound3D [_file,_body,false,(getPosASL _body) vectorAdd [0,0,0.5],_volume,_pitch,_range,_offset,true,_loop]};
    case 2: {playSoundUI [_file,_volume,_pitch,true,_offset,_loop]};
    default {-1};
}
