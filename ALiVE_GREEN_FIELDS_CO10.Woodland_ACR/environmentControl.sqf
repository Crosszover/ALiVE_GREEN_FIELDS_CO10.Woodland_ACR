/*
    Environment Control System for Arma 3
    Features:
    - Configurable time acceleration
    - Three weather modes (Vanilla/Diverse/Chaotic)
    - Niebla realista solo durante lluvia
    - Sin haze/bruma en ningún caso
*/

// =============================================  
// PARAMETER-BASED CONFIGURATION  
// =============================================  
private _timeAccel = ["TimeAcceleration"] call BIS_fnc_getParamValue;  
private _weatherMode = ["WeatherType"] call BIS_fnc_getParamValue;  

// =============================================  
// TIME ACCELERATION (DYNAMIC DAY/NIGHT CYCLE)  
// =============================================  
if (_timeAccel >= 24) then {  
    [] spawn {  
        private _dayMultiplier = 24;  // Daytime speed (longer days)  
        private _nightMultiplier = 48; // Nighttime speed (shorter nights)  

        while {true} do {  
            private _currentHour = daytime;  
            private _isDay = (_currentHour >= 6 && _currentHour < 18);  
            setTimeMultiplier (if (_isDay) then { _dayMultiplier } else { _nightMultiplier });  
            sleep 60; // Check every minute  
        };  
    };  
} else {  
    // Fixed time acceleration  
    setTimeMultiplier _timeAccel;  
};  

// =============================================  
// WEATHER SYSTEM  
// =============================================  
switch (_weatherMode) do {  
    // Vanilla (Clear/Calm) - Sin haze
    case 0: {  
        0 setOvercast 0.3;  
        0 setRain 0;  
        0 setFog [0, 0, 0];  // Niebla completamente desactivada
        0 setFog 0;          // Doble seguridad para eliminar haze
        forceWeatherChange;  
    };  

    // Diverse (Randomized) - Sin haze
    case 1: {  
        [] spawn {  
            while {true} do {  
                private _overcast = selectRandom [0.1, 0.4, 0.7];  
                private _rain = if (_overcast > 0.6) then { selectRandom [0, 0.3, 0.6] } else { 0 };  
                
                // Niebla solo si llueve y sin haze
                private _fog = if (_rain > 0.2) then { _rain * 0.5 } else { 0 };  

                60 setOvercast _overcast;  
                60 setRain _rain;  
                60 setFog [0, 0, 0];  // Elimina cualquier haze
                60 setFog _fog;        // Aplica solo niebla real
                forceWeatherChange;  
                sleep 1800; // Update every 30min  
            };  
        };  
    };  

    // Chaotic (Extreme but Realistic) - Niebla solo con lluvia y sin haze
    case 2: {
        [] spawn {
            // Initial state (no fog or haze)
            private _currentOvercast = random [0.2, 0.5, 0.8];
            private _currentRain = if (_currentOvercast > 0.65) then { random 0.5 } else { 0 };
            
            0 setOvercast _currentOvercast;
            0 setRain _currentRain;
            0 setFog [0, 0, 0]; // Elimina haze
            0 setFog 0;         // Doble seguridad
            forceWeatherChange;
            
            while {true} do {
                // Cloud progression logic
                private _nextOvercast = switch (true) do {
                    case (_currentOvercast > 0.8): { random [0.7, 0.9, 1.0] };
                    case (_currentOvercast > 0.6): { random [0.5, 0.75, 1.0] };
                    case (_currentOvercast < 0.2): { random [0.0, 0.3, 0.6] };
                    default { random [0.2, 0.6, 0.9] };
                };
                
                // Rain depends on cloud cover
                private _nextRain = if (_nextOvercast > 0.7) then {
                    if (_currentRain > 0.3) then { random [0.4, 0.8, 1.0] } 
                    else { random [0.0, 0.3, 0.7] }
                } else {
                    _currentRain * random [0.1, 0.3, 0.5]
                };
                
                // Niebla solo durante lluvia intensa (>40%) y sin haze
                private _nextFog = if (_nextRain > 0.4) then {
                    (_nextRain - 0.4) * 0.7 // Escala con la lluvia
                } else {
                    0 // Sin niebla ni haze
                };
                
                // Asegurar valores dentro de límites
                _nextOvercast = 0 max (_nextOvercast min 1);
                _nextRain = 0 max (_nextRain min 1);
                _nextFog = 0 max (_nextFog min 0.35); // Limitar niebla máxima
                
                // Transition time (10-30 minutes)
                private _transitionTime = random [600, 900, 1200];
                
                // Aplicar cambios asegurando no haya haze
                _transitionTime setOvercast _nextOvercast;
                _transitionTime setRain _nextRain;
                _transitionTime setFog [0, 0, 0]; // Eliminar haze primero
                _transitionTime setFog _nextFog;   // Aplicar niebla real
                forceWeatherChange;
                
                // Update current state
                _currentOvercast = _nextOvercast;
                _currentRain = _nextRain;
                
                // Time between weather changes (15-45 minutes)
                sleep (1200 + random 1800);
            };
        };
    };  
};  

// =============================================  
// DEBUG TOOLS  
// =============================================  
private _weatherName = ["Vanilla", "Diverse", "Chaotic"] select _weatherMode;  
systemChat format ["Environment Loaded: %1 Weather | Time Acceleration %2x", _weatherName, _timeAccel];