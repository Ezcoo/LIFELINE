# LIFELINE 0.3 | Stratis

Host **LIFELINE 0.3 - Stratis** with one to six players. Pick a medic for solo testing. The [medical guide](FIELD-GUIDE-02.md) still applies to treatment and patient movement. In this version the hospital returns tickets on recovery.

## First evacuation

1. At the cones, scroll to **Spawn practice casualty**. Aim at the casualty and hold **Request MEDEVAC**. Any nearby teammate can do this. The request costs nothing.
2. Open **MEDEVAC dispatch** from the scroll menu or press **Ctrl + Shift + D**. Select the case and **Mule 1 / HEMTT**, then **Assign**. The truck starts near the cones. **Locate case** opens the map with a temporary marker at the last known position. Reopen dispatch for a fresh position.
3. Examine and treat the patient. Hold **Prepare MEDEVAC** to spend one ticket and hand off to AI. A missing request is filed automatically. A stable wounded player can instead be revived in place, closing the request without spending a ticket.
4. Hold **Load patient** near the parked truck. Drive north along the runway to the green hospital circle. Stop, dismount, leave space on your right and scroll to unload.
5. Aim at the stable patient and hold **Admit to hospital**. Watch dispatch as the bed counts down. After 90 seconds the bed clears, the recovered count rises and the team gets one ticket back.

## Coordinating crews

- Anyone on the team can assign a vehicle. Tell the driver or pilot to respond over comms. Dispatch shows the vehicle grid and current driver. Assigning an empty vehicle does not summon an AI crew.
- Each assignment reserves one cargo seat for LIFELINE loading. Multiple patients can share a vehicle. Vanilla player boarding can still take seats, so leave space for the patient.
- The assigning teammate, driver or a medic can release a reservation before loading. Release before switching vehicles. With no assignment the loader chooses a nearby vehicle with an available seat. Unloading clears the reservation.
- If an assigned vehicle becomes disabled or the dispatcher dies before loading, check dispatch and reassign. Returning to duty, death and admission remove the request.
- Two beds are available. When full, keep the next patient stable and repeat **Admit** after a bed opens. There is no automatic waiting queue. Admitted patients are safe.

## Multiplayer checks

Have a second player file a request while the medic examines the casualty. Assign a vehicle from the driver's seat using the keyboard shortcut. Check the same case number on both screens before and after handoff. Join mid-mission to check current requests and occupied beds. To stress capacity, prepare three patients, moving each away from the cones before spawning the next. Transport them together in the truck and try to admit all three within 90 seconds.

## Mission settings

Set positive values for `LL_bedCount` and `LL_recoveryTime` (seconds) in `LIFELINE_03.Stratis/lifeline/fn_config.sqf`. Fleet vehicles and callsigns are in `fn_layout.sqf`. Rebuild with `node tools/pack.cjs 03` and replace the PBO before hosting again. Keep `tools/smoke03.sqf` outside the release mission. It uses an accelerated one-bed scenario on an isolated test server.
