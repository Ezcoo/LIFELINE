# LIFELINE | First Response

A standalone Altis showcase for one to six players. [Playable PBO](../LIFELINE_Showcase.Altis.pbo) · [Workshop description](WORKSHOP.txt) · [Preview artwork](../artwork/LIFELINE-512.png) · [Programmer guide](../README.md#programmer-guide)

## Host a session

Put the PBO in the host's `MPMissions` folder. Choose **Altis → LIFELINE | First Response** in multiplayer. For a dedicated host the template is `LIFELINE_Showcase.Altis`. All six slots are medics. Start alone or bring a crew. No community mods are required.

After the mission loads, choose **Military** or **Civilian** and select **Training**, **Ground**, **Air Rescue** or **Mixed**. Press **Confirm selection**. The first valid confirmation sets the team and mode for everyone. Late joiners start with the same team. Restart the mission to change routes. Replaying the three calls keeps your current route.

| Team | Route | Requirements |
| --- | --- | --- |
| Military | Return to the Altis Airport field hospital by road or to its flight line by air. The fleet includes a HEMTT, Ghost Hawk and Hunter. | Base game |
| Civilian | Drive the ambulance into Kavala Hospital from the west, or fly the red Hummingbird to the southwest rooftop pad of Kavala Hospital. | Laws of War DLC for the ambulance and paramedic outfit |

## Live Dispatch

Choose **Ground** for road incidents around your base, **Air Rescue** for helicopter extractions 3.5–11 km from the receiving pad, or **Mixed** to alternate between vehicles. Each group of three Mixed calls includes both types. The first call can be either. Choose **Pilot / AI** on the selection screen to let a pilot fly both legs. **Player** is the default. The pilot choice applies to the whole team. Passengers can treat in flight. A medic flying manually must land to treat.

### Riding with an AI driver

The Kavala ambulance uses its built-in emergency lights and siren. The AI switches both on when responding and transporting a patient. At pickup, only the beacons stay on. Hospital arrival, **Stop here**, cancellation and driver dismissal switch both off. An empty trip back is quiet. When driving yourself, use Arma's **Beacons On** and **Siren On** actions independently.

1. Select **Ground** or **Mixed**. Click **Driver** to switch from **Player** to **AI**. In Mixed mode the pilot control is independent. The civilian ambulance, military HEMTT and Hunter support AI driving.
2. Board as a passenger and scroll to **Drive to pickup**. If another vehicle was assigned in dispatch, release it or use the assigned vehicle. The driver stops short of the scene and waits while you treat and load.
3. Board the same vehicle and select **Drive to hospital**. Use **Treat aboard** while moving. Once parked in the green circle, admit the patient directly. The driver waits for orders after each leg.
4. Use **Stop here** to interrupt a trip. Reissue the destination to resume. If Arma cannot find a route or the road is blocked, stop, select **Dismiss AI driver** and drive the remaining distance yourself. Use **Request AI driver** near a parked vehicle with an empty driver seat to switch back.

### Flying with an AI pilot

1. Start **Air Rescue** or **Mixed** and switch the pilot to AI before confirming. You can also use **Request AI pilot** beside a parked helicopter with an empty pilot seat. Use **Dismiss AI pilot** when parked to take over.
2. In Kavala, use **Hospital lift** on foot to move between the courtyard and rooftop. Air Rescue starts on the roof. Board as a passenger and scroll to **PILOT / Fly to pickup**.
3. The pilot lands at the marked LZ and waits. Examine, stabilize and prepare the casualty, then load them. Board again before giving the return order.
4. Choose **PILOT / Fly to hospital** and select **Treat aboard**. The pilot lands at the airport receiving pad or on the southwestern roof of Kavala Hospital. Once stopped, admit directly from the helicopter. Ground calls still use the courtyard in Kavala.
5. The flight order becomes available again after 30 seconds if you need to retry an approach.

### Working a call

1. Check **Tasks** for the caller's report, map grid and destination. The HUD shows range and bearing. You can hide it from the scroll menu. Operations files a request automatically. Use **MEDEVAC dispatch** to assign someone a vehicle if desired.
2. On road calls, approach the orange pickup carefully. The casualty is on the road. On air calls, follow the blue LZ marker. Green smoke marks the patient **beside** the landing zone. Look for lamps around the landing area. Check your approach for obstacles.
3. Examine the patient. The dispatch strip checks eight continuous seconds of circulation, controlled external bleeding, simulated SpO2 of at least 90 and systolic pressure of at least 80. The clock resets if the patient deteriorates before transfer. Choose your treatments. These are fictional game rules.
4. Hold **Prepare MEDEVAC**. Load directly within 12 metres of a parked transport, or drag or carry closer. The ambulance reserves its two stretchers for patients. Air calls require a helicopter and a patient flight of at least 200 metres. Use **Treat aboard** as needed.
5. Park in the active green circle. Road calls use the field hospital or Kavala courtyard. Air calls use the marked receiving pad. A medic aboard or beside the parked vehicle can admit directly. The team scores when the bed clears.

### Staying on duty

The shift continues one patient at a time until the crew stands down. Between calls, wait 45 seconds, select **Take next call** or confirm **End shift for crew** twice. A report tracks air and ground recoveries, losses and the longest run of successful rescues. **Start new shift** resets these figures. The dispatch board maintains the mission totals. Progress lasts for the session.

Treatment supplies default to unlimited. With finite supplies enabled, refill near the hospital or flight line. Crew and fleet have damage protection. Stand on foot near base and use **Recover empty fleet at base** to return, repair and refuel stationary, unoccupied, unassigned vehicles. Turn off engines, keep people clear of parking spaces and release assignments first.

## Guided Training

A single soft note announces a new objective. A rising double tone confirms completion. Hide the instructor to silence both cues. These cues play locally and remain separate from the patient's monitor.

At the orange cones select **Start guided call**. The instructor shows the next objective and confirms each completed step. Hover over the chart's instruction strip for details. The scroll menu can hide and restore the instructor.

| Call | Field objectives | Care during transport |
| --- | --- | --- |
| First pickup · introductory | Examine, connect the monitor, treat the bleeding limb, recheck and tag | Complete a manual cuff cycle |
| Uneven breathing · intermediate | Compare both sides with the scope, treat the chest, support breathing, observe IV flow, medication uptake and trends | Renew breathing support |
| No pulse · advanced | Coordinate CPR and the defibrillator, restore circulation, examine, control bleeding, warm, tag and review trends | Repeat the physical exam |

Every call includes dispatch, a transport assignment, AI handoff, loading, travel, admission and a returned ticket. Load directly within 12 metres or drag or carry closer. After travelling at least 50 metres from pickup, select **Treat aboard**. Solo drivers must stop on the ground and stay seated. Passengers can work while moving. The hospital is the green circle on the map. Park inside it. Select **Admit [patient] from vehicle** while seated or beside the vehicle. You can still unload and admit on foot.

**Try two medics on one casualty.** Start an exam and a monitor connection together. On the final call one person can charge while another performs CPR. The charging player must deliver the shock. The instructor acknowledges overlapping procedures. Only one person can change the IV line at a time.

The team shares its current call and confirmations, including for late joiners. After a successful call, wait for the recovery notice and use **Return to pickup**. A loss repeats the current call. To abandon a stuck attempt, dismount and select **Restart call** twice within six seconds. This resets the attempt for the whole team. Starting again after the third pass replays the course. Progress lasts for the mission session.

### Training adjustments

Players are protected from damage and the scripted casualty starts as AI. Field physiology runs during the lesson. The showcase shortens bed recovery to 15 seconds, restores any finite training supplies and replenishes missing tickets between attempts. Leave the vehicle empty after handover so it can return to pickup. First Aid Kits are available at the supply crates. Treatment choices and timing are fictional game mechanics.

## Integrate LIFELINE in another mission

Start from [the regular mission](../LIFELINE_07.Stratis/). It handles live player casualties and retains normal ticket costs. Keep this showcase's instructor, training protections and scripted profiles out of your operation.

1. Copy the base mission's `lifeline/`, `sfx/` and `body.jpg` into a working copy of the destination mission. Keep the destination's terrain and playable units.
2. Merge the dialogs, LL function registrations including preInit, and remote execution whitelist from [description.ext](../LIFELINE_07.Stratis/description.ext). Reconcile the mission's revive, ticket, side and respawn settings. The sample assumes WEST.
3. Call `[] call LL_fnc_server;` from `initServer.sqf` and `[] spawn LL_fnc_client;` from `initPlayerLocal.sqf` once. Preserve your existing initialization.
4. Set `LL_drill = false` in the base configuration. Change pickup, hospital and respawn coordinates. Adapt `fn_layout.sqf` including its hard-coded props, supply depots, markers and fleet. Provide playable medics and cargo seats.
5. On a private server, test a real player handoff, simultaneous procedures, en route treatment, admission, recovery and a late join. Check for conflicts with existing damage handlers.

## Build and publish

Run `node tools/pack.cjs showcase` from the repository root. The command prints a fresh standalone Eden source path under `work/` and writes the PBO in the repository root. The existing `node tools/pack.cjs` command still builds the base mission.

[tools/showcase.cjs](../tools/showcase.cjs) copies the base mission, registers these lesson functions and inserts server hooks in the copy. It stops if an expected hook disappears. Change the lesson files here and rebuild. Edits to generated copies do not flow back.

[fn_picker.sqf](fn_picker.sqf) displays both choices of team and mode locally. The server verifies the sender and accepts one selection in [fn_choose.sqf](fn_choose.sqf) before starting case processing. [fn_route.sqf](fn_route.sqf) supplies shared coordinates. [fn_altisLayout.sqf](fn_altisLayout.sqf) places the fleet, markers and depots. Only military mode spawns hospital buildings.

The server publishes `LL_course = [level, state, caseId, completedKeys, contributorCount]`. The case ID survives body swaps. The client presents shared goals. Dispatch, care, transport and recovery are credited on the server. Stethoscope and Trends checks verify access to data, not how the player interprets it.

[fn_liveTick.sqf](fn_liveTick.sqf) publishes `LL_shift = [call, state, caseId, saved, lost, deadline]` on transitions. It uses the same server-owned AI case and handoff as training. [fn_findSite.sqf](fn_findSite.sqf) samples Altis roads or checks slope, terrain objects and water around a proposed landing site. It retries in bounded batches and avoids the last ten sites. [fn_scene.sqf](fn_scene.sqf) owns temporary props and witnesses. The server draws from seven incident templates, varies the injury parameters and sends only the report and navigation data in `LL_incident`. [fn_task.sqf](fn_task.sqf) and [fn_liveHUD.sqf](fn_liveHUD.sqf) reconstruct the current task locally, including for late joiners.

Travel time is balanced for solo play. Until a responder comes within 65 m or completes an exam, the simulation advances at 55% speed for up to two minutes on ground calls and 18% for up to six minutes on air calls. The normal simulation resumes at contact or at the limit. The crew spends one ticket per transfer and earns it back on recovery. Dispatch restores a single ticket if necessary to keep an open-ended shift playable. [fn_receiver.sqf](fn_receiver.sqf) supplies the same destination to dispatch and admission checks. Only the showcase uses these rules.

[fn_driver.sqf](fn_driver.sqf) checks vehicle membership, medic access, assignment and patient location before issuing a ground order. [fn_driveTick.sqf](fn_driveTick.sqf) slows the vehicle near the scene, stops on arrival and retries stalled routes. [fn_emergency.sqf](fn_emergency.sqf) changes the van's beacon animation and uses the same sound controller and join-in-progress key as Arma's driver actions. Keep the showcase's BIS_fnc_setCustomSoundController permission in CfgRemoteExec when merging missions. Use [smokeDrive.sqf](../tools/smokeDrive.sqf) in a disposable copy with test mode 14 for the HEMTT, 15 for the ambulance or 16 for the Hunter.

The optional pilot runs in a separate server-owned group. [fn_pilot.sqf](fn_pilot.sqf) validates the crew member, aircraft and case ID. [fn_flight.sqf](fn_flight.sqf) switches from navigation to the native helicopter landing command on approach. The roof has an invisible landing target at the surveyed deck elevation. [fn_atReceiver.sqf](fn_atReceiver.sqf) checks altitude so the street underneath cannot count as a landing.

For regression testing append [smokeShowcase.sqf](../tools/smokeShowcase.sqf) on a fresh line in a disposable copy of the generated `initServer.sqf`. Set `LL_testMode = 0;` for military or `LL_testMode = 1;` for civilian training before the appended code. Use 3 and 4 for ground, 5 and 6 for air or 7 and 8 for mixed. The first number in each pair runs the military variant. Run on an isolated server and check the RPT for `LLCOURSE FINISHED`, failures and script errors. The test accelerates jobs and bed timers and repositions vehicles to simulate movement. Use [smokePilot.sqf](../tools/smokePilot.sqf) instead with 10 for military or 11 for civilian for a short live AI round trip. Never publish a test copy.

For Workshop, open the clean generated mission in Eden, import the legacy mission if prompted and save a separate editor copy. Test hosted solo and with a second player. Use the supplied listing text and existing square logo. Confirm the GitHub link is public and the bundled assets are cleared for redistribution before publishing. Keep the same Workshop item for future updates.
