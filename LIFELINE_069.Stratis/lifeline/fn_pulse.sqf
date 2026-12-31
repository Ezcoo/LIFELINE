// One source of phase for the pleth and its sound. A peak is at phase 0.25.
// Never replay a backlog of tones after a frame hitch.
params ["_phase","_rate","_seconds"];
if (_rate <= 0) exitWith {[0,false]};
private _end = _phase + _rate*_seconds/60;
[_end mod 1,floor (_end+0.75) > floor (_phase+0.75)]
