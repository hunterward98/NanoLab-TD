#pragma once
#include "components.h"

// Initialize game state for a level
void game_init(GameState& gs, const LevelDef& level);

// Update all game systems (call once per frame)
void game_update(GameState& gs, f32 dt);

// Try to place a tower at grid position; returns true if placed
bool game_place_tower(GameState& gs, TowerType type, i32 gx, i32 gy);

// Sell a tower at grid position; returns gold refunded
i32 game_sell_tower(GameState& gs, i32 gx, i32 gy);

// Upgrade a tower at grid position; returns true if upgraded
bool game_upgrade_tower(GameState& gs, i32 gx, i32 gy, i32 target_tier);

// Calculate damage with weakness/resistance/armor/status effects
f32 calc_damage(f32 base_damage, DamageCategory category,
                const Health& hp, const EnemyDef& edef,
                const StatusEffects& status);

// Rotate a directional tower to the specified angle
void game_rotate_tower(GameState& gs, i32 gx, i32 gy, f32 angle);

// Get a hardcoded level definition (for Phase A)
LevelDef get_level_01();
