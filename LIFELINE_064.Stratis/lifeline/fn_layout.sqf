// Sample range. Replace this function for other terrains.
{
    _x params ["_key","_pos","_type","_text","_color"];
    private _m = createMarker [_key,_pos];
    _m setMarkerType _type;
    _m setMarkerColor _color;
    _m setMarkerText _text;
} forEach [
    ["ll_pickup",LL_pickup,"mil_pickup","01   CASUALTY PICKUP","ColorOrange"],
    ["ll_hospital",LL_hospital,"mil_flag","02   FIELD HOSPITAL","ColorGreen"],
    ["respawn_west",LL_base,"respawn_inf","Reinforcements","ColorWEST"]
];
private _area = createMarker ["ll_admission",LL_hospital];
_area setMarkerShape "ELLIPSE";
_area setMarkerSize [LL_radius,LL_radius];
_area setMarkerColor "ColorGreen";
_area setMarkerAlpha 0.25;
private _place = {
    params ["_class","_pos","_az"];
    private _o = createVehicle [_class,_pos,[],0,"CAN_COLLIDE"];
    _o setDir _az;
    _o setPosATL _pos;
    _o
};
["Land_Medevac_house_V1_F",[1702,5700,0],285] call _place;
["Land_Medevac_HQ_V1_F",[1725,5707,0],105] call _place;
["Land_HelipadSquare_F",[1713,5700,0],15] call _place;
["Land_HelipadCircle_F",[1625,5336,0],15] call _place;
private _hawk = ["B_Heli_Transport_01_F",[1625,5336,0],15] call _place;
private _truck = ["B_Truck_01_transport_F",[1613,5308,0],15] call _place;
private _hunter = ["B_MRAP_01_F",[1695,5690,0],195] call _place;
LL_fleet = [_truck,_hawk,_hunter];
{
    _x setVariable ["LL_callsign",["Mule 1 / HEMTT","Angel 2 / Ghost Hawk","Scout 3 / Hunter"] select _forEachIndex,true];
} forEach LL_fleet;
{
    private _box = ["Box_NATO_Support_F",_x,15] call _place;
    clearWeaponCargoGlobal _box;
    clearMagazineCargoGlobal _box;
    clearItemCargoGlobal _box;
    clearBackpackCargoGlobal _box;
    _box addItemCargoGlobal ["FirstAidKit",80];
    _box setVariable ["LL_depot",true,true];
} forEach [[1599,5305,0],[1705,5696,0]];
{
    ["RoadCone_F",_x,0] call _place;
} forEach [[1603,5305,0],[1609,5305,0],[1705,5689,0],[1715,5686,0]];
