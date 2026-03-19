// Laboratory Defense TD — built on Wander engine
#include <wander/wander.h>
#include "scenes/app_globals.h"
#include "scenes/menu_scene.h"
#include "game/sprite_loader.h"

using namespace wander;

static AppGlobals app;

static void game_cb_init() {
    LOG_INFO("Laboratory Defense TD — initializing");

    app.input.init();
    app.input.bind_key("quit", SDLK_ESCAPE);
    app.input.bind_key("debug", SDLK_F3);
    app.input.bind_key("deselect", SDLK_Q);
    app.input.bind_key("speed1", SDLK_1);
    app.input.bind_key("speed2", SDLK_2);
    app.input.bind_key("speed3", SDLK_3);
    app.input.bind_key("scroll_up", SDLK_UP);
    app.input.bind_key("scroll_down", SDLK_DOWN);
    app.input.bind_key("rotate", SDLK_R);
    app.input.bind_key("cam_up", SDLK_W);
    app.input.bind_key("cam_down", SDLK_S);
    app.input.bind_key("cam_left", SDLK_A);
    app.input.bind_key("cam_right", SDLK_D);
    app.input.bind_mouse("click", 1);
    app.input.bind_mouse("right_click", 3);

    // Load fonts (m3x6 pixel font, doubled size for readability)
    app.font = font_load("assets/fonts/m3x6.ttf", 32);
    app.font_small = font_load("assets/fonts/m3x6.ttf", 32);
    app.font.shadow = {{0, 0, 0, 200}, 1.0f, 1.0f};
    app.font_small.shadow = {{0, 0, 0, 200}, 1.0f, 1.0f};

    // Load save data
    if (!save_data_read(app.save)) {
        save_data_init(app.save);
        LOG_INFO("No save found, initialized fresh save data");
    } else {
        LOG_INFO("Save loaded: RP=%d, highest_level=%d", app.save.rp_available, app.save.highest_level_unlocked);
    }

    // Load and apply settings
    settings_load(app.settings);
    settings_apply(app.settings);

    // Load sprite atlases
    sprite_db_load(app.sprites, "assets/sprites");

    // Initialize viewport layout with current window size
    Vec2i ws = app_window_size();
    app.layout.recalculate(ws.x, ws.y);

    // Push initial scene
    app.scene_mgr.push(std::make_unique<MenuScene>(app));
}

static void game_cb_event(SDL_Event* event) {
    // Update viewport layout on window resize
    if (event->type == SDL_EVENT_WINDOW_RESIZED) {
        app.layout.recalculate(event->window.data1, event->window.data2);
    }
    app.scene_mgr.on_event(event);
}

static void game_cb_update(f32 dt) {
    app.scene_mgr.update(dt);
    app.input.update(); // Clear per-frame flags AFTER scenes have read them
}

static void game_cb_render() {
    app.scene_mgr.render();
}

static void game_cb_shutdown() {
    // Save on exit
    if (app.save_dirty) {
        save_data_write(app.save);
        LOG_INFO("Save data written on shutdown");
    }
    font_destroy(app.font);
    font_destroy(app.font_small);
    sprite_db_destroy(app.sprites);
    app.input.shutdown();
    LOG_INFO("Laboratory Defense TD — shutdown");
}

int main(int /*argc*/, char* /*argv*/[]) {
    log_init(LogLevel::Debug);

    AppConfig config;
    config.title = "Laboratory Defense TD";
    config.window_width = WINDOW_WIDTH * 2;
    config.window_height = WINDOW_HEIGHT * 2;
    config.use_logical_presentation = false;  // Dynamic viewport — no scaling
    config.render_scale = 2.0f;               // Fixed 2x pixel scale
    config.min_window_width = WINDOW_WIDTH;   // Minimum 1280x720 physical
    config.min_window_height = WINDOW_HEIGHT;
    config.vsync = true;
    config.resizable = true;

    GameCallbacks callbacks;
    callbacks.on_init = game_cb_init;
    callbacks.on_event = game_cb_event;
    callbacks.on_update = game_cb_update;
    callbacks.on_render = game_cb_render;
    callbacks.on_shutdown = game_cb_shutdown;

    return app_run(config, callbacks);
}
