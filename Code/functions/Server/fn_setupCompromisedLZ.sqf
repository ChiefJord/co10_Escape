if (!isServer) exitWith {};

params [["_lzPos", [0, 0, 0]], ["_markerName", ""]];

missionNamespace setVariable ["A3E_CompromisedLZTriggered", true, true];

private _fnc_snapToSurface = {
	params ["_obj", "_pos2D"];
	private _terrainH = getTerrainHeightASL _pos2D;
	private _hits = lineIntersectsSurfaces [
		[_pos2D select 0, _pos2D select 1, _terrainH + 200],
		[_pos2D select 0, _pos2D select 1, _terrainH - 50],
		_obj,
		objNull,
		true,
		1,
		"GEOM",
		"NONE"
	];
	if (count _hits > 0) then {
		_obj setPosASL ((_hits select 0) select 0);
	};
};

private _jammerPos = [_lzPos, 0, 25, 4, 0, 0.3, 0, [], [_lzPos, _lzPos]] call BIS_fnc_findSafePos;
private _jammer = createVehicle ["Land_TTowerSmall_1_F", _jammerPos, [], 0, "NONE"];
[_jammer, _jammerPos] call _fnc_snapToSurface;
_jammer allowDamage true;

// Allow players up close to sabotage the jammer without needing explosives
[_jammer, ["<t color='#FF4444'>Sabotage Comms Jammer</t>", {
	params ["_target", "_caller", "_actionId"];
	_target removeAction _actionId;
	_target setDamage 1;
}, nil, 6, true, true, "", "alive _target && {damage _target < 0.85}", 5]] remoteExec ["addAction", 0, true];

// Small sandbag perimeter around the jammer
{
	private _sbPos = _jammerPos getPos [4, _x];
	private _sb = createVehicle ["Land_SandbagBarricade_01_half_F", _sbPos, [], 0, "CAN_COLLIDE"];
	_sb setDir _x;
	[_sb, _sbPos] call _fnc_snapToSurface;
} forEach [0, 120, 240];

// Wait until players get within 800m to spawn defenders
waitUntil {
	sleep 3;
	!alive _jammer || {({(_x distance _lzPos) < 800} count ([] call A3E_fnc_GetPlayers)) > 0}
};

if (alive _jammer) then {
	private _squadSize = [] call a3e_fnc_getDynamicSquadSize;
	for "_i" from 1 to 2 do {
		private _spawnPos = _lzPos getPos [15 + random 25, random 360];
		private _grp = [_spawnPos, A3E_VAR_Side_Opfor, _squadSize] call A3E_FNC_spawnPatrol;
		[_grp, _lzPos, 60] call BIS_fnc_taskPatrol;
		[_grp, "AMBUSH LZ"] call a3e_fnc_SetTaskState;
	};

	private _lightArmor = missionNamespace getVariable ["a3e_arr_ComCenDefence_lightArmorClasses", []];
	if (count _lightArmor > 0) then {
		private _vehPos = [_lzPos, 15, 45, 5, 0, 0.3, 0, [], [_lzPos, _lzPos]] call BIS_fnc_findSafePos;
		private _vehRes = [_vehPos, random 360, selectRandom _lightArmor, A3E_VAR_Side_Opfor] call BIS_fnc_spawnVehicle;
		private _veh = _vehRes select 0;
		[_veh, _vehPos] call _fnc_snapToSurface;
		private _vehGrp = _vehRes select 2;
		[_veh] call a3e_fnc_onVehicleSpawn;
		[_vehGrp] call A3E_fnc_onEnemyGroupSpawn;
		[_vehGrp, "AMBUSH LZ ARMOR"] call a3e_fnc_SetTaskState;
		{[_x] call A3E_fnc_onEnemySoldierSpawn;} forEach units _vehGrp;
		private _wp = _vehGrp addWaypoint [_lzPos, 0];
		_wp setWaypointType "GUARD";
		_wp setWaypointBehaviour "COMBAT";
	};
};

// Warn players when they get within 300m
waitUntil {
	sleep 2;
	!alive _jammer || {damage _jammer >= 0.85} || {({(_x distance _lzPos) < 300} count ([] call A3E_fnc_GetPlayers)) > 0}
};

if (alive _jammer && {damage _jammer < 0.85}) then {
	if (_markerName != "") then {
		_markerName setMarkerType "hd_warning";
		_markerName setMarkerColor "ColorRed";
		_markerName setMarkerText "Ambush LZ - Destroy Jammer";
	};
	"[HQ] Watch out! That extraction LZ is an enemy ambush! Destroy or sabotage the comms jammer to get backup coordinates!" remoteExec ["systemChat", 0, false];
};

waitUntil {
	sleep 2;
	!alive _jammer || {damage _jammer >= 0.85}
};
_jammer setDamage 1;

if (_markerName != "") then {
	_markerName setMarkerType "hd_destroy";
	_markerName setMarkerColor "ColorGrey";
	_markerName setMarkerText "Jammer Destroyed";
};

"[HQ] Jammer destroyed! Transmitting backup extraction coordinates now." remoteExec ["systemChat", 0, false];
[_lzPos] call A3E_fnc_SelectExtractionZone;
