#include "research_scene.h"
#include <cstdio>
#include <cmath>

void ResearchScene::on_enter() {
    scroll_offset = 0;
    hover_node = -1;
    selected_category = 0;

    if (app.save.tutorial_step == static_cast<i32>(TutorialStep::RESEARCH_INTRO)) {
        tutorial_init(tutorial, app.save);
    }

    LOG_INFO("Research scene entered, RP available: %d", app.save.rp_available);
}

void ResearchScene::on_event(SDL_Event* event) {
    app.input.process_event(*event);
}

void ResearchScene::on_update(f32 dt) {
    (void)dt;

    Vec2 mpos = app.input.mouse_pos();

    // Back button (ESC)
    if (app.input.pressed("quit")) {
        // Save if dirty
        if (app.save_dirty) {
            save_data_write(app.save);
            app.save_dirty = false;
        }
        app.scene_mgr.pop({TransitionType::Fade, 0.3f});
        return;
    }

    if (tutorial_active(tutorial)) tutorial.step_timer += dt;

    // Category tabs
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
        f32 tab_x = 20;
        for (i32 c = 0; c < 3; c++) {
            f32 tab_w = 160;
            if (mpos.x >= tab_x && mpos.x < tab_x + tab_w && mpos.y >= 50 && mpos.y < 80) {
                selected_category = c;
                scroll_offset = 0;
                return;
            }
            tab_x += tab_w + 10;
        }

        // Node buttons
        f32 start_y = 100 - static_cast<f32>(scroll_offset);
        f32 node_h = 60;
        f32 node_w = 500;
        f32 node_x = 40;
        i32 drawn = 0;

        for (i32 i = 0; i < NUM_RESEARCH_NODES; i++) {
            const auto& node = RESEARCH_NODES[i];

            // Filter by category
            bool show = false;
            if (selected_category == 0 && node.category == ResearchCategory::TowerUnlock) show = true;
            if (selected_category == 1 && (node.category == ResearchCategory::TowerTier2 ||
                                           node.category == ResearchCategory::TowerPath)) show = true;
            if (selected_category == 2 && (node.category == ResearchCategory::GlobalBattery ||
                                           node.category == ResearchCategory::GlobalGold ||
                                           node.category == ResearchCategory::GlobalRange ||
                                           node.category == ResearchCategory::GlobalReward)) show = true;
            if (!show) continue;

            f32 ny = start_y + drawn * (node_h + 8);
            if (ny > -node_h && ny < app.layout.win_h) {
                if (mpos.x >= node_x && mpos.x < node_x + node_w &&
                    mpos.y >= ny && mpos.y < ny + node_h) {
                    if (can_purchase_research(app.save, i)) {
                        purchase_research(app.save, i);
                        app.save_dirty = true;
                    }
                    return;
                }
            }
            drawn++;
        }

        // Back button
        if (mpos.x >= 20 && mpos.x < 120 && mpos.y >= app.layout.win_h - 50 && mpos.y < app.layout.win_h - 15) {
            if (app.save_dirty) {
                save_data_write(app.save);
                app.save_dirty = false;
            }
            app.scene_mgr.pop({TransitionType::Fade, 0.3f});
            return;
        }
    }

    // Scroll with mouse wheel or arrow keys
    f32 wheel = app.input.mouse_wheel_y();
    if (wheel > 0 || app.input.pressed("scroll_up") || app.input.held("scroll_up")) {
        scroll_offset -= 40;
        if (scroll_offset < 0) scroll_offset = 0;
    }
    if (wheel < 0 || app.input.pressed("scroll_down") || app.input.held("scroll_down")) {
        scroll_offset += 40;
    }
}

void ResearchScene::on_render() {
    draw_rect({0, 0, static_cast<f32>(app.layout.win_w), static_cast<f32>(app.layout.win_h)}, Color(18, 20, 28));

    // Title + RP display
    draw_text(app.font, "R&D LABORATORY", {20, 10}, Color(200, 200, 220));

    char rp_buf[32];
    std::snprintf(rp_buf, sizeof(rp_buf), "RP: %d", app.save.rp_available);
    draw_text(app.font, rp_buf, {static_cast<f32>(app.layout.win_w) - 200, 10}, Color(100, 200, 255));

    // Category tabs
    Vec2 mpos = app.input.mouse_pos();
    const char* cats[] = {"Tower Unlocks", "Tower Upgrades", "Global Bonuses"};
    f32 tab_x = 20;
    for (i32 c = 0; c < 3; c++) {
        f32 tab_w = 160;
        bool sel = (c == selected_category);
        bool hov = mpos.x >= tab_x && mpos.x < tab_x + tab_w && mpos.y >= 50 && mpos.y < 80;
        Color bg = sel ? Color(50, 60, 80) : (hov ? Color(40, 45, 60) : Color(28, 30, 38));
        draw_rect({tab_x, 50, tab_w, 30}, bg);
        draw_rect_outline({tab_x, 50, tab_w, 30}, sel ? Color(100, 120, 180) : Color(50, 55, 65));
        f32 tab_th = measure_text(app.font_small, cats[c]).y;
        f32 tab_ty = 50.0f + (30.0f - tab_th) * 0.5f;
        draw_text(app.font_small, cats[c], {tab_x + 8, tab_ty},
                  sel ? Color(220, 220, 255) : Color(130, 130, 150));
        tab_x += tab_w + 10;
    }

    // Node list
    f32 start_y = 100 - static_cast<f32>(scroll_offset);
    f32 node_h = 60;
    f32 node_w = 500;
    f32 node_x = 40;
    i32 drawn = 0;

    for (i32 i = 0; i < NUM_RESEARCH_NODES; i++) {
        const auto& node = RESEARCH_NODES[i];

        bool show = false;
        if (selected_category == 0 && node.category == ResearchCategory::TowerUnlock) show = true;
        if (selected_category == 1 && (node.category == ResearchCategory::TowerTier2 ||
                                       node.category == ResearchCategory::TowerPath)) show = true;
        if (selected_category == 2 && (node.category == ResearchCategory::GlobalBattery ||
                                       node.category == ResearchCategory::GlobalGold ||
                                       node.category == ResearchCategory::GlobalRange ||
                                       node.category == ResearchCategory::GlobalReward)) show = true;
        if (!show) continue;

        f32 ny = start_y + drawn * (node_h + 8);

        // Clip to visible area
        if (ny > app.layout.win_h || ny + node_h < 50) { drawn++; continue; }

        bool purchased = is_research_purchased(app.save, i);
        bool can_buy = can_purchase_research(app.save, i);
        bool hov = mpos.x >= node_x && mpos.x < node_x + node_w &&
                   mpos.y >= ny && mpos.y < ny + node_h;

        // Background
        Color bg;
        if (purchased) bg = Color(30, 50, 30);
        else if (can_buy && hov) bg = Color(45, 50, 65);
        else if (can_buy) bg = Color(35, 38, 48);
        else bg = Color(25, 25, 30);

        draw_rect({node_x, ny, node_w, node_h}, bg);

        Color border = purchased ? Color(60, 120, 60) : (can_buy ? Color(70, 80, 100) : Color(40, 40, 50));
        draw_rect_outline({node_x, ny, node_w, node_h}, border);

        // Name
        Color name_c = purchased ? Color(100, 200, 100) : (can_buy ? Color(200, 200, 220) : Color(80, 80, 90));
        draw_text(app.font_small, node.name, {node_x + 10, ny + 8}, name_c);

        // Description
        Color desc_c = purchased ? Color(80, 150, 80) : (can_buy ? Color(150, 150, 170) : Color(60, 60, 70));
        draw_text(app.font_small, node.description, {node_x + 10, ny + 28}, desc_c);

        // Cost / status
        if (purchased) {
            draw_text(app.font_small, "PURCHASED", {node_x + node_w - 110, ny + 8}, Color(80, 180, 80));
        } else {
            char cost_buf[16];
            std::snprintf(cost_buf, sizeof(cost_buf), "%d RP", node.cost_rp);
            Color cost_c = can_buy ? Color(100, 200, 255) : Color(100, 60, 60);
            draw_text(app.font_small, cost_buf, {node_x + node_w - 70, ny + 8}, cost_c);

            if (!can_buy && node.prerequisite >= 0 && !is_research_purchased(app.save, node.prerequisite)) {
                draw_text(app.font_small, "Requires:", {node_x + node_w - 180, ny + 30}, Color(120, 80, 80));
                draw_text(app.font_small, RESEARCH_NODES[node.prerequisite].name,
                         {node_x + node_w - 110, ny + 30}, Color(140, 100, 100));
            }
        }

        // Tower color indicator for tower-related nodes
        if (node.tower != TowerType::Count) {
            const TowerDef& tdef = get_tower_def(node.tower);
            draw_rect({node_x + node_w - 24, ny + 34, 16, 16}, tdef.color);
        }

        drawn++;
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

    // Scroll hint
    if (drawn > 8) {
        draw_text(app.font_small, "Scroll or arrow keys", {static_cast<f32>(app.layout.win_w) - 200,
                  static_cast<f32>(app.layout.win_h - 44)}, Color(80, 80, 100));
    }

    // Tutorial overlay
    if (tutorial_active(tutorial)) {
        tutorial.has_spotlight = true;
        tutorial.spotlight = {40, 100, 500, 200};
        Vec2 mouse = app.input.mouse_pos();
        tutorial_render(tutorial, app.font, app.font_small, mouse);
    }
}
