#include "sprite_renderer.h"

static constexpr f32 TOWER_DRAW_SIZE = 32.0f;
static constexpr f32 ENEMY_DRAW_SIZE = 16.0f;

bool get_sprite_region(const std::unordered_map<std::string, Recti>& regions,
                       const char* name, Recti& out) {
    auto it = regions.find(name);
    if (it == regions.end()) return false;
    out = it->second;
    return true;
}

void draw_tower_sprite(const SpriteDB& db, TowerType type, i32 tier,
                       bool active, const SpriteAnimator& animator, Vec2 pos,
                       f32 scale) {
    if (!db.loaded) return;

    const SpriteFrame* frame = animator.current_frame();
    if (!frame || frame->region.w == 0) return;

    f32 size = TOWER_DRAW_SIZE * scale;
    f32 half = size / 2.0f;
    Rect dst = {pos.x - half, pos.y - half, size, size};
    Color tint_color = active ? Color::white() : Color(120, 120, 120);

    draw_texture_ex(db.tower_atlas, frame->region, dst,
                    0.0f, {0.5f, 0.5f}, false, false, tint_color);
}

void draw_enemy_sprite(const SpriteDB& db, EnemyType type,
                       const SpriteAnimator& animator, Vec2 pos,
                       bool frozen, bool marked, f32 scale) {
    if (!db.loaded) return;

    const SpriteFrame* frame = animator.current_frame();
    if (!frame || frame->region.w == 0) return;

    f32 size = ENEMY_DRAW_SIZE * scale;
    f32 half = size / 2.0f;
    Rect dst = {pos.x - half, pos.y - half, size, size};

    Color tint_color = Color::white();
    if (frozen) tint_color = Color(150, 200, 255);
    else if (marked) tint_color = Color(255, 200, 220);

    draw_texture_ex(db.enemy_atlas, frame->region, dst,
                    0.0f, {0.5f, 0.5f}, false, false, tint_color);
}

void draw_tile_sprite(const SpriteDB& db, const char* tile_name, Rect cell) {
    if (!db.loaded) return;
    Recti region;
    if (!get_sprite_region(db.tile_regions, tile_name, region)) return;
    draw_texture_region(db.tile_atlas, region, cell);
}

void draw_ui_sprite(const SpriteDB& db, const char* name, Rect dst) {
    if (!db.loaded) return;
    Recti region;
    if (!get_sprite_region(db.ui_regions, name, region)) return;
    draw_texture_region(db.ui_atlas, region, dst);
}

void draw_effect_sprite(const SpriteDB& db, const char* name, Vec2 pos, f32 size) {
    if (!db.loaded) return;
    Recti region;
    if (!get_sprite_region(db.effect_regions, name, region)) return;
    f32 half = size / 2.0f;
    Rect dst = {pos.x - half, pos.y - half, size, size};
    draw_texture_region(db.effect_atlas, region, dst);
}
