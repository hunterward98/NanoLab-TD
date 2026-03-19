#pragma once
#include <wander/scene/scene.h>
#include <wander/render/text.h>
#include <wander/audio/audio.h>

using namespace wander;

struct AppGlobals;

class SettingsScene : public Scene {
public:
    SettingsScene(AppGlobals& app);
    void on_enter() override;
    void on_event(SDL_Event* event) override;
    void on_update(f32 dt) override;
    void on_render() override;

private:
    AppGlobals& app;
    f32 master_vol, bgm_vol, sfx_vol;
    i32 dragging_slider = -1;
};
