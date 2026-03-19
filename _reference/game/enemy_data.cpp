#include "components.h"

using namespace wander;

//                                                                                                                                                              abilities              spawn_type        spawn_ct regen  param
const EnemyDef ENEMY_DEFS[] = {
    // Tier 1 — Common
    {EnemyType::Rhinovirus,     "Rhinovirus",       30,  60, 0,  1, 5,  DamageCategory::Chemical, DamageCategory::None, Color(120,200,120), 1, EnemyAbility::None,          EnemyType::Rhinovirus, 0, 0,   0},
    {EnemyType::EColi,          "E. coli",          40,  45, 0,  1, 4,  DamageCategory::Heat,     DamageCategory::None, Color(140,210,100), 1, EnemyAbility::None,          EnemyType::EColi,      0, 0,   0},
    {EnemyType::DustMite,       "Dust Mite",        15,  80, 0,  1, 3,  DamageCategory::None,     DamageCategory::None, Color(180,180,160), 1, EnemyAbility::None,          EnemyType::DustMite,   0, 0,   0},
    {EnemyType::CandidaYeast,   "Candida Yeast",    60,  30, 0,  1, 6,  DamageCategory::Chemical, DamageCategory::Cold, Color(220,200,140), 1, EnemyAbility::SplitOnDeath,  EnemyType::MiniYeast,  2, 0,   0},
    {EnemyType::PollenSpore,    "Pollen Spore",     25,  65, 0,  1, 4,  DamageCategory::Cold,     DamageCategory::None, Color(200,200,80),  1, EnemyAbility::RangeDebuff,   EnemyType::PollenSpore,0, 0,   60}, // param=debuff radius
    {EnemyType::Staphylococcus, "Staphylococcus",   50,  50, 2,  1, 5,  DamageCategory::Chemical, DamageCategory::None, Color(180,160,100), 1, EnemyAbility::None,          EnemyType::Staphylococcus,0,0, 0},
    // Tier 2 — Uncommon
    {EnemyType::Influenza,      "Influenza",        80,  50, 0,  2, 8,  DamageCategory::None,     DamageCategory::Light,Color(100,150,220), 2, EnemyAbility::MutateAtHalf,  EnemyType::Influenza,  0, 0,   0},
    {EnemyType::Salmonella,     "Salmonella",       70,  60, 0,  2, 7,  DamageCategory::Heat,     DamageCategory::None, Color(120,180,200), 2, EnemyAbility::ToxinTrail,    EnemyType::Salmonella, 0, 0,   40}, // param=trail radius
    {EnemyType::StrepChain,     "Strep Chain",      45,  40, 0,  2, 6,  DamageCategory::Chemical, DamageCategory::None, Color(140,140,220), 2, EnemyAbility::ChainLink,     EnemyType::StrepChain, 0, 0,   0.15f}, // param=speed bonus per link
    {EnemyType::Aspergillus,    "Aspergillus",      90,  35, 0,  2, 9,  DamageCategory::Heat,     DamageCategory::Chemical,Color(100,130,100),2, EnemyAbility::SpawnOnDeath,  EnemyType::TinySpore,  3, 0,   0},
    {EnemyType::Rotavirus,      "Rotavirus",        75,  50, 0,  2, 7,  DamageCategory::Chemical, DamageCategory::None, Color(120,120,200), 2, EnemyAbility::SpeedBuff,     EnemyType::Rotavirus,  0, 0,   80}, // param=aura radius
    {EnemyType::Giardia,        "Giardia",         120,  30, 8,  2, 10, DamageCategory::Chemical, DamageCategory::None, Color(100,160,180), 2, EnemyAbility::None,          EnemyType::Giardia,    0, 0,   0},
    // Tier 3 — Dangerous
    {EnemyType::MRSA,           "MRSA",            200,  45, 12, 3, 15, DamageCategory::Heat,     DamageCategory::Chemical,Color(180,100,200),3, EnemyAbility::None,          EnemyType::MRSA,       0, 0,   0},
    {EnemyType::Norovirus,      "Norovirus",       100,  65, 0,  2, 10, DamageCategory::Cold,     DamageCategory::None, Color(170,120,220), 3, EnemyAbility::None,          EnemyType::Norovirus,  0, 0,   0},
    {EnemyType::Tuberculosis,   "Tuberculosis",    350,  20, 20, 4, 25, DamageCategory::Heat,     DamageCategory::Chemical,Color(160,130,180),3, EnemyAbility::None,          EnemyType::Tuberculosis,0,0,   0},
    {EnemyType::Plasmodium,     "Plasmodium",      150,  50, 0,  3, 15, DamageCategory::Chemical, DamageCategory::None, Color(200,100,100), 3, EnemyAbility::PeriodicShield,EnemyType::Plasmodium, 0, 0,   4.0f}, // param=shield interval
    {EnemyType::Hookworm,       "Hookworm",        180,  45, 5,  3, 15, DamageCategory::Cold,     DamageCategory::None, Color(180,140,160), 3, EnemyAbility::Regeneration,  EnemyType::Hookworm,   0, 5.0f,0},
    {EnemyType::HPylori,        "H. pylori",       160,  45, 5,  3, 12, DamageCategory::Heat,     DamageCategory::Chemical,Color(150,160,130),3, EnemyAbility::None,          EnemyType::HPylori,    0, 0,   0},
    // Tier 4 — Severe
    {EnemyType::HIV,            "HIV",             250,  40, 0,  5, 20, DamageCategory::Light,    DamageCategory::Bio,  Color(220,80,80),   4, EnemyAbility::DisableTower,  EnemyType::HIV,        0, 0,   50}, // param=disable radius
    {EnemyType::RabiesVirus,    "Rabies Virus",    200,  70, 0,  4, 18, DamageCategory::Cold,     DamageCategory::Heat, Color(240,100,100), 4, EnemyAbility::EnrageAura,    EnemyType::RabiesVirus,0, 0,   100}, // param=aura radius
    {EnemyType::AnthraxSpore,   "Anthrax Spore",   400,  25, 15, 5, 30, DamageCategory::Chemical, DamageCategory::None, Color(200,80,60),   4, EnemyAbility::ToxicDeath,    EnemyType::AnthraxSpore,0,0,   60}, // param=death cloud radius
    {EnemyType::CDifficile,     "C. difficile",    280,  40, 5,  4, 22, DamageCategory::Heat,     DamageCategory::Chemical,Color(180,100,80),4, EnemyAbility::Regeneration|EnemyAbility::ChemicalHeals, EnemyType::CDifficile,0,10.0f,0},
    {EnemyType::Prion,          "Prion",           100,  50, 0,  8, 40, DamageCategory::None,     DamageCategory::None, Color(255,60,60),   4, EnemyAbility::Unkillable,    EnemyType::Prion,      0, 0,   3.0f}, // param=hold time to kill
    {EnemyType::NecrotizingFasciitis,"Nec. Fasciitis",220,65,0,  5, 25, DamageCategory::Light,    DamageCategory::None, Color(230,70,70),   4, EnemyAbility::PowerScaling,  EnemyType::NecrotizingFasciitis,0,0,0},
    // Tier 5 — Boss / Legendary
    {EnemyType::EbolaVirus,     "Ebola Virus",     800,  40, 5,  8,  50, DamageCategory::Cold,    DamageCategory::None, Color(255,180,50),  5, EnemyAbility::Hemorrhage,    EnemyType::Rhinovirus, 1, 0,   200}, // param=HP interval for spawn
    {EnemyType::BubonicPlague,  "Bubonic Plague",  1200, 20, 10, 10, 80, DamageCategory::Heat,    DamageCategory::Cold, Color(255,200,60),  5, EnemyAbility::InfectTower,   EnemyType::BubonicPlague,0,0,   40}, // param=infect radius
    {EnemyType::Smallpox,       "Smallpox",        1000, 30, 5,  8,  60, DamageCategory::Light,   DamageCategory::None, Color(255,190,70),  5, EnemyAbility::CreateNodes,   EnemyType::PoxNode,    1, 0,   200}, // param=distance interval
    {EnemyType::BiofilmColony,  "Biofilm Colony",   600, 25, 0,  10, 70, DamageCategory::None,    DamageCategory::None, Color(255,210,80),  5, EnemyAbility::ShieldAura,    EnemyType::BiofilmColony,0,0,   100}, // param=shield radius
    {EnemyType::Superbug,       "Superbug",        1500, 35, 25, 15,100, DamageCategory::None,    DamageCategory::None, Color(255,220,100), 5, EnemyAbility::RequireDebuff, EnemyType::Superbug,   0, 0,   8.0f}, // param=vulnerable duration
    {EnemyType::PandemicOmega,  "Pandemic Omega",  3000, 30, 15, 20,200, DamageCategory::None,    DamageCategory::None, Color(255,50,50),   5, EnemyAbility::PhaseShift,    EnemyType::Rhinovirus, 2, 15.0f,0},
    // Spawned types
    {EnemyType::MiniYeast,      "Mini Yeast",        20, 35, 0,  1, 2,  DamageCategory::Chemical, DamageCategory::None, Color(220,200,140), 1, EnemyAbility::None,          EnemyType::MiniYeast,  0, 0,   0},
    {EnemyType::TinySpore,      "Tiny Spore",        10, 70, 0,  1, 1,  DamageCategory::Heat,     DamageCategory::None, Color(100,130,100), 1, EnemyAbility::None,          EnemyType::TinySpore,  0, 0,   0},
    {EnemyType::PoxNode,        "Pox Node",         100,  0, 0,  0, 10, DamageCategory::Light,    DamageCategory::None, Color(200,100,100), 3, EnemyAbility::None,          EnemyType::DustMite,   1, 0,   5.0f}, // param=spawn interval
};

const EnemyDef& get_enemy_def(EnemyType type) {
    return ENEMY_DEFS[static_cast<int>(type)];
}
