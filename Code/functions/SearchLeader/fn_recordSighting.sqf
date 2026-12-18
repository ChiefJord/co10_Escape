params["_reporter","_reported"];
//[format["This is %1 of squad %2. Reporting an enemy at %3. Looks like %4.",name _reporter, str(group _reporter),mapGridPosition _reported,name _reported]] remoteexec ["systemchat",0];
private _knowledge = _reporter targetKnowledge _reported;
private _reportedPos = _knowledge select 6;
if (isNil "_reportedPos" || {!(_reportedPos isEqualType [])} || {count _reportedPos < 2} || {(_reportedPos distance2D [0,0,0]) < 1}) then {
	if (!isNull _reported) then {
		_reportedPos = getPos _reported;
	} else {
		_reportedPos = [0,0,0];
	};
};
if ((_reportedPos distance2D [0,0,0]) >= 1) then {
	[_reportedPos,(_knowledge select 5)] call A3E_fnc_CreateKnownPosition;
};
if ((missionNamespace getVariable ["A3E_Param_RadioIntercepts", 1]) >= 1) then {
	{
		if (((assignedItems _x) findIf { "radio" in (toLower _x) || {"tfar_" in (toLower _x)} || {"acre_" in (toLower _x)} }) != -1) then {
			"[Radio Intercept] Enemy reported your position — relocate!" remoteExec ["systemChat", _x, false];
		};
	} forEach ([] call A3E_fnc_GetPlayers);
};
[] spawn {
	sleep 60;
	[] call A3E_fnc_PlayerDetection;
};