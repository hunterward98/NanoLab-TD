#pragma once
#include "components.h"

// Dynamic viewport layout — recalculated on window resize.
// HUD stays at top (HUD_HEIGHT px), panel stays on right (PANEL_WIDTH px),
// game area fills the remaining space.
// All values are in logical (render-scaled) coordinates.
struct ViewportLayout {
    i32 win_w = WINDOW_WIDTH;
    i32 win_h = WINDOW_HEIGHT;
    i32 game_area_w = WINDOW_WIDTH - PANEL_WIDTH;
    i32 game_area_h = WINDOW_HEIGHT - HUD_HEIGHT;
    f32 panel_x = static_cast<f32>(WINDOW_WIDTH - PANEL_WIDTH);
    f32 render_scale = 2.0f;

    // window_w/h are physical pixels; divided by render_scale for logical coords
    void recalculate(i32 window_w, i32 window_h) {
        win_w = static_cast<i32>(window_w / render_scale);
        win_h = static_cast<i32>(window_h / render_scale);
        game_area_w = win_w - PANEL_WIDTH;
        game_area_h = win_h - HUD_HEIGHT;
        panel_x = static_cast<f32>(win_w - PANEL_WIDTH);
    }
};
