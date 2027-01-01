// In-game reference. Each entry contains a topic and three short reading cards.
[
    ["First casualty","Your first call",[
        ["01   At the cones","Choose a medic and spawn a practice casualty.","Aim at the patient and hold Patient chart.","Choose Physical exam, then Start."],
        ["02   Observe the response","Check Body for findings. Connect in Monitor.","Watch the readings change after a procedure.","Repeat the exam to update physical signs."],
        ["03   Plan the handoff","Close the chart for Request MEDEVAC.","Prepare MEDEVAC hands the case to AI.","Use Case debrief after the field case closes."]
    ]],
    ["Assessment","Reading a patient",[
        ["Two different clocks","The exam records skin, response, pain and wounds.","Monitor refreshes numbers about every two seconds.","Check the age of both before trusting a finding."],
        ["A changing picture","Injuries can overlap. A dry limb can coexist with","hidden blood loss. A falling pressure trend can","matter even if the last exam looked reassuring."],
        ["Work as a team","Each player can perform one procedure at a time.","Read Team log to avoid duplicate treatments.","Leave the patient or press Interrupt to cancel."]
    ]],
    ["Body & bleeding","The body survey",[
        ["Read the figure","The figure faces you. Its right arm is on your left.","Select a region to highlight the recorded finding.","Head and chest observations come from the exam."],
        ["Local effects",(if (LL_unlimitedSupplies) then {"Apply a dressing to the selected limb."} else {"A dressing spends a First Aid Kit on one limb."}),"A tourniquet blocks simulated flow at that site.","Removing it can expose continuing bleeding."],
        ["Recheck all four limbs","Multiple wounds can bleed at once. A procedure","can be performed on the wrong side. Examine","again to see whether the finding has changed."]
    ]],
    ["Airway & chest","Breathing and fatigue",[
        ["What the game shows","Look at airway noise, chest movement and RR.","The patient's effort can change as fatigue builds.","Motion can also distort the monitor traces."],
        ["What the controls change","Airway adjunct and Chest seal change different","parts of the model. Oxygen and Ventilation give","temporary support. Defib shows their timers."],
        ["Read more than one number","SpO2 and breath rate can move independently.","Watch the amber trace and repeat the exam.","Temporary improvement can fade in transit."]
    ]],
    ["Monitor & cuff","Signals and alarms",[
        ["Three traces","Mint shows electrical activity. Blue shows pulse.","Amber tracks simulated exhalation. Movement","can add noise without changing the actual rate."],
        ["Blood pressure","Cycle BP plays a full cuff cycle. The old reading","stays until it finishes. Connected monitors renew","pressure about every 30 seconds."],
        ["Audio","AUTO plays beats on all tabs. ALL adds closed charts.","A continuous tone means no measured pulse.","MUTE silences your monitor and cuff only."]
    ]],
    ["Monitor alerts","Recognizing sounds",[
        ["Pulse and pressure","Pulse uses pairs of short taps, including VT.","Blood pressure uses a low, sustained beep.","Only recent cuff readings trigger a BP alert."],
        ["Oxygen and breathing","Oxygen uses two high taps and a longer low beep.","Breathing uses a long then short lower beep.","Check the monitor for the measured values."],
        ["Severity","Yellow repeats twice. Red repeats three times.","Values keep flashing on MUTE.","A steady tone replaces alerts on loss of pulse."]
    ]],
    ["Rhythms & defib","Electrical activity and pulse",[
        ["Compare the channels","SINUS, PVC, AF and VT can carry a pulse.","PEA can show ECG activity with no pulse.","VF and ASYS have no measured pulse."],
        ["Device controls","CPR gives temporary support. The game's shock","effect depends on the rhythm. Watch the patient","after discharge. Underlying injuries can persist."],
        ["Charge ownership","Only the charging medic can use the charge.","The two-tone signal lasts up to 20 seconds.","Expiry resets the device without using stock."]
    ]],
    ["Medications","Reading the Meds tab",[
        ["Simulated exposure","Select a name to read its effect, then use Give.","Pending is still taking effect. Active is the current","game level. Further actions can overlap."],
        ["Interactions","The panel flags overlapping pairs. In this model,","morphine and midazolam combine to suppress","breathing. An exam can show altered response."],
        ["Watch the trend","The game clears effects more slowly when cold","or poorly perfused. Check the timestamps and","review the team log before repeating an action."]
    ]],
    ["Fluids & warmth","The infusion line",[
        ["One bag per patient","Choose crystalloid, blood or plasma. Flow starts","at Normal. The gauge shows contents remaining,","not the patient's circulating volume."],
        ["Pause or discard","Pause holds the remainder. Discard loses it.","Interrupt cancels a procedure already in progress.","A mounted bag keeps running during transport."],
        ["Trade-offs","The products affect volume and dilution differently.","Excess fluid can impair simulated breathing.","The blanket changes heat loss over time."]
    ]],
    ["Triage & dispatch","Requesting transport",[
        ["Manual priority","Choose a tag in Chart. Dispatch displays it until","someone changes it. The tag is a team decision","and never changes the patient's physiology."],
        ["Reserve a vehicle","Ctrl + Shift + D opens dispatch. Select a request","and transport, then Assign. A player must drive.","Patient capacity excludes firing positions."],
        ["Read the live map","Blue connects the vehicle and pickup. Green","leads to the hospital. Lines show direction only.","Locate case opens the full map."]
    ]],
    ["Evacuation","Moving a casualty",[
        ["Return or hand off","Return to duty requires an examined player who","meets the game's recovery checks. A handoff","costs one ticket and preserves the case history."],
        ["Moving on foot","While dragging or carrying, scroll to Load patient.","Put down before treatment or admission.","Getting in yourself leaves the patient outside."],
        ["Loading","Park nearby with room in cargo. Load uses the","assigned vehicle first. Passengers can treat","aboard. Drivers and pilots must park on land."]
    ]],
    ["Trends","Reading the chart",[
        ["Measurements","Connect the monitor to collect serial readings.","A physical exam adds a single observation.","Blank space means no readings were recorded."],
        ["Time scale","Select a 5, 10 or 15 minute window.","The right edge is the latest poll. Bars span","the low and high readings in one interval."],
        ["Events","Gold lines mark completed procedures.","Compare the time list to changes in the plot.","SYS uses the time of the cuff measurement."]
    ]],
    ["Stethoscope","Compare listening sites",[
        ["Scope","Choose a numbered site or its matching label.","The patient faces you. Their right is your left.","Only the examiner hears the stethoscope."],
        ["Compare sides","Switch between matching sites. Compare volume","and texture. Fatigue, support and injury change","the sounds. The monitor is optional."],
        ["Listen again","Compare with an earlier exam after treatment.","A quiet site can reflect several problems.","Check the link indicator before interpreting it."]
    ]],
    ["Shock & recovery","Delayed changes in the simulation",[
        ["Compensation","Pressure can hold while pulse rises. Low flow","and poor oxygenation build debt at different","rates in the heart, brain and other tissues."],
        ["Rhythm changes","PVC adds broad beats. AF varies the rate.","Both can occur with a pulse. Check the flow","and the direction of change across readings."],
        ["After arrest","Restored circulation can remain weak.","Watch for a second decline. Repeat the exam","as skin and responsiveness may recover slowly."]
    ]],
    ["Hospital & review","Closing the field case",[
        ["Admission","Park inside the green hospital circle.","A medic aboard or beside the vehicle can admit","a patient with circulation directly to a free bed."],
        ["Capacity","Full beds leave the patient in your care. Retry","Admit when a bed opens. One ticket returns","when recovery finishes, not at admission."],
        ["Training review","Scroll to Case debrief after closure. Compare","your findings with the injuries, team actions","and changes in the simulated vital signs."]
    ]]
]
