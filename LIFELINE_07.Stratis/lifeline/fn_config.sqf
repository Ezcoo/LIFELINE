// Shared defaults. Distances are metres, times are seconds.
LL_drill = true;
LL_pickup = [1606,5305,0];
LL_spawn = [1601,5300,0];
LL_hospital = [1713,5700,0];
LL_base = [1702,5707,0];
LL_radius = 25;
LL_bedCount = 2;
LL_recoveryTime = 90;
LL_initialTickets = 12;
// Gameplay balance. Times in seconds. Larger time settings slow deterioration.
LL_vtBuildTime = 60;         // Earliest VT from zero strain under maximum stress.
LL_collapseTime = 100;      // Earliest arrest from 90 reserve under maximum stress.
LL_arrestTime = 180;        // Full arrest reserve under maximum stress, without CPR.
LL_cprDrain = 0.20;         // Fraction of normal arrest drain during CPR support.
LL_arrestReserve = 28;
LL_recoveryReserve = 52;
LL_damageThreshold = 0.72;
LL_loadRange = 12;
LL_gearRange = 100; // Local visual props only. Zero disables them.
LL_gear = createHashMap;
LL_maxCases = 16;
LL_returnDelay = 5;
// Set false to enforce per-medic stock and consume First Aid Kits for dressings.
LL_unlimitedSupplies = true;
// Airway, defibrillator, tourniquet, seal, oxygen, fluids, blood, blanket, five compounds, plasma.
LL_supplies = [3,3,3,3,4,3,2,3,3,3,3,3,3,2];
// Real medication names with fictional game parameters. Operation, label, role, uptake, clearance, panel hint.
LL_drugs = [
    ["pain","Morphine","Analgesic",0.125,0.014,"Less pain. Can slow breathing."],
    ["calm","Midazolam","Sedative",0.18,0.023,"Sedation. Adds to morphine effects."],
    ["pressor","Norepinephrine","Vasopressor",0.21,0.030,"Raises pressure. May strain rhythm."],
    ["stim","Doxapram","Respiratory stimulant",0.26,0.037,"Boosts breathing and heart rate."],
    ["damp","Amiodarone","Antiarrhythmic",0.10,0.016,"Dampens strain and pressure."]
];
LL_drugOps = LL_drugs apply {_x select 0};
LL_bags = [["fluid","Crystalloid",16],["blood","Blood",20],["plasma","Plasma",14]];
LL_bagOps = LL_bags apply {_x select 0};
LL_rates = [0,0.35,0.7,1.35];
LL_lineOps = ["pauseIV","slowIV","normalIV","fastIV","discardIV"];
LL_rxOps = LL_drugOps + LL_bagOps + LL_lineOps;
LL_tags = ["UNSORTED","IMMEDIATE","DELAYED","MINIMAL","EXPECTANT"];
LL_injuries = ["Limb bleeding","Internal loss","Obstructed airway","Chest injury","Head injury","Exposure"];
LL_chargeTime = 6;
LL_readyTime = 20;
LL_limbs = ["Right arm","Left arm","Right leg","Left leg"];
LL_cuffPeriod = 30;
LL_cuffDuration = 11.784; // Full 44.1 kHz recording
// Master multipliers for LIFELINE effects only. Set both to 1 for the v0.6.7 mix.
LL_sfxGain = 1.5;
LL_sfxDistance = 3;
LL_velcroRange = 6 * LL_sfxDistance;
LL_cuffVolume = 0.20 * LL_sfxGain;
LL_velcroVolume = 0.39 * LL_sfxGain;
LL_medicAnimations = true;
LL_monitorRange = 12 * LL_sfxDistance; // Routine pulse
LL_warningRange = 2 * LL_monitorRange; // Warnings, critical alerts and no-pulse alarm
LL_cuffRange = 6 * LL_sfxDistance;
LL_beatClocks = createHashMap;
LL_audioMode = 1; // 0 chart pulse, 1 all pulses, 2 mute monitor and cuff
LL_warningVolume = 0.56 * LL_sfxGain;
LL_criticalVolume = 0.68 * LL_sfxGain;
LL_toneVolume = 0.32 * LL_sfxGain;
LL_alarmVolume = 0.26 * LL_sfxGain;
LL_catalog = [] call LL_fnc_options;
LL_careOps = LL_catalog apply {_x select 0};
LL_readySounds = createHashMap;
LL_carryOffset = [0.39,-0.06,-1.25];
LL_carryYaw = 195;
LL_deviceVolume = 0.65 * LL_sfxGain;
LL_deviceRange = 14 * LL_sfxDistance;
LL_pulseVolume = 0.42 * LL_sfxGain;
LL_charging = createHashMap;
