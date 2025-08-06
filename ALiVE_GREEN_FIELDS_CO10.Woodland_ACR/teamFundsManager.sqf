// =====================================================
// TEAM FUNDS MANAGER - FINANCIAL MANAGEMENT SYSTEM
// =====================================================

// Wait for server initialization
waitUntil {time > 0};

// =====================================================
// INITIAL CONFIGURATION
// =====================================================

// Define available factions
TEAM_SIDES = [east, west, resistance]; // OPFOR, BLUFOR, Independent
TEAM_NAMES = createHashMapFromArray [
    [east, "OPFOR"],
    [west, "BLUFOR"],
    [resistance, "INDEPENDENT"]
];

// =====================================================
// GLOBAL VARIABLES
// =====================================================

// =====================================================
// FUND INITIALIZATION - ALTERNATIVE VERSION
// =====================================================

if (isServer) then {
    // Function to initialize team funds
    fnc_initTeamFunds = {
        TEAM_FUNDS = createHashMap;
        TEAM_FUNDS set [east, 5000];
        TEAM_FUNDS set [west, 7500];
        TEAM_FUNDS set [resistance, 3000];
        publicVariable "TEAM_FUNDS";
        
        TEAM_TRANSACTIONS = createHashMap;
        {
            TEAM_TRANSACTIONS set [_x, []];
        } forEach TEAM_SIDES;
        publicVariable "TEAM_TRANSACTIONS";
        
        diag_log "[TEAM FUNDS] Financial system initialized successfully";
    };
    
    // Execute initialization function
    [] call fnc_initTeamFunds;
    
    // Enable manual restart via trigger or action if needed
    publicVariable "fnc_initTeamFunds";
};

// =====================================================
// CORE FUNCTIONS
// =====================================================

// Retrieve current team funds
fnc_getTeamFunds = {
    params ["_side"];
    
    if (isNil "_side" || {!(_side in TEAM_SIDES)}) exitWith {
        diag_log format ["[TEAM FUNDS] Invalid faction specified: %1", _side];
        0
    };
    
    private _funds = TEAM_FUNDS getOrDefault [_side, 0];
    _funds
};

// Add funds to a team
fnc_addTeamFunds = {
    params ["_side", "_amount", ["_reason", ""], ["_broadcast", true]];
    
    if (isNil "_side" || {!(_side in TEAM_SIDES)}) exitWith {
        diag_log format ["[TEAM FUNDS] Invalid faction in addTeamFunds: %1", _side];
        false
    };
    
    if (_amount <= 0) exitWith {
        diag_log format ["[TEAM FUNDS] Invalid amount in addTeamFunds: %1", _amount];
        false
    };
    
    if (isServer) then {
        private _currentFunds = [_side] call fnc_getTeamFunds;
        private _newBalance = _currentFunds + _amount;
        TEAM_FUNDS set [_side, _newBalance];
        
        // Record transaction
        private _transaction = [
            time,
            _amount,
            _newBalance,
            _reason,
            "CREDIT"
        ];
        
        private _teamTransactions = TEAM_TRANSACTIONS getOrDefault [_side, []];
        _teamTransactions pushBack _transaction;
        TEAM_TRANSACTIONS set [_side, _teamTransactions];
        
        if (_broadcast) then {
            publicVariable "TEAM_FUNDS";
            publicVariable "TEAM_TRANSACTIONS";
            
            // Notify team members
            private _teamName = TEAM_NAMES get _side;
            private _message = format ["%1 has received $%2. Reason: %3", _teamName, _amount, _reason];
            [_message, _side] call fnc_notifyTeam;
        };
        
        diag_log format ["[TEAM FUNDS] %1: +$%2 (New balance: $%3) - Reason: %4", 
                        TEAM_NAMES get _side, _amount, _newBalance, _reason];
    };
    
    true
};

// Deduct funds from a team (with validation)
fnc_spendTeamFunds = {
    params ["_side", "_amount", ["_reason", ""], ["_broadcast", true]];
    
    if (isNil "_side" || {!(_side in TEAM_SIDES)}) exitWith {
        diag_log format ["[TEAM FUNDS] Invalid faction in spendTeamFunds: %1", _side];
        [false, 0]
    };
    
    if (_amount <= 0) exitWith {
        diag_log format ["[TEAM FUNDS] Invalid amount in spendTeamFunds: %1", _amount];
        [false, 0]
    };
    
    private _currentFunds = [_side] call fnc_getTeamFunds;
    
    if (_currentFunds < _amount) exitWith {
        diag_log format ["[TEAM FUNDS] Insufficient funds for %1: $%2 requested, $%3 available", 
                         TEAM_NAMES get _side, _amount, _currentFunds];
        [false, _currentFunds]
    };
    
    if (isServer) then {
        private _newBalance = _currentFunds - _amount;
        TEAM_FUNDS set [_side, _newBalance];
        
        // Record transaction
        private _transaction = [
            time,
            _amount,
            _newBalance,
            _reason,
            "DEBIT"
        ];
        
        private _teamTransactions = TEAM_TRANSACTIONS getOrDefault [_side, []];
        _teamTransactions pushBack _transaction;
        TEAM_TRANSACTIONS set [_side, _teamTransactions];
        
        if (_broadcast) then {
            publicVariable "TEAM_FUNDS";
            publicVariable "TEAM_TRANSACTIONS";
            
            // Notify team members
            //private _teamName = TEAM_NAMES get _side;
            //private _message = format ["%1 has spent $%2 purchasing %3", _teamName, _amount, _reason];
            //[_message, _side] call fnc_notifyTeam;
        };
        
        diag_log format ["[TEAM FUNDS] %1: -$%2 (New balance: $%3) - Purchase: %4", 
                        TEAM_NAMES get _side, _amount, _newBalance, _reason];
    };
    
    [true, _currentFunds - _amount]
};

// Send notification to team members
fnc_notifyTeam = {
    params ["_message", "_side"];
    
    {
        if (side _x == _side && isPlayer _x) then {
            [_message] remoteExec ["systemChat", _x];
        };
    } forEach allPlayers;
};


// =====================================================
// OBJECTIVE REWARD SYSTEM
// =====================================================

// Function to reward teams for completing objectives
fnc_rewardTeamForObjective = {
    params ["_side", "_objectiveName", "_rewardAmount"];
    
    if (isServer) then {
        private _reason = format ["Objective reward: %1", _objectiveName];
        [_side, _rewardAmount, _reason] call fnc_addTeamFunds;
    };
};


// =====================================================
// PUBLISH FUNCTIONS
// =====================================================

publicVariable "fnc_getTeamFunds";
publicVariable "fnc_addTeamFunds";
publicVariable "fnc_spendTeamFunds";
publicVariable "fnc_rewardTeamForObjective";
publicVariable "fnc_buyVehicle";
publicVariable "fnc_buyInfantry";

// =====================================================
// COMPLETE INITIALIZATION
// =====================================================

diag_log "[TEAM FUNDS] Financial management system initialized successfully";
systemChat "Team funds system initialized";