#pragma once
#include <wander/core/types.h>
#include <wander/render/renderer.h>
#include <wander/scene/scene.h>
#include <wander/render/text.h>
#include <wander/input/input.h>
#include "game/save_data.h"
#include "game/settings.h"
#include "game/sprite_data.h"
#include "game/layout.h"

using namespace wander;

// Shared application state accessible by all scenes
struct AppGlobals {
    SceneManager scene_mgr;
    InputManager input;
    Font font;
    Font font_small;
    SaveData save;
    GameSettings settings;
    SpriteDB sprites;
    ViewportLayout layout;
    bool save_dirty = false; // Needs writing to disk

    // Draw helper for circles
    static void draw_circle_approx(Vec2 center, f32 radius, Color color, i32 segments = 32) {
        f32 step = 6.2832f / static_cast<f32>(segments);
        for (i32 i = 0; i < segments; i++) {
            f32 a1 = step * i;
            f32 a2 = step * (i + 1);
            Vec2 p1 = {center.x + std::cos(a1) * radius, center.y + std::sin(a1) * radius};
            Vec2 p2 = {center.x + std::cos(a2) * radius, center.y + std::sin(a2) * radius};
            f32 dx = p2.x - p1.x;
            f32 dy = p2.y - p1.y;
            draw_rect({std::min(p1.x, p2.x), std::min(p1.y, p2.y),
                       std::max(std::abs(dx), 1.0f), std::max(std::abs(dy), 1.0f)}, color);
        }
    }
};
