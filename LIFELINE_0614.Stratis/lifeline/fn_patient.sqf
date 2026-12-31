// Server-owned patient. No inventory clone, no autonomous movement or combat.
params ["_pos",["_source",objNull],["_transport",objNull],["_seat",-1]];
private _u = LL_group createUnit ["B_Soldier_F",_pos,[],0,"CAN_COLLIDE"];
if (isNull _u) exitWith {objNull};
// A leader can be chosen even for an unconscious group. Silence each new
// stand-in before issuing orders, including replacement bodies created for cargo.
_u disableAI "RADIOPROTOCOL";
if ((productVersion select 2) >= 222) then {_u disableAI "COMMAND"};
_u disableConversation true;
_u setPosATL _pos;
removeAllWeapons _u;
removeAllItems _u;
removeBackpack _u;
removeVest _u;
removeAllAssignedItems _u;
if (!isNull _source) then {
    _u setDir getDir _source;
    _u setName (name _source);
    if (uniform _source != "") then {
        _u forceAddUniform (uniform _source);
        clearItemCargoGlobal (uniformContainer _u);
    };
};
{_u disableAI _x} forEach ["PATH","TARGET","AUTOTARGET","AUTOCOMBAT","COVER","SUPPRESSION"];
_u setUnitPos "DOWN";
if (!isNull _transport) then {
    if (_seat >= 0) then {
        _u assignAsCargoIndex [_transport,_seat];
        // With reassignment disabled Arma refuses even free positions after
        // a firing seat. The caller verifies the exact result before handoff.
        _u moveInCargo [_transport,_seat,true];
    };
};
_u setUnconscious true;
_u
