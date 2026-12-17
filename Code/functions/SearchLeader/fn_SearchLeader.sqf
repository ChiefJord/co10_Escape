private _knownPositions =  missionNamespace getvariable ["A3E_KnownPositions",[]];
private _legacySearchmarker = missionNamespace getvariable ["A3E_LegacySearchMarker","noMarker"];


//All groups under control
private _groups = allGroups select{(side _x) == A3E_VAR_Side_Ind  || (side _x) == A3E_VAR_Side_Opfor};
private _patrols = (_groups select {(_x getvariable ["A3E_TaskState","IDLE"]) == "PATROL"});
private _maxInvestigationRange = missionNamespace getvariable ["A3E_var_MaxInvestigationRange",1300];

if(count(_knownPositions)==0) then {
	//Nothing to do, order all patrols pack to their original route
	{
		[_x] call A3E_fnc_Patrol;
	} foreach (_groups select {(_x getvariable ["A3E_TaskState","IDLE"]) == "SAD"});
	deleteMarker _legacySearchmarker;
	missionNamespace setvariable ["A3E_LegacySearchMarker","noMarker"];
	
	["No reports."] call A3E_fnc_SearchLeaderRadio;
	
} else {
	//If no Legacy marker. Create one!
	if(_legacySearchmarker == "noMarker") then {
			private _np = (_knownPositions select 0);
			_legacySearchmarker = createMarker [drn_searchAreaMarkerName, getpos _np];
			_legacySearchmarker setMarkerShape "ELLIPSE";
			_legacySearchmarker setMarkerColor "ColorRed";
			_legacySearchmarker setMarkerAlpha 0;
			_legacySearchmarker setMarkerSize [400, 400];
			 missionNamespace setvariable ["A3E_LegacySearchMarker",_legacySearchmarker];
			["Creating legacy searchzone."] call A3E_fnc_SearchLeaderRadio;
	};

	//How many are troops are idling
	private _sad = (_groups select {(_x getvariable ["A3E_TaskState","IDLE"]) == "SAD"});
	private _patrolsWithoutHome = _patrols select {_x getvariable ["a3e_homeMarker","noMarker"] == "noMarker"};
	if(count(_sad)<=count(_patrols)) then {
		if(count(_patrolsWithoutHome)>0) then {
			//There should be more patrols engaging. Command one to a known position!
			private _kpos = (selectRandom _knownPositions);
			//select nearest Patrol
			private _minDisSqr = -1;
			private _maxRangeSqr = _maxInvestigationRange * _maxInvestigationRange;
			private _grp = grpNull;
			{
				private _disSqr = (leader _x) distanceSqr _kpos;
				if (_disSqr < _maxRangeSqr && {_disSqr < _minDisSqr || {_minDisSqr < 0}}) then {
					_grp = _x;
					_minDisSqr = _disSqr;
				};
			} foreach _patrolsWithoutHome;
			//Order patrol to investigate
			if(!isNull _grp) then {
				[_grp,getpos _kpos] call A3E_fnc_Search;
				["Sending squad " + str(_grp) +" to investigate report!"] call A3E_fnc_SearchLeaderRadio;
			};
		};
	};
	
	
	//Put legacy marker to newest KP
	private _lastUpdate = 0;
	private _kp = objNull;
	{
		if(_x getvariable ["A3E_LastUpdated",0] > _lastUpdate) then {
			_lastUpdate = _x getvariable ["A3E_LastUpdated",0];
			_kp = _x;
		};
	} foreach _knownPositions;
	
	if(!isNull _kp) then {
		_legacySearchmarker setmarkerpos getpos _kp;

		private _kpPos = getPos _kp;
		private _prevPos = missionNamespace getVariable ["A3E_PrevKnownPos", []];
		if (count _prevPos == 0) then {
			missionNamespace setVariable ["A3E_PrevKnownPos", _kpPos];
		} else {
			if ((_prevPos distance _kpPos) > 100) then {
				private _lastAmbush = missionNamespace getVariable ["A3E_LastAmbushTime", -600];
				if ((missionNamespace getVariable ["A3E_Param_AheadAmbush", 1]) == 1 && {diag_tickTime > (_lastAmbush + 600)}) then {
					private _heading = _prevPos getDir _kpPos;
					[_kpPos, _heading] call A3E_fnc_spawnAheadAmbush;
					missionNamespace setVariable ["A3E_LastAmbushTime", diag_tickTime];
				};
				missionNamespace setVariable ["A3E_PrevKnownPos", _kpPos];
			};
		};
	};
	
	//Check if we need to call an arti strike
	private _lastStrike = missionNamespace getvariable ["A3E_var_LastArtilleryStrike",0];
	private _strikeCooldown = missionNamespace getvariable ["a3e_var_artillery_cooldown",200];
	private _strikeTimeThreshold = missionNamespace getvariable ["a3e_var_artilleryTimeThreshold",300];
	if(diag_TickTime > (_lastStrike+_strikeCooldown)) then {
		private _strikeCandidates = _knownPositions select {(((_x getVariable ["A3E_LastUpdated",0]) - (_x getVariable ["A3E_FirstSight",0])) >= _strikeTimeThreshold) && ((diag_tickTime -(_x getVariable ["A3E_LastUpdated",0])) < 60)};
		if(count(_strikeCandidates) > 0) then {
			private _strikePos = getpos selectRandom(_strikeCandidates);
			
			if (a3e_debug_artillery) then {
				["Trying to call artillery on "+ mapGridPosition _strikePos] call A3E_fnc_SearchLeaderRadio;
			};
			private _strikesuccess = false;
			if(random 100 < 80) then {
				diag_log ("Escape Searchleader: Calling for artillery strike!");
				_strikesuccess = [_strikePos] call a3e_fnc_FireArtillery;
				if ((missionNamespace getVariable ["A3E_Param_RadioIntercepts", 1]) >= 2) then {
					{
						if (((assignedItems _x) findIf { "radio" in (toLower _x) || {"tfar_" in (toLower _x)} || {"acre_" in (toLower _x)} }) != -1) then {
							(format ["[Radio Intercept] Enemy artillery fire mission called on %1!", mapGridPosition _strikePos]) remoteExec ["systemChat", _x, false];
						};
					} forEach ([] call A3E_fnc_GetPlayers);
				};
			} else {
				diag_log ("Escape Searchleader: Calling for CAS strike!");
				_strikesuccess = [_strikePos] call a3e_fnc_CallCAS;
			};
			missionNamespace setvariable ["A3E_var_LastArtilleryStrike",diag_tickTime];
		};
	};

	//Separate cooldown for enemy CAS bombing runs
	private _lastCAS = missionNamespace getvariable ["A3E_var_LastCASStrike", 0];
	private _casCooldown = missionNamespace getvariable ["a3e_var_cas_cooldown", 360];
	private _casTimeThreshold = missionNamespace getvariable ["a3e_var_casTimeThreshold", 90];
	if (diag_TickTime > (_lastCAS + _casCooldown)) then {
		private _casCandidates = _knownPositions select {(((_x getVariable ["A3E_LastUpdated",0]) - (_x getVariable ["A3E_FirstSight",0])) >= _casTimeThreshold) && ((diag_tickTime - (_x getVariable ["A3E_LastUpdated",0])) < 60)};
		if (count _casCandidates > 0) then {
			private _casPos = getPos (selectRandom _casCandidates);
			if (a3e_debug_artillery) then {
				["Calling CAS bombing run on " + mapGridPosition _casPos] call A3E_fnc_SearchLeaderRadio;
			};
			diag_log "Escape Searchleader: Calling for CAS bombing run!";
			[_casPos, 3] call a3e_fnc_CallCAS;
			if ((missionNamespace getVariable ["A3E_Param_RadioIntercepts", 1]) >= 2) then {
				{
					if (((assignedItems _x) findIf { "radio" in (toLower _x) || {"tfar_" in (toLower _x)} || {"acre_" in (toLower _x)} }) != -1) then {
						(format ["[Radio Intercept] Enemy airstrike inbound on %1!", mapGridPosition _casPos]) remoteExec ["systemChat", _x, false];
					};
				} forEach ([] call A3E_fnc_GetPlayers);
			};
			missionNamespace setVariable ["A3E_var_LastCASStrike", diag_tickTime];
		};
	};

	//More frequent smoke (and night flare) mortar marking
	private _lastSmoke = missionNamespace getVariable ["A3E_var_LastSmokeStrike", 0];
	private _smokeCooldown = missionNamespace getVariable ["a3e_var_smoke_cooldown", 240];
	private _smokeTimeThreshold = missionNamespace getVariable ["a3e_var_smokeTimeThreshold", 30];
	if (diag_TickTime > (_lastSmoke + _smokeCooldown)) then {
		private _smokeCandidates = _knownPositions select {(((_x getVariable ["A3E_LastUpdated",0]) - (_x getVariable ["A3E_FirstSight",0])) >= _smokeTimeThreshold) && ((diag_tickTime - (_x getVariable ["A3E_LastUpdated",0])) < 60)};
		if (count _smokeCandidates > 0) then {
			private _smokePos = getPos (selectRandom _smokeCandidates);
			if (([_smokePos, "SMOKE"] call a3e_fnc_FireArtillery)) then {
				missionNamespace setVariable ["A3E_var_LastSmokeStrike", diag_tickTime];
			};
		};
	};
};
private _grouplist = missionNamespace getvariable ["A3E_StatusOfPatrols",[]];
/*{
	_x params ["_grp","_pos","_units","_despawn"];
	if(isNull _grp || count(units _grp)==0) then {
		["Lost contact with a group. Sending somebody to investigate to "+ mapGridPosition _pos] call A3E_fnc_SearchLeaderRadio;
		private _send =  grpNull;
		private _minDis = -1;
		{
			if((leader _x) distance _pos < _minDis || _minDis < 0) then {_send = _x; _minDis = ((leader _x) distance _pos);};
		} foreach (_patrols select {(leader _x distance _pos) < _maxInvestigationRange && _x getvariable ["a3e_homeMarker","noMarker"] == "noMarker"});
		if(!isNull _send) then {
			[_send,_pos] call A3E_fnc_Search;
			["Sending squad " + str(_send) +" to inve stigate missing squad!"] call A3E_fnc_SearchLeaderRadio;
		};
	};
	
} foreach _grouplist select {!(_x # 3)};*/

//Store an update of all group and their last known position
_grouplist = [];
{
	if(count(units _x) > 0) then {
		_grouplist pushBack [_x, getpos (leader _x), count(units _x), false];
	};
} foreach _groups;
missionNamespace setvariable ["A3E_StatusOfPatrols",_grouplist];