// Never publish the model, true stability or arrest flags. Only share sampled findings.
LL_board = [LL_cases apply {
    private _s = +(_x select [0,13]);
    _s set [3,0];
    _s set [4,false];
    _s set [8,false];
    _s set [9,false];
    _s
},LL_saved,LL_lost,[west] call BIS_fnc_respawnTickets,+LL_beds,+LL_fleet,+LL_reports];
publicVariable "LL_board";
