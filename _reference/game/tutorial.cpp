#include "tutorial.h"
#include "save_data.h"
#include "components.h"
#include <wander/app/app.h>
#include <cmath>

using namespace wander;

// ============================================================
// Tutorial Messages
// ============================================================
static const char* MESSAGES[] = {
    "",  // NONE
    "Welcome to Laboratory Defense!\nLet's learn the basics.",
    "Select a tower from the panel to begin.",
    "Click a green cell near the path\nto place your tower.",
    "Your tower will attack enemies\nwithin range automatically.",
    "Enemies arrive in waves.\nThe first wave is approaching!",
    "Watch your tower attack!\nEnemy health bars show remaining HP.",
    "Rhinoviruses are weak to Chemical damage.\nMatch tower types to enemy weaknesses!",
    "Try placing a Disinfectant Sprayer.\nIt deals Chemical damage, effective\nagainst these enemies.",
    "Click a placed tower to inspect its stats.",
    "Click the upgrade button\nto power up your tower!",
    "Upgraded! Research more upgrades\nin the R&D Lab after the level.",
    "Right-click a tower to sell it\nfor 50% of its cost. Try it now!",
    "Gold refunded!\nUse it to build new towers.",
    "Great! Complete the level to earn\nstars and Research Points. Good luck!",
    "Stars are based on remaining lives.\nMore stars = more Research Points!",
    "Spend RP in the R&D Lab to unlock\nnew towers and upgrades.",
    "Level 2 is unlocked! Visit the Research\nLab to power up before your next mission.",
    "Spend RP to unlock new towers and\nupgrade paths. Upgrades make your\ntowers stronger in battle!",
    "",  // COMPLETE
};

static const char* PROMPTS[] = {
    "",  // NONE
    "Click to continue",           // WELCOME
    "",                             // SELECT_TOWER (action-based)
    "",                             // PLACE_TOWER (action-based)
    "Click to continue",           // TOWER_PLACED
    "",                             // WAIT_ENEMIES (auto)
    "",                             // COMBAT (auto)
    "Click to continue",           // ENEMY_TRAITS
    "",                             // TRY_SECOND (action-based)
    "",                             // INSPECT_TOWER (action-based)
    "",                             // UPGRADE_TOWER (action-based)
    "Click to continue",           // UPGRADE_DONE
    "",                             // SELL_PROMPT (action-based)
    "Click to continue",           // SELL_DONE
    "Click to continue",           // FREE_PLAY
    "Click to continue",           // RESULTS_STARS
    "Click to continue",           // RESULTS_RP
    "Click to continue",           // LEVEL_SELECT_HINT
    "Click to continue",           // RESEARCH_INTRO
    "",                             // COMPLETE
};

// ============================================================
// Tutorial API Implementation
// ============================================================
void tutorial_init(TutorialState& ts, SaveData& save) {
    i32 step = save.tutorial_step;
    if (step <= 0) step = static_cast<i32>(TutorialStep::WELCOME);
    if (step >= static_cast<i32>(TutorialStep::COMPLETE)) {
        ts.step = TutorialStep::NONE;
        return;
    }
    ts.step = static_cast<TutorialStep>(step);
    ts.step_timer = 0;
    ts.has_spotlight = false;
    ts.paused = tutorial_should_pause(ts.step);
}

bool tutorial_active(const TutorialState& ts) {
    return ts.step != TutorialStep::NONE && ts.step != TutorialStep::COMPLETE;
}

bool tutorial_should_pause(TutorialStep step) {
    switch (step) {
        case TutorialStep::WELCOME:
        case TutorialStep::TOWER_PLACED:
        case TutorialStep::ENEMY_TRAITS:
        case TutorialStep::UPGRADE_DONE:
        case TutorialStep::SELL_DONE:
            return true;
        default:
            return false;
    }
}

void tutorial_advance(TutorialState& ts, SaveData& save) {
    i32 next = static_cast<i32>(ts.step) + 1;
    if (next >= static_cast<i32>(TutorialStep::COMPLETE)) {
        ts.step = TutorialStep::COMPLETE;
        save.tutorial_step = static_cast<i32>(TutorialStep::COMPLETE);
        return;
    }
    ts.step = static_cast<TutorialStep>(next);
    ts.step_timer = 0;
    ts.has_spotlight = false;
    ts.paused = tutorial_should_pause(ts.step);
    save.tutorial_step = next;
}

void tutorial_skip(TutorialState& ts, SaveData& save) {
    ts.step = TutorialStep::COMPLETE;
    ts.has_spotlight = false;
    ts.paused = false;
    save.tutorial_step = static_cast<i32>(TutorialStep::COMPLETE);
}

const char* tutorial_message(TutorialStep step) {
    i32 idx = static_cast<i32>(step);
    if (idx < 0 || idx >= static_cast<i32>(TutorialStep::COMPLETE) + 1) return "";
    return MESSAGES[idx];
}

const char* tutorial_prompt(TutorialStep step) {
    i32 idx = static_cast<i32>(step);
    if (idx < 0 || idx >= static_cast<i32>(TutorialStep::COMPLETE) + 1) return "";
    return PROMPTS[idx];
}

bool tutorial_allows_click(TutorialStep step, Vec2 pos, f32 panel_x, f32 hud_h) {
    switch (step) {
        // Click-to-continue steps: any click advances
        case TutorialStep::WELCOME:
        case TutorialStep::TOWER_PLACED:
        case TutorialStep::ENEMY_TRAITS:
        case TutorialStep::UPGRADE_DONE:
        case TutorialStep::SELL_DONE:
        case TutorialStep::FREE_PLAY:
            return true;

        // Only allow clicking tower buttons in panel
        case TutorialStep::SELECT_TOWER:
            return pos.x >= panel_x;

        // Only allow clicking buildable grid cells
        case TutorialStep::PLACE_TOWER:
            return pos.x < panel_x && pos.y >= hud_h;

        // Allow tower buttons and grid cells
        case TutorialStep::TRY_SECOND:
            return pos.y >= hud_h || pos.x >= panel_x;

        // Only allow clicking occupied grid cells
        case TutorialStep::INSPECT_TOWER:
            return pos.x < panel_x && pos.y >= hud_h;

        // Only allow clicking upgrade button in panel
        case TutorialStep::UPGRADE_TOWER:
            return pos.x >= panel_x;

        // Only sell button in panel (right-click handled separately)
        case TutorialStep::SELL_PROMPT:
            return pos.x >= panel_x;

        // Auto-advance steps: no click needed
        case TutorialStep::WAIT_ENEMIES:
        case TutorialStep::COMBAT:
            return false;

        default:
            return true;
    }
}

bool tutorial_allows_right_click(TutorialStep step) {
    return step == TutorialStep::SELL_PROMPT ||
           step == TutorialStep::FREE_PLAY ||
           step == TutorialStep::NONE ||
           step == TutorialStep::COMPLETE;
}

bool tutorial_blocks_esc(TutorialStep step) {
    return step != TutorialStep::NONE && step != TutorialStep::COMPLETE &&
           step != TutorialStep::FREE_PLAY;
}

template<typename FontT>
static void render_message_box(const char* msg, const char* prompt,
                                Vec2 pos, const FontT& font_small) {
    Vec2 msg_size = measure_text(font_small, msg);
    f32 box_w = msg_size.x + 40;
    if (box_w < 280) box_w = 280;
    f32 box_h = msg_size.y + 40;
    if (prompt[0] != '\0') box_h += 24;

    // Clamp to screen bounds
    Vec2i ws = app_window_size();
    if (pos.x + box_w > ws.x) pos.x = ws.x - box_w - 10;
    if (pos.x < 10) pos.x = 10;
    if (pos.y + box_h > ws.y) pos.y = ws.y - box_h - 10;
    if (pos.y < 10) pos.y = 10;

    // Background
    draw_rect({pos.x, pos.y, box_w, box_h}, Color(15, 18, 28, 235));
    draw_rect_outline({pos.x, pos.y, box_w, box_h}, Color(100, 180, 255, 180));
    draw_rect_outline({pos.x + 1, pos.y + 1, box_w - 2, box_h - 2}, Color(50, 90, 130, 100));

    // Message text (handle newlines by splitting)
    f32 text_y = pos.y + 15;
    const char* line_start = msg;
    while (*line_start) {
        const char* line_end = line_start;
        while (*line_end && *line_end != '\n') line_end++;
        char line_buf[256];
        i32 len = static_cast<i32>(line_end - line_start);
        if (len >= 255) len = 255;
        for (i32 i = 0; i < len; i++) line_buf[i] = line_start[i];
        line_buf[len] = '\0';
        draw_text(font_small, line_buf, {pos.x + 20, text_y}, Color(230, 235, 255));
        text_y += measure_text(font_small, "A").y + 2;
        line_start = (*line_end == '\n') ? line_end + 1 : line_end;
    }

    // Prompt text
    if (prompt[0] != '\0') {
        draw_text(font_small, prompt, {pos.x + 20, pos.y + box_h - 22},
                  Color(180, 200, 255, 160));
    }
}

// ============================================================
// Main Render Function (templated core)
// ============================================================
template<typename FontT>
static bool tutorial_render_impl(const TutorialState& ts, const FontT& font_small,
                                  Vec2 mouse_pos) {
    if (!tutorial_active(ts)) return false;

    // Draw pulsing highlight border around spotlight area
    if (ts.has_spotlight) {
        f32 pulse = 0.6f + 0.4f * std::sin(ts.step_timer * 3.0f);
        u8 alpha = static_cast<u8>(pulse * 200);
        draw_rect_outline({ts.spotlight.x - 2, ts.spotlight.y - 2,
                          ts.spotlight.w + 4, ts.spotlight.h + 4},
                          Color(255, 220, 80, alpha));
    } else {
        // No overlay — just show the message box over the live game
    }

    // Calculate message position
    const char* msg = tutorial_message(ts.step);
    const char* prompt = tutorial_prompt(ts.step);
    Vec2 msg_pos;
    if (ts.has_spotlight) {
        f32 below_y = ts.spotlight.y + ts.spotlight.h + 15;
        Vec2i ws2 = app_window_size();
        if (below_y + 100 < ws2.y) {
            msg_pos = {ts.spotlight.x, below_y};
        } else {
            msg_pos = {ts.spotlight.x, ts.spotlight.y - 110};
        }
    } else {
        Vec2i ws2 = app_window_size();
        msg_pos = {ws2.x / 2.0f - 160, ws2.y / 2.0f - 50};
    }
    render_message_box(msg, prompt, msg_pos, font_small);

    // Skip button
    Rect skip_rect = {10, 10, 60, 24};
    bool skip_hovered = mouse_pos.x >= skip_rect.x && mouse_pos.x < skip_rect.x + skip_rect.w &&
                        mouse_pos.y >= skip_rect.y && mouse_pos.y < skip_rect.y + skip_rect.h;
    Color skip_bg = skip_hovered ? Color(80, 60, 60, 200) : Color(40, 35, 35, 180);
    draw_rect(skip_rect, skip_bg);
    draw_rect_outline(skip_rect, Color(150, 100, 100, 150));
    draw_text(font_small, "Skip", {skip_rect.x + 14, skip_rect.y + 4},
              skip_hovered ? Color(255, 180, 180) : Color(180, 140, 140));

    return false;
}

bool tutorial_render(const TutorialState& ts, const Font& font,
                     const Font& font_small, Vec2 mouse_pos) {
    (void)font;
    return tutorial_render_impl(ts, font_small, mouse_pos);
}

bool tutorial_render(const TutorialState& ts, const BitmapFont& font,
                     const BitmapFont& font_small, Vec2 mouse_pos) {
    (void)font;
    return tutorial_render_impl(ts, font_small, mouse_pos);
}
