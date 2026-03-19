#include "settings_scene.h"
#include "app_globals.h"
#include <cstdio>

static constexpr f32 SLIDER_X = 200;
static constexpr f32 SLIDER_W = 300;
static constexpr f32 SLIDER_START_Y = 180;
static constexpr f32 SLIDER_SPACING = 60;

SettingsScene::SettingsScene(AppGlobals& app) : app(app) {}

void SettingsScene::on_enter() {
    master_vol = app.settings.master_volume;
    bgm_vol = app.settings.bgm_volume;
    sfx_vol = app.settings.sfx_volume;
    dragging_slider = -1;
}

void SettingsScene::on_event(SDL_Event* event) {
    app.input.process_event(*event);
}

void SettingsScene::on_update(f32 dt) {
    (void)dt;

    Vec2 mpos = app.input.mouse_pos();
    f32* values[] = {&master_vol, &bgm_vol, &sfx_vol};

    if (app.input.pressed("quit")) {
        // Save settings and go back
        app.settings.master_volume = master_vol;
        app.settings.bgm_volume = bgm_vol;
        app.settings.sfx_volume = sfx_vol;
        settings_save(app.settings);
        settings_apply(app.settings);
        app.scene_mgr.pop({TransitionType::Fade, 0.3f});
        return;
    }

    // Start dragging
    if (app.input.pressed("click")) {
        for (i32 i = 0; i < 3; i++) {
            f32 sy = SLIDER_START_Y + i * SLIDER_SPACING;
            if (mpos.x >= SLIDER_X - 10 && mpos.x < SLIDER_X + SLIDER_W + 10 &&
                mpos.y >= sy - 4 && mpos.y < sy + 20) {
                dragging_slider = i;
                break;
            }
        }

        // Back button
        if (mpos.x >= 20 && mpos.x < 120 && mpos.y >= app.layout.win_h - 50 && mpos.y < app.layout.win_h - 15) {
            app.settings.master_volume = master_vol;
            app.settings.bgm_volume = bgm_vol;
            app.settings.sfx_volume = sfx_vol;
            settings_save(app.settings);
            settings_apply(app.settings);
            app.scene_mgr.pop({TransitionType::Fade, 0.3f});
            return;
        }
    }

    // Continue dragging
    if (dragging_slider >= 0 && app.input.held("click")) {
        f32 val = (mpos.x - SLIDER_X) / SLIDER_W;
        if (val < 0) val = 0;
        if (val > 1) val = 1;
        *values[dragging_slider] = val;

        // Apply in real-time
        app.settings.master_volume = master_vol;
        app.settings.bgm_volume = bgm_vol;
        app.settings.sfx_volume = sfx_vol;
        settings_apply(app.settings);
    }

    // Stop dragging
    if (app.input.released("click")) {
        dragging_slider = -1;
    }
}

void SettingsScene::on_render() {
    draw_rect({0, 0, static_cast<f32>(app.layout.win_w), static_cast<f32>(app.layout.win_h)}, Color(18, 20, 28));

    draw_text(app.font, "SETTINGS", {20, 10}, Color(200, 200, 220));

    const char* labels[] = {"Master Volume", "Music Volume", "SFX Volume"};
    f32* values[] = {&master_vol, &bgm_vol, &sfx_vol};
    Vec2 mpos = app.input.mouse_pos();

    for (i32 i = 0; i < 3; i++) {
        f32 sy = SLIDER_START_Y + i * SLIDER_SPACING;

        // Label
        draw_text(app.font_small, labels[i], {40, sy}, Color(180, 180, 200));

        // Track background
        draw_rect({SLIDER_X, sy + 4, SLIDER_W, 8}, Color(40, 40, 50));

        // Fill
        draw_rect({SLIDER_X, sy + 4, SLIDER_W * (*values[i]), 8}, Color(100, 200, 255));

        // Handle
        f32 hx = SLIDER_X + SLIDER_W * (*values[i]);
        bool hovering = (dragging_slider == i) ||
                        (mpos.x >= hx - 8 && mpos.x < hx + 8 && mpos.y >= sy && mpos.y < sy + 16);
        Color handle_c = hovering ? Color(255, 255, 255) : Color(200, 200, 220);
        draw_rect({hx - 6, sy, 12, 16}, handle_c);

        // Value text
        char val_buf[8];
        std::snprintf(val_buf, sizeof(val_buf), "%d%%", static_cast<i32>(*values[i] * 100));
        draw_text(app.font_small, val_buf, {SLIDER_X + SLIDER_W + 15, sy}, Color(150, 150, 170));
    }

    // Back button
    bool back_hover = mpos.x >= 20 && mpos.x < 120 &&
                      mpos.y >= app.layout.win_h - 50 && mpos.y < app.layout.win_h - 15;
    draw_rect({20, static_cast<f32>(app.layout.win_h - 50), 100, 35},
              back_hover ? Color(60, 50, 50) : Color(40, 35, 38));
    draw_rect_outline({20, static_cast<f32>(app.layout.win_h - 50), 100, 35}, Color(120, 80, 80));
    f32 back_th = measure_text(app.font_small, "< BACK").y;
    f32 back_ty = static_cast<f32>(app.layout.win_h - 50) + (35.0f - back_th) * 0.5f;
    draw_text(app.font_small, "< BACK", {35, back_ty}, Color(200, 150, 150));
}
