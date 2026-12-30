# LIFELINE 0.5 | Field instruments

Host **LIFELINE 0.5 - Stratis**, choose a medic, then spawn a practice casualty at the cones. Aim at the casualty and hold **Patient chart**. Four tabs share the same case, procedure queue and supplies. Changing tabs does not interrupt work. Use **Interrupt** to stop a procedure or move away.

## Body

Press **Examine** to record a survey. The diagram faces you, so **R ARM** is the patient's right arm on your left. Select an arm or leg to target a dressing, a tourniquet or its removal. These actions change only the selected site. The game lets you spend supplies on the wrong side. More than one limb can bleed at once.

Highlighted findings are the team's last observations. The survey time tells you how old they are. Examine again to assess a change. Head and chest selectors show findings. Use **Chart** for interventions that do not target a limb, the team log and manual triage tags.

## Monitor

Press **Connect**. The team shares numerical readings. Each observer draws their own rolling traces while the panel is open.

| Channel | In-game display |
| --- | --- |
| Mint ECG | Electrical rate and rhythm, with a separate pulse count |
| Blue pleth | Pulse waveform scaled by simulated flow and an oxygen reading when a pulse is present |
| Amber CO2 | Breath cycles, simulated expired CO2, respiration rate and temperature |

The model tracks respiratory fatigue and accumulated stress. Electrical activity can continue when the pulse disappears. The five display states are sinus, VT, VF, PEA and ASYS. Vehicle movement adds interference. Old telemetry blanks the traces until fresh samples arrive.

The monitor updates about every two seconds. Blood pressure has its own 30-second cycle. **Cycle BP** takes a new measurement. Physical exams and connecting the monitor also take a new measurement. **Mute** affects local monitor beeps and alarm sounds, including on the Defib tab. The charging and ready sounds are independent.

## Defib

The dedicated panel shows an ECG strip, charge owner, remaining batteries and a progress bar. Start procedures directly from this panel. During charging the bar fills. The ready tone plays as the bar runs down over 20 seconds. Only the player who charged the unit can use that charge. Expiry resets the device without consuming a battery. The lower row shows the last observed support timers. Connect the monitor for live updates.

For a repeatable UI check, use **Practice cardiac arrest** and compare the electrical and pulse channels. Try changing tabs during a procedure, allowing a charge to expire and having another medic observe the same patient. For a second run, use a random casualty and compare your survey with the debrief after evacuation.

## Evacuation

Close the chart for **Request MEDEVAC** and **Prepare MEDEVAC**. Dispatch is still **Ctrl + Shift + D**. Passengers can access the patient aboard. Drivers must park. Unload inside the hospital circle and admit with circulation. The two beds each return a ticket after 90 seconds. **Case debrief** includes the original injury sites, time series and interventions. See the [v0.4 guide](FIELD-GUIDE-04.md) for the rest of the workflow.

## Mission authors

Build with `node tools/pack.cjs 05`. Use `LIFELINE_05.Stratis.pbo` in Arma 3's `MPMissions` folder. No mods are required. The packer includes the body diagram and a short monitor sound extracted from the project's original defibrillator recording. The server test harness stays outside the PBO.

The display is implemented in `fn_medical.sqf`, `fn_devices.sqf`, `fn_wave.sqf` and `fn_sweep.sqf`. Edit `LL_cuffPeriod` and `LL_toneVolume` in `lifeline/fn_config.sqf` to tune the devices. The simulation and traces are fictional gameplay abstractions. They are unsuitable for clinical training.
