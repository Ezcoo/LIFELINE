params ["_row"];
(_row select 6) params ["_time","_signs","_values","_prior","_live","_log","_tag"];
private _status = if (_values isEqualTo []) then {"No readings"} else {
    format ["HR %1 / O2 %2%3 / %4 s ago",_values select 0,_values select 1,"%",0 max floor (serverTime-_time)]
};
format ["%1 / %2",LL_tags select _tag,_status]
