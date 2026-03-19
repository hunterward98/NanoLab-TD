#pragma once
#include <wander/core/types.h>
#include <wander/save/save.h>
#include <cstring>
#include "components.h"

using namespace wander;

static constexpr i32 SAVE_VERSION = 2;
static constexpr i32 MAX_LEVELS = 60;
static constexpr i32 MAX_TOWERS = 12;

struct SaveData {
    i32 version;
    i32 rp_available;               // RP not yet spent
    i32 rp_total_earned;            // Lifetime RP earned
    i32 level_stars[MAX_LEVELS];    // 0=locked, 1-3=stars earned
    i32 highest_level_unlocked;     // Highest level accessible

    // Tower unlocks (R&D)
    bool tower_unlocked[MAX_TOWERS];
    bool tower_tier2[MAX_TOWERS];   // Tier 2 upgrade research unlocked
    bool tower_path[MAX_TOWERS][3]; // Path A/B/C research unlocked

    // Global upgrades
    i32 battery_upgrades;           // 0-5, each +100 capacity
    i32 gold_upgrades;              // 0-5, each +50 starting gold
    i32 range_upgrades;             // 0-3, each +5%
    i32 reward_upgrades;            // 0-3, each +10%

    // Tutorial
    i32 tutorial_step;              // 0 = not started, >0 = current step
};

inline void save_data_init(SaveData& sd) {
    std::memset(&sd, 0, sizeof(SaveData));
    sd.version = SAVE_VERSION;
    sd.highest_level_unlocked = 1;

    // Towers 1-4 available from start
    sd.tower_unlocked[0] = true; // Halogen Lamp
    sd.tower_unlocked[1] = true; // Disinfectant Sprayer
    sd.tower_unlocked[2] = true; // Centrifuge
    sd.tower_unlocked[3] = true; // Microscope Laser
}

inline bool save_data_write(const SaveData& sd, const char* path = "labdefense.sav") {
    return save_write(path, &sd, sizeof(SaveData));
}

inline bool save_data_read(SaveData& sd, const char* path = "labdefense.sav") {
    std::vector<u8> data;
    if (!save_read(path, data)) return false;
    if (data.size() < sizeof(SaveData)) return false;
    std::memcpy(&sd, data.data(), sizeof(SaveData));
    if (sd.version != SAVE_VERSION) {
        save_data_init(sd); // Reset on version mismatch
        return false;
    }
    return true;
}

// Calculate RP earned for a level completion
inline i32 calc_rp_reward(i32 stars) {
    return stars; // 1 star = 1 RP, 2 = 2, 3 = 3
}

// Apply global upgrades to level parameters
inline i32 apply_gold_bonus(const SaveData& sd, i32 base_gold) {
    return base_gold + sd.gold_upgrades * 50;
}

inline f32 apply_battery_bonus(const SaveData& sd, f32 base_battery) {
    return base_battery + sd.battery_upgrades * 100.0f;
}

inline f32 apply_range_bonus(const SaveData& sd, f32 base_range) {
    return base_range * (1.0f + sd.range_upgrades * 0.05f);
}

inline f32 apply_reward_bonus(const SaveData& sd, f32 base_reward) {
    return base_reward * (1.0f + sd.reward_upgrades * 0.10f);
}

// Check if a tower type is available (unlocked via R&D)
inline bool is_tower_available(const SaveData& sd, TowerType type) {
    i32 idx = static_cast<i32>(type);
    if (idx < 0 || idx >= MAX_TOWERS) return false;
    return sd.tower_unlocked[idx];
}

// Check if a tower can be upgraded to a given tier (R&D unlocked)
inline bool is_upgrade_researched(const SaveData& sd, TowerType type, i32 tier) {
    i32 idx = static_cast<i32>(type);
    if (idx < 0 || idx >= MAX_TOWERS) return false;
    if (tier == UPGRADE_BASE) return true;
    if (tier == UPGRADE_TIER2) return sd.tower_tier2[idx];
    if (tier >= UPGRADE_PATH_A && tier <= UPGRADE_PATH_C) {
        return sd.tower_path[idx][tier - UPGRADE_PATH_A];
    }
    return false;
}
