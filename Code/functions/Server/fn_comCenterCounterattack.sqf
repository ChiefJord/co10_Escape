if (!isServer) exitWith {};
if ((missionNamespace getVariable ["A3E_Param_ComCenterCounterattack", 1]) != 1) exitWith {};

params [["_targetPos", [0, 0, 0]]];

diag_log format["[Feature Log] ComCenter counterattack triggered at %1", mapGridPosition _targetPos];
if ((missionNamespace getVariable ["A3E_Param_FeatureDebugChat", 0]) == 1) then {
	[format ["[Feature Log] ComCenter counterattack triggered at %1", mapGridPosition _targetPos], { if (hasInterface && {(call BIS_fnc_admin) > 0}) then { systemChat _this; }; }] remoteExec ["call", 0, false];
};

private _enemyFrequency = missionNamespace getVariable ["A3E_Param_EnemyFrequency", 2];
private _minSkill = missionNamespace getVariable ["a3e_var_Escape_enemyMinSkill", 0.3];
private _maxSkill = missionNamespace getVariable ["a3e_var_Escape_enemyMaxSkill", 0.6];
private _debug = missionNamespace getVariable ["A3E_Debug", false];

// Ensure drn_searchAreaMarkerName exists at _targetPos so SearchChopper, InsertionTruck, and SearchGroup have a valid target
if !([drn_searchAreaMarkerName] call drn_fnc_CL_MarkerExists) then {
	private _searchMarker = createMarker [drn_searchAreaMarkerName, _targetPos];
	_searchMarker setMarkerShape "ELLIPSE";
	_searchMarker setMarkerColor "ColorRed";
	_searchMarker setMarkerAlpha 0;
	_searchMarker setMarkerSize [400, 400];
	missionNamespace setVariable ["A3E_LegacySearchMarker", _searchMarker];
} else {
	drn_searchAreaMarkerName setMarkerPos _targetPos;
};

// Spawn Attack Helicopter
private _attackHelis = missionNamespace getVariable ["a3e_arr_O_attack_heli", []];
if (count _attackHelis > 0) then {
	private _helitype = selectRandom _attackHelis;
	private _spawnPos = getMarkerPos "drn_russianSearchChopperStartPosMarker";
	if (_spawnPos isEqualTo [0, 0, 0]) then {
		_spawnPos = _targetPos getPos [2500, random 360];
	};
	private _chopper = createVehicle [_helitype, _spawnPos, [], 0, "FLY"];
	_chopper lock false;
	[_chopper] call a3e_fnc_onVehicleSpawn;

	private _heliIdx = missionNamespace getVariable ["A3E_CounterattackHeliIdx", 0];
	missionNamespace setVariable ["A3E_CounterattackHeliIdx", _heliIdx + 1];
	private _heliVarName = format ["A3E_CounterattackHeli_%1", _heliIdx];
	_chopper setVehicleVarName _heliVarName;
	_chopper call compile format ["%1 = _this;", _heliVarName];

	private _group = createVehicleCrew _chopper;
	{
		_x setUnitRank "LIEUTENANT";
		_x call drn_fnc_Escape_OnSpawnGeneralSoldierUnit;
	} foreach units _group;
	[_group] call A3E_fnc_onEnemyGroupSpawn;
	[_group, "COUNTERATTACK HELI"] call a3e_fnc_SetTaskState;

	[_chopper, drn_searchAreaMarkerName, (5 + random 10), (5 + random 10), _debug] spawn DRN_fnc_SearchChopper;
};

// Also spawn either Reinforcement Truck or Drop Chopper
private _choice = selectRandom ["TRUCK", "CHOPPER"];

if (_choice == "TRUCK") then {
	private _spawnSegment = [750, 1200] call A3E_fnc_FindSpawnRoad;
	if (!isNull _spawnSegment) then {
		[getPos _spawnSegment, _minSkill, _maxSkill, _enemyFrequency, _debug] execVM "Scripts\Escape\CreateReinforcementTruck.sqf";
	} else {
		_choice = "CHOPPER";
	};
};

if (_choice == "CHOPPER") then {
	private _helis = missionNamespace getVariable ["a3e_arr_O_transport_heli", []];
	private _pilots = missionNamespace getVariable ["a3e_arr_O_pilots", []];
	private _infantry = missionNamespace getVariable ["A3E_arr_recon_InfantryTypes", []];
	if (count _helis == 0 || {count _pilots == 0} || {count _infantry == 0}) exitWith {};

	private _noOfDropUnits = (_enemyFrequency + 2) + floor random (_enemyFrequency * 2);
	private _dropGroup = createGroup A3E_VAR_Side_Opfor;
	private _dropUnits = [];

	for "_i" from 1 to _noOfDropUnits do {
		private _soldierType = selectRandom _infantry;
		private _soldier = _dropGroup createUnit [_soldierType, [0, 0, 30], [], 0, "FORM"];
		_soldier setRank "CAPTAIN";
		_soldier call drn_fnc_Escape_OnSpawnGeneralSoldierUnit;
		_dropUnits pushBack _soldier;
	};

	private _dropPosition = _targetPos getPos [100 + random 150, random 360];
	[_dropGroup] call A3E_fnc_onEnemyGroupSpawn;
	[_dropGroup, "PARATROOPERS"] call a3e_fnc_SetTaskState;
	private _onGroupDropped = {
		params ["_group", "_dropPos"];
		[_group, drn_searchAreaMarkerName, _dropPos, missionNamespace getVariable ["A3E_Debug", false]] spawn DRN_fnc_SearchGroup;
	};

	private _helitype = selectRandom _helis;
	private _crewtype = selectRandom _pilots;
	private _dropSpawnPos = getMarkerPos "drn_dropChopperStartPosMarker";
	if (_dropSpawnPos isEqualTo [0, 0, 0]) then {
		_dropSpawnPos = _targetPos getPos [2500, random 360];
	};
	[_dropSpawnPos, A3E_VAR_Side_Opfor, _helitype, _crewtype, _dropUnits, _dropPosition, _minSkill, _maxSkill, _onGroupDropped, _debug] execVM "Scripts\Escape\CreateDropChopper.sqf";
};
