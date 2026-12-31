// Client lifetime, independent of dialogs. Stop only our own looping sound.
if (!hasInterface) exitWith {};
private _sound = -1;
private _file = getMissionPath "sfx\nopulse.ogg";
while {true} do {
    private _need = [LL_board select 0,player,LL_tones && {LL_alarmVolume > 0},serverTime] call LL_fnc_noPulse;
    if (_need && {_sound < 0}) then {
        _sound = playSoundUI [_file,LL_alarmVolume,1,true,0,true];
    };
    if (!_need && {_sound >= 0}) then {
        stopSound _sound;
        _sound = -1;
    };
    uiSleep 0.1;
};
