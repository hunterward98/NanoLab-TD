#pragma once
#include <wander/scene/scene.h>
#include "app_globals.h"

using namespace wander;

class MenuScene : public Scene {
public:
    MenuScene(AppGlobals& app) : app(app) {}
    void on_enter() override;
    void on_event(SDL_Event* event) override;
    void on_update(f32 dt) override;
    void on_render() override;

private:
    AppGlobals& app;
    i32 selected_button = 0;
    f32 title_anim = 0;
};
