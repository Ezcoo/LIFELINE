// Recheck at completion: a nearly empty bag can finish while the medic works.
params ["_r","_op"];
private _mounted = count ((_r select 13) get "line") > 0;
if (_mounted && {_op in LL_bagOps}) exitWith {"Line occupied. Finish or discard the current bag."};
if (!_mounted && {_op in LL_lineOps}) exitWith {"No bag on this line."};
""
