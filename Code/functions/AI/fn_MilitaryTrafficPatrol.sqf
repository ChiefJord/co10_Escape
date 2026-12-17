params[["_group",grpNull]];

if(isNull _group) exitwith {};

if !(_group getVariable ["A3E_PatrolCombatLoop", false]) then {
	_group setVariable ["A3E_PatrolCombatLoop", true];
	[_group] spawn {
		params ["_grp"];
		while {!isNull _grp && {({alive _x} count units _grp) > 0}} do {
			sleep 10;
			if (isNull _grp || {({alive _x} count units _grp) == 0}) exitWith {};
			private _inCombat = [_grp] call A3E_fnc_InCombat;
			if (_inCombat) then {
				_grp setVariable ["A3E_LastCombatTime", diag_tickTime];
				if !(_grp getVariable ["A3E_EngagingTarget", false]) then {
					private _leader = leader _grp;
					private _target = _leader findNearestEnemy _leader;
					if (!isNull _target) then {
						_grp setVariable ["A3E_EngagingTarget", true];
						[_grp, getPos _target, "SAD", "COLUMN", "NORMAL", "COMBAT", "[group this] spawn A3E_fnc_MilitaryTrafficPatrol;"] call A3E_FNC_Move;
						[_grp, "ENGAGING"] call a3e_fnc_SetTaskState;
					};
				};
			} else {
				private _lastCombat = _grp getVariable ["A3E_LastCombatTime", -100];
				if ((_grp getVariable ["A3E_EngagingTarget", false]) && {(diag_tickTime - _lastCombat) > 30}) then {
					_grp setVariable ["A3E_EngagingTarget", false];
					[_grp] spawn A3E_fnc_MilitaryTrafficPatrol;
				};
			};
		};
	};
};

if ([_group] call A3E_fnc_InCombat) then {
	private _leader = leader _group;
	private _target = _leader findNearestEnemy _leader;
	if (!isNull _target) exitWith {
		_group setVariable ["A3E_EngagingTarget", true];
		[_group, getPos _target, "SAD", "COLUMN", "NORMAL", "COMBAT", "[group this] spawn A3E_fnc_MilitaryTrafficPatrol;"] call A3E_FNC_Move;
		[_group, "ENGAGING"] call a3e_fnc_SetTaskState;
	};
};

_group setVariable ["A3E_EngagingTarget", false];

private _MinSpawnCircleDistance = 0;
private _MaxSpawnCircleDistance = missionNamespace getvariable ["A3E_MaxSpawnCircleDistance",1500];

private _movePos = [getpos (leader _group), 500,_MaxSpawnCircleDistance,"ROAD"] call A3E_fnc_GetRandomCirclePosition;

if(count(_movePos)==0) exitwith {
	[_group] spawn {
		sleep 10;
		[_this select 0] spawn A3E_fnc_MilitaryTrafficPatrol;
	};
};

private _waypoint = [_group,_movePos,"MOVE","COLUMN","LIMITED","AWARE","[group this] spawn A3E_fnc_MilitaryTrafficPatrol;"] call A3E_FNC_Move;

if(!isNil("_waypoint")) then {
	_waypoint setWaypointTimeout [0, 10, 30];
};

[_group,"VEHICLEPATROL"] call a3e_fnc_SetTaskState;