// Bounded work per server tick. Retry on the next tick if every candidate fails.
params ["_air"];
private _origin = [LL_hospital,LL_pad] select _air;
private _found = [];
for "_try" from 1 to 40 do {
    private _az = random 360;
    private _p = _origin getPos [if (_air) then {3500+random 7500} else {450+random 2350},_az];
    _p set [2,0];
    if (surfaceIsWater _p || {_p select 0 < 100} || {_p select 1 < 100} || {LL_usedSites findIf {_p distance2D _x < 400} >= 0}) then {continue};
    if (_air) then {
        // Keep the entire rotor disc clear, including the uphill side.
        if (surfaceNormal _p select 2 < 0.997 || {nearestTerrainObjects [_p,["House","Building","Wall","Fence","Tree","Small Tree","Rock","Rocks","Power Lines","PowerSolar","PowerWind","Transmitter","Hide","BusStop","Main Road","Road","Track","Railway"],21,false,true] isNotEqualTo []}) then {continue};
        private _height = getTerrainHeightASL _p;
        if ([0,45,90,135,180,225,270,315] findIf {
            private _q = _p getPos [13,_x];
            surfaceIsWater _q || {abs ((getTerrainHeightASL _q)-_height) > 1.15} || {surfaceNormal _q select 2 < 0.993}
        } >= 0) then {continue};
        private _site = _p getPos [17,_az];
        if (surfaceIsWater _site || {surfaceNormal _site select 2 < 0.98}) then {continue};
        _found = [_site,_p,_az];
    } else {
        private _roads = _p nearRoads 240;
        if (_roads isEqualTo []) then {continue};
        private _road = selectRandom _roads;
        private _next = roadsConnectedTo _road;
        if (count _next != 2) then {continue};
        private _site = getPosATL _road;
        _site set [2,0];
        if (_site distance2D _origin < 350 || {surfaceIsWater _site} || {!isOnRoad _site} || {surfaceNormal _site select 2 < 0.99}) then {continue};
        if (LL_usedSites findIf {_site distance2D _x < 250} >= 0) then {continue};
        if (nearestObjects [_site,["LandVehicle","Air","Man"],12] isNotEqualTo []) then {continue};
        _az = _road getDir (_next select 0);
        _found = [_site,[],_az];
    };
    if (_found isNotEqualTo []) exitWith {};
};
_found
