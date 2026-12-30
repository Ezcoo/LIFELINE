// Count waiting patients only. Loaded patients already occupy physical seats.
params ["_asset","_rows","_except"];
private _waiting = {
    (_x select 1) != _except && {vehicle (_x select 0) == (_x select 0)} &&
    {((_x select 12) param [1,objNull]) == _asset}
} count _rows;
0 max ((_asset emptyPositions "Cargo") - _waiting)
