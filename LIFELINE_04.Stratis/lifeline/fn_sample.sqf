// The exam and monitor have independent timestamps. A monitor cannot refresh a physical exam.
params ["_r",["_exam",false]];
private _m = _r select 13;
private _s = _r select 6;
private _v = _m get "vitals";
_s set [3,+(_s select 2)];
_s set [0,serverTime];
private _readings = +_v;
if !(_s select 4) then {_readings set [6,"--"]};
_s set [2,_readings];
if (_exam) then {
    private _inj = _m get "inj";
    private _w = _m get "external";
    private _mental = if (_r select 8 || {_m get "reserve" < 50} || {_inj select 4 > 0.65}) then {"Unresponsive"} else {if (_v select 1 < 89 || {_v select 2 < 85}) then {"Responds to pain"} else {"Responds to voice"}};
    private _skin = if (_m get "temp" < 35 || {_v select 2 < 90}) then {"Cold, pale"} else {if (_m get "pain" > 55) then {"Clammy"} else {"Warm"}};
    private _air = if (_inj select 2 > 0.25 && {_m get "airway" == 0}) then {"Noisy"} else {"Quiet"};
    private _chest = if (_v select 4 == 0) then {"No rise"} else {if (_inj select 3 > 0.25 && {_m get "seal" == 0}) then {"Uneven rise"} else {"Even rise"}};
    private _limb = if (_m get "tour" >= 0) then {"Tourniquet in place"} else {if (_w > 0.25) then {"Active bleeding"} else {if (_w > 0) then {"Oozing"} else {"Dry"}}};
    _s set [1,[_mental,_skin,_air,_chest,_limb,if (_inj select 4 > 0.4) then {"Scalp bruising"} else {"No obvious wound"}]];
    _s set [7,serverTime];
    _r set [7,true];
};
