// Server-only layout. No military hospital or aircraft in Kavala.
{
    _x params ["_key","_pos","_type","_text","_color"];
    private _marker = createMarker [_key,_pos];
    _marker setMarkerType _type;
    _marker setMarkerText _text;
    _marker setMarkerColor _color;
} forEach [
    ["ll_pickup",LL_pickup,"mil_pickup","01   CASUALTY PICKUP","ColorOrange"],
    ["ll_hospital",LL_hospital,"mil_flag","02   "+toUpper LL_destination,"ColorGreen"],
    [["respawn_west","respawn_civilian"] select LL_scenario,LL_base,"respawn_inf","Reinforcements","ColorWEST"]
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
private _vehicle = [LL_ambulanceClass,LL_vehiclePos,LL_vehicleDir] call _place;
_vehicle setVariable ["LL_callsign",LL_unitName,true];
if (LL_live) then {
    "ll_pickup" setMarkerAlpha 0;
    _vehicle allowDamage false;
};
LL_fleet = [_vehicle];
if (LL_scenario == 0) then {
    ["Land_Medevac_house_V1_F",[14885,16608,0],315] call _place;
    ["Land_Medevac_HQ_V1_F",[14911,16614,0],135] call _place;
    ["Land_HelipadSquare_F",LL_hospital,45] call _place;
    private _pad = [[14383,16121,0],[14855,16575,0]] select LL_live;
    ["Land_HelipadCircle_F",_pad,45] call _place;
    private _hawk = ["B_Heli_Transport_01_F",_pad,45] call _place;
    private _hunter = ["B_MRAP_01_F",[14913,16591,0],225] call _place;
    _hawk setVariable ["LL_callsign","Angel 2 / Ghost Hawk",true];
    _hunter setVariable ["LL_callsign","Scout 3 / Hunter",true];
    LL_fleet append [_hawk,_hunter];
};
if (LL_road isNotEqualTo []) then {
    private _route = createMarker ["ll_kavala_route",LL_pickup];
    _route setMarkerShape "POLYLINE";
    _route setMarkerPolyline LL_road;
    _route setMarkerColor "ColorGreen";
};
{
    private _box = ["Box_NATO_Support_F",_x,0] call _place;
    clearWeaponCargoGlobal _box;
    clearMagazineCargoGlobal _box;
    clearItemCargoGlobal _box;
    clearBackpackCargoGlobal _box;
    _box addItemCargoGlobal ["FirstAidKit",80];
    _box setVariable ["LL_depot",true,true];
} forEach LL_depots;
{["RoadCone_F",_x,0] call _place} forEach LL_cones;
