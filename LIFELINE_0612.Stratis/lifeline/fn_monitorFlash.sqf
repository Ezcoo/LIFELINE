// [ECG, pulse/rhythm, SpO2, respiratory rate, BP]. Sign selects bright or dim.
// The mechanical pulse can be absent while the ECG still shows activity.
params ["_warning","_time"];
private _states = [0,0,0,0,0];
private _caution = [1,-1] select ((_time mod 1) >= 0.5);
private _urgent = [2,-2] select (((_time*1.5) mod 1) >= 0.5);
if (_warning select 0 == 3) exitWith {[0,_urgent,0,0,0]};
{
    _x params ["_channel","_level"];
    private _flash = [_caution,_urgent] select (_level == 2);
    switch (_channel) do {
        case "pulse": {_states set [0,_flash]; _states set [1,_flash]};
        case "oxygen": {_states set [2,_flash]};
        case "resp": {_states set [3,_flash]};
        case "bp": {_states set [4,_flash]};
    };
} forEach (_warning select 2);
_states
