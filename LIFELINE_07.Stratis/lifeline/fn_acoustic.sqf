// Server-side mix. 0 heart, 1/2 right/left apex, 3/4 right/left base.
params ["_r","_site","_now"];
private _m = _r select 13;
private _v = _m get "vitals";
(_m get "inj") params ["","","_obstruction","_chest"];
private _air = _obstruction*(1-0.88*(_m get "airway"));
private _load = _m get "lungLoad";
private _affected = _site > 0 && {(_site-1) mod 2 == _m get "side"};
private _local = if (_affected) then {_chest*(1-0.82*(_m get "seal"))} else {0};
private _assist = (_m get "vent") > _now;
private _rr = _v select 4;
if (_assist) then {_rr = _rr max 12};
private _heart = ([0.93,0.12,0.31,0.08,0.18] select _site)*(0.18+0.008*(_v select 9));
private _breath = ([0.21,0.86,0.86,1,1] select _site)*(1-0.86*_local)*(1-0.52*_air)*(1-0.36*(_m get "fatigue"));
private _rough = _air + _local*0.52 + _load*([0.25,1] select (_site >= 3));
[_v select 0,_rr,_heart,_breath,_rough > 0.32]
