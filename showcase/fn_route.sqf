// Called on every machine before any patient action or dispatch UI.
if (LL_scenario == 1) then {
    LL_pickup = [3411,13040,0];
    LL_spawn = [3410,13046,0];
    LL_vehiclePos = [3408,13033,0];
    LL_vehicleDir = 181;
    // Enter the courtyard from the west, between the hospital wings.
    LL_radius = 12;
    LL_hospital = [3737,12996,0];
    LL_base = [3730,13002,0];
    LL_destination = "Kavala Hospital";
    LL_depots = [[3414,13044,0],[3734,13002,0]];
    LL_cones = [[3409,13040,0],[3413,13040,0],[3727,12992,0],[3727,13000,0]];
    LL_road = [3408,13033,3409,12990,3450,12989,3518,12983,3537,12979,3554,12971,3609,12940,3612,12971,3650,12945,3670,12932,3715,12960,3715,12996,3737,12996];
} else {
    LL_pickup = [14400,16100,0];
    LL_spawn = [14399,16094,0];
    LL_vehiclePos = [14406,16105,0];
    LL_vehicleDir = 45;
    LL_hospital = [14900,16600,0];
    LL_base = [14890,16605,0];
    LL_destination = "Altis Field Hospital";
    LL_depots = [[14394,16100,0],[14891,16600,0]];
    LL_cones = [[14397,16100,0],[14403,16100,0],[14888,16595,0],[14895,16588,0]];
    LL_road = [];
};
// Kavala's painted H is on the raised deck of the southwest wing.
// Use ASL for the level roof and convert once for the layout's ATL positions.
LL_pad = [[14855,16575,0],ASLToATL [3733,12976,38.52]] select LL_scenario;
LL_roofDoor = ASLToATL [3744,12975,37.95];
LL_padName = ["Air medical pad","Kavala Hospital roof"] select LL_scenario;
if (LL_live) then {
    LL_spawn = [[14900,16588,0],[3729,13006,0]] select LL_scenario;
    if (LL_duty == 2) then {LL_spawn = [LL_pad vectorAdd [0,-13,0],LL_roofDoor] select LL_scenario};
    LL_vehiclePos = [[14894,16593,0],[3732,12996,0]] select LL_scenario;
    LL_vehicleDir = [225,270] select LL_scenario;
    LL_depots deleteAt 0;
    LL_cones deleteRange [0,2];
    LL_road = [];
    LL_pickup = LL_hospital;
};
LL_unitName = ["Mule 1 / HEMTT","Medic 1 / Ambulance"] select LL_scenario;
