// Objective IDs are also used by the server gates and event recorder.
params ["_level"];
private _exam = ["exam","Examine the patient","Hold Patient chart near the casualty. Select Physical exam and START. A second medic can connect the monitor at the same time."];
private _monitor = ["monitor","Connect live monitoring","Open MONITOR and press CONNECT. Compare HR, oxygen, pressure and breathing. A physical exam is a snapshot."];
private _bleed = ["bleed","Control the bleeding","In BODY, select the bleeding limb. Use DRESSING or TOURNIQUET. A dressing slows loss. A tourniquet stops it but adds strain over time."];
private _tag = ["tag","Set triage priority","In CHART, scroll down the procedure list, select a Tag and press START. Your choice appears on the dispatch board."];
private _trend = ["trend","Review the response","Open TRENDS after treatment. Read left to right. Gold lines mark procedures. Gaps between cuff measurements are normal."];
private _cases = [
    ["First pickup","01   /   INTRODUCTORY","A ground crew member is bleeding. Learn the chart, dispatch and the full trip to hospital. The next two calls get harder.",[
        _exam,_monitor,_bleed,
        ["check","Recheck the wound","Repeat Physical exam after bleeding control. Check BODY for a change. The last exam stays on screen until you repeat it."],
        _tag
    ],["cabin","Measure BP aboard","Travel 50 m toward the green H. Solo drivers must stop and stay seated. Scroll to Treat aboard, then MONITOR and CYCLE BP. If AUTO is cycling, wait and then start a manual reading."]],
    ["Uneven breathing","02   /   INTERMEDIATE","A fall has affected breathing and circulation. Compare both sides and manage an infusion. Two medics can work on this patient together.",[
        _exam,_monitor,
        ["right","Listen on the right","In SCOPE, select Right upper or Right lower. Listen for air movement. Only the examiner hears the stethoscope."],
        ["left","Compare the left side","Select Left upper or Left lower in SCOPE. Compare with the other side. Look at chest rise in CHART."],
        ["seal","Treat the chest injury","In CHART select Chest seal and START. Watch the response. Another medic can support breathing at the same time."],
        ["air","Support breathing","Use Oxygen support or Assist ventilation in CHART. Effects wear off. Reassess throughout the trip. Airway adjunct is available for obstruction in other cases."],
        ["flow","Start a flowing IV","Open MEDS. Choose a fluid bag and let some flow. Watch remaining volume. Try SLOW or PAUSE and resume. Only one person can adjust the line at a time."],
        ["pain","Observe medication uptake","For this game scenario only, give Morphine once in MEDS. Watch the pending and active bars, pain and breathing. Other drugs can compound those effects."],
        _trend
    ],["cabin","Continue support aboard","Leave pickup by 50 m. Park if driving and remain seated. Scroll to Treat aboard. Give Oxygen support or Assist ventilation. A passenger can do this on the move."]],
    ["No pulse","03   /   ADVANCED","A critical casualty arrives in VF. Time matters. Split CPR and the defibrillator between medics or perform them in sequence alone.",[
        _monitor,
        ["cpr","Start compressions","In DEFIB use CPR. Check rhythm and pulse separately. A teammate can charge during compressions. Solo players can charge immediately after CPR."],
        ["pulse","Restore circulation","For VF use DEFIB, CHARGE then USE CHARGE within 20 s. The same operator does both. For PEA or ASYS use CPR and breathing support. Confirm a pulse."],
        _exam,_bleed,
        ["warm","Limit heat loss","In CHART apply Thermal blanket. Recheck temperature, rhythm and breathing. Circulation can deteriorate again after arrest."],
        _tag,_trend
    ],["cabin","Reassess during transfer","Travel 50 m from pickup. Scroll to Treat aboard. Run a fresh Physical exam and compare it to MONITOR. A solo driver can park without getting out."]]
];
(_cases select _level) params ["_name","_rank","_brief","_steps","_ride"];
private _route = [
    ["request","Request a pickup","Close the chart. Hold Request MEDEVAC beside the patient. A second player can now handle dispatch."],
    ["assign","Assign your transport",format ["Open MEDEVAC dispatch. Select this case and %1, then ASSIGN.",LL_unitName]],
    ["convert","Prepare MEDEVAC","Hold Prepare MEDEVAC beside the patient. This costs one ticket. In a live mission the wounded player returns to base and an AI keeps the case."],
    ["load","Load the patient","Park within 12 m and select Load patient directly. Drag or carry only if needed. Ambulances use stretcher positions."],
    _ride,
    ["arrival","Deliver to "+LL_destination,["Drive northeast along the runway to the green field hospital circle. Park for handover.","Follow the green route on the map. Enter Kavala Hospital from the west. Park in the green courtyard circle."] select LL_scenario],
    ["admit","Hand over at hospital","With a pulse, scroll to Admit from vehicle while aboard or beside it. On foot beside an unloaded patient, hold Admit to hospital. Keep treating if beds are full."],
    ["saved","Wait for recovery","Check the beds in MEDEVAC dispatch or open Case debrief. The training bed takes 15 seconds. The ticket returns only when recovery finishes."]
];
[_name,_rank,_brief,_steps+_route]
