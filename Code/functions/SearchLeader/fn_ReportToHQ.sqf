params["_side"];
//systemchat ("Trigger for "+_side);

missionnamespace setvariable ["A3E_var_PlayerCanBeDetected",false];

//Stupid workaround for side names, because "resistance" translates to "GUER" but not both ways...
switch(_side) do {
	case "EAST": { _side = east; };
	case "WEST": { _side = west; };
	case "GUER": { _side = resistance; };
	case "CIV": { _side = civilian; };
};
private _knowledgeThreshold = missionnamespace getvariable ["A3E_var_DetectionKnowledgeThreshold",2.5];
private _players = [] call A3E_fnc_GetPlayers;
if(({(_side knowsAbout (vehicle _x)) >= _knowledgeThreshold} count _players)==0) exitWith {
	//Side does not know enough about any player, all units "decided" they are not ready to report any strange sightings
	sleep 5;
	[] call A3E_fnc_PlayerDetection; //Refresh triggers
};
private _knownPlayers = (_players select {(_side knowsAbout (vehicle _x)) >= _knowledgeThreshold}); //All known players to _side
private _groups = allGroups select {side _x == _side};

private _reported = false;
scopeName "main";
{
	private _grp = _x;
	{
		private _player = _x;
		if((_grp knowsAbout (vehicle _x)) >= _knowledgeThreshold && {alive _x} count (units _grp)>0) then {
			//We found a group that knows about a player.
			private _unitsAbleToRadio = [];
			_unitsAbleToRadio = (units _grp) select {alive _x && {(_x distance _player) > 10} && {getSuppression _x <= 0}};

			if(count(_unitsAbleToRadio) > 0) then 
			{
				[_unitsAbleToRadio,_player] call {
					//This is the actual reporting code!
					params["_units","_player"];

						private _reporter = selectRandom _unitsAbleToRadio;
						private _useAnim = false;
						if (vehicle _reporter == _reporter) then {
							private _coverPos = [];
							private _houses = nearestObjects [_reporter, ["House", "Building"], 25];
							{
								private _bPos = _x buildingPos -1;
								if (count _bPos > 0) exitWith {
									_coverPos = selectRandom _bPos;
								};
							} forEach _houses;

							if (count _coverPos == 0) then {
								private _best = selectBestPlaces [getPos _reporter, 25, "(trees + houses) - water", 5, 3];
								if (count _best > 0) then {
									_coverPos = (_best select 0) select 0;
								} else {
									_coverPos = _reporter getPos [12, _player getDir _reporter];
								};
							};

							[_reporter, _coverPos] remoteExec ["doMove", _reporter];
							private _moveTimeout = diag_tickTime + 5;
							waitUntil {
								sleep 0.5;
								!alive _reporter || {getSuppression _reporter > 0.5} || {unitReady _reporter} || {(_reporter distance _coverPos) < 2.5} || {diag_tickTime > _moveTimeout}
							};
						};

						if (!alive _reporter || {getSuppression _reporter > 0.5}) exitWith {
							[] spawn {
								sleep 2;
								[] call A3E_fnc_PlayerDetection;
							};
						};

						private _sound = selectRandom (missionNamespace getvariable ["A3E_Radio_Reporting",["RadioAmbient2","RadioAmbient6","RadioAmbient8"]]);
						//sound[] = {"a3\sounds_f\sfx\radio\ambient_radio8",0.398107,1};
						[_reporter,[_sound,100,1,true,0]] remoteExec ["say3D",0];
						[_reporter,true] remoteexec ["setRandomLip",0];
						if ((missionNamespace getVariable ["A3E_Param_RadioIntercepts", 1]) >= 1 && {(diag_tickTime - (missionNamespace getVariable ["A3E_var_LastRadioChatterMsg", -999])) >= 60}) then {
							missionNamespace setVariable ["A3E_var_LastRadioChatterMsg", diag_tickTime];
							{
								if (((assignedItems _x) findIf { "radio" in (toLower _x) || {"tfar_" in (toLower _x)} || {"acre_" in (toLower _x)} }) != -1) then {
									"[Radio Intercept] Enemy radio chatter — someone is calling in a sighting!" remoteExec ["systemChat", _x, false];
								};
							} forEach ([] call A3E_fnc_GetPlayers);
						};
						if(vehicle _reporter == _reporter) then {
							//Unit is on foot, hold position and play radio animation
							[_reporter, "PATH"] remoteExec ["disableAI", _reporter];
							[_reporter,"acts_listeningtoradio_loop"] remoteExec ["playmovenow", _reporter];
							_useAnim = true;
						};
						private _reportTime = missionNamespace getvariable ["A3E_var_ReportTime",10];
						while{alive _reporter && _reportTime > 0} do {
							sleep 1;
							_reportTime = _reportTime - 1;
						};
						if (_useAnim && alive _reporter) then {
							[_reporter, "PATH"] remoteExec ["enableAI", _reporter];
						};
						if(alive _reporter && _reportTime == 0) then {
								[_reporter,false] remoteexec ["setRandomLip",0];
							if(vehicle _reporter == _reporter) then {
								if (lifeState _reporter != "INCAPACITATED") then {
									if ((animationState _reporter) in ["acts_listeningtoradio_in","acts_listeningtoradio_loop","acts_listeningtoradio_out"]) then {
										[_reporter,"acts_listeningtoradio_out"] remoteExec ["playmovenow", _reporter];
									};
									[_reporter,_player] call A3E_fnc_recordSighting;
								} else {
									[] spawn {
										sleep 2; //Small delay for other people to notice reporter died
										[] call A3E_fnc_PlayerDetection; //Refresh triggers
									};
								};
							} else {
								[_reporter,_player] call A3E_fnc_recordSighting;
							};
						} else {
							//Report was not successfull. Reset detection states
							if(vehicle _reporter == _reporter) then {
								[_reporter,false] remoteexec ["setRandomLip",0];
							};
							[] spawn {
								sleep 2; //Small delay for other people to notice reporter died
								[] call A3E_fnc_PlayerDetection; //Refresh triggers
							};
						};
					
				};
				_reported = true; //some reporting attempt was made
				breakTo "main";
			};
		};
	} foreach _knownPlayers;

} foreach _groups;

if(!_reported) then {
	//Trigger fired but script was unable to make atleast one reporting attempt. Resetting triggers for next try
	sleep 5;
	[] call A3E_fnc_PlayerDetection;
};