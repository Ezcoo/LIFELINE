params ["_r","_text"];
private _m = _r select 13;
private _history = _m get "history";
_history pushBack format ["+%1s    %2",round (serverTime-(_m get "start")),_text];
if (count _history > 60) then {_history deleteAt 0};
(_r select 6) set [5,_history select [(count _history-10) max 0,10]];
