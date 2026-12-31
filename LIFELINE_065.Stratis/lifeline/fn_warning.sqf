// Game thresholds, checked against displayed readings only. Never infer a new cuff value.
params ["_v","_bpAt","_now"];
_v params ["_pulse","_sat","_sys","_dia","_rr","_temp","_rhythm"];
private _bp = _bpAt >= 0 && {_now-_bpAt <= LL_cuffPeriod+5};
if (_pulse == 0) exitWith {[3,"NO PULSE"]};
if (_rhythm == "VT") exitWith {[2,"VT"]};
if (_sat < 85) exitWith {[2,"LOW SpO2"]};
if (_rr < 6) exitWith {[2,"LOW RR"]};
if (_pulse > 165) exitWith {[2,"HIGH RATE"]};
if (_pulse < 40) exitWith {[2,"LOW RATE"]};
if (_bp && {_sys < 70}) exitWith {[2,"LOW BP"]};
if (_sat < 92) exitWith {[1,"LOW SpO2"]};
if (_rr < 10) exitWith {[1,"LOW RR"]};
if (_rr > 32) exitWith {[1,"HIGH RR"]};
if (_pulse > 140) exitWith {[1,"HIGH RATE"]};
if (_pulse < 50) exitWith {[1,"LOW RATE"]};
if (_bp && {_sys < 90}) exitWith {[1,"LOW BP"]};
[0,""]
