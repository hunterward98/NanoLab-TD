#pragma once
#include <wander/core/types.h>
#include <wander/render/text.h>
#include <wander/render/bitmap_font.h>

using namespace wander;

// Forward declarations
struct SaveData;
struct GameState;

// ============================================================
// Tutorial Step Definitions
// ============================================================
enum class TutorialStep : i32 {
    NONE = 0,

    // Phase 1: In-Game (Level 1)
    WELCOME,
    SELECT_TOWER,
    PLACE_TOWER,
    TOWER_PLACED,
    WAIT_ENEMIES,
    COMBAT,
    ENEMY_TRAITS,
    TRY_SECOND,
    INSPECT_TOWER,
    UPGRADE_TOWER,
    UPGRADE_DONE,
    SELL_PROMPT,
    SELL_DONE,
    FREE_PLAY,

    // Phase 2: Results Screen
    RESULTS_STARS,
    RESULTS_RP,

    // Phase 3: Level Select
    LEVEL_SELECT_HINT,

    // Phase 4: Research Scene
    RESEARCH_INTRO,

    // Done
    COMPLETE
};

// ============================================================
// Tutorial State
// ============================================================
struct TutorialState {
    TutorialStep step = TutorialStep::NONE;
    f32 step_timer = 0;         // Time in current step
    Rect spotlight = {};        // Area to highlight (empty = full dim overlay)
    bool has_spotlight = false;  // Whether spotlight is active
    bool paused = false;        // Whether game should be paused for this step
};

// ============================================================
// Tutorial API
// ============================================================

// Initialize tutorial state from save data. Call on scene enter.
void tutorial_init(TutorialState& ts, SaveData& save);

// Check if tutorial is currently running
bool tutorial_active(const TutorialState& ts);

// Check if game should be paused for current tutorial step
bool tutorial_should_pause(TutorialStep step);

// Advance to next step, persist to save
void tutorial_advance(TutorialState& ts, SaveData& save);

// Skip tutorial entirely
void tutorial_skip(TutorialState& ts, SaveData& save);

// Get the message text for current step
const char* tutorial_message(TutorialStep step);

// Get the action prompt for current step (e.g., "Click to continue")
const char* tutorial_prompt(TutorialStep step);

// Check if a left-click at the given position is allowed during this tutorial step
// panel_x = start of tower panel, hud_h = HUD height
bool tutorial_allows_click(TutorialStep step, Vec2 pos, f32 panel_x, f32 hud_h);

// Check if right-click is allowed during this step
bool tutorial_allows_right_click(TutorialStep step);

// Check if ESC should be blocked during tutorial
bool tutorial_blocks_esc(TutorialStep step);

// ============================================================
// Tutorial Rendering
// ============================================================

// Render the full tutorial overlay (spotlight + message + skip button)
bool tutorial_render(const TutorialState& ts, const Font& font,
                     const Font& font_small, Vec2 mouse_pos);
bool tutorial_render(const TutorialState& ts, const BitmapFont& font,
                     const BitmapFont& font_small, Vec2 mouse_pos);
