// Only delete objects owned by this incident. Responders and transports persist.
params [["_site",[]],["_az",0],["_prop",""]];
{if (!isNull _x) then {deleteVehicle _x}} forEach (missionNamespace getVariable ["LL_scene",[]]);
LL_scene = [];
if (markerShape "ll_lz" != "") then {deleteMarker "ll_lz"};
"ll_pickup" setMarkerAlpha 0;
if (_site isEqualTo []) exitWith {};
private _place = {
    params ["_class","_pos","_dir"];
    private _o = createVehicle [_class,_pos,[],0,"CAN_COLLIDE"];
    _o setDir _dir;
    _o setPosATL _pos;
    _o setVectorUp surfaceNormal _pos;
    _o allowDamage false;
    LL_scene pushBack _o;
};
private _wreck = _site getPos [7,_az];
if (!surfaceIsWater _wreck && {nearestTerrainObjects [_wreck,["HOUSE","BUILDING","WALL","TREE","ROCK"],3,false,true] isEqualTo []}) then {
    [_prop,_wreck,_az+15] call _place;
};
["Land_FirstAidKit_01_open_F",_site getPos [1.7,_az+90],_az] call _place;
// The caller stands beyond the patient, never inside the landing zone.
LL_witness = objNull;
private _spot = _site getPos [3.8,_az+55];
if (!surfaceIsWater _spot && {nearestTerrainObjects [_spot,["HOUSE","WALL","TREE","ROCK"],1,false,true] isEqualTo []}) then {
    LL_witness = LL_witnessGroup createUnit [selectRandom ["C_man_1","C_man_polo_2_F","C_man_polo_4_F"],_spot,[],0,"CAN_COLLIDE"];
    if (!isNull LL_witness) then {
        LL_witness disableAI "PATH";
        LL_witness disableAI "RADIOPROTOCOL";
        LL_witness disableAI "AUTOCOMBAT";
        LL_witness setBehaviour "CARELESS";
        LL_witness setDir (LL_witness getDir _site);
        LL_witness allowDamage false;
        LL_scene pushBack LL_witness;
    };
};
if (LL_airCall) then {
    LL_landing = createVehicle ["Land_HelipadEmpty_F",LL_incident select 3,[],0,"CAN_COLLIDE"];
    LL_landing setPosATL (LL_incident select 3);
    LL_scene pushBack LL_landing;
    private _lz = createMarker ["ll_lz",LL_incident select 3];
    _lz setMarkerType "mil_pickup";
    _lz setMarkerText "LZ / GREEN SMOKE";
    _lz setMarkerColor "ColorBlue";
    {["Land_Camping_Light_F",(LL_incident select 3) getPos [12,_x],0] call _place} forEach [45,135,225,315];
} else {
    {["RoadCone_F",_site getPos [3,_az+_x],0] call _place} forEach [135,225,45,315];
    ["Land_PortableLight_single_F",_site getPos [4,_az],_az+180] call _place;
};
"ll_pickup" setMarkerPos _site;
"ll_pickup" setMarkerText format ["#%1 / %2",LL_serial,LL_incident select 1];
"ll_pickup" setMarkerAlpha 1;
