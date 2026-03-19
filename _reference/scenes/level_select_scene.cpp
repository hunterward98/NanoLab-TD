#include "level_select_scene.h"
#include "game_scene.h"
#include "game/level_data.h"
#include "game/sprite_renderer.h"
#include <cstdio>

void LevelSelectScene::on_enter() {
    selected_chapter = 0;
    hover_level = -1;

    if (app.save.tutorial_step == static_cast<i32>(TutorialStep::LEVEL_SELECT_HINT)) {
        tutorial_init(tutorial, app.save);
    }

    LOG_INFO("Level select scene entered");
}

void LevelSelectScene::on_event(SDL_Event* event) {
    app.input.process_event(*event);
}

void LevelSelectScene::on_update(f32 dt) {
    (void)dt;

    Vec2 mpos = app.input.mouse_pos();

    // Back button (ESC)
    if (app.input.pressed("quit")) {
        app.scene_mgr.pop({TransitionType::Fade, 0.3f});
        return;
    }

    if (tutorial_active(tutorial)) tutorial.step_timer += dt;

    if (app.input.pressed("click")) {
        // Tutorial click handling
        if (tutorial_active(tutorial)) {
            Vec2 skip = {10, 10};
            if (mpos.x >= skip.x && mpos.x < skip.x + 60 &&
                mpos.y >= skip.y && mpos.y < skip.y + 24) {
                tutorial_skip(tutorial, app.save);
                app.save_dirty = true;
                return;
            }
            tutorial_advance(tutorial, app.save);
            app.save_dirty = true;
            return;
        }

        // Chapter tabs
        f32 tab_x = 20;
        for (i32 c = 0; c < NUM_CHAPTERS; c++) {
            f32 tab_w = 180;
            if (mpos.x >= tab_x && mpos.x < tab_x + tab_w && mpos.y >= 50 && mpos.y < 80) {
                selected_chapter = c;
                return;
            }
            tab_x += tab_w + 10;
        }

        // Level buttons
        const auto& ch = CHAPTERS[selected_chapter];
        i32 cols = 5;
        f32 start_x = 60, start_y = 120;
        f32 btn_w = 100, btn_h = 80, gap = 15;

        for (i32 lvl = ch.first_level; lvl <= ch.last_level; lvl++) {
            i32 idx = lvl - ch.first_level;
            i32 row = idx / cols;
            i32 col = idx % cols;
            f32 bx = start_x + col * (btn_w + gap);
            f32 by = start_y + row * (btn_h + gap);

            if (mpos.x >= bx && mpos.x < bx + btn_w && mpos.y >= by && mpos.y < by + btn_h) {
                if (lvl <= app.save.highest_level_unlocked) {
                    app.scene_mgr.push(std::make_unique<GameScene>(app, lvl),
                                      {TransitionType::Fade, 0.3f});
                    return;
                }
            }
        }

        // Back button
        if (mpos.x >= 20 && mpos.x < 120 && mpos.y >= app.layout.win_h - 50 && mpos.y < app.layout.win_h - 15) {
            app.scene_mgr.pop({TransitionType::Fade, 0.3f});
            return;
        }
    }
}

void LevelSelectScene::on_render() {
    f32 win_w = static_cast<f32>(app.layout.win_w);
    f32 win_h = static_cast<f32>(app.layout.win_h);
    draw_rect({0, 0, win_w, win_h}, Color(18, 20, 28));

    // Title
    draw_text(app.font, "SELECT LEVEL", {20, 10}, Color(200, 200, 220));

    // Chapter tabs
    f32 tab_x = 20;
    Vec2 mpos = app.input.mouse_pos();
    for (i32 c = 0; c < NUM_CHAPTERS; c++) {
        f32 tab_w = 180;
        bool selected = (c == selected_chapter);
        bool hovered = mpos.x >= tab_x && mpos.x < tab_x + tab_w && mpos.y >= 50 && mpos.y < 80;
        Color bg = selected ? Color(50, 60, 80) : (hovered ? Color(40, 45, 60) : Color(28, 30, 38));
        draw_rect({tab_x, 50, tab_w, 30}, bg);
        draw_rect_outline({tab_x, 50, tab_w, 30}, selected ? Color(100, 120, 180) : Color(50, 55, 65));

        char tab_label[64];
        std::snprintf(tab_label, sizeof(tab_label), "Ch.%d: %s", c + 1, CHAPTERS[c].name);
        f32 tab_th = measure_text(app.font_small, tab_label).y;
        f32 tab_ty = 50.0f + (30.0f - tab_th) * 0.5f;
        draw_text(app.font_small, tab_label, {tab_x + 5, tab_ty}, selected ? Color(220, 220, 255) : Color(130, 130, 150));
        tab_x += tab_w + 10;
    }

    // Level grid
    const auto& ch = CHAPTERS[selected_chapter];
    i32 cols = 5;
    f32 start_x = 60, start_y = 120;
    f32 btn_w = 100, btn_h = 80, gap = 15;

    for (i32 lvl = ch.first_level; lvl <= ch.last_level; lvl++) {
        i32 idx = lvl - ch.first_level;
        i32 row = idx / cols;
        i32 col = idx % cols;
        f32 bx = start_x + col * (btn_w + gap);
        f32 by = start_y + row * (btn_h + gap);

        bool unlocked = lvl <= app.save.highest_level_unlocked;
        bool hovered = unlocked && mpos.x >= bx && mpos.x < bx + btn_w && mpos.y >= by && mpos.y < by + btn_h;
        i32 stars = app.save.level_stars[lvl - 1];

        Color bg = unlocked ? (hovered ? Color(50, 60, 75) : Color(35, 38, 48)) : Color(22, 22, 28);
        draw_rect({bx, by, btn_w, btn_h}, bg);
        draw_rect_outline({bx, by, btn_w, btn_h}, unlocked ? Color(70, 80, 100) : Color(35, 35, 40));

        // Level number
        char num_buf[8];
        std::snprintf(num_buf, sizeof(num_buf), "%d", lvl);
        Color num_c = unlocked ? Color(200, 200, 220) : Color(60, 60, 70);
        draw_text(app.font, num_buf, {bx + 10, by + 8}, num_c);

        // Stars
        if (unlocked) {
            for (i32 s = 0; s < 3; s++) {
                if (app.sprites.loaded) {
                    const char* sn = (s < stars) ? "icon_star_filled" : "icon_star_empty";
                    draw_ui_sprite(app.sprites, sn, {bx + 15 + s * 22.0f, by + 50, 16, 16});
                } else {
                    Color star_c = (s < stars) ? Color(255, 220, 50) : Color(50, 50, 55);
                    draw_rect({bx + 15 + s * 22.0f, by + 50, 16, 16}, star_c);
                }
            }
        } else {
            draw_text(app.font_small, "LOCKED", {bx + 15, by + 50}, Color(60, 60, 70));
        }
    }

    // Back button
    bool back_hover = mpos.x >= 20 && mpos.x < 120 && mpos.y >= win_h - 50 && mpos.y < win_h - 15;
    draw_rect({20, win_h - 50, 100, 35},
              back_hover ? Color(60, 50, 50) : Color(40, 35, 38));
    draw_rect_outline({20, win_h - 50, 100, 35}, Color(120, 80, 80));
    f32 back_th = measure_text(app.font_small, "< BACK").y;
    f32 back_ty = (win_h - 50) + (35.0f - back_th) * 0.5f;
    draw_text(app.font_small, "< BACK", {35, back_ty}, Color(200, 150, 150));

    // RP display
    char rp_buf[32];
    std::snprintf(rp_buf, sizeof(rp_buf), "RP: %d", app.save.rp_available);
    draw_text(app.font_small, rp_buf, {win_w - 120, 14}, Color(100, 200, 255));

    // Tutorial overlay
    if (tutorial_active(tutorial)) {
        // Spotlight level 2 button area
        tutorial.has_spotlight = true;
        f32 btn_w = 100, btn_h = 80, gap = 15;
        f32 lv2_x = 60 + 1 * (btn_w + gap);  // Level 2 is index 1, col 1
        tutorial.spotlight = {lv2_x, 120, btn_w, btn_h};
        Vec2 mouse = app.input.mouse_pos();
        tutorial_render(tutorial, app.font, app.font_small, mouse);
    }
}
