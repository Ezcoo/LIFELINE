// The server creates one fleet and one matching patient group.
[] call LL_fnc_route;
// Use the current connected crew for dispatch and approach detection.
LL_crew = {allPlayers select {alive _x && {!(_x isKindOf "HeadlessClient_F")}}};
LL_opsSide = [west,civilian] select LL_scenario;
LL_ambulanceClass = ["B_Truck_01_transport_F","C_Van_02_medevac_F"] select LL_scenario;
if (LL_scenario == 1) then {
    LL_paramedics = createGroup [civilian,false];
    publicVariable "LL_paramedics";
};
publicVariable "LL_scenario";
