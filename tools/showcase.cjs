// Produce an independent Eden folder without editing the base mission.
// Fail on changed integration points instead of silently omitting course checks.
const fs = require("node:fs"), path = require("node:path");
module.exports = (root,name) => {
  const base = path.join(root,"LIFELINE_07.Stratis");
  const work = path.join(root,"work");
  fs.mkdirSync(work,{recursive:true});
  const out = path.join(fs.mkdtempSync(path.join(work,"course-")),name);
  fs.cpSync(base,out,{recursive:true});
  const sqf = path.join(out,"lifeline");
  for (const cue of ["step_new.ogg","step_done.ogg"]) fs.copyFileSync(path.join(root,"showcase",cue),path.join(out,"sfx",cue));
  const modules = ["choose","picker","scenario","route","paramedic","lessons","track","credit","liveTick","liveHUD","findSite","scene","receiver","atReceiver","pilot","pilotMenu","flight","driver","driverMenu","driveTick","emergency","duty","task","courseTick","startLesson","gate","courseBind","coach"];
  for (const id of modules) {
    const file = "fn_"+id+".sqf";
    fs.copyFileSync(path.join(root,"showcase",file),path.join(sqf,file));
  }
  function patch(id,pairs) {
    const file = id.includes(".") ? path.join(out,id) : path.join(sqf,"fn_"+id+".sqf");
    let source = fs.readFileSync(file,"utf8").replace(/\r/g,"");
    for(const [needle,change] of pairs) {
      const updated = source.replace(needle,change);
      if (updated === source) throw Error("Review showcase hook in "+id+" / "+needle);
      source=updated;
    }
    fs.writeFileSync(file,source);
  }
  const title="LIFELINE | First Response";
  patch("mission.sqm",[
    ["LIFELINE 0.7 - Stratis",title],
    [/A3_Map_Stratis/g,"A3_Map_Altis"],
    [/position\[\]=\{(\d+),5,5300\}/g,(_,x)=>"position[]={"+(+x+12794)+",18,16094}"],
    [/id=(\d+);/g,(_,id)=>`id=${id};\n                    init="this setVariable ['LL_slot',${id}];";`],
    [/A3_Characters_F_BLUFOR/g,"A3_Characters_F"],
    [/vehicle="B_(?!medic_F)[^"]+";/g,'vehicle="B_medic_F";'],
    ["Rifleman 1","Trauma medic"],["Rifleman 2","Transport medic"],
    ['"Driver"','"Driver / medic"'],['"Pilot"','"Pilot / medic"']
  ]);
  patch("description.ext",[
    ["LIFELINE v0.7",title],
    // The vanilla ambulance's Siren On/Off actions use this specific JIP function.
    ["class LL_fnc_request { allowedTargets=2; };","$&\n        class BIS_fnc_setCustomSoundController { allowedTargets=0; jip=1; };"],
    ["class CfgFunctions","class LL_ScenarioPicker : LL_Dispatch { idd=74041; };\nclass CfgFunctions"],
    ["Stratis Air Base | Field care and medical guide","Altis | Choose military medics or civilian paramedics in game"],
    [/overviewText=.*;/,'overviewText="Train or run dynamic road and helicopter rescues across Altis. Military uses the base game. Civilian requires Laws of War DLC.";'],
    ["class config { preInit=1; };","$&\n"+modules.map(id=>"            class "+id+" {};").join("\n")]
  ]);
  patch("config",[
    ["LL_recoveryTime = 90;","LL_recoveryTime = 15;"],
    [/LL_pickup = [^]*?(?=LL_radius =)/,"// fn_route supplies positions once the team has been selected.\n"]
  ]);
  patch("initServer.sqf",[["[] call LL_fnc_server;",'LL_scenario = -1;\npublicVariable "LL_scenario";\n']]);
  patch("initPlayerLocal.sqf",[["[] spawn LL_fnc_client;","[] spawn LL_fnc_picker;"]]);
  patch("request",[
    ['["_limb",0,[0]]','["_limb",0,[0]],["_ai",false,[false]],["_drive",false,[false]]'],
    [' || {isNil "LL_cases"}',''],
    ['[_actor,_op,_id,_vehicle,_limb] call LL_fnc_handle;',[
      'if (_op == "selectTeam") exitWith {[_actor,_id,_limb,_ai,_drive] call LL_fnc_choose};',
      'if (isNil "LL_cases" || {LL_scenario < 0}) exitWith {};',
      '$&'
    ].join("\n")]
  ]);
  patch("console",[['"03    FIELD HOSPITAL    /    %1     +     %2 OF %3 BEDS FREE"','("03    "+toUpper LL_destination+"    /    %1     +     %2 OF %3 BEDS FREE")']]);
  patch("dispatchMap",[
    ['_ctrl drawLine [_loc,LL_hospital,_green];','if (LL_scenario == 0) then {$&};'],
    ['0,"HOSPITAL",2','0,toUpper LL_destination,2']
  ]);
  for (const id of ["console","dispatchMap","canAdmitFrom","actions"]) {
    patch(id,[[/\bLL_hospital\b/g,"(call LL_fnc_receiver)"]]);
  }
  patch("canAdmitFrom",[["_vehicle distance2D (call LL_fnc_receiver) <= LL_radius","[_vehicle] call LL_fnc_atReceiver"]]);
  patch("actions",[["_target distance (call LL_fnc_receiver) <= LL_radius","[_target] call LL_fnc_atReceiver"]]);
  patch("console",[
    ["_u distance (call LL_fnc_receiver) <= LL_radius","[_u] call LL_fnc_atReceiver"],
    ["_u distance (call LL_fnc_receiver) > LL_radius","!([_u] call LL_fnc_atReceiver)"],
    ["toUpper LL_destination",'toUpper (if (LL_live && {LL_airCall}) then {LL_padName} else {LL_destination})'],
    ["_ground && {isNull _asset}",'$& && {!LL_live || {!LL_airCall} || {_v isKindOf "Helicopter"}}']
  ]);
  patch("dispatchMap",[
    ["if (LL_scenario == 0)", "if (LL_scenario == 0 || {LL_live && {LL_airCall}})"],
    ["toUpper LL_destination",'toUpper (if (LL_live && {LL_airCall}) then {LL_padName} else {LL_destination})']
  ]);
  // Use the Altis layout in place of the Stratis layout.
  fs.copyFileSync(path.join(root,"showcase","fn_altisLayout.sqf"),path.join(sqf,"fn_layout.sqf"));
  patch("patient",[['"B_Soldier_F"','(["B_Soldier_F","C_man_1"] select (LL_scenario > 0))']]);
  for(const file of ["publish","update","handle"]) patch(file,[[/\bwest\b/g,"LL_opsSide"]]);
  patch("server",[[/\bwest\b/g,"LL_opsSide"],["LL_cases = [];",'[] call LL_fnc_scenario;\n$&\nLL_course = [0,"ready",0,[],0];\nLL_responders = [];\npublicVariable "LL_course";'],["[] call LL_fnc_publish;",'if (LL_live) then {[true] call LL_fnc_liveTick};\n$&']]);
  patch("update",[
    ['_survives = [_row,', 'if (LL_live && {!LL_contact} && {_now < LL_graceUntil}) then {_dt = _dt * LL_transitRate};\n        $&'],
    ['if (_phase == "EVAC")','if (LL_live || {_phase == "EVAC"})'],["[] call LL_fnc_jobs;","$&\n[] call LL_fnc_courseTick;"]]);
  // Attached even with collision disabled, a local medical prop makes the AI
  // climb vertically on a hosted server. Let the usual cleanup stow the props.
  patch("equipment",[
    ['if (_items isNotEqualTo []) then {','if (_aboard && {_vehicle isKindOf "Helicopter"} && {!isNull (_vehicle getVariable ["LL_pilot",objNull])}) then {_items = []};\n        $&']
  ]);
  patch("bind",[
    ['if (LL_drill) then {','[_unit] call LL_fnc_paramedic;\n$&'],
    [/    _unit addAction \["<t color='#63E6BE'>LIFELINE  \/  Spawn practice casualty[^]*?\n};/,'    [_unit] call LL_fnc_courseBind;\n};'],
    [/_unit addAction \["LIFELINE  \/  Case board"[^]*/,'// Protected training participants. Only the scripted patient enters the course.\n']
  ]);
  patch("client",[
    ["Hold Request MEDEVAC beside a casualty or let Prepare MEDEVAC file it automatically.","In training hold Request MEDEVAC before handoff. Live Dispatch files the request automatically."],
    ["A teammate must drive or fly it.","Drive it yourself or assign a teammate to drive."],
    ['!isNil "LL_board"','!isNil "LL_board" && {!isNil "LL_course"} && {!isNil "LL_scenario"} && {!isNil "LL_unitName"} && {LL_scenario == 0 || {!isNil "LL_paramedics"}}'],
    [/        if \(!dialog && \{_lines[^]*?(?=    };\n    \[LL_board select 0,player\])/,'        [] call LL_fnc_coach;\n'],
    [/player createDiaryRecord \["Diary",\["LIFELINE \| Field guide"[^]*?\]\];/,'// The course diary is created on bind.']
  ]);
  patch("medical",[["private _close =",[
    'LL_coachScale = _scale;',
    'private _strip = ["RscText",8820,0,-0.038,1.3,0.038,"",_mint,_panel] call _make;',
    '_strip ctrlSetShadow 0;',
    'private _close ='
  ].join("\n")]]);
  patch("handle",[
    ['{((getPosATL _veh) select 2) > 2}', '{((getPosATL _veh) select 2) > 2 && {!(isTouchingGround _veh && {[_veh] call LL_fnc_atReceiver})}}'],
    ['_u setPosATL (_actor getPos [1.6,getDir _actor + 90]);','private _exit = _actor getPos [1.6,getDir _actor + 90];\n            if (LL_live && {LL_airCall} && {LL_scenario == 1} && {[_veh] call LL_fnc_atReceiver}) then {_exit = ASLToATL [_exit select 0,_exit select 1,38.55]};\n            _u setPosATL _exit;'],
    ["_u distance LL_hospital > LL_radius","!([_u] call LL_fnc_atReceiver)"],
    ["private _self =",[
      'if (_op in ["driverOn","driverOff","driveOut","driveHome","driveStop"]) exitWith {[_actor,_op,_id,_veh] call LL_fnc_driver};',
      'if (_op in ["pilotOn","pilotOff","flyOut","flyHome"]) exitWith {if (LL_live && {LL_duty >= 2}) then {[_actor,_op,_id] call LL_fnc_pilot}};',
      'if (LL_live && {_op in ["lesson","retry","returnLesson","shuttle"]}) exitWith {};',
      'if (LL_live && {_op in ["standDown","nextCall","recover"]}) exitWith {[_actor,_op,_id] call LL_fnc_duty};',
      'if (LL_live && {_op == "shift"}) exitWith {if (LL_shift select 1 == "end" && {_id == LL_shift select 2} && {_actor getUnitTrait "Medic"}) then {[true] call LL_fnc_liveTick}};',
      'if (_op in ["lesson","retry"]) exitWith {[_actor,_op,_id] call LL_fnc_startLesson};',
      'if (_op == "returnLesson") exitWith {',
      '    if (vehicle _actor == _actor && {LL_course select 1 != "active" || {"admit" in (LL_course select 3)}}) then {["shuttle",_actor] remoteExecCall ["LL_fnc_effect",owner _actor]};',
      '};',
      'private _why = [_op,_id,_veh] call LL_fnc_gate;',
      'if (_why != "") exitWith {_why call _tell};',
      'private _self ='
    ].join("\n")],
    ['private _model = _case select 13;',[
      '$&',
      '    if (_op == "listen" && {_limb > 0}) then {[_id,["left","right"] select (_limb mod 2),_actor] call LL_fnc_track};',
      '    if (_op == "trends" && {count (_model get "events") > 0} && {_case select 6 select 4}) then {[_id,"trend",_actor] call LL_fnc_track};'
    ].join("\n")],
    ['_r set [0,_seated];','$&\n        [_id,"load",_actor] call LL_fnc_track;'],
    ['_r set [2,"EVAC"];','$&\n        [_id,"convert",_actor] call LL_fnc_track;'],
    ['LL_beds pushBack [_id,_label,serverTime + LL_recoveryTime];','$&\n        [_id,"arrival"] call LL_fnc_track;\n        [_id,"admit",_actor] call LL_fnc_track;']
  ]);
  patch("dispatch",[
    ['_row set [12,[name _actor,objNull,objNull]];','$&\n    [_id,"request",_actor] call LL_fnc_track;'],
    ['_row set [12,[_caller,_asset,_actor]];','$&\n[_id,"assign",_actor] call LL_fnc_track;']
  ]);
  patch("care",[['_title + " completed"','[_r,_actor,_op,_limb,_wasArrest] call LL_fnc_credit;\n$&']]);
  console.log("Eden source:",out);
  return out;
};
