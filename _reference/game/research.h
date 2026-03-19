#pragma once
#include "save_data.h"

// ============================================================
// R&D Research Tree
// ============================================================

enum class ResearchCategory : u8 {
    TowerUnlock,    // Unlock a new tower type
    TowerTier2,     // Unlock Tier 2 for a tower
    TowerPath,      // Unlock a specific path (A/B/C)
    GlobalBattery,  // +100 battery capacity
    GlobalGold,     // +50 starting gold
    GlobalRange,    // +5% tower range
    GlobalReward,   // +10% enemy gold reward
};

struct ResearchNode {
    const char* name;
    const char* description;
    ResearchCategory category;
    i32 cost_rp;
    TowerType tower;    // For tower-specific nodes
    i32 path_index;     // 0=A, 1=B, 2=C (for TowerPath)
    i32 prerequisite;   // Index into RESEARCH_NODES, -1 = none
};

// Master list of all research nodes
inline const ResearchNode RESEARCH_NODES[] = {
    // Tower unlocks (towers 5-8: 3 RP each)
    /* 0*/ {"Pollen Spore Filter",  "Unlock Autoclave",          ResearchCategory::TowerUnlock, 3, TowerType::Autoclave,       0, -1},
    /* 1*/ {"Pipette Training",     "Unlock Pipette Dropper",    ResearchCategory::TowerUnlock, 3, TowerType::PipetteDropper,   0, -1},
    /* 2*/ {"Magnetic Theory",      "Unlock Magnetic Stirrer",   ResearchCategory::TowerUnlock, 3, TowerType::MagneticStirrer,  0, -1},
    /* 3*/ {"Combustion Lab",       "Unlock Bunsen Burner",      ResearchCategory::TowerUnlock, 3, TowerType::BunsenBurner,     0, -1},
    // Tower unlocks (towers 9-12: 5 RP each)
    /* 4*/ {"Cryogenics Lab",       "Unlock Cryogenic Cooler",   ResearchCategory::TowerUnlock, 5, TowerType::CryogenicCooler,  0, -1},
    /* 5*/ {"Immunology Dept",      "Unlock Antibody Injector",  ResearchCategory::TowerUnlock, 5, TowerType::AntibodyInjector, 0, -1},
    /* 6*/ {"Chemistry Wing",       "Unlock pH Modulator",       ResearchCategory::TowerUnlock, 5, TowerType::PhModulator,      0, -1},
    /* 7*/ {"Solar Research",       "Unlock Solar Cell Array",   ResearchCategory::TowerUnlock, 5, TowerType::SolarCellArray,   0, -1},

    // Tier 2 upgrades (3 RP each, requires tower unlocked)
    /* 8*/ {"UV Technology",        "UV Lamp upgrade",           ResearchCategory::TowerTier2, 3, TowerType::HalogenLamp,       0, -1},
    /* 9*/ {"Industrial Spray",     "Industrial Sprayer",        ResearchCategory::TowerTier2, 3, TowerType::DisinfectantSprayer,0, -1},
    /*10*/ {"Ultra Spin",           "Ultracentrifuge",           ResearchCategory::TowerTier2, 3, TowerType::Centrifuge,        0, -1},
    /*11*/ {"Electron Optics",      "Electron Beam",             ResearchCategory::TowerTier2, 3, TowerType::MicroscopeLaser,   0, -1},
    /*12*/ {"Pressure Systems",     "Industrial Autoclave",      ResearchCategory::TowerTier2, 3, TowerType::Autoclave,         0, 0},
    /*13*/ {"Auto Titration",       "Automated Titrator",        ResearchCategory::TowerTier2, 3, TowerType::PipetteDropper,    0, 1},
    /*14*/ {"EM Field Theory",      "EM Array",                  ResearchCategory::TowerTier2, 3, TowerType::MagneticStirrer,   0, 2},
    /*15*/ {"Plasma Physics",       "Plasma Torch",              ResearchCategory::TowerTier2, 3, TowerType::BunsenBurner,      0, 3},
    /*16*/ {"Liquid Nitrogen",      "LN2 System",                ResearchCategory::TowerTier2, 3, TowerType::CryogenicCooler,   0, 4},
    /*17*/ {"Monoclonal Abs",       "Monoclonal Injector",       ResearchCategory::TowerTier2, 3, TowerType::AntibodyInjector,  0, 5},
    /*18*/ {"pH Precision",         "Advanced pH Controller",    ResearchCategory::TowerTier2, 3, TowerType::PhModulator,       0, 6},
    /*19*/ {"Photovoltaics",        "Photovoltaic Station",      ResearchCategory::TowerTier2, 3, TowerType::SolarCellArray,    0, 7},

    // Path specializations (5 RP each, requires tier 2)
    /*20*/ {"Focused UV",           "Focused UV Beam (Path A)",  ResearchCategory::TowerPath, 5, TowerType::HalogenLamp,       0, 8},
    /*21*/ {"Germicidal",           "Germicidal Array (Path B)", ResearchCategory::TowerPath, 5, TowerType::HalogenLamp,       1, 8},
    /*22*/ {"Pressure Wash",        "Pressure Washer (Path A)",  ResearchCategory::TowerPath, 5, TowerType::DisinfectantSprayer,0, 9},
    /*23*/ {"Fumigation",           "Fumigation Cloud (Path B)", ResearchCategory::TowerPath, 5, TowerType::DisinfectantSprayer,1, 9},
    /*24*/ {"Density Sep",          "Density Separator (A)",     ResearchCategory::TowerPath, 5, TowerType::Centrifuge,        0, 10},
    /*25*/ {"Cyclone Gen",          "Cyclone Generator (B)",     ResearchCategory::TowerPath, 5, TowerType::Centrifuge,        1, 10},
    /*26*/ {"Scanning",             "Scanning Array (Path A)",   ResearchCategory::TowerPath, 5, TowerType::MicroscopeLaser,   0, 11},
    /*27*/ {"Tunneling",            "Tunneling Probe (Path B)",  ResearchCategory::TowerPath, 5, TowerType::MicroscopeLaser,   1, 11},
    /*28*/ {"Pressure Ch",          "Pressure Chamber (A)",      ResearchCategory::TowerPath, 5, TowerType::Autoclave,         0, 12},
    /*29*/ {"Steam Pipe",           "Steam Pipeline (B)",        ResearchCategory::TowerPath, 5, TowerType::Autoclave,         1, 12},
    /*30*/ {"Decon Blast",          "Decon Blast (Path C)",      ResearchCategory::TowerPath, 5, TowerType::Autoclave,         2, 12},
    /*31*/ {"Corrosive",            "Corrosive Reagent (A)",     ResearchCategory::TowerPath, 5, TowerType::PipetteDropper,    0, 13},
    /*32*/ {"Catalytic",            "Catalytic Agent (B)",       ResearchCategory::TowerPath, 5, TowerType::PipetteDropper,    1, 13},
    /*33*/ {"EMP Pulse",            "EMP Pulse (Path A)",        ResearchCategory::TowerPath, 5, TowerType::MagneticStirrer,   0, 14},
    /*34*/ {"Containment",          "Magnetic Containment (B)",  ResearchCategory::TowerPath, 5, TowerType::MagneticStirrer,   1, 14},
    /*35*/ {"Inferno Jet",          "Inferno Jet (Path A)",      ResearchCategory::TowerPath, 5, TowerType::BunsenBurner,      0, 15},
    /*36*/ {"Plasma Cut",           "Plasma Cutter (Path B)",    ResearchCategory::TowerPath, 5, TowerType::BunsenBurner,      1, 15},
    /*37*/ {"Flash Freeze",         "Flash Freeze (Path A)",     ResearchCategory::TowerPath, 5, TowerType::CryogenicCooler,   0, 16},
    /*38*/ {"Cryo Trail",           "Cryo Trail (Path B)",       ResearchCategory::TowerPath, 5, TowerType::CryogenicCooler,   1, 16},
    /*39*/ {"Immune Cascade",       "Immune Cascade (A)",        ResearchCategory::TowerPath, 5, TowerType::AntibodyInjector,  0, 17},
    /*40*/ {"Vaccine",              "Vaccine Protocol (B)",      ResearchCategory::TowerPath, 5, TowerType::AntibodyInjector,  1, 17},
    /*41*/ {"Acid Bath",            "Acid Bath (Path A)",        ResearchCategory::TowerPath, 5, TowerType::PhModulator,       0, 18},
    /*42*/ {"Alkaline Wash",        "Alkaline Wash (Path B)",    ResearchCategory::TowerPath, 5, TowerType::PhModulator,       1, 18},
    /*43*/ {"Capacitor",            "Capacitor Bank (A)",        ResearchCategory::TowerPath, 5, TowerType::SolarCellArray,    0, 19},
    /*44*/ {"Wireless",             "Wireless Charger (B)",      ResearchCategory::TowerPath, 5, TowerType::SolarCellArray,    1, 19},

    // Global upgrades (repeatable — each entry is one purchase)
    /*45*/ {"Battery +100 (1)",     "+100 battery capacity",     ResearchCategory::GlobalBattery, 2, TowerType::Count, 0, -1},
    /*46*/ {"Battery +100 (2)",     "+100 battery capacity",     ResearchCategory::GlobalBattery, 2, TowerType::Count, 0, 45},
    /*47*/ {"Battery +100 (3)",     "+100 battery capacity",     ResearchCategory::GlobalBattery, 2, TowerType::Count, 0, 46},
    /*48*/ {"Battery +100 (4)",     "+100 battery capacity",     ResearchCategory::GlobalBattery, 2, TowerType::Count, 0, 47},
    /*49*/ {"Battery +100 (5)",     "+100 battery capacity",     ResearchCategory::GlobalBattery, 2, TowerType::Count, 0, 48},
    /*50*/ {"Gold +50 (1)",         "+50 starting gold",         ResearchCategory::GlobalGold,    2, TowerType::Count, 0, -1},
    /*51*/ {"Gold +50 (2)",         "+50 starting gold",         ResearchCategory::GlobalGold,    2, TowerType::Count, 0, 50},
    /*52*/ {"Gold +50 (3)",         "+50 starting gold",         ResearchCategory::GlobalGold,    2, TowerType::Count, 0, 51},
    /*53*/ {"Gold +50 (4)",         "+50 starting gold",         ResearchCategory::GlobalGold,    2, TowerType::Count, 0, 52},
    /*54*/ {"Gold +50 (5)",         "+50 starting gold",         ResearchCategory::GlobalGold,    2, TowerType::Count, 0, 53},
    /*55*/ {"Range +5% (1)",        "+5% tower range",           ResearchCategory::GlobalRange,   3, TowerType::Count, 0, -1},
    /*56*/ {"Range +5% (2)",        "+5% tower range",           ResearchCategory::GlobalRange,   3, TowerType::Count, 0, 55},
    /*57*/ {"Range +5% (3)",        "+5% tower range",           ResearchCategory::GlobalRange,   3, TowerType::Count, 0, 56},
    /*58*/ {"Reward +10% (1)",      "+10% gold rewards",         ResearchCategory::GlobalReward,  3, TowerType::Count, 0, -1},
    /*59*/ {"Reward +10% (2)",      "+10% gold rewards",         ResearchCategory::GlobalReward,  3, TowerType::Count, 0, 58},
    /*60*/ {"Reward +10% (3)",      "+10% gold rewards",         ResearchCategory::GlobalReward,  3, TowerType::Count, 0, 59},
};

static constexpr i32 NUM_RESEARCH_NODES = sizeof(RESEARCH_NODES) / sizeof(RESEARCH_NODES[0]);

// Check if a research node is already purchased
inline bool is_research_purchased(const SaveData& sd, i32 node_idx) {
    if (node_idx < 0 || node_idx >= NUM_RESEARCH_NODES) return false;
    const auto& node = RESEARCH_NODES[node_idx];

    switch (node.category) {
        case ResearchCategory::TowerUnlock:
            return sd.tower_unlocked[static_cast<i32>(node.tower)];
        case ResearchCategory::TowerTier2:
            return sd.tower_tier2[static_cast<i32>(node.tower)];
        case ResearchCategory::TowerPath:
            return sd.tower_path[static_cast<i32>(node.tower)][node.path_index];
        case ResearchCategory::GlobalBattery:
            // Count how many battery nodes before this one are purchased
            { i32 count = 0;
              for (i32 i = 0; i < node_idx; i++) {
                  if (RESEARCH_NODES[i].category == ResearchCategory::GlobalBattery &&
                      is_research_purchased(sd, i)) count++;
              }
              return sd.battery_upgrades > count;
            }
        case ResearchCategory::GlobalGold:
            { i32 count = 0;
              for (i32 i = 0; i < node_idx; i++) {
                  if (RESEARCH_NODES[i].category == ResearchCategory::GlobalGold &&
                      is_research_purchased(sd, i)) count++;
              }
              return sd.gold_upgrades > count;
            }
        case ResearchCategory::GlobalRange:
            { i32 count = 0;
              for (i32 i = 0; i < node_idx; i++) {
                  if (RESEARCH_NODES[i].category == ResearchCategory::GlobalRange &&
                      is_research_purchased(sd, i)) count++;
              }
              return sd.range_upgrades > count;
            }
        case ResearchCategory::GlobalReward:
            { i32 count = 0;
              for (i32 i = 0; i < node_idx; i++) {
                  if (RESEARCH_NODES[i].category == ResearchCategory::GlobalReward &&
                      is_research_purchased(sd, i)) count++;
              }
              return sd.reward_upgrades > count;
            }
    }
    return false;
}

// Check if a research node can be purchased
inline bool can_purchase_research(const SaveData& sd, i32 node_idx) {
    if (node_idx < 0 || node_idx >= NUM_RESEARCH_NODES) return false;
    if (is_research_purchased(sd, node_idx)) return false;

    const auto& node = RESEARCH_NODES[node_idx];
    if (sd.rp_available < node.cost_rp) return false;

    // Check prerequisite
    if (node.prerequisite >= 0 && !is_research_purchased(sd, node.prerequisite)) return false;

    return true;
}

// Purchase a research node — modifies save data
inline bool purchase_research(SaveData& sd, i32 node_idx) {
    if (!can_purchase_research(sd, node_idx)) return false;

    const auto& node = RESEARCH_NODES[node_idx];
    sd.rp_available -= node.cost_rp;

    switch (node.category) {
        case ResearchCategory::TowerUnlock:
            sd.tower_unlocked[static_cast<i32>(node.tower)] = true;
            break;
        case ResearchCategory::TowerTier2:
            sd.tower_tier2[static_cast<i32>(node.tower)] = true;
            break;
        case ResearchCategory::TowerPath:
            sd.tower_path[static_cast<i32>(node.tower)][node.path_index] = true;
            break;
        case ResearchCategory::GlobalBattery:
            sd.battery_upgrades++;
            break;
        case ResearchCategory::GlobalGold:
            sd.gold_upgrades++;
            break;
        case ResearchCategory::GlobalRange:
            sd.range_upgrades++;
            break;
        case ResearchCategory::GlobalReward:
            sd.reward_upgrades++;
            break;
    }

    LOG_INFO("Research purchased: %s (-%d RP, %d remaining)", node.name, node.cost_rp, sd.rp_available);
    return true;
}
