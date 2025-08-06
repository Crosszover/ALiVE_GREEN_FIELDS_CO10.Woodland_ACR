//opforUnits.sqf
// Archivo de configuración de unidades OPFOR (SLA - CUP)
// Guardar en la carpeta raíz como "opforUnits.sqf"

// Infantry - SLA (CUP)
OPFOR_Officer         = ["O_T_Officer_F", 15, 200];
OPFOR_SquadLeader    = ["O_T_Soldier_SL_F", 10, 150];
OPFOR_TeamLeader    = ["O_T_Soldier_TL_F", 10, 150];
OPFOR_Grenadier      = ["O_T_Soldier_GL_F", 10, 100];
OPFOR_AutoRifleman   = ["O_T_Soldier_AR_F", 10, 125];
OPFOR_Rifleman       = ["O_T_Soldier_F", 8, 75];
OPFOR_Marksman       = ["O_T_Soldier_M_F", 12, 150];
OPFOR_Engineer       = ["O_T_Engineer_F", 10, 125];
OPFOR_Medic          = ["O_T_Medic_F", 10, 125];
OPFOR_MachineGunner  = ["O_T_Support_MG_F", 12, 150];
OPFOR_MGAssistant    = ["O_T_Support_AMG_F", 8, 100]; // Asistente de ametralladora
OPFOR_AA             = ["O_T_Soldier_AA_F", 15, 200];
OPFOR_AT             = ["O_T_Soldier_LAT_F", 12, 175];
OPFOR_ATAssistant    = ["O_T_Soldier_A_F", 8, 100]; // Asistente de antitanque
OPFOR_HAT            = ["O_T_Soldier_AT_F", 15, 250];
OPFOR_Crew          = ["O_T_Crew_F", 8, 100];
OPFOR_Pilot         = ["O_T_Pilot_F", 10, 150];

// Light Vehicles - SLA (CUP)
OPFOR_Vehicle_Car     = ["O_T_MRAP_02_ghex_F", 20, 300];
OPFOR_Vehicle_CarMG   = ["CUP_O_Tigr_M_233114_KORD_CSAT_T", 25, 500];
OPFOR_Vehicle_CarAT   = ["O_T_LSV_02_AT_F", 30, 750];
OPFOR_Vehicle_Truck   = ["O_T_Truck_02_transport_F", 25, 400];
OPFOR_Vehicle_APC     = ["O_T_APC_Wheeled_02_rcws_v2_ghex_F", 35, 800];
OPFOR_Vehicle_APC2    = ["CUP_O_BMP1_CSAT_T", 35, 1200];
OPFOR_Vehicle_IFV     = ["O_T_APC_Tracked_02_cannon_ghex_F", 40, 1500];
OPFOR_Vehicle_AA_Light = ["CUP_O_BMP2_ZU_CSAT_T", 30, 1000];
OPFOR_Vehicle_Artillery = ["O_T_MBT_02_arty_ghex_F", 45, 2000];

// Heavy Vehicles - SLA (CUP)
OPFOR_Vehicle_Tank_Light = ["CUP_O_T72_CSAT_T", 45, 2000];
OPFOR_Vehicle_Tank_Heavy = ["O_T_MBT_02_cannon_ghex_F", 50, 2500];
OPFOR_Vehicle_AA_Heavy   = ["O_T_APC_Tracked_02_AA_ghex_F", 40, 1800];

// Support Vehicles - SLA (CUP)
OPFOR_Vehicle_Command    = ["CUP_O_BRDM2_HQ_CSAT_T", 30, 5000];
OPFOR_Vehicle_Repair     = ["O_T_Truck_02_Box_F", 25, 800];
OPFOR_Vehicle_Ammo       = ["O_T_Truck_02_Ammo_F", 25, 800];
OPFOR_Vehicle_Fuel       = ["O_T_Truck_02_fuel_F", 25, 800];

// Air Assets - SLA (CUP)
OPFOR_Heli_Light        = ["DVK_PLA_ORCA_A", 40, 2000];
OPFOR_Heli_Transport    = ["CUP_O_MI6T_CSAT_T", 45, 2500];
OPFOR_Heli_Attack       = ["CUP_O_Mi24_D_Dynamic_CSAT_T", 50, 3500];
OPFOR_Heli_Attack_Heavy = ["CUP_O_Mi24_Mk4_CSAT_T", 60, 4000];
OPFOR_Plane_Light       = ["CUP_O_AN2_TK", 35, 1500];
OPFOR_Plane_CAS         = ["DVK_PLA_to199", 60, 4500];

// Arrays for iteration if needed
OPFOR_ALL_UNITS = [
    OPFOR_Officer,
    OPFOR_SquadLeader,
	OPFOR_TeamLeader,
    OPFOR_Grenadier,
    OPFOR_AutoRifleman,
    OPFOR_Rifleman,
    OPFOR_Marksman,
    OPFOR_Engineer,
    OPFOR_Medic,
    OPFOR_MachineGunner,
    OPFOR_MGAssistant,  // Asistente de ametralladora añadido
    OPFOR_AA,
    OPFOR_AT,
    OPFOR_ATAssistant,  // Asistente de antitanque añadido
    OPFOR_HAT,
    OPFOR_Crew,
    OPFOR_Pilot
];

OPFOR_ALL_VEHICLES = [
    OPFOR_Vehicle_Car,
    OPFOR_Vehicle_CarMG,
    OPFOR_Vehicle_CarAT,
    OPFOR_Vehicle_Truck,
    OPFOR_Vehicle_APC,
    OPFOR_Vehicle_APC2,
    OPFOR_Vehicle_IFV,
    OPFOR_Vehicle_AA_Light,
    OPFOR_Vehicle_Artillery,
    OPFOR_Vehicle_Tank_Light,
    OPFOR_Vehicle_Tank_Heavy,
    OPFOR_Vehicle_AA_Heavy,
    OPFOR_Vehicle_Command,
    OPFOR_Vehicle_Repair,
    OPFOR_Vehicle_Ammo,
    OPFOR_Vehicle_Fuel
];

OPFOR_ALL_AIR = [
    OPFOR_Heli_Light,
    OPFOR_Heli_Transport,
    OPFOR_Heli_Attack,
    OPFOR_Heli_Attack_Heavy,
    OPFOR_Plane_Light,
    OPFOR_Plane_CAS
];

