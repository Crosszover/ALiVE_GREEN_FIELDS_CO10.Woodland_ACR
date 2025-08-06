// =====================================================
// PLAYERMENU.SQF - MENÚ SIMPLIFICADO PARA OBJETO
// =====================================================

// Función principal del menú (versión simplificada)
PM_openPlayerMainMenu = {
    disableSerialization;
    private _display = findDisplay 46 createDisplay "RscDisplayEmpty";
    private _player = player;
    private _side = side _player;
    private _teamName = if (_side == east) then {"OPFOR"} else {str _side};
    private _funds = [_side] call fnc_getTeamFunds;
    
    // Background
    private _bg = _display ctrlCreate ["RscText", -1];
    _bg ctrlSetPosition [safezoneX, safezoneY, safezoneW, safezoneH];
    _bg ctrlSetBackgroundColor [0,0,0,0.7];
    _bg ctrlCommit 0;
    
    // Main container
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
    
    // Title
    private _title = _display ctrlCreate ["RscText", -1];
    _title ctrlSetPosition [
        safezoneX + safezoneW * 0.2, 
        safezoneY + safezoneH * 0.15, 
        safezoneW * 0.6, 
        safezoneH * 0.06
    ];
    _title ctrlSetText format ["%1 MENÚ DE COMPRAS", _teamName];
    _title ctrlSetTextColor [0.67,0.85,1,1];
    _title ctrlSetFontHeight 0.05;
    _title ctrlSetFont "PuristaBold";
    _title ctrlCommit 0;
    
    // Show available funds
    private _fundsText = _display ctrlCreate ["RscStructuredText", -1];
    _fundsText ctrlSetPosition [
        safezoneX + safezoneW * 0.25, 
        safezoneY + safezoneH * 0.22, 
        safezoneW * 0.5, 
        safezoneH * 0.05
    ];
    _fundsText ctrlSetStructuredText parseText format [
        "<t size='1.2' shadow='1' color='#FFD700'>Fondos disponibles: $%1</t>", 
        _funds
    ];
    _fundsText ctrlCommit 0;
    
    // Main buttons
    private _buttonHeight = safezoneH * 0.07;
    private _buttonWidth = safezoneW * 0.5;
    private _spacing = safezoneH * 0.015;
    private _startY = safezoneY + safezoneH * 0.28;
    
    // Menu options array (solo las opciones esenciales)
    private _menuOptions = [
        ["Comprar Unidades", {
            if (side player == east) then {
                [] call PM_openMainMenu; // Llama al menú de compras OPFOR
            } else {
                hint "Sistema de compras solo disponible para OPFOR";
            };
        }, "true"],
        
        ["Arsenal Virtual", {
            ["Open", true] call BIS_fnc_arsenal;
        }, "player distance (getMarkerPos 'base_opfor') < 150"]
    ];
    
    // Create buttons for each option
    {
        _x params ["_text", "_code", "_condition"];
        
        private _button = _display ctrlCreate ["RscButton", -1];
        _button ctrlSetPosition [
            safezoneX + safezoneW * 0.25, 
            _startY + (_forEachIndex * (_buttonHeight + _spacing)), 
            _buttonWidth, 
            _buttonHeight
        ];
        _button ctrlSetText _text;
        _button ctrlSetFontHeight 0.04;
        _button ctrlSetFont "PuristaBold";
        _button ctrlSetTextColor [1,1,1,1];
        _button ctrlSetBackgroundColor [0,0.2,0.4,0.8];
        
        _button ctrlAddEventHandler ["ButtonClick", _code];
        
        // Apply condition if exists
        if (_condition != "") then {
            _button ctrlEnable (call compile _condition);
        };
        
        _button ctrlCommit 0;
    } forEach _menuOptions;
    
    // Exit button
    private _exitButton = _display ctrlCreate ["RscButton", -1];
    _exitButton ctrlSetPosition [
        safezoneX + safezoneW * 0.25, 
        _startY + ((count _menuOptions) * (_buttonHeight + _spacing)) + _spacing, 
        _buttonWidth, 
        _buttonHeight
    ];
    _exitButton ctrlSetText "SALIR";
    _exitButton ctrlSetFontHeight 0.04;
    _exitButton ctrlSetFont "PuristaBold";
    _exitButton ctrlSetTextColor [1,1,1,1];
    _exitButton ctrlSetBackgroundColor [0.4,0,0,0.8];
    _exitButton ctrlAddEventHandler ["ButtonClick", {
        ctrlParent (_this select 0) closeDisplay 0;
    }];
    _exitButton ctrlCommit 0;
};

// =====================================================
// INICIALIZACIÓN EN OBJETO
// =====================================================

[] spawn {
    waitUntil {time > 0 && !isNull player};
    
    // Buscar el objeto donde añadir la acción (ej. una bandera OPFOR)
    private _menuObject = nearestObject [player, "Flag_CSAT_F"]; // Cambiar por tu objeto
    
    if (isNull _menuObject) then {
        // Crear un objeto alternativo si no existe
        _menuObject = createVehicle ["Land_InfoStand_V1_F", getMarkerPos "base_opfor", [], 0, "CAN_COLLIDE"];
        _menuObject setObjectTextureGlobal [0, ""];
    };
    
    // Añadir acción al objeto
    _menuObject addAction [
        "<t color='#FF0000'>Menú de Compras OPFOR</t>",
        { [] call PM_openPlayerMainMenu; },
        nil,
        1.5,
        true,
        true,
        "",
        "playerSide == east && (_this distance _target < 20)", // Solo OPFOR cerca del objeto
        3
    ];
    
    systemChat "Sistema de compras inicializado (Busca la bandera OPFOR)";
};