#pragma once
#include <wander/render/renderer.h>
#include <wander/render/sprite.h>
#include "components.h"
#include <string>
#include <unordered_map>

using namespace wander;

// Animation set for a single entity variant
struct AnimationSet {
    SpriteAnimation idle;
    SpriteAnimation attack;
    SpriteAnimation placement;
    SpriteAnimation destruction;
    SpriteAnimation power_down;
    SpriteAnimation move;
    SpriteAnimation death;
    SpriteAnimation special;
};

// Tower sprite key: type * 5 + tier
inline i32 tower_sprite_key(TowerType type, i32 tier) {
    return static_cast<i32>(type) * 5 + tier;
}

// The master sprite database — loaded once at startup
struct SpriteDB {
    // Atlas textures
    Texture tower_atlas;
    Texture enemy_atlas;
    Texture tile_atlas;
    Texture ui_atlas;
    Texture effect_atlas;

    // Tower animations indexed by tower_sprite_key()
    static constexpr i32 MAX_TOWER_ANIMS = static_cast<i32>(TowerType::Count) * 5;
    AnimationSet tower_anims[MAX_TOWER_ANIMS];

    // Enemy animations indexed by EnemyType enum
    AnimationSet enemy_anims[static_cast<i32>(EnemyType::Count)];

    // Named sprite regions from atlas JSON
    std::unordered_map<std::string, Recti> tower_regions;
    std::unordered_map<std::string, Recti> enemy_regions;
    std::unordered_map<std::string, Recti> tile_regions;
    std::unordered_map<std::string, Recti> ui_regions;
    std::unordered_map<std::string, Recti> effect_regions;

    bool loaded = false;
};
