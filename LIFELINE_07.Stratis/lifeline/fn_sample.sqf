// The exam and monitor have independent timestamps. A monitor cannot refresh a physical exam.
params ["_r",["_exam",false],["_cycle",false]];
private _m = _r select 13;
private _s = _r select 6;
private _v = _m get "vitals";
_s set [3,+(_s select 2)];
_s set [0,serverTime];
private _readings = +_v;
if !(_s select 4) then {_readings resize 7; _readings set [6,"--"]};
if (_s select 9 < 0 || {_cycle && {(_s select 13) isEqualTo []}}) then {
    _s set [9,serverTime];
} else {
    {_readings set [_x,(_s select 3) select _x]} forEach [2,3];
};
_s set [10,[_m get "cpr",_m get "vent",_m get "gas"]];
_s set [2,_readings];
// One actual observation per five-second bucket. Keep the cuff's own time.
private _samples = _m get "samples";
private _point = [serverTime,_readings select 0,_readings select 1,_readings select 2,_readings select 4,_s select 9];
private _last = count _samples-1;
if (_last >= 0 && {floor (((_samples select _last) select 0)/5) == floor (serverTime/5)}) then {
    _samples set [_last,_point];
} else {
    _samples pushBack _point;
    if (count _samples > 181) then {_samples deleteAt 0};
};
if (_exam) then {
    (_m get "debts") params ["_brain","_heart","_tissue"];
    private _inj = _m get "inj";
    private _w = _m get "external";
    private _mental = if (((_m get "active") select 1) > 0.62 || {_brain > 0.67} || {_r select 8} || {_m get "reserve" < 50} || {_inj select 4 > 0.65}) then {"Unresponsive"} else {if (_brain > 0.3 || {_v select 1 < 89} || {_v select 2 < 85}) then {"Responds to pain"} else {"Responds to voice"}};
    private _skin = if (_tissue > 0.45 || {_m get "temp" < 35} || {_v select 2 < 90}) then {"Cold, pale"} else {if (_m get "pain" > 55 || {_m get "shock" > 0.2}) then {"Clammy"} else {"Warm"}};
    private _air = if (_inj select 2 > 0.25 && {_m get "airway" == 0}) then {"Noisy"} else {"Quiet"};
    private _chest = if (_v select 4 == 0) then {"No rise"} else {if (_inj select 3 > 0.25 && {_m get "seal" == 0}) then {"Uneven rise"} else {"Even rise"}};
    private _regions = [];
    {
        private _state = if ((_m get "tour") select _forEachIndex >= 0) then {"Tourniquet"} else {
            if (_x > 0.25) then {"Bleeding"} else {if (_x > 0) then {"Oozing"} else {"Dry"}}
        };
        _regions pushBack _state;
    } forEach (_m get "bleeds");
    _s set [8,_regions];
    private _limb = if (_w > 0.25) then {"Bleeding / see map"} else {if (_w > 0) then {"Oozing / see map"} else {"Dry"}};
    _s set [1,[_mental,_skin,_air,_chest,_limb,if (_inj select 4 > 0.4) then {"Scalp bruising"} else {"No obvious wound"}]];
    private _pain = _m get "pain";
    private _response = if (_mental == "Unresponsive") then {"Unclear"} else {
        if (_pain > 55) then {"Strong"} else {if (_pain > 30) then {"Moderate"} else {"Mild"}}
    };
    _s set [12,_response];
    _s set [7,serverTime];
    _r set [7,true];
};
