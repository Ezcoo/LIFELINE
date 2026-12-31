// Ground positions are relative to the actual casualty, including ragdolls.
// Reposition only when the pose changes, never on every monitor sample.
params ["_record"];
_record params ["_signature","_objects","_last"];
_signature params ["_body","_anchor","_mode","_items"];
if (_mode == 1) exitWith {
    if (_last isEqualTo []) then {
        {
            private _device = (_items select _forEachIndex) == "Land_Defibrillator_F";
            _x attachTo [_anchor,[[ -0.32,-0.08,-0.08],[0.31,-0.08,-0.09]] select _device,"Pelvis"];
            // Hang the two cases upright on opposite sides of the rescuer.
            if (_device) then {_x setVectorDirAndUp [[0,0,1],[1,0,0]]} else {_x setDir 90};
        } forEach _objects;
        _record set [2,[true]];
    };
};
private _pelvis = _body selectionPosition "pelvis";
if (_mode == 2) exitWith {
    // Use this seat's local coordinates, not the vehicle origin. Track seat
    // animation settling without repeatedly detaching gear in a moving vehicle.
    private _knees = ((_body selectionPosition "leftleg") vectorAdd (_body selectionPosition "rightleg")) vectorMultiply 0.5;
    private _lap = (_pelvis vectorAdd _knees) vectorMultiply 0.5;
    private _offset = _anchor worldToModel (_body modelToWorld _lap);
    if (_last isEqualTo [] || {_offset distance _last > 0.09}) then {
        private _forward = _knees vectorDiff _pelvis;
        private _yaw = (getDir _body - getDir _anchor) + ((_forward select 0) atan2 (_forward select 1));
        {
            private _device = (_items select _forEachIndex) == "Land_Defibrillator_F";
            _x attachTo [_anchor,_offset vectorAdd [0,0,[0.27,0.17] select _device]];
            _x setDir _yaw;
        } forEach _objects;
        _record set [2,_offset];
    };
};
private _base = _body modelToWorldWorld _pelvis;
private _head = _body modelToWorldWorld (_body selectionPosition "head");
if (_last isNotEqualTo [] && {_base distance (_last select 0) < 0.12} && {_head distance (_last select 1) < 0.12}) exitWith {};
_record set [2,[_base,_head]];
private _along = _head vectorDiff _base;
_along set [2,0];
_along = if (vectorMagnitude _along < 0.15) then {vectorDir _body} else {vectorNormalized _along};
private _side = _along vectorCrossProduct [0,0,1];
{
    private _prop = _x;
    private _slot = switch (_items select _forEachIndex) do {
        case "Land_Defibrillator_F": {[0.61,0.44,90]};
        case "Land_FirstAidKit_01_open_F": {[-0.68,0.1,90]};
        case "Land_Bandage_F": {[-0.56,-0.36,20]};
        case "Land_BloodBag_F": {[0.52,0.01,-20]};
        case "Land_HeatPack_F": {[0.54,-0.30,15]};
        default {[-0.67,0.53,5]};
    };
    _slot params ["_across","_up","_yaw"];
    private _p = (_base vectorAdd (_side vectorMultiply _across)) vectorAdd (_along vectorMultiply _up);
    private _hits = lineIntersectsSurfaces [_p vectorAdd [0,0,0.5],_p vectorDiff [0,0,2.5],_body,_prop,true,8,"GEOM","NONE"];
    private _i = _hits findIf {(_x select 1 select 2) > 0.55 && {!((_x select 2) isKindOf "AllVehicles")} && {!((_x select 2) in _objects)}};
    private _normal = [0,0,1];
    if (_i >= 0) then {
        _p = _hits select _i select 0;
        _normal = _hits select _i select 1;
    } else {
        _p set [2,getTerrainHeightASL _p];
        _normal = surfaceNormal _p;
    };
    private _dir = (_along vectorMultiply cos _yaw) vectorAdd (_side vectorMultiply sin _yaw);
    private _tangent = _normal vectorCrossProduct (_dir vectorCrossProduct _normal);
    _prop setVectorDirAndUp [vectorNormalized _tangent,_normal];
    private _height = 0.004 - (boundingBoxReal _prop select 0 select 2);
    _prop setPosASL (_p vectorAdd (_normal vectorMultiply _height));
} forEach _objects;
