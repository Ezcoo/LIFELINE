// Fictional display traces. Angle functions in SQF use degrees.
// Separate electrical and mechanical phases allow organized ECG without a pulse.
params ["_phase","_pulse","_breath","_rhythm","_flow","_co2","_time","_motion"];
private _ecg = switch (_rhythm) do {
    case "ASYS": {0};
    case "VF": {0.32*sin (_time*1960)+0.23*sin (_time*2760)+0.13*sin (_time*3640)};
    case "VT": {0.63*sin (360*_phase)-0.25*sin (720*_phase)};
    default {
        private _p = 0.13*(0 max (1-abs (_phase-0.16)*15));
        if (_rhythm == "AF") then {_p = 0.055*sin (_time*2570)+0.04*sin (_time*3100)};
        private _q = -0.16*(0 max (1-abs (_phase-0.29)*28));
        private _r = 0.98*(0 max (1-abs (_phase-0.35)*21));
        private _s = -0.32*(0 max (1-abs (_phase-0.41)*19));
        private _t = 0.24*(0 max (1-abs (_phase-0.68)*7));
        _p+_q+_r+_s+_t
    };
};
if (_rhythm == "PVC" && {_time mod 3.6 < 0.52}) then {
    _ecg = 0.74*sin (360*_phase)-0.25*sin (720*_phase);
};
private _pleth = (0 max (1-abs (_pulse-0.25)*4))*0.88 + 0.33*(0 max (1-abs (_pulse-0.58)*3.1));
private _cap = (1 min (_breath*12)) * (1 min ((0 max (0.73-_breath))*14)) * (0.84+0.2*_breath);
private _noise = _motion*(0.16*sin (_time*3900)+0.11*sin (_time*1460));
[_ecg+_noise,_pleth*_flow+_noise,_cap*(1 min (_co2/48))]
