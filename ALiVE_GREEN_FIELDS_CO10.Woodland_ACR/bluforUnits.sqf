// BLUFOR Units Configuration File - CUP USMC Woodland

// Infantry - CUP USMC Woodland
BLUFOR_Officer         = ["CUP_B_USMC_Officer", 15, 200];
BLUFOR_SquadLeader     = ["CUP_B_USMC_Soldier_SL", 10, 150];
BLUFOR_Grenadier       = ["CUP_B_USMC_Soldier_GL", 10, 100];
BLUFOR_AutoRifleman    = ["CUP_B_USMC_Soldier_AR", 10, 125];
BLUFOR_Rifleman        = ["CUP_B_USMC_Soldier", 8, 75];
BLUFOR_Marksman        = ["CUP_B_USMC_Soldier_Marksman", 12, 150];
BLUFOR_Engineer        = ["CUP_B_USMC_Engineer", 10, 125];
BLUFOR_Medic           = ["CUP_B_USMC_Medic", 10, 125];
BLUFOR_MachineGunner   = ["CUP_B_USMC_Soldier_MG", 12, 150];
BLUFOR_AA              = ["CUP_B_USMC_Soldier_AA", 15, 200];
BLUFOR_AT              = ["CUP_B_USMC_Soldier_LAT", 12, 175];
BLUFOR_HAT             = ["CUP_B_USMC_Soldier_AT", 15, 250];
BLUFOR_Crew            = ["CUP_B_USMC_Crew", 8, 100];
BLUFOR_Pilot           = ["CUP_B_USMC_Pilot", 10, 150];
BLUFOR_SpecOps         = ["CUP_B_USMC_SpecOps", 20, 300];
BLUFOR_Sniper          = ["CUP_B_USMC_Sniper_M40A3", 25, 350];
BLUFOR_Spotter         = ["CUP_B_USMC_Spotter", 15, 200];

// Light Vehicles - CUP USMC Woodland
BLUFOR_Vehicle_Car     = ["CUP_B_nM1025_Unarmed_USMC_WDL", 20, 300];
BLUFOR_Vehicle_CarMG   = ["CUP_B_nM1025_M240_USMC_WDL", 25, 500];
BLUFOR_Vehicle_CarAT   = ["CUP_B_nM1025_Mk19_USMC_WDL", 30, 750];
BLUFOR_Vehicle_Truck   = ["CUP_B_MTVR_USMC", 25, 400];
BLUFOR_Vehicle_APC     = ["CUP_B_M113A3_USA", 35, 800];
BLUFOR_Vehicle_APC2    = ["CUP_B_M113A3_USA", 35, 1200];
BLUFOR_Vehicle_IFV     = ["CUP_B_M7Bradley_USA_W", 40, 1500];
BLUFOR_Vehicle_AA_Light = ["CUP_B_nM1097_AVENGER_USMC_WDL", 30, 1000];
BLUFOR_Vehicle_Artillery = ["CUP_B_M270_HE_USMC", 45, 8000];

// Heavy Vehicles - CUP USMC Woodland
BLUFOR_Vehicle_Tank_Light = ["CUP_B_M60A3_USMC", 45, 2000];
BLUFOR_Vehicle_Tank_Heavy = ["CUP_B_M1A1FEP_Woodland_USMC", 50, 2500];
BLUFOR_Vehicle_AA_Heavy   = ["CUP_B_M6LineBacker_USA_W", 40, 1800];

// Support Vehicles - CUP USMC
BLUFOR_Vehicle_Command    = ["CUP_B_nM1025_M2_USMC_WDL", 30, 5000];
BLUFOR_Vehicle_Repair     = ["CUP_B_MTVR_Repair_USMC", 25, 800];
BLUFOR_Vehicle_Ammo       = ["CUP_B_MTVR_Ammo_USMC", 25, 800];
BLUFOR_Vehicle_Fuel       = ["CUP_B_MTVR_Refuel_USMC", 25, 800];

// Air Assets - CUP USMC
BLUFOR_Heli_Light         = ["CUP_B_UH1Y_UNA_USMC", 40, 2000];
BLUFOR_Heli_Transport     = ["CUP_B_CH53E_USMC", 45, 2500];
BLUFOR_Heli_Attack        = ["CUP_B_UH1Y_Gunship_Dynamic_USMC", 50, 3500];
BLUFOR_Heli_Attack_Heavy  = ["CUP_B_AH1Z_Dynamic_USMC", 60, 4000];
BLUFOR_Plane_Light        = ["CUP_B_MV22_USMC", 35, 1500];
BLUFOR_Plane_CAS          = ["CUP_B_AV8B_DYN_USMC", 60, 4500];
BLUFOR_Plane_Fighter      = ["CUP_B_F35B_USMC", 70, 5000];
BLUFOR_Plane_Transport    = ["CUP_B_C130J_USMC", 50, 3000];

// Arrays for iteration if needed
BLUFOR_ALL_UNITS = [
    BLUFOR_Officer,
    BLUFOR_SquadLeader,
    BLUFOR_Grenadier,
    BLUFOR_AutoRifleman,
    BLUFOR_Rifleman,
    BLUFOR_Marksman,
    BLUFOR_Engineer,
    BLUFOR_Medic,
    BLUFOR_MachineGunner,
    BLUFOR_AA,
    BLUFOR_AT,
    BLUFOR_HAT,
    BLUFOR_Crew,
    BLUFOR_Pilot,
    BLUFOR_SpecOps,
    BLUFOR_Sniper,
    BLUFOR_Spotter
];

BLUFOR_ALL_VEHICLES = [
    BLUFOR_Vehicle_Car,
    BLUFOR_Vehicle_CarMG,
    BLUFOR_Vehicle_CarAT,
    BLUFOR_Vehicle_Truck,
    BLUFOR_Vehicle_APC,
    BLUFOR_Vehicle_APC2,
    BLUFOR_Vehicle_IFV,
    BLUFOR_Vehicle_AA_Light,
    BLUFOR_Vehicle_Artillery,
    BLUFOR_Vehicle_Tank_Light,
    BLUFOR_Vehicle_Tank_Heavy,
    BLUFOR_Vehicle_AA_Heavy,
    BLUFOR_Vehicle_Command,
    BLUFOR_Vehicle_Repair,
    BLUFOR_Vehicle_Ammo,
    BLUFOR_Vehicle_Fuel
];

BLUFOR_ALL_AIR = [
    BLUFOR_Heli_Light,
    BLUFOR_Heli_Transport,
    BLUFOR_Heli_Attack,
    BLUFOR_Heli_Attack_Heavy,
    BLUFOR_Plane_Light,
    BLUFOR_Plane_CAS,
    BLUFOR_Plane_Fighter,
    BLUFOR_Plane_Transport
];