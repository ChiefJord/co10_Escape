if (!isServer) exitWith {};
if ((missionNamespace getVariable ["A3E_Param_SupplyDrops", 1]) != 1) exitWith {};

private _players = ([] call A3E_fnc_GetPlayers) select {((getPos _x) distance2D [0,0,0]) >= 1};
if (count _players == 0) exitWith {};

private _anchor = getPos (selectRandom _players);
private _dropPos = [_anchor, 500, 900, 8, 0, 0.3, 0, [], [[0, 0, 0], [0, 0, 0]]] call BIS_fnc_findSafePos;
if (isNil "_dropPos" || {!(_dropPos isEqualType [])} || {count _dropPos < 2} || {(_dropPos distance2D [0,0,0]) < 1} || {surfaceIsWater _dropPos}) then {
	_dropPos = [];
	for "_t" from 1 to 12 do {
		private _cand = _anchor getPos [500 + random 400, random 360];
		if (!surfaceIsWater _cand) exitWith {
			_dropPos = _cand;
		};
	};
};
if (count _dropPos < 2 || {(_dropPos distance2D [0,0,0]) < 1} || {surfaceIsWater _dropPos}) exitWith {};

private _isVehicle = (random 1 < 0.5);
private _obj = objNull;

if (_isVehicle) then {
	private _lightArmor = missionNamespace getVariable ["a3e_arr_ComCenDefence_lightArmorClasses", ["B_MRAP_01_F"]];
	private _vehClass = if (count _lightArmor > 0) then { selectRandom _lightArmor } else { "B_MRAP_01_F" };
	_obj = createVehicle [_vehClass, [_dropPos select 0, _dropPos select 1, 250], [], 0, "NONE"];
	_obj lock false;
	_obj setFuel (0.4 + random 0.3);
} else {
	private _cratePool = missionNamespace getVariable ["a3e_arr_AmmoDepotCrate_CrashSite", ["B_supplyCrate_F"]];
	private _crateClass = if (count _cratePool > 0) then { selectRandom _cratePool } else { "B_supplyCrate_F" };
	_obj = createVehicle [_crateClass, [_dropPos select 0, _dropPos select 1, 250], [], 0, "NONE"];
};

_obj allowDamage false;
clearWeaponCargoGlobal _obj;
clearMagazineCargoGlobal _obj;
clearItemCargoGlobal _obj;
clearBackpackCargoGlobal _obj;

_obj addItemCargoGlobal ["ToolKit", 1];
_obj addItemCargoGlobal ["Medikit", [2, 1] select _isVehicle];
_obj addItemCargoGlobal ["FirstAidKit", [8, 4] select _isVehicle];
_obj addMagazineCargoGlobal ["HandGrenade", [6, 4] select _isVehicle];
_obj addMagazineCargoGlobal ["MiniGrenade", [4, 2] select _isVehicle];
_obj addMagazineCargoGlobal ["SmokeShell", [6, 4] select _isVehicle];
_obj addMagazineCargoGlobal ["SmokeShellGreen", [4, 2] select _isVehicle];
_obj addMagazineCargoGlobal ["SmokeShellRed", 2];
_obj addMagazineCargoGlobal ["Chemlight_green", 4];

if (!_isVehicle) then {
	_obj addItemCargoGlobal ["ItemMap", 4];
	_obj addItemCargoGlobal ["ItemCompass", 4];
	if ((missionNamespace getVariable ["A3E_Param_NoNightvision", 0]) == 0) then {
		_obj addItemCargoGlobal ["NVGoggles", 2];
	};
};

private _fnc_addWeaponEntry = {
	params ["_box", "_pool", "_count", "_magCount"];
	if (count _pool == 0) exitWith {};
	for "_i" from 1 to _count do {
		private _entry = selectRandom _pool;
		if (count _entry >= 5) then {
			_box addWeaponCargoGlobal [_entry select 0, 1];
			private _mags = _entry select 4;
			if (_mags isEqualType [] && {count _mags > 0}) then {
				_box addMagazineCargoGlobal [selectRandom _mags, _magCount];
			};
		};
	};
};

[_obj, missionNamespace getVariable ["a3e_arr_AmmoDepotBasicWeapons", []], [3, 2] select _isVehicle, 6] call _fnc_addWeaponEntry;
[_obj, missionNamespace getVariable ["a3e_arr_AmmoDepotSpecialWeapons", []], [2, 1] select _isVehicle, 5] call _fnc_addWeaponEntry;
[_obj, missionNamespace getVariable ["a3e_arr_AmmoDepotLaunchers", []], [2, 1] select _isVehicle, 3] call _fnc_addWeaponEntry;

private _chute = createVehicle ["B_Parachute_02_F", [_dropPos select 0, _dropPos select 1, 250], [], 0, "FLY"];
_chute setPosATL [_dropPos select 0, _dropPos select 1, 250];
_obj attachTo [_chute, [0, 0, 0]];

private _airSmoke = createVehicle ["SmokeShellGreen", [_dropPos select 0, _dropPos select 1, 250], [], 0, "CAN_COLLIDE"];
_airSmoke attachTo [_obj, [0, 0, 0.5]];

(format ["[HQ] Friendly %1 paradropped near %2 — watch for the green smoke!", ["supply crate", "light armored vehicle"] select _isVehicle, mapGridPosition _dropPos]) remoteExec ["systemChat", 0, false];

[_obj, _chute, _isVehicle] spawn {
	params ["_dropObj", "_parachute", "_wasVehicle"];
	private _timeout = diag_tickTime + 60;
	waitUntil {
		sleep 0.5;
		isNull _dropObj || {isNull _parachute} || {((getPos _parachute) select 2) < 2} || {diag_tickTime > _timeout}
	};
	if (isNull _dropObj) exitWith {};
	if (!isNull _parachute) then {
		detach _dropObj;
		deleteVehicle _parachute;
	};
	private _posASL = getPosASL _dropObj;
	private _hits = lineIntersectsSurfaces [
		[_posASL select 0, _posASL select 1, (_posASL select 2) + 5],
		[_posASL select 0, _posASL select 1, -100],
		_dropObj,
		objNull,
		true,
		1,
		"GEOM",
		"NONE"
	];
	if (count _hits > 0) then {
		_dropObj setPosASL ((_hits select 0) select 0);
	} else {
		private _landPos = getPos _dropObj;
		_dropObj setPos [_landPos select 0, _landPos select 1, 0];
	};
	_dropObj setVelocity [0, 0, 0];
	_dropObj allowDamage true;

	private _landPos = getPosASL _dropObj;
	private _fxPosASL = [(_landPos select 0) + 1.5, (_landPos select 1) + 1.5, (_landPos select 2) + 0.5];
	private _smoke = createVehicle ["SmokeShellGreen", [0, 0, 0], [], 0, "CAN_COLLIDE"];
	_smoke setPosASL _fxPosASL;
	_smoke setVelocity [0, 0, -1];
	if (sunOrMoon < 0.5) then {
		private _chem = createVehicle ["Chemlight_green", [0, 0, 0], [], 0, "CAN_COLLIDE"];
		_chem setPosASL _fxPosASL;
		_chem setVelocity [0, 0, -1];
	};
	private _landPos2D = getPos _dropObj;

	private _idx = missionNamespace getVariable ["A3E_SupplyDropCount", 0];
	missionNamespace setVariable ["A3E_SupplyDropCount", _idx + 1];
	private _marker = createMarker [format ["A3E_SupplyDropMarker_%1", _idx], _landPos2D];
	_marker setMarkerShape "ICON";
	_marker setMarkerType "hd_objective";
	_marker setMarkerColor "ColorBlue";
	_marker setMarkerSize [1.2, 1.2];
	_marker setMarkerAlpha 1;
	_marker setMarkerText (["Supply Drop", "Vehicle Supply Drop"] select _wasVehicle);

	(format ["[HQ] The air-dropped %1 has landed at %2 — expect enemy patrols to investigate!", ["supply crate", "light armored vehicle"] select _wasVehicle, mapGridPosition _landPos2D]) remoteExec ["systemChat", 0, false];

	// Alert up to 2 nearby patrols to investigate the drop
	private _alerted = 0;
	{
		if (_alerted >= 2) exitWith {};
		if ((side _x == A3E_VAR_Side_Opfor || {side _x == A3E_VAR_Side_Ind}) && {(_x getVariable ["A3E_TaskState", "IDLE"]) == "PATROL"} && {((leader _x) distance _landPos2D) < 700}) then {
			[_x, _landPos2D] call A3E_fnc_Search;
			_alerted = _alerted + 1;
		};
	} forEach allGroups;
};
