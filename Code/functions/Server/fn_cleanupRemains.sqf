if (!isServer) exitWith {};

private _corpseLimit = missionNamespace getVariable ["A3E_Param_CorpseLimit", 50];
private _wreckLimit = missionNamespace getVariable ["A3E_Param_WreckLimit", 10];
private _minAge = 300;
private _now = diag_tickTime;
private _players = [] call A3E_fnc_GetPlayers;

private _corpses = allDeadMen;
if (count _corpses > _corpseLimit) then {
	private _excess = (count _corpses) - _corpseLimit;
	{
		if (_excess <= 0) exitWith {};
		private _body = _x;
		private _deathTime = _body getVariable ["A3E_DeathTime", -1];
		if (_deathTime < 0) then {
			_deathTime = _now;
			_body setVariable ["A3E_DeathTime", _deathTime];
		};
		if (!isPlayer _body && {(_now - _deathTime) >= _minAge} && {_players findIf { (_x distanceSqr _body) < 2500 } == -1}) then {
			deleteVehicle _body;
			_excess = _excess - 1;
		};
	} forEach _corpses;
};

private _wrecks = allDead - _corpses;
if (count _wrecks > _wreckLimit) then {
	private _excess = (count _wrecks) - _wreckLimit;
	{
		if (_excess <= 0) exitWith {};
		private _wreck = _x;
		private _deathTime = _wreck getVariable ["A3E_DeathTime", -1];
		if (_deathTime < 0) then {
			_deathTime = _now;
			_wreck setVariable ["A3E_DeathTime", _deathTime];
		};
		if ((_now - _deathTime) >= _minAge && {_players findIf { (_x distanceSqr _wreck) < 2500 } == -1}) then {
			deleteVehicle _wreck;
			_excess = _excess - 1;
		};
	} forEach _wrecks;
};
