#pragma once
#include <wander/scene/scene.h>
#include "app_globals.h"
#include "game/research.h"
#include "game/tutorial.h"

using namespace wander;

class ResearchScene : public Scene {
public:
    ResearchScene(AppGlobals& app) : app(app) {}
    void on_enter() override;
    void on_event(SDL_Event* event) override;
    void on_update(f32 dt) override;
    void on_render() override;

private:
    AppGlobals& app;
    i32 scroll_offset = 0;
    i32 hover_node = -1;
    i32 selected_category = 0; // 0=towers, 1=global
    TutorialState tutorial;
};
