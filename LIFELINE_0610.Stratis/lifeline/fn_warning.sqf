// Return the highest priority display label plus every abnormal channel.
params ["_v","_bpAt","_now"];
_v params ["_pulse","_sat","_sys","_dia","_rr","_temp","_rhythm"];
if (_pulse == 0) exitWith {[3,"NO PULSE",[]]};
private _list = [];
private _level = 0;
private _label = "";
private _add = {
    params ["_channel","_text","_urgent"];
    private _severity = [1,2] select _urgent;
    _list pushBack [_channel,_severity];
    if (_severity > _level) then {_level = _severity; _label = _text};
};
if (_rhythm == "VT") then {["pulse","VT",true] call _add};
if (_sat < 92) then {["oxygen","LOW SpO2",_sat < 85] call _add};
if (_rr < 10 || {_rr > 32}) then {["resp",["LOW RR","HIGH RR"] select (_rr > 32),_rr < 6] call _add};
if (_rhythm != "VT" && {_pulse < 50 || {_pulse > 140}}) then {
    ["pulse",["LOW RATE","HIGH RATE"] select (_pulse > 140),_pulse < 40 || {_pulse > 165}] call _add;
};
if (_bpAt >= 0 && {_now-_bpAt <= LL_cuffPeriod+5} && {_sys < 90}) then {
    ["bp","LOW BP",_sys < 70] call _add;
};
[_level,_label,_list]
