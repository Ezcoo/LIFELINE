// [operation, menu label, seconds, supply slot (-1 reusable, -2 FAK), medic only]
// Operations never depend on the hidden injuries.
[
    ["examine","Physical exam",3,-1,false],
    ["cuff","Cycle BP cuff",4,-1,true],
    ["monitor","Connect monitor",3,-1,true],
    ["bandage","Pressure dressing",4,-2,false],
    ["tourniquet","Limb tourniquet",4,2,true],
    ["loosen","Remove tourniquet",3,-1,true],
    ["airway","Airway adjunct",4,0,true],
    ["seal","Chest seal",4,3,true],
    ["oxygen","Oxygen support",3,4,true],
    ["vent","Assist ventilation",6,-1,true],
    ["fluid","Fluid infusion",6,5,true],
    ["blood","Blood transfusion",8,6,true],
    ["warm","Thermal blanket",3,7,false],
    ["pain","Analgesia",4,8,true],
    ["cpr","CPR",7,-1,false],
    ["arm","Charge defibrillator",LL_chargeTime,-1,true],
    ["resuscitate","Use charge",0.5,1,true],
    ["tag1","Tag immediate",1,-1,false],
    ["tag2","Tag delayed",1,-1,false],
    ["tag3","Tag minimal",1,-1,false],
    ["tag4","Tag expectant",1,-1,false]
]
