if (!isServer) exitWith {};
if ((missionNamespace getVariable ["A3E_Param_AheadAmbush", 1]) != 1) exitWith {};

params [["_originPos", [0, 0, 0]], ["_heading", 0], ["_dist", 450 + random 200]];

private _reconTypes = missionNamespace getVariable ["A3E_arr_recon_InfantryTypes", missionNamespace getVariable ["a3e_arr_Escape_InfantryTypes", []]];
if (count _reconTypes == 0) exitWith {};

private _fallback = _originPos getPos [_dist, _heading + (random 40 - 20)];
private _ambushPos = [_fallback, 0, 80, 3, 0, 0.35, 0, [], [_fallback, _fallback]] call BIS_fnc_findSafePos;

// Do not spawn right on top of any player
private _players = [] call A3E_fnc_GetPlayers;
if (_players findIf { (_x distance _ambushPos) < 250 } != -1) exitWith {};

private _grp = createGroup A3E_VAR_Side_Opfor;
for "_i" from 1 to 2 do {
	private _unit = _grp createUnit [selectRandom _reconTypes, _ambushPos, [], 5, "FORM"];
	[_unit] call A3E_fnc_onEnemySoldierSpawn;
};
[_grp] call A3E_fnc_onEnemyGroupSpawn;
[_grp, "AMBUSH"] call a3e_fnc_SetTaskState;

private _wp = _grp addWaypoint [_ambushPos, 0];
_wp setWaypointType "HOLD";
_wp setWaypointBehaviour "STEALTH";
_wp setWaypointCombatMode "RED";
_wp setWaypointSpeed "LIMITED";
_grp setFormDir (_ambushPos getDir _originPos);

private _ambientGroups = missionNamespace getVariable ["A3E_AmbientAIGroups", []];
_ambientGroups pushBack _grp;
missionNamespace setVariable ["A3E_AmbientAIGroups", _ambientGroups];

["Recon ambush team deployed ahead of player vector."] call A3E_fnc_SearchLeaderRadio;
