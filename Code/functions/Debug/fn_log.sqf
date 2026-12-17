if (
	!(missionNamespace getVariable ["A3E_Debug", false])
	&& {count (missionNamespace getVariable ["A3E_DebugLogFilter", []]) == 0}
) exitWith {};

_this spawn {
	params[["_msg","No Message",[""]],["_types","General",["",[]]],["_data",[]]];
	waituntil{time>1};
	[_msg,_types,_data] remoteExec ["a3e_fnc_logMessage", 0, false];
};