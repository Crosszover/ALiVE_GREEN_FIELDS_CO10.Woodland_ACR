// =====================================================
// OPFOR REWARD SYSTEM - ADAPTADO DESDE SCRIPT FUNCIONAL
// =====================================================

// Global variables
KILL_STREAKS = createHashMap;  // Player killstreak tracking

// Function to add funds to OPFOR team
fnc_addOpforFunds = {
    params ["_amount"];
    
    if (isServer) then {
        // Obtener fondos actuales de OPFOR
        private _currentFunds = TEAM_FUNDS get east;
        
        // Añadir nueva cantidad
        private _newFunds = _currentFunds + _amount;
        TEAM_FUNDS set [east, _newFunds];
        publicVariable "TEAM_FUNDS";
        
        // Notificar a jugadores OPFOR
        {
            if (side _x == east && isPlayer _x) then {
                [format ["OPFOR +$%1", _amount]] remoteExec ["systemChat", _x];
            };
        } forEach allPlayers;
    };
};

// Function to calculate distance bonus
fnc_getDistanceBonus = {
    params ["_distance"];
    private _bonus = 0;
    switch (true) do {
        case (_distance >= 500): { _bonus = 100 };
        case (_distance >= 300): { _bonus = 50 };
        case (_distance >= 200): { _bonus = 25 };
    };
    _bonus
};

// Entity Killed Event Handler
addMissionEventHandler ["EntityKilled", {
    params ["_killed", "_killer", "_instigator"];
    
    if (isNull _instigator) then {_instigator = _killer};
    
    // OPFOR mata a BLUFOR o INDEPENDENT
    private _playerSide = east;      // OPFOR
    private _enemySides = [west, resistance];  // BLUFOR y INDEPENDENT
    
    if (!isNull _instigator && 
        {side group _instigator == _playerSide} && 
        {side group _killed in _enemySides}) then {
        
        private _baseReward = switch (true) do {
            case (_killed isKindOf "CAManBase"): { 100 };
            case (_killed isKindOf "Car"): { 200 };
            case (_killed isKindOf "Tank"): { 500 };
            case (_killed isKindOf "Air"): { 1000 };
            default { 50 };
        };
        
        // Bonus system
        if (_killed isKindOf "CAManBase" && isPlayer _instigator) then {
            private _killDistance = round(_instigator distance _killed);
            private _distanceBonus = [_killDistance] call fnc_getDistanceBonus;
            
            private _playerUID = getPlayerUID _instigator;
            private _currentStreak = KILL_STREAKS getOrDefault [_playerUID, 0];
            KILL_STREAKS set [_playerUID, _currentStreak + 1];
            
            private _streakBonus = 0;
            if ((_currentStreak + 1) mod 3 == 0) then {
                _streakBonus = 100;
                [format ["Killstreak! +$%1", _streakBonus]] remoteExec ["systemChat", _instigator];
            };
            
            _baseReward = _baseReward + _distanceBonus + _streakBonus;
            
            // Silent streak reset
            [_playerUID] spawn {
                params ["_uid"];
                sleep 30;
                KILL_STREAKS set [_uid, 0];
            };
            
            // Natural message
            private _message = if (_killDistance >= 200) then {
                format ["Target eliminated at %1m. +$%2", _killDistance, _baseReward];
            } else {
                format ["Target eliminated. +$%1", _baseReward];
            };
            
            [_message] remoteExec ["systemChat", _instigator];
        } else {
            // Simple message for vehicles
            private _vehicleType = switch (true) do {
                case (_killed isKindOf "Car"): { "vehicle" };
                case (_killed isKindOf "Tank"): { "tank" };
                case (_killed isKindOf "Air"): { "aircraft" };
                default { "target" };
            };
            
            // Mensaje para todos los OPFOR
            {
                if (side _x == east && isPlayer _x) then {
                    [format ["%1 destroyed. +$%2", _vehicleType, _baseReward]] remoteExec ["systemChat", _x];
                };
            } forEach allPlayers;
        };
        
        // Add funds for all kills, including AI kills
        [_baseReward] call fnc_addOpforFunds;
    };
}];

// Publish functions
publicVariable "fnc_addOpforFunds";
publicVariable "fnc_getDistanceBonus";

// Initialize the system
[] spawn {
    {
        if (side _x == east && isPlayer _x) then {
            ["OPFOR kill rewards system initialized."] remoteExec ["systemChat", _x];
        };
    } forEach allPlayers;
};