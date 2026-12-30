# LIFELINE 0.4 | Stratis

Host **LIFELINE 0.4 - Stratis** and pick a medic for solo testing. The chart uses fictional game physiology, compressed time and invented response curves. It is for Arma gameplay only.

## First call

1. At the cones, scroll to **Spawn practice casualty**. The server rolls a primary injury, severity and a possible second injury. **Practice cardiac arrest** gives a repeatable scenario instead.
2. Aim at the patient and hold **Patient chart**. Select **Physical exam** and click **Start**. Stay within four metres until it finishes. You can interrupt an action, or close the chart and let it finish while you stay in reach.
3. **Connect monitor** to update numerical readings and rhythm about every two seconds. A plus or minus indicates a change since the preceding sample. The physical findings have their own age. Examine again to refresh them. Watch how the readings change over time.
4. Scroll through the intervention list. An available action means your role and equipment permit it. The game records what you did without grading the choice. Other responders can work at the same time. Coordinate to avoid spending supplies twice.
5. Scroll to the bottom of the list to tag the patient. **Immediate**, **Delayed**, **Minimal** and **Expectant** are team judgments. Tags do not change survival. The dispatch board displays the last tag until somebody changes it.
6. Close the chart. **Request MEDEVAC** opens the dispatch case. **Ctrl + Shift + D** opens dispatch. Assign Mule 1 and use **Prepare MEDEVAC** to hand off the patient for one ticket. Preparing also files an outstanding request automatically. An examined player who meets the game's recovery conditions may be returned to duty instead.
7. Load into the parked truck. Passengers can use the chart in transit. Drivers must park on the ground. Load, unload, moving out of reach or picking up a patient interrupts unfinished procedures. The patient retains the same readings, model and history.
8. Drive to the green hospital circle, get out and unload with room on your right. A medic can admit a patient with circulation to a free bed. A patient in arrest cannot be admitted. Two beds are available. Each recovery takes 90 seconds and returns one ticket. Keep reassessing waiting patients.
9. Scroll to **Case debrief** to compare the hidden injuries, simulated readings and team actions. The last five closed field cases are kept. Admission closes the field case, even while the hospital bed is occupied. Select **Return to pickup** at the hospital for another run.

## Equipment

The chart shows the selected procedure's duration and supply count. Dressing uses an inventory First Aid Kit. The other consumables use personal mission stock. Scroll to refill beside a supply crate and take replacement First Aid Kits separately. The monitor stays attached for the case. Defibrillator charge lasts 20 seconds and belongs to the charging medic. An unused charge expires without consuming a battery. The existing two-tone sound follows the charge.

## What to compare in a playtest

- Examine once and leave the monitor disconnected. Compare the age of the readings after connecting it. Check whether a repeated exam changes the physical findings.
- Have a second medic start a different procedure. Walk away during yours. Check both the team log and supply count.
- File a request, change the tag and verify the dispatcher sees the change. Check the same case after handoff and vehicle loading.
- After evacuation, compare your initial assessment with the debrief. The simulation history samples approximately every ten seconds and at closure. Long cases keep their first sample and recent history.

## Mission authors

Build with `node tools/pack.cjs 04`. Install `LIFELINE_04.Stratis.pbo` in Arma 3's `MPMissions`. Keep the test harness outside the release. Gameplay settings live in `lifeline/fn_config.sqf`. Set `LL_drill = false` to remove practice actions, the shuttle and case debrief. The case generation and simulation are in `fn_model.sqf` and `fn_step.sqf`. The catalog is in `fn_options.sqf`, the server queue in `fn_jobs.sqf`, and the intervention effects in `fn_care.sqf`. Change supply slots and stock together.

The simulation uses a single limb wound and regional observations. It does not model individual extremities, drug dosing or full ECG waveforms. The patient remains physically incapacitated in Arma while the chart simulates responsiveness. The server retains true injuries until the field case closes. Training debriefs are visible to the team.
