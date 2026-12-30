// Shared defaults. Distances are metres, times are seconds.
LL_drill = true;
LL_pickup = [1606,5305,0];
LL_spawn = [1601,5300,0];
LL_hospital = [1713,5700,0];
LL_base = [1702,5707,0];
LL_radius = 25;
LL_initialTickets = 12;
LL_bleedTime = 150;
LL_stableTime = 600;
LL_damageThreshold = 0.72;
LL_loadRange = 12;
LL_maxCases = 16;
LL_returnDelay = 5;
// Game rules. Each new medic life starts with airway and resuscitation charges.
LL_supplies = [3,2];
LL_airTime = 120;
LL_multiTime = 90;
LL_arrestTime = 60;
LL_cprBonus = 45;
LL_partialBonus = 30;
LL_careOps = ["examine","bandage","airway","cpr","resuscitate","charge"];
LL_carryOffset = [0.39,-0.06,-1.25];
LL_carryYaw = 195;
LL_deviceVolume = 0.65;
LL_deviceRange = 14;
LL_pulseVolume = 0.42;
LL_charging = createHashMap;
