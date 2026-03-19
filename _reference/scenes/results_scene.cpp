#include "results_scene.h"
#include "level_select_scene.h"
#include "menu_scene.h"
#include "research_scene.h"
#include "game_scene.h"
#include "game/level_data.h"
#include "game/sprite_renderer.h"
#include <cstdio>

ResultsScene::ResultsScene(AppGlobals& app, i32 level_num, i32 stars, i32 lives,
                           i32 lives_max, i32 kills, i32 gold_earned)
    : app(app), level_num(level_num), stars(stars), lives(lives),
      lives_max(lives_max), kills(kills), gold_earned(gold_earned) {
    rp_earned = calc_rp_reward(stars);
}

void ResultsScene::on_enter() {
    anim_timer = 0;
    rp_awarded = false;
    hover_btn = -1;

    // Initialize tutorial if on the results step
    if (app.save.tutorial_step == static_cast<i32>(TutorialStep::RESULTS_STARS)) {
        tutorial_init(tutorial, app.save);
    }

    LOG_INFO("Results scene: level %d, stars %d, rp %d", level_num, stars, rp_earned);
}

void ResultsScene::on_event(SDL_Event* event) {
    app.input.process_event(*event);
}

bool ResultsScene::can_next_level() const {
    return stars > 0 && level_num < MAX_LEVELS;
}

Rect ResultsScene::btn_rect(i32 index) const {
    f32 cx = app.layout.win_w / 2.0f;
    f32 x = cx - BTN_W / 2;
    f32 y = BTN_START_Y + index * (BTN_H + BTN_GAP);
    return {x, y, BTN_W, BTN_H};
}

void ResultsScene::on_update(f32 dt) {
    anim_timer += dt;
    if (tutorial_active(tutorial)) tutorial.step_timer += dt;

    // Award RP once (after short delay for reveal animation)
    if (!rp_awarded && anim_timer > 1.0f) {
        rp_awarded = true;
        i32 prev_stars = app.save.level_stars[level_num - 1];
        if (stars > prev_stars) {
            i32 rp_delta = stars - prev_stars;
            app.save.rp_available += rp_delta;
            app.save.rp_total_earned += rp_delta;
            app.save.level_stars[level_num - 1] = stars;
            LOG_INFO("RP awarded: +%d (prev %d* -> %d*)", rp_delta, prev_stars, stars);
        }
        // Unlock next level
        if (stars > 0 && level_num >= app.save.highest_level_unlocked) {
            app.save.highest_level_unlocked = level_num + 1;
            if (app.save.highest_level_unlocked > MAX_LEVELS) {
                app.save.highest_level_unlocked = MAX_LEVELS;
            }
        }
        app.save_dirty = true;
    }

    // Update hover state
    hover_btn = -1;
    if (anim_timer > 1.5f) {
        Vec2 mouse = app.input.mouse_pos();
        for (i32 i = 0; i < BTN_COUNT; i++) {
            Rect r = btn_rect(i);
            if (mouse.x >= r.x && mouse.x < r.x + r.w &&
                mouse.y >= r.y && mouse.y < r.y + r.h) {
                // Skip hover on disabled Next Level
                if (i == 0 && !can_next_level()) continue;
                hover_btn = i;
                break;
            }
        }

        // Handle tutorial clicks
        if (tutorial_active(tutorial) && app.input.pressed("click")) {
            // Check skip button
            Vec2 mouse = app.input.mouse_pos();
            Rect skip_rect = {10, 10, 60, 24};
            if (mouse.x >= skip_rect.x && mouse.x < skip_rect.x + skip_rect.w &&
                mouse.y >= skip_rect.y && mouse.y < skip_rect.y + skip_rect.h) {
                tutorial_skip(tutorial, app.save);
                app.save_dirty = true;
                return;
            }
            tutorial_advance(tutorial, app.save);
            app.save_dirty = true;
            return;
        }

        // Handle click
        if (app.input.pressed("click") && hover_btn >= 0) {
            Transition fade = {TransitionType::Fade, 0.3f};
            switch (hover_btn) {
                case 0: // Next Level
                    app.scene_mgr.replace(
                        std::make_unique<GameScene>(app, level_num + 1), fade);
                    return;
                case 1: // Research Lab
                    app.scene_mgr.push(
                        std::make_unique<ResearchScene>(app), fade);
                    return;
                case 2: // Level Select
                    app.scene_mgr.replace(
                        std::make_unique<LevelSelectScene>(app), fade);
                    return;
                case 3: // Main Menu
                    app.scene_mgr.replace(
                        std::make_unique<MenuScene>(app), fade);
                    return;
            }
        }
    }

    // ESC goes to level select
    if (app.input.pressed("quit")) {
        app.scene_mgr.replace(std::make_unique<LevelSelectScene>(app),
                              {TransitionType::Fade, 0.3f});
    }
}

void ResultsScene::on_render() {
    f32 win_w = static_cast<f32>(app.layout.win_w);
    f32 win_h = static_cast<f32>(app.layout.win_h);
    draw_rect({0, 0, win_w, win_h}, Color(18, 20, 28));

    f32 cx = win_w / 2.0f;

    // Title
    bool victory = stars > 0;
    const char* title = victory ? "LEVEL COMPLETE!" : "LEVEL FAILED";
    Color title_c = victory ? Color(100, 255, 150) : Color(255, 100, 100);
    draw_text_aligned(app.font, title, {0, 40}, win_w,
                     TextAlign::Center, title_c);

    // Level name
    char buf[64];
    std::snprintf(buf, sizeof(buf), "Level %d", level_num);
    draw_text_aligned(app.font_small, buf, {0, 80}, win_w,
                     TextAlign::Center, Color(150, 150, 170));

    // Stars (animated reveal)
    f32 star_y = 120;
    f32 star_size = 50;
    f32 star_gap = 20;
    f32 total_star_w = 3 * star_size + 2 * star_gap;
    f32 star_start_x = cx - total_star_w / 2;

    for (i32 i = 0; i < 3; i++) {
        f32 reveal_time = 0.3f + i * 0.3f;
        bool earned = i < stars && anim_timer > reveal_time;
        f32 sx = star_start_x + i * (star_size + star_gap);

        if (app.sprites.loaded) {
            const char* sn = earned ? "icon_star_filled" : "icon_star_empty";
            draw_ui_sprite(app.sprites, sn, {sx, star_y, star_size, star_size});
        } else {
            draw_rect({sx, star_y, star_size, star_size}, Color(40, 40, 50));
            draw_rect_outline({sx, star_y, star_size, star_size}, Color(60, 60, 70));
            if (earned) {
                draw_rect({sx + 5, star_y + 5, star_size - 10, star_size - 10},
                         Color(255, 220, 50));
            }
        }
    }

    // Stats box
    f32 box_x = cx - 150;
    f32 box_y = 200;
    draw_rect({box_x, box_y, 300, 160}, Color(28, 30, 38));
    draw_rect_outline({box_x, box_y, 300, 160}, Color(60, 65, 80));

    f32 sy = box_y + 15;
    std::snprintf(buf, sizeof(buf), "Lives: %d / %d", lives, lives_max);
    draw_text(app.font_small, buf, {box_x + 20, sy}, Color(220, 100, 100));
    sy += app.font_small.size * 1.5f;

    std::snprintf(buf, sizeof(buf), "Enemies Killed: %d", kills);
    draw_text(app.font_small, buf, {box_x + 20, sy}, Color(200, 200, 220));
    sy += app.font_small.size * 1.5f;

    std::snprintf(buf, sizeof(buf), "Gold Earned: %d", gold_earned);
    draw_text(app.font_small, buf, {box_x + 20, sy}, Color(255, 220, 80));
    sy += app.font_small.size * 1.5f;

    // RP earned
    if (rp_awarded) {
        i32 prev_stars = app.save.level_stars[level_num - 1];
        if (stars > prev_stars || prev_stars == stars) {
            std::snprintf(buf, sizeof(buf), "RP Earned: +%d", rp_earned);
        } else {
            std::snprintf(buf, sizeof(buf), "RP Earned: +0 (already cleared)");
        }
        draw_text(app.font_small, buf, {box_x + 20, sy}, Color(100, 200, 255));
        sy += app.font_small.size * 1.5f;

        std::snprintf(buf, sizeof(buf), "Total RP: %d", app.save.rp_available);
        draw_text(app.font_small, buf, {box_x + 20, sy}, Color(80, 180, 255));
    }

    // Menu buttons (appear after animation)
    if (anim_timer > 1.5f) {
        const char* labels[BTN_COUNT] = {"Next Level", "Research Lab", "Level Select", "Main Menu"};

        for (i32 i = 0; i < BTN_COUNT; i++) {
            Rect r = btn_rect(i);
            bool disabled = (i == 0 && !can_next_level());
            bool hovered = (hover_btn == i);

            Color bg, border, text_c;
            if (disabled) {
                bg = Color(25, 25, 30);
                border = Color(40, 40, 50);
                text_c = Color(60, 60, 70);
            } else if (hovered) {
                bg = Color(50, 65, 85);
                border = Color(120, 160, 220);
                text_c = Color(220, 230, 255);
            } else {
                bg = Color(35, 40, 52);
                border = Color(70, 80, 100);
                text_c = Color(180, 185, 200);
            }

            draw_rect(r, bg);
            draw_rect_outline(r, border);
            f32 ty = r.y + (BTN_H - measure_text(app.font_small, labels[i]).y) * 0.5f;
            draw_text_aligned(app.font_small, labels[i], {r.x, ty},
                            r.w, TextAlign::Center, text_c);
        }
    }

    // Tutorial overlay
    if (tutorial_active(tutorial)) {
        // Set spotlight based on step
        if (tutorial.step == TutorialStep::RESULTS_STARS) {
            tutorial.has_spotlight = true;
            f32 star_size = 50, star_gap = 20;
            f32 total_w = 3 * star_size + 2 * star_gap;
            tutorial.spotlight = {cx - total_w / 2, 115, total_w, star_size + 10};
        } else if (tutorial.step == TutorialStep::RESULTS_RP) {
            tutorial.has_spotlight = true;
            tutorial.spotlight = {cx - 150, 285, 300, 50};
        }
        tutorial.step_timer += 0; // Timer updated in on_update
        Vec2 mouse = app.input.mouse_pos();
        tutorial_render(tutorial, app.font, app.font_small, mouse);
    }
}
