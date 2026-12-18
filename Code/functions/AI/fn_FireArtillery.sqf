private["_position","_success","_mode"];
_position = [_this,0,[0,0,0],[[]]] call bis_fnc_param;
_mode = [_this,1,"HE",[""]] call bis_fnc_param;


_success = false;
{
	private _ammoList = getArtilleryAmmo [_x];
	if (count _ammoList > 0) then {
		private _selectedAmmo = _ammoList select 0;
		private _flareAmmo = "";
		if (_mode == "SMOKE") then {
			private _smokeList = _ammoList select { "smoke" in (toLower _x) };
			if (count _smokeList > 0) then {
				private _whiteIdx = _smokeList findIf { "white" in (toLower _x) };
				_selectedAmmo = _smokeList select (if (_whiteIdx != -1) then { _whiteIdx } else { 0 });
			} else {
				_selectedAmmo = "";
			};
			if (sunOrMoon < 0.5) then {
				private _flareList = _ammoList select { "flare" in (toLower _x) };
				if (count _flareList > 0) then {
					_flareAmmo = _flareList select 0;
				};
			};
		};

		if (_selectedAmmo != "" && {_position inRangeOfArtillery [[_x], _selectedAmmo]} && {alive gunner _x}) then {
			_x setVehicleAmmo 1;
			[_x, _position, _selectedAmmo, _flareAmmo, _mode] spawn {
				params ["_mortar", "_center", "_ammo", "_flare", "_fireMode"];
				private _radius = if (_fireMode == "SMOKE") then { 25 } else { a3e_var_artillery_dispersion };
				private _rounds = if (_fireMode == "SMOKE") then { 6 } else { a3e_var_artillery_rounds * A3E_Param_Artillery };
				for "_i" from 1 to _rounds do {
					private _pos = [
						(_center select 0) - _radius + (2 * random _radius),
						(_center select 1) - _radius + (2 * random _radius),
						0
					];
					_mortar commandArtilleryFire [_pos, _ammo, 1];
					sleep 3;
				};
				if (_flare != "") then {
					_mortar commandArtilleryFire [_center, _flare, 1];
				};
			};
			if (_mode != "SMOKE") then {
				[_position] spawn {
					{
						private["_group","_rotation","_pos","_fleepos"];
						_position = _this select 0;
						_group = _x;
						if((side _group) == A3E_VAR_Side_Opfor  || (side _group) == A3E_VAR_Side_Ind ) then {
							if((((units _group) select 0) distance _position)<a3e_var_artillery_fleeingDistance) then {
								_pos = getposATL((units _x) select 0);
								_rotation = [_position,getposATL((units _group) select 0)] call bis_fnc_DirTo;
								_fleepos = [(_pos select 0)+sin(_rotation)*2*a3e_var_artillery_fleeingDistance,(_pos select 1)+cos(_rotation)*2*a3e_var_artillery_fleeingDistance,0];
								[_group,_fleepos] spawn a3e_fnc_Flee;
							};
						};
					} foreach AllGroups;	
				};
			};
			_success = true;
		} else {
			if(a3e_debug_artillery) then {
				player sidechat format["Arti %1 is out of range (Distance %2)",_x,_x distance _position];
			};
		};
	};
	if(_success) exitwith {};
} foreach a3e_var_artillery_units;

_success;