// buymenuopfor.sqf - Menú gráfico con sistema de preview nativo de Arma 3
// MODIFICADO para integrarse con Team Funds Manager


[] spawn {
    waitUntil {!isNull player && time > 1};
    
    // Verificar que existe el marcador base_opfor
    if !(markerPos "base_opfor" isEqualTo [0,0,0]) then {
        //systemChat "OPFOR Purchase System Initialized";
    } else {
        systemChat "ERROR: Marker 'base_opfor' not found! Purchase system disabled";
        // Deshabilitar todo el sistema si no hay marcador
        PM_unitCategories = [];
    };
};


// ==============================================
// FUNCIONES DE COMPRA INTEGRADAS
// ==============================================

PM_buyInfantry = {
    params ["_unitData"];
    private _classname = _unitData select 0;
    private _cost = _unitData select 2;
    private _side = east;
    private _player = player;

    // Verificar fondos usando Team Funds Manager
    private _currentFunds = [_side] call fnc_getTeamFunds;
    if (_cost > _currentFunds) exitWith {
        systemChat format ["Error: Not enough funds. Needed: $%1, Available: $%2", _cost, _currentFunds];
        false
    };

    // Obtener posición segura
    private _spawnPos = [getMarkerPos "base_opfor", 10, 20] call PM_spawnUnitSafe;

    // Crear la unidad remotamente en el servidor
    [_classname, _spawnPos, group _player, name _player] remoteExecCall ["PM_createRemoteUnit", 2];

    // Gastar los fondos
    //private _success = [_side, _cost, format["Purchased infantry: %1", _classname]] call fnc_spendTeamFunds;
    
    if (_success select 0) then {
        // Mensaje de confirmación
        private _unitName = getText (configFile >> "CfgVehicles" >> _classname >> "displayName");
        private _message = format ["You have recruited: %1\nRemaining funds: %2", _unitName, ([_side] call fnc_getTeamFunds)];
        [_message, "hint", clientOwner] remoteExecCall ["BIS_fnc_MP", clientOwner];
        playSound "FD_Finish_F";
        systemChat format ["Unit %1 added to your group", _unitName];
        true
    } else {
        systemChat "Error: Could not complete purchase transaction";
        false
    };
};

// Función remota para crear unidad - CORREGIDA
PM_createRemoteUnit = {
    params ["_classname", "_pos", "_group", "_playerName"];
    
    // Validación exhaustiva de parámetros
    if (!isServer) exitWith {
        diag_log "[ERROR] PM_createRemoteUnit: Function must run on server";
    };
    
    if (isNil "_classname" || {_classname == ""}) exitWith {
        diag_log "[ERROR] PM_createRemoteUnit: Invalid classname";
        [format["Error: Invalid unit class: %1", _classname], "systemChat"] remoteExec ["BIS_fnc_MP", 0];
    };
    
    if (isNil "_pos" || {_pos isEqualTo [0,0,0]}) exitWith {
        diag_log "[ERROR] PM_createRemoteUnit: Invalid position";
        ["Error: Invalid spawn position", "systemChat"] remoteExec ["BIS_fnc_MP", 0];
    };
    
    if (isNil "_group" || {isNull _group}) exitWith {
        diag_log "[ERROR] PM_createRemoteUnit: Invalid group";
        ["Error: Invalid group", "systemChat"] remoteExec ["BIS_fnc_MP", 0];
    };

    // Verificar que la clase existe en el config
    if (!isClass (configFile >> "CfgVehicles" >> _classname)) exitWith {
        diag_log format ["[ERROR] PM_createRemoteUnit: Class %1 does not exist in config", _classname];
        [format["Error: Unit class %1 not found", _classname], "systemChat"] remoteExec ["BIS_fnc_MP", 0];
    };

    // Debug detallado
    diag_log format ["[DEBUG] PM_createRemoteUnit: Creating unit %1 at %2 for group %3", _classname, _pos, _group];
    
    // Crear la unidad con validación paso a paso
    private _unit = objNull;
    
    try {
        _unit = _group createUnit [_classname, _pos, [], 0, "NONE"];
    } catch {
        diag_log format ["[ERROR] PM_createRemoteUnit: Exception during unit creation: %1", _exception];
        ["Error: Failed to create unit (exception)", "systemChat"] remoteExec ["BIS_fnc_MP", 0];
    };
    
    if (isNull _unit) exitWith {
        diag_log "[ERROR] PM_createRemoteUnit: Unit creation returned null";
        ["Error: Unit creation failed", "systemChat"] remoteExec ["BIS_fnc_MP", 0];
    };
    
    // Configuración básica de la unidad
    try {
        _unit setDir (random 360);
        _unit setSkill 0.5;
        _unit doFollow leader _group;
        
        // Evento de limpieza
        _unit addEventHandler ["Killed", {
            params ["_unit"];
            if (!isNull _unit) then {
                [_unit] spawn {
                    params ["_deadUnit"];
                    sleep 5; // Esperar antes de eliminar
                    if (!isNull _deadUnit) then {
                        deleteVehicle _deadUnit;
                        diag_log format ["[CLEANUP] Unit deleted: %1", typeOf _deadUnit];
                    };
                };
            };
        }];
        
        // Notificación de éxito
        private _unitName = getText (configFile >> "CfgVehicles" >> _classname >> "displayName");
        [format["Unit successfully created: %1", _unitName], "systemChat"] remoteExec ["BIS_fnc_MP", 0];
        diag_log format ["[SUCCESS] Unit created: %1 (%2)", _unitName, _classname];
        
    } catch {
        diag_log format ["[ERROR] PM_createRemoteUnit: Exception during unit configuration: %1", _exception];
        ["Error: Unit created but configuration failed", "systemChat"] remoteExec ["BIS_fnc_MP", 0];
    };
};

// ======================================================
// FUNCIÓN PM_buyVehicle - CORREGIDA (SOLO VALIDACIÓN)
// ======================================================

PM_buyVehicle = {
    params ["_unitData"];
    private _classname = _unitData select 0;
    private _cost = _unitData select 2;
    private _side = east;
    private _player = player;

    // Verificación inicial de fondos
    private _currentFunds = [_side] call fnc_getTeamFunds;
    if (_cost > _currentFunds) exitWith {
        systemChat format ["Error: Not enough funds. Needed: $%1, Available: $%2", _cost, _currentFunds];
        false
    };

    // Obtener posición segura
    private _spawnPos = [getMarkerPos "base_opfor", 20, 40, 10, 0, 1, 0] call BIS_fnc_findSafePos;
    if (_spawnPos isEqualTo []) then {
        _spawnPos = getMarkerPos "base_opfor" getPos [20, random 360];
    };
    _spawnPos set [2, 0];

    // Enviar solicitud al servidor - no verificar el valor de retorno de remoteExecCall
    [_classname, _spawnPos, name _player, _cost, _side, clientOwner] remoteExecCall ["PM_createRemoteVehicle", 2];
    
    systemChat "Vehicle purchase request sent. Processing...";
    true
};

// ======================================================
// FUNCIÓN PM_createRemoteVehicle - SIN HINT
// ======================================================

PM_buyVehicle = {
    params ["_unitData"];
    private _classname = _unitData select 0;
    private _cost = _unitData select 2;
    private _side = east;
    private _player = player;

    // Obtener posición segura
    private _spawnPos = [getMarkerPos "base_opfor", 20, 40, 10, 0, 1, 0] call BIS_fnc_findSafePos;
    if (_spawnPos isEqualTo []) then {
        _spawnPos = getMarkerPos "base_opfor" getPos [20, random 360];
    };
    _spawnPos set [2, 0];

    // Enviar solicitud al servidor SIN gestión de fondos
    [_classname, _spawnPos, name _player] remoteExecCall ["PM_createRemoteVehicle", 2];
    true
};

PM_createRemoteVehicle = {
    params ["_classname", "_pos", "_playerName"];
    
    if (!isServer) exitWith {
        diag_log "[ERROR] PM_createRemoteVehicle: Must run on server";
    };
    
    // Validación básica
    if (!isClass (configFile >> "CfgVehicles" >> _classname)) exitWith {
        diag_log format ["[ERROR] Invalid vehicle class: %1", _classname];
    };

    // Crear vehículo (sin verificación de fondos)
    private _vehicle = createVehicle [_classname, _pos, [], 0, "CAN_COLLIDE"];
    if (isNull _vehicle) exitWith {
        diag_log "[ERROR] Vehicle creation failed";
    };

    // Configuración básica
    _vehicle setDir (random 360);
    _vehicle setPosATL [_pos select 0, _pos select 1, 0];
    _vehicle setVehicleLock "UNLOCKED";
    
    // Notificación
    private _vehicleName = getText (configFile >> "CfgVehicles" >> _classname >> "displayName");
    private _message = format ["%1 ha desplegado: %2", _playerName, _vehicleName];
    [_message, "systemChat"] remoteExec ["BIS_fnc_MP", 0];
};

PM_spawnUnitSafe = {
    params ["_center", "_minDist", "_maxDist"];
    
    private _attempts = 0;
    private _maxAttempts = 20;
    private _safePos = [];
    
    while {_attempts < _maxAttempts && _safePos isEqualTo []} do {
        private _angle = random 360;
        private _distance = _minDist + (random (_maxDist - _minDist));
        private _testPos = _center getPos [_distance, _angle];
        
        // Asegurarse de que la posición está al nivel del suelo
        _testPos set [2, 0]; // Forzar altura 0
        
        // Verificar que la posición es segura
        if (!surfaceIsWater _testPos) then {
            private _flatPos = _testPos isFlatEmpty [
                5,            // Radio de verificación
                0,            // Modo (0 = terreno plano)
                0.5,          // Máxima inclinación permitida (más tolerante)
                5,            // Distancia de verificación
                0,            // No ignorar objetos
                false,        // No solo orilla
                objNull      // Objeto a ignorar (ninguno)
            ];
            
            if (_flatPos isNotEqualTo []) then {
                // Asegurar altura correcta sobre el terreno
                _flatPos set [2, 0];
                _safePos = ASLToATL (_flatPos);
                
                // Verificación final de seguridad
                if (count (nearestObjects [_safePos, ["All"], 2]) > 0) then {
                    _safePos = []; // Posición ocupada, intentar de nuevo
                };
            };
        };
        
        _attempts = _attempts + 1;
    };
    
    // Fallback seguro si no se encuentra posición ideal
    if (_safePos isEqualTo []) then {
        _safePos = [_center, _minDist, _maxDist, 5, 0, 0.5, 0] call BIS_fnc_findSafePos;
        diag_log "[WARNING] Using BIS_fnc_findSafePos as fallback";
    };
    
    // Asegurar altura final correcta
    _safePos set [2, 0];
    _safePos = ASLToATL (_safePos);
    
    diag_log format ["[DEBUG] Spawn position selected: %1", _safePos];
    _safePos
};

// ==============================================
// ==============================================

[] spawn {
    waitUntil {!isNull player && time > 1};
    
    // No añadir acción al jugador, solo inicializar el sistema
    systemChat "OPFOR Purchase System Initialized";
};

// Variables globales
PM_currentUnitIndex = -1;
PM_selectedUnit = [];
PM_unitCategories = ["Infantry", "Light Vehicles", "Heavy Vehicles", "Air Assets"];

// Función para obtener información detallada de la unidad
PM_getUnitInfo = {
    params ["_unitData", "_category"];
    
    private _info = "";
    private _classname = "";
    private _displayName = "";
    private _cost = 0;
    
    _classname = _unitData select 0;
    _cost = _unitData select 2;
    _displayName = getText (configFile >> "CfgVehicles" >> _classname >> "displayName");
    
    _info = format ["<t size='1.2' color='#67D5FF'>%1</t><br/>", _displayName];
    _info = _info + format ["<t size='1.1' color='#FFD700'>Cost: $%1</t><br/><br/>", _cost];
    
    // Información adicional según el tipo
    if (_category == "Infantry") then {
        private _weapons = getArray (configFile >> "CfgVehicles" >> _classname >> "weapons");
        if (count _weapons > 0) then {
            _info = _info + "<t size='1.0' color='#FFFFFF'>Primary Equipment:</t><br/>";
            {
                private _weaponName = getText (configFile >> "CfgWeapons" >> _x >> "displayName");
                if (_weaponName != "" && _weaponName != "Throw" && _weaponName != "Put") then {
                    _info = _info + format ["<t size='0.9' color='#CCCCCC'>• %1</t><br/>", _weaponName];
                };
            } forEach (_weapons select [0, 4]); // Mostrar solo las primeras 4 armas
        };
        
        // Información de facción
        private _faction = getText (configFile >> "CfgVehicles" >> _classname >> "faction");
        private _factionName = getText (configFile >> "CfgFactionClasses" >> _faction >> "displayName");
        if (_factionName != "") then {
            _info = _info + format ["<t size='0.9' color='#AAAAAA'>Faction: %1</t><br/>", _factionName];
        };
    } else {
        // Para vehículos, mostrar información técnica
        private _maxSpeed = getNumber (configFile >> "CfgVehicles" >> _classname >> "maxSpeed");
        private _armor = getNumber (configFile >> "CfgVehicles" >> _classname >> "armor");
        private _fuelCapacity = getNumber (configFile >> "CfgVehicles" >> _classname >> "fuelCapacity");
        private _transportSoldier = getNumber (configFile >> "CfgVehicles" >> _classname >> "transportSoldier");
        
        _info = _info + "<t size='1.0' color='#FFFFFF'>Specifications:</t><br/>";
        
        if (_maxSpeed > 0) then {
            _info = _info + format ["<t size='0.9' color='#CCCCCC'>• Max Speed: %1 km/h</t><br/>", round _maxSpeed];
        };
        if (_armor > 0) then {
            _info = _info + format ["<t size='0.9' color='#CCCCCC'>• Armor: %1</t><br/>", round _armor];
        };
        if (_fuelCapacity > 0) then {
            _info = _info + format ["<t size='0.9' color='#CCCCCC'>• Fuel Capacity: %1L</t><br/>", round _fuelCapacity];
        };
        if (_transportSoldier > 0) then {
            _info = _info + format ["<t size='0.9' color='#CCCCCC'>• Passenger Seats: %1</t><br/>", _transportSoldier];
        };
    };
    
    _info
};

// Función para obtener fondos actuales del equipo OPFOR
PM_getCurrentFunds = {
    private _side = east; // OPFOR
    private _funds = [_side] call fnc_getTeamFunds;
    _funds
};

// Función para actualizar el display de fondos
PM_updateFundsDisplay = {
    params ["_display"];
    
    private _currentFunds = call PM_getCurrentFunds;
    
    // Buscar y actualizar el control de fondos en el menú principal
    private _fundsControl = _display displayCtrl 2000; // ID específico para fondos
    if (!isNull _fundsControl) then {
        _fundsControl ctrlSetStructuredText parseText format [
            "<t size='1.1' shadow='1' color='#FFD700'>Available Funds: $%1</t>", 
            _currentFunds
        ];
        _fundsControl ctrlCommit 0;
    };
};

// Función para actualizar estados de botones después de compra
PM_updateButtonStates = {
    params ["_display", "_category"];
    
    private _currentFunds = call PM_getCurrentFunds;
    
    // Obtener unidades según categoría
    private _units = [];
    switch (_category) do {
        case "Infantry": { _units = OPFOR_ALL_UNITS; };
        case "Light Vehicles": { _units = OPFOR_ALL_VEHICLES select {(_x select 2) < 1500}; };
        case "Heavy Vehicles": { _units = OPFOR_ALL_VEHICLES select {(_x select 2) >= 1500}; };
        case "Air Assets": { _units = OPFOR_ALL_AIR + [["CUP_C_Tractor_CIV", "", 200]]; };
    };
    
    // Actualizar colores de botones según fondos disponibles
    for "_i" from 3000 to (3000 + count _units - 1) do {
        private _button = _display displayCtrl _i;
        if (!isNull _button) then {
            private _unitData = _button getVariable "unitData";
            if (!isNil "_unitData") then {
                private _cost = _unitData select 2;
                
                if (_cost <= _currentFunds) then {
                    _button ctrlSetTextColor [1,1,1,1];
                    _button ctrlSetBackgroundColor [0,0.25,0.4,0.7];
                } else {
                    _button ctrlSetTextColor [0.5,0.5,0.5,1];
                    _button ctrlSetBackgroundColor [0.3,0,0,0.7];
                };
                _button ctrlCommit 0;
            };
        };
    };
    
    // Actualizar botón de compra si hay una unidad seleccionada
    private _buyButton = _display displayCtrl 1002;
    if (!isNull _buyButton && count PM_selectedUnit > 0) then {
        private _cost = PM_selectedUnit select 2;
        if (_cost <= _currentFunds) then {
            _buyButton ctrlEnable true;
            _buyButton ctrlSetTextColor [1,1,1,1];
            _buyButton ctrlSetBackgroundColor [0,0.5,0,0.8];
        } else {
            _buyButton ctrlEnable false;
            _buyButton ctrlSetTextColor [0.5,0.5,0.5,1];
            _buyButton ctrlSetBackgroundColor [0.2,0.2,0.2,0.8];
        };
        _buyButton ctrlCommit 0;
    };
};

// Función para abrir el menú principal
PM_openMainMenu = {
    disableSerialization;
    private _display = findDisplay 46 createDisplay "RscDisplayEmpty";
    
    private _currentFunds = call PM_getCurrentFunds;
    
    // Fondo
    private _bg = _display ctrlCreate ["RscText", -1];
    _bg ctrlSetPosition [safezoneX, safezoneY, safezoneW, safezoneH];
    _bg ctrlSetBackgroundColor [0,0,0,0.7];
    _bg ctrlCommit 0;
    
    // Contenedor principal
    private _container = _display ctrlCreate ["RscText", -1];
    _container ctrlSetPosition [
        safezoneX + safezoneW * 0.2, 
        safezoneY + safezoneH * 0.15, 
        safezoneW * 0.6, 
        safezoneH * 0.7
    ];
    _container ctrlSetBackgroundColor [0.1,0.1,0.1,0.9];
    _container ctrlSetTextColor [0,0.3,0.6,1];
    _container ctrlCommit 0;
    
    // Título
    private _title = _display ctrlCreate ["RscText", -1];
    _title ctrlSetPosition [
        safezoneX + safezoneW * 0.2, 
        safezoneY + safezoneH * 0.15, 
        safezoneW * 0.6, 
        safezoneH * 0.06
    ];
    _title ctrlSetText "OPFOR UNIT PURCHASE SYSTEM";
    _title ctrlSetTextColor [0.67,0.85,1,1];
    _title ctrlSetFontHeight 0.05;
    _title ctrlSetFont "PuristaBold";
    _title ctrlCommit 0;
    
    // Mostrar fondos disponibles
    private _fundsText = _display ctrlCreate ["RscStructuredText", -1];
    _fundsText ctrlSetPosition [
        safezoneX + safezoneW * 0.25, 
        safezoneY + safezoneH * 0.22, 
        safezoneW * 0.5, 
        safezoneH * 0.05
    ];
    _fundsText ctrlSetStructuredText parseText format [
        "<t size='1.2' shadow='1' color='#FFD700'>Available Funds: $%1</t>", 
        _currentFunds
    ];
    _fundsText ctrlCommit 0;
    
    // Botones por categoría
    private _buttonHeight = safezoneH * 0.07;
    private _buttonWidth = safezoneW * 0.5;
    private _spacing = safezoneH * 0.015;
    private _startY = safezoneY + safezoneH * 0.28;
    
    {
        private _category = _x;
        private _button = _display ctrlCreate ["RscButton", -1];
        _button ctrlSetPosition [
            safezoneX + safezoneW * 0.25, 
            _startY + (_forEachIndex * (_buttonHeight + _spacing)), 
            _buttonWidth, 
            _buttonHeight
        ];
        _button ctrlSetText _category;
        _button ctrlSetFontHeight 0.04;
        _button ctrlSetFont "PuristaBold";
        _button ctrlSetTextColor [1,1,1,1];
        _button ctrlSetBackgroundColor [0,0.2,0.4,0.8];
        
        _button ctrlAddEventHandler ["ButtonClick", {
            _category = ctrlText (_this select 0);
            [_category] call PM_openCategoryMenu;
        }];
        
        _button ctrlCommit 0;
    } forEach PM_unitCategories;
    
    // Botón de salir
    private _exitButton = _display ctrlCreate ["RscButton", -1];
    _exitButton ctrlSetPosition [
        safezoneX + safezoneW * 0.25, 
        _startY + ((count PM_unitCategories) * (_buttonHeight + _spacing)) + _spacing, 
        _buttonWidth, 
        _buttonHeight
    ];
    _exitButton ctrlSetText "EXIT";
    _exitButton ctrlSetFontHeight 0.04;
    _exitButton ctrlSetFont "PuristaBold";
    _exitButton ctrlSetTextColor [1,1,1,1];
    _exitButton ctrlSetBackgroundColor [0.4,0,0,0.8];
    _exitButton ctrlAddEventHandler ["ButtonClick", {
        ctrlParent (_this select 0) closeDisplay 0;
    }];
    _exitButton ctrlCommit 0;
};

// Función para abrir menú de categoría específica con preview nativo
PM_openCategoryMenu = {
    params ["_category"];
    PM_lastCategory = _category;
    PM_selectedUnit = [];
    
    disableSerialization;
    private _display = findDisplay 46 createDisplay "RscDisplayEmpty";
    
    private _currentFunds = call PM_getCurrentFunds;
    
    // Fondo
    private _bg = _display ctrlCreate ["RscText", -1];
    _bg ctrlSetPosition [safezoneX, safezoneY, safezoneW, safezoneH];
    _bg ctrlSetBackgroundColor [0,0,0,0.7];
    _bg ctrlCommit 0;
    
    // Contenedor principal
    private _container = _display ctrlCreate ["RscText", -1];
    _container ctrlSetPosition [
        safezoneX + safezoneW * 0.05, 
        safezoneY + safezoneH * 0.1, 
        safezoneW * 0.9, 
        safezoneH * 0.8
    ];
    _container ctrlSetBackgroundColor [0.1,0.1,0.1,0.9];
    _container ctrlCommit 0;
    
    // Título
    private _title = _display ctrlCreate ["RscText", -1];
    _title ctrlSetPosition [
        safezoneX + safezoneW * 0.05, 
        safezoneY + safezoneH * 0.1, 
        safezoneW * 0.9, 
        safezoneH * 0.06
    ];
    _title ctrlSetText format ["OPFOR %1", _category];
    _title ctrlSetTextColor [0.67,0.85,1,1];
    _title ctrlSetFontHeight 0.05;
    _title ctrlSetFont "PuristaBold";
    _title ctrlCommit 0;
    
    // Mostrar fondos disponibles con ID específico para poder actualizarlo
    private _fundsText = _display ctrlCreate ["RscStructuredText", 2000];
    _fundsText ctrlSetPosition [
        safezoneX + safezoneW * 0.07, 
        safezoneY + safezoneH * 0.17, 
        safezoneW * 0.3, 
        safezoneH * 0.05
    ];
    _fundsText ctrlSetStructuredText parseText format [
        "<t size='1.1' shadow='1' color='#FFD700'>Available Funds: $%1</t>", 
        _currentFunds
    ];
    _fundsText ctrlCommit 0;
    
    // Obtener unidades según categoría
    private _units = [];
    switch (_category) do {
        case "Infantry": { _units = OPFOR_ALL_UNITS; };
        case "Light Vehicles": { _units = OPFOR_ALL_VEHICLES select {(_x select 2) < 1500}; };
        case "Heavy Vehicles": { _units = OPFOR_ALL_VEHICLES select {(_x select 2) >= 1500}; };
        case "Air Assets": { _units = OPFOR_ALL_AIR + [["CUP_C_Tractor_CIV", "", 200]]; };
    };
    
    // Panel izquierdo - Lista de unidades
    private _leftPanel = _display ctrlCreate ["RscText", -1];
    _leftPanel ctrlSetPosition [
        safezoneX + safezoneW * 0.07, 
        safezoneY + safezoneH * 0.23, 
        safezoneW * 0.35, 
        safezoneH * 0.6
    ];
    _leftPanel ctrlSetBackgroundColor [0.05,0.05,0.05,0.8];
    _leftPanel ctrlCommit 0;
    
    // Panel derecho - Preview y información
    private _rightPanel = _display ctrlCreate ["RscText", -1];
    _rightPanel ctrlSetPosition [
        safezoneX + safezoneW * 0.45, 
        safezoneY + safezoneH * 0.23, 
        safezoneW * 0.47, 
        safezoneH * 0.6
    ];
    _rightPanel ctrlSetBackgroundColor [0.05,0.05,0.05,0.8];
    _rightPanel ctrlCommit 0;
    
    // PREVIEW NATIVO DE ARMA 3 - RscPicture con código especial
    private _previewArea = _display ctrlCreate ["RscPicture", 1000];
    _previewArea ctrlSetPosition [
        safezoneX + safezoneW * 0.47, 
        safezoneY + safezoneH * 0.25, 
        safezoneW * 0.43, 
        safezoneH * 0.3
    ];
    _previewArea ctrlSetText "#(argb,512,512,1)color(0.1,0.1,0.1,1)"; // Fondo por defecto
    _previewArea ctrlCommit 0;
    
    // Información de la unidad
    private _infoArea = _display ctrlCreate ["RscStructuredText", 1001];
    _infoArea ctrlSetPosition [
        safezoneX + safezoneW * 0.47, 
        safezoneY + safezoneH * 0.57, 
        safezoneW * 0.43, 
        safezoneH * 0.13
    ];
    _infoArea ctrlSetBackgroundColor [0.02,0.02,0.02,0.8];
    _infoArea ctrlSetStructuredText parseText "<t size='1.0' color='#FFFFFF' align='center'>Select a unit to view details</t>";
    _infoArea ctrlCommit 0;
    
    // Botón de compra (inicialmente deshabilitado)
    private _buyButton = _display ctrlCreate ["RscButton", 1002];
    _buyButton ctrlSetPosition [
        safezoneX + safezoneW * 0.47, 
        safezoneY + safezoneH * 0.72, 
        safezoneW * 0.2, 
        safezoneH * 0.06
    ];
    _buyButton ctrlSetText "PURCHASE";
    _buyButton ctrlSetFontHeight 0.04;
    _buyButton ctrlSetFont "PuristaBold";
    _buyButton ctrlSetTextColor [0.5,0.5,0.5,1];
    _buyButton ctrlSetBackgroundColor [0.2,0.2,0.2,0.8];
    _buyButton ctrlEnable false;
    _buyButton ctrlCommit 0;
    
    // Crear lista scrolleable de unidades
    private _buttonHeight = safezoneH * 0.03;
    private _buttonWidth = safezoneW * 0.33;
    private _startY = safezoneY + safezoneH * 0.25;
    private _spacing = safezoneH * 0.005;
    
    private _scrollLimit = 18;
    private _needScroll = count _units > _scrollLimit;
    
    private _listContainer = _display;
    if (_needScroll) then {
        private _controlsGroup = _display ctrlCreate ["RscControlsGroup", -1];
        _controlsGroup ctrlSetPosition [
            safezoneX + safezoneW * 0.08,
            _startY,
            _buttonWidth + safezoneW * 0.01,
            safezoneH * 0.56
        ];
        _controlsGroup ctrlCommit 0;
        _listContainer = _controlsGroup;
    };
    
    {
        private _unitData = _x;
        private _classname = _unitData select 0;
        private _cost = _unitData select 2;
        private _displayName = getText (configFile >> "CfgVehicles" >> _classname >> "displayName");
        
        // Usar IDs únicos para poder actualizar botones después de compras
        private _button = _listContainer ctrlCreate ["RscButton", 3000 + _forEachIndex];
        private _yPos = if (_needScroll) then {
            _forEachIndex * (_buttonHeight + _spacing)
        } else {
            _startY + (_forEachIndex * (_buttonHeight + _spacing))
        };
        
        _button ctrlSetPosition [
            if (_needScroll) then {0} else {safezoneX + safezoneW * 0.08},
            _yPos,
            _buttonWidth,
            _buttonHeight
        ];
        _button ctrlSetText format ["%1 - $%2", _displayName, _cost];
        _button ctrlSetFontHeight 0.032;
        _button ctrlSetFont "PuristaMedium";
        
        if (_cost <= _currentFunds) then {
            _button ctrlSetTextColor [1,1,1,1];
            _button ctrlSetBackgroundColor [0,0.25,0.4,0.7];
        } else {
            _button ctrlSetTextColor [0.5,0.5,0.5,1];
            _button ctrlSetBackgroundColor [0.3,0,0,0.7];
        };
        
        // Evento de selección con preview nativo
        _button ctrlAddEventHandler ["ButtonClick", {
            params ["_ctrl"];
            private _unitData = _ctrl getVariable "unitData";
            private _category = missionNamespace getVariable ["PM_lastCategory", ""];
            
            // Guardar unidad seleccionada
            PM_selectedUnit = _unitData;
            
            // Obtener display principal
            private _display = ctrlParent _ctrl;
            if (_display isEqualType controlNull) then {
                _display = ctrlParent _display;
            };
            
            // Obtener controles por ID
            private _previewArea = _display displayCtrl 1000;
            private _infoArea = _display displayCtrl 1001;
            private _buyButton = _display displayCtrl 1002;
            
            // Actualizar preview con imagen nativa de Arma 3
            if (!isNull _previewArea) then {
                private _classname = _unitData select 0;
                
                if (_classname != "") then {
                    // Usar la imagen de preview nativa de Arma 3
                    private _previewImage = getText (configFile >> "CfgVehicles" >> _classname >> "picture");
                    if (_previewImage != "") then {
                        _previewArea ctrlSetText _previewImage;
                    } else {
                        // Fallback: usar icono editorPreview si no hay picture
                        private _editorPreview = getText (configFile >> "CfgVehicles" >> _classname >> "editorPreview");
                        if (_editorPreview != "") then {
                            _previewArea ctrlSetText _editorPreview;
                        } else {
                            _previewArea ctrlSetText "#(argb,512,512,1)color(0.2,0.2,0.2,1)";
                        };
                    };
                } else {
                    _previewArea ctrlSetText "#(argb,512,512,1)color(0.2,0.2,0.2,1)";
                };
                _previewArea ctrlCommit 0;
            };
            
            // Actualizar información
            if (!isNull _infoArea) then {
                private _info = [_unitData, _category] call PM_getUnitInfo;
                _infoArea ctrlSetStructuredText parseText _info;
                _infoArea ctrlCommit 0;
            };
            
            // Habilitar/deshabilitar botón de compra
            if (!isNull _buyButton) then {
                private _cost = _unitData select 2;
                private _currentFunds = call PM_getCurrentFunds;
                
                if (_cost <= _currentFunds) then {
                    _buyButton ctrlEnable true;
                    _buyButton ctrlSetTextColor [1,1,1,1];
                    _buyButton ctrlSetBackgroundColor [0,0.5,0,0.8];
                    
                    // Configurar evento de compra SIN CERRAR EL MENÚ
                    _buyButton ctrlRemoveAllEventHandlers "ButtonClick";
                    _buyButton ctrlAddEventHandler ["ButtonClick", {
                        private _category = missionNamespace getVariable ["PM_lastCategory", ""];
                        private _unitData = missionNamespace getVariable ["PM_selectedUnit", []];
                        private _display = ctrlParent (_this select 0);
                        
                        if (count _unitData > 0) then {
                            private _classname = _unitData select 0;
                            private _cost = _unitData select 2;
                            private _side = east; // OPFOR
                            
                            // Verificar fondos nuevamente antes de comprar
                            private _currentFunds = [_side] call fnc_getTeamFunds;
                            
                            if (_cost <= _currentFunds) then {
                                // Intentar gastar los fondos
                                private _success = [_side, _cost, format["Purchased %1", _classname]] call fnc_spendTeamFunds;
                                
                                if (_success select 0) then {
                                    // Realizar la compra
                                    private _isInfantry = (_category == "Infantry");
                                    if (_isInfantry) then {
                                        [_unitData] call PM_buyInfantry;
                                    } else {
                                        [_unitData] call PM_buyVehicle;
                                    };
                                    
                                    // Actualizar el display de fondos y estados de botones
                                    [_display] call PM_updateFundsDisplay;
                                    [_display, _category] call PM_updateButtonStates;
                                    
                                    // Mostrar mensaje de compra exitosa
                                    systemChat "Purchase completed successfully!";
                                } else {
                                    systemChat "Error: Could not complete purchase (insufficient funds)";
                                };
                            } else {
                                systemChat "Error: Insufficient funds for this purchase";
                            };
                        };
                    }];
                } else {
                    _buyButton ctrlEnable false;
                    _buyButton ctrlSetTextColor [0.5,0.5,0.5,1];
                    _buyButton ctrlSetBackgroundColor [0.2,0.2,0.2,0.8];
                };
                _buyButton ctrlCommit 0;
            };
        }];
        
        _button setVariable ["unitData", _unitData];
        _button ctrlCommit 0;
        
    } forEach _units;
    
    // Configurar scroll si es necesario
    if (_needScroll) then {
        private _totalHeight = (count _units) * (_buttonHeight + _spacing);
        private _controlsGroup = _listContainer;
        _controlsGroup ctrlSetScrollValues [0, (_totalHeight / (safezoneH * 0.56)) - 1];
    };
    
    // Botón de regreso
    private _backButton = _display ctrlCreate ["RscButton", -1];
    _backButton ctrlSetPosition [
        safezoneX + safezoneW * 0.7, 
        safezoneY + safezoneH * 0.72, 
        safezoneW * 0.15, 
        safezoneH * 0.06
    ];
    _backButton ctrlSetText "BACK";
    _backButton ctrlSetFontHeight 0.04;
    _backButton ctrlSetFont "PuristaBold";
    _backButton ctrlSetTextColor [1,1,1,1];
    _backButton ctrlSetBackgroundColor [0.4,0,0,0.8];
    _backButton ctrlAddEventHandler ["ButtonClick", {
        ctrlParent (_this select 0) closeDisplay 0;
        [] call PM_openMainMenu;
    }];
    _backButton ctrlCommit 0;
};



