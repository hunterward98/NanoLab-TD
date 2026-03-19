#include "components.h"

using namespace wander;

//                                                type,                    name,                cost, range, dmg, rate, cat,                   mechanic,                  batt,  color,                    slow,  sp1,   sp2
const TowerUpgradeTable TOWER_UPGRADES[] = {
    // T1: Halogen Lamp
    {{ {TowerType::HalogenLamp, "Halogen Lamp",          100, 80,   8,  0,    DamageCategory::Heat,     TowerMechanic::PassiveAOE,    2.0f,  Color(255,200,50),   0,    0,    0},
       {TowerType::HalogenLamp, "UV Lamp",               150, 100, 15,  0,    DamageCategory::Heat,     TowerMechanic::PassiveAOE,    3.0f,  Color(200,180,255),  0,    0,    0},
       {TowerType::HalogenLamp, "Focused UV Beam",       250, 160, 45,  0,    DamageCategory::Light,    TowerMechanic::LockOnBeam,    5.0f,  Color(180,140,255),  0,    0.2f, 0},
       {TowerType::HalogenLamp, "Germicidal Array",      200, 130, 20,  0,    DamageCategory::Heat,     TowerMechanic::PassiveAOE,    4.0f,  Color(220,200,255),  0,    0,    0.3f}, // sp2 = sterilize bonus
       {TowerType::HalogenLamp, "",                        0,  0,   0,  0,    DamageCategory::None,     TowerMechanic::PassiveAOE,    0,     Color(0,0,0),        0,    0,    0} },
     2},
    // T2: Disinfectant Sprayer
    {{ {TowerType::DisinfectantSprayer, "Disinfectant Spray",   80, 90,  12, 1.0f, DamageCategory::Chemical, TowerMechanic::TargetedCone,  0,    Color(50,200,80),   0,    0.5f,  0},
       {TowerType::DisinfectantSprayer, "Industrial Sprayer",  120, 110, 20, 0.8f, DamageCategory::Chemical, TowerMechanic::TargetedCone,  0,    Color(40,220,90),   0,    0.6f,  0},
       {TowerType::DisinfectantSprayer, "Pressure Washer",     200, 170, 55, 0.5f, DamageCategory::Chemical, TowerMechanic::LockOnBeam,    0,    Color(30,240,100),  0,    0.2f,  0},
       {TowerType::DisinfectantSprayer, "Fumigation Cloud",    180, 120, 15, 3.0f, DamageCategory::Chemical, TowerMechanic::ZoneDrop,      0,    Color(80,200,60),   0,    40.0f, 3.0f},
       {TowerType::DisinfectantSprayer, "",                      0,  0,   0, 0,    DamageCategory::None,     TowerMechanic::TargetedCone,  0,    Color(0,0,0),       0,    0,     0} },
     2},
    // T3: Centrifuge
    {{ {TowerType::Centrifuge, "Centrifuge",              120, 70,   0, 2.0f, DamageCategory::Physical, TowerMechanic::KnockbackAura, 0,    Color(150,150,170),  0,    40.0f, 0},
       {TowerType::Centrifuge, "Ultracentrifuge",         150, 90,   0, 1.5f, DamageCategory::Physical, TowerMechanic::KnockbackAura, 0,    Color(170,170,200),  0,    70.0f, 0},
       {TowerType::Centrifuge, "Density Separator",       200, 100,  5, 1.0f, DamageCategory::Physical, TowerMechanic::KnockbackAura, 0,    Color(180,180,220),  0,    60.0f, 0},
       {TowerType::Centrifuge, "Cyclone Generator",       250, 85,   0, 6.0f, DamageCategory::Physical, TowerMechanic::KnockbackAura, 0,    Color(160,160,240),  0,   100.0f, 2.0f}, // sp2 = hold duration
       {TowerType::Centrifuge, "",                          0,  0,   0, 0,    DamageCategory::None,     TowerMechanic::KnockbackAura, 0,    Color(0,0,0),        0,    0,     0} },
     2},
    // T4: Microscope Laser
    {{ {TowerType::MicroscopeLaser, "Microscope Laser",   150, 132, 25, 0,    DamageCategory::Light,    TowerMechanic::LockOnBeam,    3.0f,  Color(255,50,50),   0,    0.5f,  0},
       {TowerType::MicroscopeLaser, "Electron Beam",      200, 140, 40, 0,    DamageCategory::Light,    TowerMechanic::LockOnBeam,    4.0f,  Color(255,80,80),   0,    0.3f,  0},
       {TowerType::MicroscopeLaser, "Scanning Array",     300, 130, 25, 0,    DamageCategory::Light,    TowerMechanic::LockOnBeam,    6.0f,  Color(255,100,100), 0,    0.3f,  3}, // sp2 = chain count
       {TowerType::MicroscopeLaser, "Tunneling Probe",    350, 150, 80, 0,    DamageCategory::Light,    TowerMechanic::LockOnBeam,    8.0f,  Color(255,40,40),   0,    0.2f,  0},
       {TowerType::MicroscopeLaser, "",                     0,   0,  0, 0,    DamageCategory::None,     TowerMechanic::LockOnBeam,    0,     Color(0,0,0),       0,    0,     0} },
     2},
    // T5: Autoclave
    {{ {TowerType::Autoclave, "Autoclave",                130, 70,  50, 4.0f, DamageCategory::Heat,     TowerMechanic::BurstAOE,      0,     Color(200,200,220), 0,    0,     0},
       {TowerType::Autoclave, "Industrial Autoclave",     180, 85,  80, 3.0f, DamageCategory::Heat,     TowerMechanic::BurstAOE,      0,     Color(210,210,235), 0,    0,     0},
       {TowerType::Autoclave, "Pressure Chamber",         250, 75,  30, 3.0f, DamageCategory::Heat,     TowerMechanic::BurstAOE,      0,     Color(220,220,240), 0,    80.0f, 0}, // sp1=continuous dmg + burst
       {TowerType::Autoclave, "Steam Pipeline",           300, 150, 20, 0,    DamageCategory::Heat,     TowerMechanic::PassiveAOE,    0,     Color(230,230,250), 0,    0,     0}, // Links to other autoclaves
       {TowerType::Autoclave, "Decontamination Blast",    280, 130,200,10.0f, DamageCategory::Heat,     TowerMechanic::BurstAOE,      0,     Color(240,240,255), 0,    0,     0},
     }, 3},
    // T6: Pipette Dropper
    {{ {TowerType::PipetteDropper, "Pipette Dropper",      90, 90,  10, 2.5f, DamageCategory::Chemical, TowerMechanic::ZoneDrop,      0,     Color(160,80,200),  0,    30.0f, 3.0f},
       {TowerType::PipetteDropper, "Automated Titrator",  130, 100, 18, 2.0f, DamageCategory::Chemical, TowerMechanic::ZoneDrop,      0,     Color(170,90,210),  0,    40.0f, 4.0f},
       {TowerType::PipetteDropper, "Corrosive Reagent",   200, 100, 30, 2.0f, DamageCategory::Chemical, TowerMechanic::ZoneDrop,      0,     Color(180,60,220),  0,    35.0f, 5.0f}, // + armor shred
       {TowerType::PipetteDropper, "Catalytic Agent",     220, 110, 15, 1.8f, DamageCategory::Chemical, TowerMechanic::ZoneDrop,      0,     Color(200,100,230), 0,    50.0f, 4.0f}, // + catalyze debuff
       {TowerType::PipetteDropper, "",                      0,   0,  0, 0,    DamageCategory::None,     TowerMechanic::ZoneDrop,      0,     Color(0,0,0),       0,    0,     0} },
     2},
    // T7: Magnetic Stirrer
    {{ {TowerType::MagneticStirrer, "Magnetic Stirrer",   110, 80,   0, 0,    DamageCategory::Physical, TowerMechanic::SlowAura,      0,     Color(80,120,220),  0.20f, 0,    0},
       {TowerType::MagneticStirrer, "EM Array",           160, 100,  0, 0,    DamageCategory::Physical, TowerMechanic::SlowAura,      0,     Color(90,130,235),  0.35f, 0,    0},
       {TowerType::MagneticStirrer, "EMP Pulse",          280, 110,  0, 8.0f, DamageCategory::Physical, TowerMechanic::SlowAura,      6.0f,  Color(100,140,255), 0.35f, 1.5f, 0}, // sp1 = stun duration
       {TowerType::MagneticStirrer, "Magnetic Containment",250, 90,  0, 5.0f, DamageCategory::Physical, TowerMechanic::SlowAura,      0,     Color(70,110,240),  0.35f, 3.0f, 3}, // sp1=hold_dur, sp2=max_trapped
       {TowerType::MagneticStirrer, "",                     0,  0,   0, 0,    DamageCategory::None,     TowerMechanic::SlowAura,      0,     Color(0,0,0),       0,     0,    0} },
     2},
    // T8: Bunsen Burner
    {{ {TowerType::BunsenBurner, "Bunsen Burner",         100, 100, 20, 0,    DamageCategory::Heat,     TowerMechanic::Directional,   0,     Color(255,140,30),  0,    20.0f, 0},
       {TowerType::BunsenBurner, "Plasma Torch",          150, 130, 35, 0,    DamageCategory::Heat,     TowerMechanic::Directional,   0,     Color(255,160,50),  0,    25.0f, 0},
       {TowerType::BunsenBurner, "Inferno Jet",           220, 110, 25, 0,    DamageCategory::Heat,     TowerMechanic::Directional,   0,     Color(255,120,20),  0,    60.0f, 5.0f}, // sp1=cone_angle(deg), sp2=burn_dot
       {TowerType::BunsenBurner, "Plasma Cutter",         280, 160, 60, 0,    DamageCategory::Heat,     TowerMechanic::Directional,   0,     Color(255,80,10),   0,    10.0f, 0},   // sp1=width, piercing
       {TowerType::BunsenBurner, "",                        0,   0,  0, 0,    DamageCategory::None,     TowerMechanic::Directional,   0,     Color(0,0,0),       0,    0,     0} },
     2},
    // T9: Cryogenic Cooler
    {{ {TowerType::CryogenicCooler, "Cryogenic Cooler",   100, 75,   0, 0,    DamageCategory::Cold,     TowerMechanic::SlowAura,      2.0f,  Color(100,220,255), 0.25f, 0,    0},
       {TowerType::CryogenicCooler, "LN2 System",         140, 95,   0, 0,    DamageCategory::Cold,     TowerMechanic::SlowAura,      3.0f,  Color(120,230,255), 0.40f, 0,    0},
       {TowerType::CryogenicCooler, "Flash Freeze",       250, 100,  0, 8.0f, DamageCategory::Cold,     TowerMechanic::SlowAura,      5.0f,  Color(140,240,255), 0.40f, 2.0f, 0}, // sp1 = freeze duration
       {TowerType::CryogenicCooler, "Cryo Trail",         230, 120,  0, 5.0f, DamageCategory::Cold,     TowerMechanic::SlowAura,      4.0f,  Color(80,200,255),  0.50f, 6.0f, 0.4f}, // sp1=trail_dur, sp2=brittle_bonus
       {TowerType::CryogenicCooler, "",                     0,   0,  0, 0,    DamageCategory::None,     TowerMechanic::SlowAura,      0,     Color(0,0,0),       0,     0,    0} },
     2},
    // T10: Antibody Injector
    {{ {TowerType::AntibodyInjector, "Antibody Injector", 120, 130,  0, 1.5f, DamageCategory::Bio,      TowerMechanic::DartShooter,   0,     Color(255,120,180), 0,    0.20f, 4.0f}, // sp1=mark_bonus, sp2=mark_dur
       {TowerType::AntibodyInjector, "Monoclonal Injector",160, 150, 0, 1.0f, DamageCategory::Bio,      TowerMechanic::DartShooter,   0,     Color(255,140,190), 0,    0.25f, 6.0f},
       {TowerType::AntibodyInjector, "Immune Cascade",    280, 140,  0, 1.2f, DamageCategory::Bio,      TowerMechanic::DartShooter,   0,     Color(255,160,200), 0,    0.40f, 5.0f}, // Marks spread on kill
       {TowerType::AntibodyInjector, "Vaccine Protocol",  250, 160,  0, 0.8f, DamageCategory::Bio,      TowerMechanic::DartShooter,   0,     Color(255,100,170), 0,    0.20f, 8.0f}, // Prevents regen/abilities
       {TowerType::AntibodyInjector, "",                    0,   0,  0, 0,    DamageCategory::None,     TowerMechanic::DartShooter,   0,     Color(0,0,0),       0,    0,     0} },
     2},
    // T11: pH Modulator
    {{ {TowerType::PhModulator, "pH Modulator",           100, 90,  12, 2.5f, DamageCategory::Chemical, TowerMechanic::ZoneDrop,      0,     Color(180,255,50),  0,    35.0f, 4.0f},
       {TowerType::PhModulator, "Advanced pH Controller", 140, 100, 20, 2.0f, DamageCategory::Chemical, TowerMechanic::ZoneDrop,      0,     Color(190,255,60),  0,    45.0f, 5.0f},
       {TowerType::PhModulator, "Acid Bath",              230, 100, 35, 2.0f, DamageCategory::Chemical, TowerMechanic::ZoneDrop,      0,     Color(200,255,30),  0,    40.0f, 6.0f}, // +50% vs bacteria, -armor
       {TowerType::PhModulator, "Alkaline Wash",          230, 110, 20, 2.0f, DamageCategory::Bio,      TowerMechanic::ZoneDrop,      0,     Color(150,255,80),  0,    50.0f, 5.0f}, // Strips shields/buffs, +50% vs virus
       {TowerType::PhModulator, "",                         0,   0,  0, 0,    DamageCategory::None,     TowerMechanic::ZoneDrop,      0,     Color(0,0,0),       0,    0,     0} },
     2},
    // T12: Solar Cell Array
    {{ {TowerType::SolarCellArray, "Solar Cell Array",     80, 0,    0, 0,    DamageCategory::None,     TowerMechanic::BatteryGen,    -3.0f, Color(255,220,80),  0,    0,     0},
       {TowerType::SolarCellArray, "Photovoltaic Station",120, 0,    0, 0,    DamageCategory::None,     TowerMechanic::BatteryGen,    -5.0f, Color(255,230,100), 0,    0,     0},
       {TowerType::SolarCellArray, "Capacitor Bank",      250, 100,  0,20.0f, DamageCategory::None,     TowerMechanic::BatteryGen,    -4.0f, Color(255,240,120), 0,    5.0f,  0}, // sp1 = overcharge duration
       {TowerType::SolarCellArray, "Wireless Charger",    200, 120,  0, 0,    DamageCategory::None,     TowerMechanic::BatteryGen,    -4.0f, Color(255,250,140), 0,    0.4f,  0}, // sp1 = drain reduction pct
       {TowerType::SolarCellArray, "",                      0,  0,   0, 0,    DamageCategory::None,     TowerMechanic::BatteryGen,    0,     Color(0,0,0),       0,    0,     0} },
     2},
};

const TowerDef& get_tower_def(TowerType type) {
    return TOWER_UPGRADES[static_cast<int>(type)].tiers[0];
}

const TowerDef& get_tower_tier_def(TowerType type, i32 tier) {
    if (tier < 0) tier = 0;
    if (tier > 4) tier = 4;
    return TOWER_UPGRADES[static_cast<int>(type)].tiers[tier];
}

i32 get_upgrade_cost(TowerType type, i32 /*from_tier*/, i32 to_tier) {
    return get_tower_tier_def(type, to_tier).gold_cost;
}

i32 get_num_paths(TowerType type) {
    return TOWER_UPGRADES[static_cast<int>(type)].num_paths;
}
