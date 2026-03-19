#pragma once
#include "sprite_data.h"

// Draw a tower sprite at screen position using its current animation frame
void draw_tower_sprite(const SpriteDB& db, TowerType type, i32 tier,
                       bool active, const SpriteAnimator& animator, Vec2 pos,
                       f32 scale = 1.0f);

// Draw an enemy sprite at screen position using its current animation frame
void draw_enemy_sprite(const SpriteDB& db, EnemyType type,
                       const SpriteAnimator& animator, Vec2 pos,
                       bool frozen, bool marked, f32 scale = 1.0f);

// Draw a tile sprite at a grid cell position
void draw_tile_sprite(const SpriteDB& db, const char* tile_name, Rect cell);

// Draw a UI sprite at the given destination rect
void draw_ui_sprite(const SpriteDB& db, const char* name, Rect dst);

// Draw an effect sprite at world position
void draw_effect_sprite(const SpriteDB& db, const char* name, Vec2 pos, f32 size);

// Get a region from a named sprite in an atlas
bool get_sprite_region(const std::unordered_map<std::string, Recti>& regions,
                       const char* name, Recti& out);
