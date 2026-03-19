#include "menu_scene.h"
#include "level_select_scene.h"
#include "research_scene.h"
#include "settings_scene.h"
#include <cstdio>

void MenuScene::on_enter() {
    selected_button = 0;
    title_anim = 0;
    LOG_INFO("Menu scene entered");
}

void MenuScene::on_event(SDL_Event* event) {
    app.input.process_event(*event);
}

void MenuScene::on_update(f32 dt) {
    title_anim += dt;

    if (app.input.pressed("click")) {
        Vec2 mpos = app.input.mouse_pos();
        f32 cx = app.layout.win_w / 2.0f;
        f32 by = 280;

        // Play button
        if (mpos.x >= cx - 120 && mpos.x < cx + 120 && mpos.y >= by && mpos.y < by + 50) {
            app.scene_mgr.push(std::make_unique<LevelSelectScene>(app),
                              {TransitionType::Fade, 0.3f});
            return;
        }
        by += 65;

        // Research button
        if (mpos.x >= cx - 120 && mpos.x < cx + 120 && mpos.y >= by && mpos.y < by + 50) {
            app.scene_mgr.push(std::make_unique<ResearchScene>(app),
                              {TransitionType::Fade, 0.3f});
            return;
        }
        by += 65;

        // Settings button
        if (mpos.x >= cx - 120 && mpos.x < cx + 120 && mpos.y >= by && mpos.y < by + 50) {
            app.scene_mgr.push(std::make_unique<SettingsScene>(app),
                              {TransitionType::Fade, 0.3f});
            return;
        }
        by += 65;

        // Quit button
        if (mpos.x >= cx - 120 && mpos.x < cx + 120 && mpos.y >= by && mpos.y < by + 50) {
            app_quit();
            return;
        }
    }

    if (app.input.pressed("quit")) {
        app_quit();
    }
}

void MenuScene::on_render() {
    // Background
    f32 win_w = static_cast<f32>(app.layout.win_w);
    f32 win_h = static_cast<f32>(app.layout.win_h);
    draw_rect({0, 0, win_w, win_h}, Color(15, 18, 25));

    // Decorative grid lines
    for (i32 x = 0; x < app.layout.win_w; x += 40) {
        draw_rect({static_cast<f32>(x), 0, 1, win_h}, Color(25, 28, 35));
    }
    for (i32 y = 0; y < app.layout.win_h; y += 40) {
        draw_rect({0, static_cast<f32>(y), win_w, 1}, Color(25, 28, 35));
    }

    // Title
    f32 cx = win_w / 2.0f;
    f32 title_y = 100 + std::sin(title_anim * 0.8f) * 3.0f;
    draw_text_aligned(app.font, "LABORATORY DEFENSE", {cx - 300, title_y}, 600,
                     TextAlign::Center, Color(200, 220, 255));
    draw_text_aligned(app.font_small, "Nanobot Tower Defense", {cx - 200, title_y + 35}, 400,
                     TextAlign::Center, Color(120, 140, 180));

    // RP display
    char rp_buf[64];
    std::snprintf(rp_buf, sizeof(rp_buf), "Research Points: %d", app.save.rp_available);
    draw_text_aligned(app.font_small, rp_buf, {cx - 200, 200}, 400, TextAlign::Center, Color(100, 200, 255));

    // Stars display
    i32 total_stars = 0;
    for (i32 i = 0; i < MAX_LEVELS; i++) total_stars += app.save.level_stars[i];
    std::snprintf(rp_buf, sizeof(rp_buf), "Stars: %d / %d", total_stars, MAX_LEVELS * 3);
    draw_text_aligned(app.font_small, rp_buf, {cx - 200, 220}, 400, TextAlign::Center, Color(255, 220, 80));

    // Buttons
    Vec2 mpos = app.input.mouse_pos();
    f32 by = 280;
    f32 btn_w = 240, btn_h = 50;
    const char* labels[] = {"PLAY", "RESEARCH LAB", "SETTINGS", "QUIT"};
    Color colors[] = {Color(50, 100, 60), Color(50, 70, 120), Color(60, 60, 80), Color(100, 50, 50)};
    Color hover_colors[] = {Color(70, 140, 80), Color(70, 100, 160), Color(90, 90, 120), Color(140, 70, 70)};

    for (i32 i = 0; i < 4; i++) {
        f32 bx = cx - btn_w * 0.5f;
        bool hovered = mpos.x >= bx && mpos.x < bx + btn_w &&
                       mpos.y >= by && mpos.y < by + btn_h;
        Color btn_c = hovered ? hover_colors[i] : colors[i];
        draw_rect({bx, by, btn_w, btn_h}, btn_c);
        draw_rect_outline({bx, by, btn_w, btn_h}, Color(btn_c.r + 40, btn_c.g + 40, btn_c.b + 40));
        f32 text_h = measure_text(app.font, labels[i]).y;
        f32 text_y = by + (btn_h - text_h) * 0.5f;
        draw_text_aligned(app.font, labels[i], {bx, text_y}, btn_w, TextAlign::Center, Color(220, 220, 240));
        by += 65;
    }

    // Version
    draw_text_aligned(app.font_small, "v0.3 - Phase E", {cx - 200, win_h - 30}, 400,
                     TextAlign::Center, Color(60, 65, 80));
}
