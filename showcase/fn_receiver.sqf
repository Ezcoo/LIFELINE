// Air incidents use the receiving pad throughout the dispatch and admission UI.
if (LL_live && {missionNamespace getVariable ["LL_airCall",false]}) then {LL_pad} else {LL_hospital}
