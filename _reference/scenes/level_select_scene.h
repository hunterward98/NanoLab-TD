#pragma once
#include <wander/scene/scene.h>
#include "app_globals.h"
#include "game/tutorial.h"

using namespace wander;

class LevelSelectScene : public Scene {
public:
    LevelSelectScene(AppGlobals& app) : app(app) {}
    void on_enter() override;
    void on_event(SDL_Event* event) override;
    void on_update(f32 dt) override;
    void on_render() override;

private:
    AppGlobals& app;
    i32 selected_chapter = 0;
    i32 hover_level = -1;
    i32 scroll_offset = 0;
    TutorialState tutorial;
};
