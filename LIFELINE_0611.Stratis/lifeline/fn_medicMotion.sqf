// Run on the responder's owner only. Never change the patient or vehicle pose.
params [["_unit",objNull]];
if (isNull _unit || {!local _unit}) exitWith {};
private _last = [];
private _hands = ["examine","monitor","cuff","bandage","tourniquet","loosen","airway","seal","vent","oxygen","warm","cpr"] + LL_drugOps + LL_bagOps;
while {alive _unit && {local _unit}} do {
    private _job = _unit getVariable ["LL_job",[]];
    if (_job isNotEqualTo _last) then {
        _last = +_job;
        if (count _job >= 6 && {(_job select 4) in _hands} && {local _unit} && {alive _unit} &&
            {lifeState _unit != "INCAPACITATED"} && {vehicle _unit == _unit} &&
            {isTouchingGround _unit} && {abs speed _unit < 1} && {!underwater _unit} &&
            {stance _unit in ["STAND","CROUCH","PRONE"]} && {serverTime < (_job select 2)}) then {
            private _rest = toLower animationState _unit;
            private _weapon = currentWeapon _unit;
            private _kind = switch (true) do {
                case (_weapon == ""): {"Wnon"};
                case (_weapon == handgunWeapon _unit): {"Wpst"};
                case (_weapon == secondaryWeapon _unit): {"Wnon"};
                default {"Wrfl"};
            };
            private _pose = if (stance _unit == "PRONE") then {"Ppne"} else {"Pknl"};
            private _move = format ["Ainv%1MstpSlay%2Dnon_medicOther",_pose,_kind];
            if (_pose == "Pknl" && {(_job select 4) in ["cpr","vent"]}) then {
                _move = "AinvPknlMstpSnonWnonDnon_medic_1";
            };
            if ((_rest select [0,4]) in ["amov","aidl"] && {_rest find "mstp" >= 0} && {isClass (configFile >> "CfgMovesMaleSdr" >> "States" >> _move)}) then {
                _unit switchMove [_move,0,1,false];
                // Let the game take over if another action or a stance change intervenes.
                waitUntil {
                    uiSleep 0.06;
                    !alive _unit || {!local _unit} || {vehicle _unit != _unit} ||
                    {lifeState _unit == "INCAPACITATED"} || {serverTime >= (_job select 2)} ||
                    {(_unit getVariable ["LL_job",[]]) isNotEqualTo _job} ||
                    {toLower animationState _unit != toLower _move}
                };
                if (alive _unit && {local _unit} && {vehicle _unit == _unit} &&
                    {lifeState _unit != "INCAPACITATED"} && {toLower animationState _unit == toLower _move} &&
                    {currentWeapon _unit == _weapon}) then {
                    _unit switchMove [_rest,0,1,false];
                };
            };
        };
    };
    uiSleep 0.08;
};
