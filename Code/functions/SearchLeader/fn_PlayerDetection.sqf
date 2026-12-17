missionNamespace setVariable ["A3E_var_PlayerCanBeDetected", true];

if !(missionNamespace getVariable ["A3E_DetectionLoopRunning", false]) then {
	missionNamespace setVariable ["A3E_DetectionLoopRunning", true];
	[] spawn {
		while {true} do {
			sleep 5;
			if (missionNamespace getVariable ["A3E_var_PlayerCanBeDetected", false]) then {
				private _players = [] call A3E_fnc_GetPlayers;
				if (count _players > 0) then {
					private _threshold = missionNamespace getVariable ["A3E_var_DetectionKnowledgeThreshold", 2.5];
					{
						private _side = _x;
						if (_players findIf { !(captive _x) && { (_side knowsAbout (vehicle _x)) >= _threshold } } != -1) exitWith {
							[str _side] spawn A3E_FNC_ReportToHQ;
						};
					} forEach [A3E_VAR_Side_Opfor, A3E_VAR_Side_Ind];
				};
			};
		};
	};
};
