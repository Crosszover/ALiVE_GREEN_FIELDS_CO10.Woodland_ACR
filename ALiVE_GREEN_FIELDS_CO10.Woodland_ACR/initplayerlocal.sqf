script_unconsciousMarkerLocal = [] spawn {
	while {true} do {
		waitUntil {
			sleep 1;
			alive player &&
			player getVariable ["ACE_isUnconscious", false]
		};

		// create marker
		private _markerName = format ["%1 - unconsciousMarker", name player];
		private _marker = createMarkerLocal [_markerName, getPosATL player];
		_marker setMarkerShapeLocal "ICON";
		_marker setMarkerTypeLocal "KIA";
		_marker setMarkerColorLocal "ColorRed";
		_marker setMarkerText (format ["%1", name player]);

		waitUntil {
			sleep 1;

			!(player getVariable ["ACE_isUnconscious", false]) ||
			!(alive player)
		};

		deleteMarker _marker;
	};
};