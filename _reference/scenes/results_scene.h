#pragma once
#include <wander/scene/scene.h>
#include "app_globals.h"
#include "game/tutorial.h"

using namespace wander;

class ResultsScene : public Scene {
public:
    ResultsScene(AppGlobals& app, i32 level_num, i32 stars, i32 lives,
                 i32 lives_max, i32 kills, i32 gold_earned);
    void on_enter() override;
    void on_event(SDL_Event* event) override;
    void on_update(f32 dt) override;
    void on_render() override;

private:
    AppGlobals& app;
    i32 level_num;
    i32 stars;
    i32 lives, lives_max;
    i32 kills, gold_earned;
    i32 rp_earned;
    f32 anim_timer = 0;
    bool rp_awarded = false;
    i32 hover_btn = -1;

    static constexpr i32 BTN_COUNT = 4;
    static constexpr f32 BTN_W = 220;
    static constexpr f32 BTN_H = 32;
    static constexpr f32 BTN_GAP = 8;
    static constexpr f32 BTN_START_Y = 390;

    bool can_next_level() const;
    Rect btn_rect(i32 index) const;

    TutorialState tutorial;
};
