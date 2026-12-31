// 0 silent, 1 patient in world, 2 shared cabin or own body.
params ["_body","_listener","_range"];
if (!alive _body || {!alive _listener} || {lifeState _listener == "INCAPACITATED"}) exitWith {0};
private _source = vehicle _body;
if (_source != _body) exitWith {[0,2] select (vehicle _listener == _source)};
if (_listener distance _body > _range) exitWith {0};
[1,2] select (_body == _listener)
