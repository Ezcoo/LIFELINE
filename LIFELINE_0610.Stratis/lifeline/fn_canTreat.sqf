params ["_actor","_r"];
private _u = _r select 0;
if (!alive _actor || {!alive _u} || {_actor == _u} || {lifeState _actor == "INCAPACITATED"} || {(_r select 10 select 1) != ""}) exitWith {false};
private _v = vehicle _actor;
if (_v == _actor) exitWith {vehicle _u == _u && {_actor distance _u <= 4}};
vehicle _u == _v && {alive _v} && {driver _v != _actor || {abs speed _v <= 2 && {isTouchingGround _v}}}
