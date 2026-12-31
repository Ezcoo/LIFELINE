// Server-private. All coefficients are fictional game balance values.
params ["_id","_body","_phase","_name","_arrest","_zone"];
private _primary = switch (_zone) do {
    case 0: {selectRandom [0,0,1]};
    case 1: {selectRandom [2,4]};
    case 2: {selectRandom [1,3]};
    default {floor random 6};
};
private _inj = [0,0,0,0,0,0];
_inj set [_primary,0.55 + random 0.45];
if (random 1 < 0.68) then {_inj set [(_primary+1+floor random 5) mod 6,0.3 + random 0.45]};
if (_arrest) then {_inj = [0.45,0,0,0,0,0]};
private _limbs = [0,0,0,0];
private _site = floor random 4;
_limbs set [_site,_inj select 0];
if (!_arrest && {_inj select 0 > 0} && {random 1 < 0.4}) then {
    _limbs set [(_site+1+floor random 3) mod 4,0.2+random 0.24];
};
private _m = createHashMapFromArray [
    ["debts",[0,0,0]],["shock",0],["post",0],["lungLoad",0],
    ["side",floor random 2],["samples",[]],["events",[]],
    ["inj",_inj],["start",serverTime],["history",[]],["trace",[]],["lastTrace",-100],
    ["volume",92-random 8],["oxygen",94-random 5],["temp",36.7-(_inj select 5)*2],
    ["pain",40+random 30],["reserve",if (_arrest) then {LL_arrestReserve} else {90}],
    ["limbs",_limbs],["dressing",[1,1,1,1]],["tour",[-1,-1,-1,-1]],["strain",0],["fatigue",0],["seal",0],["airway",0],["warm",0],
    ["gas",0],["vent",0],["cpr",0],["line",[]],["delivered",[0,0,0]],["excess",0],
    ["pending",[0,0,0,0,0]],["active",[0,0,0,0,0]],["rxTime",-10],["rxDirty",false],
    ["dilution",0],["rhythm",if (_arrest) then {"VF"} else {"SINUS"}]
];
// Public sample = [measurement time,exam,readings,previous,live,log,triage,exam time,limbs,cuff time,support timers,therapy snapshot,pain response,[start,end,manual], equipment [defib,kit,dressing,warm,injector expiry]].
private _row = [_body,_id,_phase,serverTime,false,_name,[-1,[],[],[],false,[],0,-1,[],-1,[],[],"",[],[false,false,false,false,0]],false,_arrest,false,[objNull,""],[objNull,0],[],_m];
[_row,0,serverTime] call LL_fnc_step;
_row
