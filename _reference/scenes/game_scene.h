#pragma once
#include <wander/scene/scene.h>
#include <wander/render/text.h>
#include <wander/render/particles.h>
#include <wander/audio/audio.h>
#include "game/game_session.h"
#include "game/save_data.h"
#include "game/tutorial.h"
#include <vector>

using namespace wander;

// Forward declarations
struct AppGlobals;

class GameScene : public Scene {
public:
    GameScene(AppGlobals& app, i32 level_num);
    void on_enter() override;
    void on_exit() override;
    void on_event(SDL_Event* event) override;
    void on_update(f32 dt) override;
    void on_render() override;

private:
    void render_grid();
    void render_towers();
    void render_enemies();
    void render_enemy_shadows();
    void render_zones();
    void render_hud();
    void render_tower_panel();
    void render_placement_preview();
    void render_end_screen();
    void render_pause_menu();
    void render_particles();
    void render_wave_announcement();
    void render_wave_scout();
    void handle_mouse_click(Vec2 mouse_pos);
    void handle_right_click(Vec2 mouse_pos);
    void update_tutorial(f32 dt);
    void render_tutorial();

    // Camera transform helpers (world ↔ screen for game area)
    Vec2 world_to_screen_cam(Vec2 world_pos) const;
    Vec2 screen_to_world_cam(Vec2 screen_pos) const;
    Rect rect_cam(Rect world_rect) const;
    f32 scale_cam(f32 world_size) const;

    // Particle effects
    void spawn_death_particles(Vec2 pos, Color color);
    void spawn_hit_particles(Vec2 pos, Color color);
    void spawn_tower_fire_particles(Vec2 from, Vec2 to, Color color);
    void update_particles(f32 dt);

    AppGlobals& app;
    GameState gs;
    i32 level_num;
    i32 level_chapter = 0;
    bool show_debug = false;
    bool paused = false;
    f32 game_speed = 1.0f;

    // Stored UI rects (set by render, used by click/hover handlers)
    f32 speed_btn_x = 0;
    Rect tower_btn_rects[12] = {};
    TowerType tower_btn_types[12] = {};
    i32 tower_btn_count = 0;
    Rect upgrade_btn_rects[4] = {};
    i32 upgrade_btn_tiers[4] = {};
    i32 upgrade_btn_count = 0;
    Rect sell_btn_rect = {};
    Rect activate_btn_rect = {};
    bool activate_btn_visible = false;
    f32 end_timer = 0;
    bool results_transitioning = false;
    bool end_screen_clicked = false;

    // Inspected tower
    Entity inspected_tower = INVALID_ENTITY;
    i32 inspected_gx = -1, inspected_gy = -1;

    // Tower button hover tooltip
    i32 hover_tower_btn = -1;

    // Wave scout panel
    bool wave_scout_open = false;
    Rect wave_scout_btn_rect = {};
    i32 wave_scout_wave = 0;       // which wave to preview
    Rect wave_nav_prev_rect = {};
    Rect wave_nav_next_rect = {};

    // Particle emitters
    std::vector<ParticleEmitter> particles;

    // Audio
    SoundID sfx_place = INVALID_SOUND;
    SoundID sfx_sell = INVALID_SOUND;
    SoundID sfx_upgrade = INVALID_SOUND;
    SoundID sfx_wave = INVALID_SOUND;
    SoundID sfx_victory = INVALID_SOUND;
    SoundID sfx_defeat = INVALID_SOUND;

    // Tracking for particle/audio triggers
    i32 prev_enemies_alive = 0;
    i32 prev_wave = -1;

    // Tutorial
    TutorialState tutorial;
    i32 prev_tower_count = 0;

    // Game camera (pan/zoom within game area)
    Camera2D game_camera;
    f32 cam_zoom_target = 1.0f;
    static constexpr f32 CAM_ZOOM_MIN = 0.5f;
    static constexpr f32 CAM_ZOOM_MAX = 2.0f;
    static constexpr f32 CAM_PAN_SPEED = 300.0f;

    // Wave announcement overlay
    bool wave_announce_active = false;
    f32 wave_announce_timer = 0;
    i32 wave_announce_num = -1;
    char wave_announce_text[128] = {};
    static constexpr f32 WAVE_ANNOUNCE_DURATION = 2.5f;
    static constexpr f32 WAVE_ANNOUNCE_FADE_IN = 0.3f;
    static constexpr f32 WAVE_ANNOUNCE_FADE_OUT = 0.5f;
};
