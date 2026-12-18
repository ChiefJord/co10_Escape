private["_success"];
params["_position", ["_casType", selectRandom [0,0,1,2,3,3,3,3,3]]];


_success = false;
private _pool = missionNamespace getVariable ["a3e_arr_CASplane", []];
if (count _pool == 0) exitWith { false };

private _plane = "";
if (_casType == 3) then {
	private _bombPlanes = _pool select {
		private _wpns = getArray (configFile >> "CfgVehicles" >> _x >> "weapons");
		(_wpns findIf { "bomb" in (toLower _x) }) != -1
	};
	if (count _bombPlanes > 0) then {
		_plane = selectRandom _bombPlanes;
	} else {
		_plane = selectRandom _pool;
		_casType = selectRandom [0, 2];
	};
} else {
	if (_casType in [1, 2]) then {
		private _mslPlanes = _pool select {
			private _wpns = getArray (configFile >> "CfgVehicles" >> _x >> "weapons");
			(_wpns findIf { "missile" in (toLower _x) || {"rocket" in (toLower _x)} }) != -1
		};
		if (count _mslPlanes > 0) then {
			_plane = selectRandom _mslPlanes;
		} else {
			_plane = selectRandom _pool;
			_casType = 0;
		};
	} else {
		_plane = selectRandom _pool;
	};
};

diag_log format ["Calling CAS (type %1, plane %2) to %3", _casType, _plane, _position];

_cas = createGroup sideLogic createUnit ["Logic", _position, [], 0, "NONE"];
_cas setDir (random 360);
_cas setVariable ["vehicle", _plane];
_cas setVariable ["type", _casType];


[_cas] spawn {
	params ["_cas"];
	[_cas,nil,true] call BIS_fnc_moduleCAS;
	deletevehicle _cas;
};

_success = true;
_success;