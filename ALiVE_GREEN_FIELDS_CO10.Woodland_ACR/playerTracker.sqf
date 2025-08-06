/*
    Script de Tracking de Jugadores Humanos - Arma 3
    
    Descripción: Este script crea marcadores en el mapa para trackear la posición
    de todos los jugadores humanos en tiempo real.
    
    Instrucciones:
    1. Guarda este archivo como "playerTracker.sqf"
    2. Ejecuta con: execVM "playerTracker.sqf";
    3. Para detener el tracking, usa: playerTrackingActive = false;
*/

// Variable global para controlar el tracking
playerTrackingActive = true;

// Función para crear/actualizar marcadores de jugadores
fnc_updatePlayerMarkers = {
    private _allPlayers = allPlayers;
    
    {
        private _player = _x;
        private _playerName = name _player;
        private _playerPos = getPos _player;
        private _markerName = format["player_marker_%1", getPlayerUID _player];
        
        // Solo procesar jugadores humanos vivos
        if (isPlayer _player && alive _player) then {
            
            // Crear marcador si no existe
            if (getMarkerType _markerName == "") then {
                createMarker [_markerName, _playerPos];
                _markerName setMarkerType "mil_dot";
                _markerName setMarkerColor "ColorRed";
                _markerName setMarkerSize [0.8, 0.8];
                _markerName setMarkerText _playerName;
            } else {
                // Actualizar posición del marcador existente
                _markerName setMarkerPos _playerPos;
                _markerName setMarkerText _playerName;
            };
            
            // Cambiar color según el estado del jugador
            if (vehicle _player != _player) then {
                _markerName setMarkerColor "ColorOrange"; // En vehículo
            } else {
                _markerName setMarkerColor "ColorRed";  // A pie
            };
            
        } else {
            // Eliminar marcador si el jugador está muerto o desconectado
            if (getMarkerType _markerName != "") then {
                deleteMarker _markerName;
            };
        };
        
    } forEach _allPlayers;
};

// Función para limpiar todos los marcadores de jugadores
fnc_cleanupPlayerMarkers = {
    {
        private _markerName = format["player_marker_%1", getPlayerUID _x];
        if (getMarkerType _markerName != "") then {
            deleteMarker _markerName;
        };
    } forEach allPlayers;
};

// Bucle principal de tracking
[] spawn {
    while {playerTrackingActive} do {
        call fnc_updatePlayerMarkers;
        sleep 2; // Actualizar cada 2 segundos
    };
    
    // Limpiar marcadores al terminar
    call fnc_cleanupPlayerMarkers;
    systemChat "Player tracking desactivado";
};

systemChat "Player tracking activado - Usa 'playerTrackingActive = false;' para detener";

/*
    COMANDOS ADICIONALES:
    
    // Para cambiar la frecuencia de actualización (en segundos)
    playerTrackingUpdateRate = 1; // Actualizar cada 1 segundo
    
    // Para mostrar solo jugadores de un lado específico
    playerTrackingShowOnlySide = west; // Solo lado BLUFOR
    
    // Para mostrar distancia al jugador local
    playerTrackingShowDistance = true;
*/

// Versión avanzada con configuraciones adicionales
fnc_updatePlayerMarkersAdvanced = {
    private _allPlayers = allPlayers;
    private _localPlayer = player;
    
    {
        private _player = _x;
        private _playerName = name _player;
        private _playerPos = getPos _player;
        private _markerName = format["player_marker_%1", getPlayerUID _player];
        
        // Filtrar por lado si está configurado
        private _showPlayer = true;
        if (!isNil "playerTrackingShowOnlySide") then {
            _showPlayer = (side _player == playerTrackingShowOnlySide);
        };
        
        // Solo procesar jugadores humanos vivos del lado correcto
        if (isPlayer _player && alive _player && _showPlayer && _player != _localPlayer) then {
            
            // Calcular distancia si está habilitado
            private _markerText = _playerName;
            if (!isNil "playerTrackingShowDistance" && playerTrackingShowDistance) then {
                private _distance = _localPlayer distance _player;
                _markerText = format["%1 (%2m)", _playerName, round _distance];
            };
            
            // Crear marcador si no existe
            if (getMarkerType _markerName == "") then {
                createMarker [_markerName, _playerPos];
                _markerName setMarkerType "mil_dot";
                _markerName setMarkerSize [0.8, 0.8];
            };
            
            // Actualizar marcador
            _markerName setMarkerPos _playerPos;
            _markerName setMarkerText _markerText;
            
            // Establecer color según el lado
            switch (side _player) do {
                case west: { _markerName setMarkerColor "ColorBlue"; };
                case east: { _markerName setMarkerColor "ColorRed"; };
                case independent: { _markerName setMarkerColor "ColorGreen"; };
                case civilian: { _markerName setMarkerColor "ColorWhite"; };
                default { _markerName setMarkerColor "ColorYellow"; };
            };
            
        } else {
            // Eliminar marcador si no cumple condiciones
            if (getMarkerType _markerName != "") then {
                deleteMarker _markerName;
            };
        };
        
    } forEach _allPlayers;
};