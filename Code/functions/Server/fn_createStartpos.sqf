// Build start position
private _fenceRotateDir = random 360;

private _backPack = (selectRandom (missionNamespace getVariable ["a3e_arr_PrisonBackpacks", ["B_AssaultPack_khk"]])) createvehicle A3E_StartPos;
private _template = (selectRandom (missionNamespace getVariable ["A3E_PrisonTemplates", ["a3e_fnc_BuildPrison", "a3e_fnc_BuildPrison1", "a3e_fnc_BuildPrison2", "a3e_fnc_BuildPrison3", "a3e_fnc_BuildPrison4", "a3e_fnc_BuildPrison5"]]));

[A3E_StartPos, _fenceRotateDir, _backPack] remoteExec [_template, 0, true];

if ((missionNamespace getVariable ["A3E_Param_StartVehicle", 0]) == 1) then {
	private _vehClass = "C_Offroad_01_F";
	private _vehPos = [A3E_StartPos, 15, 45, 4, 0, 0.3, 0, [], [[0, 0, 0], [0, 0, 0]]] call BIS_fnc_findSafePos;
	if (isNil "_vehPos" || {!(_vehPos isEqualType [])} || {count _vehPos < 2} || {(_vehPos distance2D [0, 0, 0]) < 1} || {surfaceIsWater _vehPos}) then {
		_vehPos = [];
		for "_t" from 1 to 12 do {
			private _cand = A3E_StartPos getPos [15 + random 30, random 360];
			if (!surfaceIsWater _cand) exitWith {
				_vehPos = _cand;
			};
		};
	};
	if (count _vehPos >= 2 && {(_vehPos distance2D [0, 0, 0]) >= 1} && {!surfaceIsWater _vehPos}) then {
		private _veh = createVehicle [_vehClass, _vehPos, [], 0, "NONE"];
		_veh setDir (random 360);
		clearItemCargoGlobal _veh;
		clearWeaponCargoGlobal _veh;
		clearMagazineCargoGlobal _veh;
		clearBackpackCargoGlobal _veh;
		_veh setFuel (0.03 + random 0.04);
		_veh setDamage (0.4 + random 0.25);
		diag_log format["[Feature Log] Starting low-fuel offroad spawned at %1", mapGridPosition _vehPos];
		if ((missionNamespace getVariable ["A3E_Param_FeatureDebugChat", 0]) == 1) then {
			[_vehPos] spawn {
				params ["_pos"];
				waitUntil {sleep 2; count ([] call A3E_fnc_GetPlayers) > 0};
				sleep 3;
				[format ["[Feature Log] Starting low-fuel offroad spawned at %1", mapGridPosition _pos], { if (hasInterface && {(call BIS_fnc_admin) > 0}) then { systemChat _this; }; }] remoteExec ["call", 0, false];
			};
		};
	};
};

A3E_StartCells = [A3E_StartPos];
private _splitMode = missionNamespace getVariable ["A3E_Param_SplitStart", 0];
if (_splitMode == 2 || {_splitMode == 1 && {random 1 < 0.5}}) then {
	diag_log "[Feature Log] Split-cell prison start triggered";
	if ((missionNamespace getVariable ["A3E_Param_FeatureDebugChat", 0]) == 1) then {
		[] spawn {
			waitUntil {sleep 2; count ([] call A3E_fnc_GetPlayers) > 0};
			sleep 3;
			["[Feature Log] Split-cell prison start triggered", { if (hasInterface && {(call BIS_fnc_admin) > 0}) then { systemChat _this; }; }] remoteExec ["call", 0, false];
		};
	};
	private _templates = missionNamespace getVariable ["A3E_PrisonTemplates", ["a3e_fnc_BuildPrison", "a3e_fnc_BuildPrison1", "a3e_fnc_BuildPrison2", "a3e_fnc_BuildPrison3", "a3e_fnc_BuildPrison4", "a3e_fnc_BuildPrison5"]];
	private _mainGate = missionNamespace getVariable ["A3E_PrisonGateObject", objNull];
	private _mainSpeaker = missionNamespace getVariable ["A3E_PrisonLoudspeakerObject", objNull];
	private _guardTypes = missionNamespace getVariable ["a3e_arr_Escape_StartPositionGuardTypes", missionNamespace getVariable ["a3e_arr_Escape_InfantryTypes_Ind", []]];
	private _cellWeapons = missionNamespace getVariable ["a3e_arr_PrisonBackpackWeapons", []];

	for "_c" from 1 to 2 do {
		private _cellPos = [A3E_StartPos, 120, 200, 12, 0, 0.2, 0, [], [[0, 0, 0], [0, 0, 0]]] call BIS_fnc_findSafePos;
		if (isNil "_cellPos" || {!(_cellPos isEqualType [])} || {count _cellPos < 2} || {(_cellPos distance2D [0, 0, 0]) < 1} || {surfaceIsWater _cellPos}) then {
			_cellPos = [];
			for "_t" from 1 to 12 do {
				private _cand = A3E_StartPos getPos [120 + random 80, random 360];
				if (!surfaceIsWater _cand && {A3E_StartCells findIf { (_x distance _cand) < 80 } == -1}) exitWith {
					_cellPos = _cand;
				};
			};
		};
		if (count _cellPos >= 2 && {!surfaceIsWater _cellPos} && {A3E_StartCells findIf { (_x distance _cellPos) < 80 } == -1}) then {
			A3E_StartCells pushBack _cellPos;

			private _cellPack = (selectRandom (missionNamespace getVariable ["a3e_arr_PrisonBackpacks", ["B_AssaultPack_khk"]])) createVehicle _cellPos;
			if (count _cellWeapons > 0) then {
				for "_w" from 1 to 2 do {
					private _wpn = selectRandom _cellWeapons;
					_cellPack addWeaponCargoGlobal [(_wpn select 0), 1];
					_cellPack addMagazineCargoGlobal [(_wpn select 1), 3];
				};
			};

			[_cellPos, random 360, _cellPack] remoteExec [selectRandom _templates, 0, true];

			// 2 guards near the secondary cell (matching starter prison guards)
			if (count _guardTypes > 0) then {
				private _grp = createGroup A3E_VAR_Side_Ind;
				private _mapItems = missionNamespace getVariable ["A3E_MapItemsUsedInMission", ["ItemMap"]];
				private _itemsToRemove = missionNamespace getVariable ["A3E_ItemsToBeRemoved", []];
				for "_g" from 1 to 2 do {
					private _u = _grp createUnit [selectRandom _guardTypes, _cellPos getPos [12 + random 10, random 360], [], 0, "FORM"];
					_u setUnitRank "CAPTAIN";
					_u unlinkItem "ItemCompass";
					_u unlinkItem "ItemGPS";
					{_u unlinkItem _x;} forEach _mapItems;
					{_u unlinkItem _x;} forEach _itemsToRemove;
					removeBackpackGlobal _u;
					[_u] call A3E_fnc_onEnemySoldierSpawn;
				};
				[_grp] call A3E_fnc_onEnemyGroupSpawn;
				[_grp, _cellPos, 30] call BIS_fnc_taskPatrol;
				[_grp, "CELLGUARD"] call a3e_fnc_SetTaskState;
			};
		};
	};

	A3E_PrisonGateObject = _mainGate;
	A3E_PrisonLoudspeakerObject = _mainSpeaker;
	publicVariable "A3E_PrisonLoudspeakerObject";
};
publicVariable "A3E_StartCells";

A3E_FenceIsCreated = true;
publicVariable "A3E_FenceIsCreated";

_backPack;