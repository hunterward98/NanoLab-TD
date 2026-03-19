#include "game_scene.h"
#include "app_globals.h"
#include "results_scene.h"
#include "game/level_data.h"
#include "game/chapter_themes.h"
#include "game/sprite_renderer.h"
#include <cstdio>

static constexpr i32 TOWER_BUTTON_SIZE = 50;
static constexpr i32 TOWER_BUTTON_PADDING = 8;
static constexpr i32 TOWER_BUTTONS_PER_ROW = 2;

static const char* DMG_NAMES_GLOBAL[] = {"Heat", "Chemical", "Cold", "Light", "Physical", "Bio", "None"};
static const Color DMG_COLORS[] = {
    {255, 120, 60},   // Heat
    {120, 220, 80},   // Chemical
    {100, 180, 255},  // Cold
    {255, 240, 100},  // Light
    {180, 180, 180},  // Physical
    {200, 100, 220},  // Bio
    {120, 120, 120},  // None
};

// Get a short label for the most notable enemy ability
static const char* get_ability_label(EnemyAbility abilities) {
    if (has_ability(abilities, EnemyAbility::PhaseShift))     return "Phase Shift";
    if (has_ability(abilities, EnemyAbility::Unkillable))     return "Unkillable";
    if (has_ability(abilities, EnemyAbility::InfectTower))    return "Infect Tower";
    if (has_ability(abilities, EnemyAbility::DisableTower))   return "Disable Tower";
    if (has_ability(abilities, EnemyAbility::RequireDebuff))  return "Needs Debuff";
    if (has_ability(abilities, EnemyAbility::ShieldAura))     return "Shield Aura";
    if (has_ability(abilities, EnemyAbility::Regeneration))   return "Regeneration";
    if (has_ability(abilities, EnemyAbility::PeriodicShield)) return "Periodic Shield";
    if (has_ability(abilities, EnemyAbility::SplitOnDeath))   return "Splits on Death";
    if (has_ability(abilities, EnemyAbility::SpawnOnDeath))   return "Spawns on Death";
    if (has_ability(abilities, EnemyAbility::ChemicalHeals))  return "Chem Heals";
    if (has_ability(abilities, EnemyAbility::ToxinTrail))     return "Toxin Trail";
    if (has_ability(abilities, EnemyAbility::EnrageAura))     return "Enrage Aura";
    if (has_ability(abilities, EnemyAbility::CreateNodes))    return "Creates Nodes";
    if (has_ability(abilities, EnemyAbility::MutateAtHalf))   return "Mutates at 50%";
    if (has_ability(abilities, EnemyAbility::SpeedBuff))      return "Speed Buff";
    if (has_ability(abilities, EnemyAbility::ChainLink))      return "Chain Link";
    if (has_ability(abilities, EnemyAbility::RangeDebuff))    return "Range Debuff";
    if (has_ability(abilities, EnemyAbility::PowerScaling))   return "Power Scaling";
    if (has_ability(abilities, EnemyAbility::Hemorrhage))     return "Hemorrhage";
    if (has_ability(abilities, EnemyAbility::ToxicDeath))     return "Toxic Death";
    return nullptr;
}

GameScene::GameScene(AppGlobals& app, i32 level_num) : app(app), level_num(level_num) {}

// ============================================================
// Camera Transform Helpers
// ============================================================
Vec2 GameScene::world_to_screen_cam(Vec2 world_pos) const {
    Vec2 center_screen = {
        app.layout.game_area_w / 2.0f,
        HUD_HEIGHT + app.layout.game_area_h / 2.0f
    };
    return center_screen + (world_pos - game_camera.position) * game_camera.zoom;
}

Vec2 GameScene::screen_to_world_cam(Vec2 screen_pos) const {
    Vec2 center_screen = {
        app.layout.game_area_w / 2.0f,
        HUD_HEIGHT + app.layout.game_area_h / 2.0f
    };
    return game_camera.position + (screen_pos - center_screen) / game_camera.zoom;
}

Rect GameScene::rect_cam(Rect world_rect) const {
    Vec2 sp = world_to_screen_cam({world_rect.x, world_rect.y});
    return {sp.x, sp.y, world_rect.w * game_camera.zoom, world_rect.h * game_camera.zoom};
}

f32 GameScene::scale_cam(f32 world_size) const {
    return world_size * game_camera.zoom;
}

void GameScene::on_enter() {
    LevelDef level = get_level(level_num);
    level_chapter = level.chapter;
    // Apply global bonuses from R&D
    level.starting_gold = apply_gold_bonus(app.save, level.starting_gold);
    level.battery_capacity = apply_battery_bonus(app.save, level.battery_capacity);
    game_init(gs, level);

    end_timer = 0;
    prev_enemies_alive = 0;
    prev_wave = -1;
    prev_tower_count = 0;

    // Initialize tutorial for level 1 on fresh save
    if (level_num == 1 && app.save.tutorial_step < static_cast<i32>(TutorialStep::FREE_PLAY)) {
        // Auto-grant Halogen Lamp Tier2 research for upgrade tutorial
        app.save.tower_tier2[0] = true;
        tutorial_init(tutorial, app.save);
        if (tutorial_active(tutorial)) paused = tutorial_should_pause(tutorial.step);
    }

    // Initialize game camera centered on the grid world
    f32 world_w = static_cast<f32>(GRID_COLS * CELL_SIZE);
    f32 world_h = static_cast<f32>(GRID_ROWS * CELL_SIZE);
    game_camera.position = {world_w / 2.0f, HUD_HEIGHT + world_h / 2.0f};
    game_camera.viewport_size = {static_cast<f32>(app.layout.game_area_w),
                                  static_cast<f32>(app.layout.game_area_h)};
    game_camera.zoom = 1.0f;
    cam_zoom_target = 1.0f;
    game_camera.use_bounds = true;
    game_camera.bounds = {0, static_cast<f32>(HUD_HEIGHT), world_w, world_h};

    // Load audio (graceful failure if files don't exist)
    sfx_place = audio_load("assets/audio/place.wav");
    sfx_sell = audio_load("assets/audio/sell.wav");
    sfx_upgrade = audio_load("assets/audio/upgrade.wav");
    sfx_wave = audio_load("assets/audio/wave.wav");
    sfx_victory = audio_load("assets/audio/victory.wav");
    sfx_defeat = audio_load("assets/audio/defeat.wav");
}

void GameScene::on_exit() {
    // Unload audio
    if (sfx_place != INVALID_SOUND) audio_unload(sfx_place);
    if (sfx_sell != INVALID_SOUND) audio_unload(sfx_sell);
    if (sfx_upgrade != INVALID_SOUND) audio_unload(sfx_upgrade);
    if (sfx_wave != INVALID_SOUND) audio_unload(sfx_wave);
    if (sfx_victory != INVALID_SOUND) audio_unload(sfx_victory);
    if (sfx_defeat != INVALID_SOUND) audio_unload(sfx_defeat);
}

void GameScene::on_event(SDL_Event* event) {
    app.input.process_event(*event);

    // Defeat screen: click to continue to results
    if (gs.phase == GamePhase::Lost && event->type == SDL_EVENT_MOUSE_BUTTON_UP) {
        end_screen_clicked = true;
    }
}

void GameScene::on_update(f32 dt) {
    // Camera pan (WASD)
    {
        Vec2 cam_vel = {0, 0};
        if (app.input.held("cam_up"))    cam_vel.y -= 1;
        if (app.input.held("cam_down"))  cam_vel.y += 1;
        if (app.input.held("cam_left"))  cam_vel.x -= 1;
        if (app.input.held("cam_right")) cam_vel.x += 1;
        if (cam_vel.x != 0 || cam_vel.y != 0) {
            f32 len = std::sqrt(cam_vel.x * cam_vel.x + cam_vel.y * cam_vel.y);
            cam_vel = cam_vel * (1.0f / len);
            game_camera.position = game_camera.position +
                cam_vel * (CAM_PAN_SPEED / game_camera.zoom) * dt;
        }

        // Camera zoom (scroll wheel)
        f32 wheel = app.input.mouse_wheel_y();
        if (wheel != 0) {
            cam_zoom_target = clamp(cam_zoom_target + wheel * 0.15f,
                                    CAM_ZOOM_MIN, CAM_ZOOM_MAX);
        }
        game_camera.zoom = lerp(game_camera.zoom, cam_zoom_target,
                                1.0f - std::pow(0.001f, dt));

        // Update viewport size to match current window layout
        game_camera.viewport_size = {static_cast<f32>(app.layout.game_area_w),
                                      static_cast<f32>(app.layout.game_area_h)};

        // Clamp camera to bounds (center if viewport > world)
        f32 world_w = static_cast<f32>(GRID_COLS * CELL_SIZE);
        f32 world_h = static_cast<f32>(GRID_ROWS * CELL_SIZE);
        f32 view_w = app.layout.game_area_w / game_camera.zoom;
        f32 view_h = app.layout.game_area_h / game_camera.zoom;

        if (view_w >= world_w) {
            game_camera.position.x = world_w / 2.0f;
        } else {
            f32 half_vw = view_w / 2.0f;
            game_camera.position.x = clamp(game_camera.position.x,
                game_camera.bounds.x + half_vw,
                game_camera.bounds.x + game_camera.bounds.w - half_vw);
        }
        if (view_h >= world_h) {
            game_camera.position.y = HUD_HEIGHT + world_h / 2.0f;
        } else {
            f32 half_vh = view_h / 2.0f;
            game_camera.position.y = clamp(game_camera.position.y,
                game_camera.bounds.y + half_vh,
                game_camera.bounds.y + game_camera.bounds.h - half_vh);
        }
    }

    // Update hover
    Vec2 mpos = app.input.mouse_pos();
    gs.hover_gx = -1;
    gs.hover_gy = -1;
    gs.hover_valid = false;

    if (mpos.x < app.layout.panel_x && mpos.y >= HUD_HEIGHT) {
        Vec2 world_mpos = screen_to_world_cam(mpos);
        Vec2i gc = world_to_grid(world_mpos);
        if (grid_in_bounds(gc.x, gc.y)) {
            gs.hover_gx = gc.x;
            gs.hover_gy = gc.y;
            gs.hover_valid = (gs.grid[gc.y * GRID_COLS + gc.x] == 0) &&
                             gs.has_tower_selected &&
                             gs.gold >= get_tower_def(gs.selected_tower_type).gold_cost;
        }
    }

    // Clicks (filtered by tutorial)
    if (app.input.pressed("click")) {
        if (tutorial_active(tutorial)) {
            // Skip button is always reachable during tutorial
            Rect skip_rect = {10, 10, 60, 24};
            if (skip_rect.contains(mpos)) {
                tutorial_skip(tutorial, app.save);
                paused = false;
                app.save_dirty = true;
            } else if (tutorial_allows_click(tutorial.step, mpos,
                                             app.layout.panel_x,
                                             static_cast<f32>(HUD_HEIGHT))) {
                handle_mouse_click(mpos);
            }
        } else {
            handle_mouse_click(mpos);
        }
    }
    if (app.input.pressed("right_click")) {
        if (!tutorial_active(tutorial) || tutorial_allows_right_click(tutorial.step)) {
            handle_right_click(mpos);
        }
    }

    // Keyboard
    if (app.input.pressed("quit") && !tutorial_blocks_esc(tutorial.step)) {
        if (paused) {
            paused = false;
        } else if (gs.has_tower_selected || inspected_tower != INVALID_ENTITY) {
            gs.has_tower_selected = false;
            inspected_tower = INVALID_ENTITY;
            inspected_gx = -1; inspected_gy = -1;
        } else {
            paused = true;
        }
    }
    if (app.input.pressed("deselect")) {
        gs.has_tower_selected = false;
        inspected_tower = INVALID_ENTITY;
        inspected_gx = -1; inspected_gy = -1;
    }
    if (app.input.pressed("debug")) show_debug = !show_debug;

    // Speed controls
    if (app.input.pressed("speed1")) game_speed = 1.0f;
    if (app.input.pressed("speed2")) game_speed = 2.0f;
    if (app.input.pressed("speed3")) game_speed = 3.0f;

    // Bunsen Burner rotate (R key)
    if (app.input.pressed("rotate") && inspected_tower != INVALID_ENTITY && gs.world.alive(inspected_tower)) {
        auto& tc = gs.world.get<TowerComp>(inspected_tower);
        const TowerDef& tdef = get_tower_tier_def(tc.type, tc.tier);
        if (tdef.mechanic == TowerMechanic::Directional) {
            tc.direction_angle += 3.14159f / 4.0f; // 45 degrees
        }
    }

    // Track enemy deaths for particles
    i32 old_alive = gs.enemies_alive;

    // Check for transition to results scene on game end
    if (gs.phase == GamePhase::Won && !results_transitioning) {
        // Victory: play SFX and go straight to results
        if (sfx_victory != INVALID_SOUND)
            audio_play(sfx_victory, SoundGroup::SFX);
        results_transitioning = true;
        auto results = std::make_unique<ResultsScene>(
            app, level_num, gs.star_rating, gs.lives, gs.lives_max,
            gs.enemies_killed, gs.gold);
        app.scene_mgr.replace(std::move(results), {TransitionType::Fade, 0.5f});
        return;
    }
    if (gs.phase == GamePhase::Lost) {
        end_timer += dt;
        // Play defeat SFX once
        if (end_timer < dt + 0.01f) {
            if (sfx_defeat != INVALID_SOUND)
                audio_play(sfx_defeat, SoundGroup::SFX);
        }
        // Player must click to continue so they can sit in defeat
        if (end_screen_clicked && !results_transitioning) {
            results_transitioning = true;
            auto results = std::make_unique<ResultsScene>(
                app, level_num, 0, gs.lives, gs.lives_max,
                gs.enemies_killed, gs.gold);
            app.scene_mgr.replace(std::move(results), {TransitionType::Fade, 0.5f});
            return;
        }
    }

    if (!paused) {
        game_update(gs, dt * game_speed);
        audio_update(dt);

        // Initialize and update sprite animations
        if (app.sprites.loaded) {
            // Set up animations for towers that don't have one yet
            gs.world.each<TowerComp, SpriteComp>([&](Entity, TowerComp& tc, SpriteComp& sc) {
                if (!sc.animator.current) {
                    i32 key = tower_sprite_key(tc.type, tc.tier);
                    auto& aset = app.sprites.tower_anims[key];
                    if (!aset.idle.frames.empty()) {
                        sc.animator.play(&aset.idle);
                        sc.current_anim = "idle";
                    }
                }
            });
            // Set up animations for enemies that don't have one yet
            gs.world.each<EnemyComp, SpriteComp>([&](Entity, EnemyComp& ec, SpriteComp& sc) {
                if (!sc.animator.current) {
                    auto& aset = app.sprites.enemy_anims[static_cast<i32>(ec.type)];
                    if (!aset.move.frames.empty()) {
                        sc.animator.play(&aset.move);
                        sc.current_anim = "move";
                    }
                }
            });
        }
        f32 sprite_dt = dt * game_speed;
        gs.world.each<SpriteComp>([sprite_dt](Entity, SpriteComp& sc) {
            sc.animator.update(sprite_dt);
        });

        // Detect new wave start for SFX + wave announcement
        if (gs.current_wave != prev_wave) {
            prev_wave = gs.current_wave;
            if (sfx_wave != INVALID_SOUND && gs.phase == GamePhase::Playing)
                audio_play(sfx_wave, SoundGroup::SFX);
            // Trigger wave announcement
            if (gs.phase == GamePhase::Playing) {
                wave_announce_active = true;
                wave_announce_timer = 0;
                wave_announce_num = gs.current_wave + 1;
                std::snprintf(wave_announce_text, sizeof(wave_announce_text),
                             "Wave %d incoming!", wave_announce_num);
            }
        }

        // Drain event queue for particles/audio
        for (auto& ev : gs.events) {
            switch (ev.type) {
                case GameEventType::EnemyDeath:
                    spawn_death_particles(ev.pos, ev.color);
                    break;
                case GameEventType::EnemyBreach:
                    spawn_hit_particles(ev.pos, Color(255, 50, 50));
                    break;
                case GameEventType::TowerFired:
                    spawn_tower_fire_particles(ev.pos, ev.pos2, ev.color);
                    break;
                case GameEventType::TowerHit:
                    spawn_hit_particles(ev.pos, ev.color);
                    break;
                case GameEventType::WaveStart:
                    break;
            }
        }
        gs.events.clear();
        prev_enemies_alive = gs.enemies_alive;
    }

    // Update tutorial
    if (tutorial_active(tutorial)) {
        update_tutorial(dt);
    }

    // Update wave announcement timer (outside pause check, uses raw dt)
    if (wave_announce_active) {
        wave_announce_timer += dt;
        if (wave_announce_timer >= WAVE_ANNOUNCE_DURATION) {
            wave_announce_active = false;
        }
    }

    // Update particle emitters
    update_particles(dt);
}

void GameScene::on_render() {
    // Clip world rendering to game area (below HUD, left of panel)
    set_clip_rect({0, static_cast<f32>(HUD_HEIGHT),
                   static_cast<f32>(app.layout.game_area_w),
                   static_cast<f32>(app.layout.game_area_h)});
    render_grid();
    render_zones();
    render_particles();
    render_towers();
    render_enemy_shadows();
    render_enemies();
    render_placement_preview();
    clear_clip_rect();

    render_hud();
    render_wave_announcement();
    render_tower_panel();
    render_end_screen();
    if (paused && !tutorial_active(tutorial)) render_pause_menu();
    render_tutorial();

    if (show_debug) {
        f32 dbg_y = static_cast<f32>(app.layout.win_h);
        draw_rect({5, dbg_y - 80, 250, 75}, Color(0, 0, 0, 180));
        char buf[128];
        std::snprintf(buf, sizeof(buf), "Alive: %d  Gold: %d  FPS: %.0f",
                     gs.enemies_alive, gs.gold, app_fps());
        draw_text(app.font_small, buf, {10, dbg_y - 72}, Color(200, 200, 200));
        std::snprintf(buf, sizeof(buf), "Wave: %d/%d  Speed: %.0fx  Battery: %.0f/%.0f",
                     gs.current_wave + 1, gs.total_waves, game_speed, gs.battery, gs.battery_max);
        draw_text(app.font_small, buf, {10, dbg_y - 56}, Color(200, 200, 200));
    }
}

// ============================================================
// Rendering
// ============================================================
void GameScene::render_grid() {
    const auto& theme = get_chapter_theme(level_chapter);
    f32 z = game_camera.zoom;
    f32 scaled_cell = CELL_SIZE * z;
    for (i32 gy = 0; gy < GRID_ROWS; gy++) {
        for (i32 gx = 0; gx < GRID_COLS; gx++) {
            Rect cell = rect_cam(grid_cell_rect(gx, gy));
            u8 type = gs.grid[gy * GRID_COLS + gx];
            // Try chapter-themed sprite tiles, fall back to themed colors
            if (app.sprites.loaded) {
                const char* tile_name = theme.floor_tile_0;
                if (type == 1)      tile_name = theme.path_tile;
                else if (type == 3) tile_name = theme.blocked_tile;
                else if ((gx + gy) % 2 == 1) tile_name = theme.floor_tile_1;
                draw_tile_sprite(app.sprites, tile_name, cell);
            } else {
                Color bg;
                if (type == 1)      bg = theme.path_color;
                else if (type == 2) bg = theme.floor_color;
                else if (type == 3) bg = theme.blocked_color;
                else                bg = ((gx + gy) % 2 == 0) ? theme.floor_color : theme.floor_alt_color;
                draw_rect(cell, bg);
                draw_rect({cell.x, cell.y, scaled_cell, 1}, theme.grid_line_color);
                draw_rect({cell.x, cell.y, 1, scaled_cell}, theme.grid_line_color);
            }
        }
    }
    // Path direction dashes (overlay on top of tile sprites)
    for (auto& path : gs.paths) {
        for (size_t i = 0; i + 1 < path.waypoints.size(); i++) {
            Vec2 a = path.waypoints[i];
            Vec2 b = path.waypoints[i + 1];
            f32 len = distance(a, b);
            i32 dashes = static_cast<i32>(len / 12.0f);
            for (i32 d = 0; d < dashes; d += 2) {
                f32 t1 = static_cast<f32>(d) / static_cast<f32>(dashes);
                f32 t2 = static_cast<f32>(d + 1) / static_cast<f32>(dashes);
                Vec2 p1 = world_to_screen_cam(lerp(a, b, t1));
                Vec2 p2 = world_to_screen_cam(lerp(a, b, t2));
                draw_rect({std::min(p1.x, p2.x) - 1, std::min(p1.y, p2.y) - 1,
                           std::max(std::abs(p2.x - p1.x), 2.0f * z),
                           std::max(std::abs(p2.y - p1.y), 2.0f * z)}, theme.path_dash_color);
            }
        }
    }
}

void GameScene::render_towers() {
    f32 z = game_camera.zoom;
    f32 vis = scale_cam(TOWER_VISUAL_SIZE);
    f32 half_vis = vis / 2.0f;
    gs.world.each<Position, TowerComp>([&](Entity e, Position& pos, TowerComp& tc) {
        const TowerDef& tdef = get_tower_tier_def(tc.type, tc.tier);
        Vec2 sp = world_to_screen_cam(pos.pos);

        // Draw tower: sprite if available, otherwise colored rect
        if (app.sprites.loaded && gs.world.has<SpriteComp>(e)) {
            auto& sc = gs.world.get<SpriteComp>(e);
            draw_tower_sprite(app.sprites, tc.type, tc.tier, tc.active, sc.animator, sp, z);
        } else {
            Color c = tc.active ? tdef.color : Color(80, 80, 80);
            draw_rect({sp.x - half_vis, sp.y - half_vis, vis, vis}, c);
            draw_rect_outline({sp.x - half_vis, sp.y - half_vis, vis, vis},
                              Color(c.r / 2, c.g / 2, c.b / 2));
            if (tc.tier > 0) {
                for (i32 i = 0; i < tc.tier && i < 3; i++) {
                    draw_rect({sp.x - 6 * z + i * 6.0f * z, sp.y + half_vis - 4 * z, 4 * z, 4 * z},
                              Color(255, 255, 255, 200));
                }
            }
        }

        // Range circle and selection highlight (always geometric overlay)
        bool show_range = (gs.hover_gx == tc.grid_x && gs.hover_gy == tc.grid_y) ||
                          (inspected_gx == tc.grid_x && inspected_gy == tc.grid_y);
        if (show_range && tdef.range > 0) {
            AppGlobals::draw_circle_approx(sp, tdef.range * z, Color(255, 255, 255, 40));
        }
        if (inspected_gx == tc.grid_x && inspected_gy == tc.grid_y) {
            draw_rect_outline({sp.x - half_vis - 2 * z, sp.y - half_vis - 2 * z,
                              vis + 4 * z, vis + 4 * z}, Color(255, 255, 100));
        }

        // Laser beam: a short bolt travels from tower to target over 100ms
        f32 lock_on = tdef.special_param > 0 ? tdef.special_param : 0.3f;
        if (tdef.mechanic == TowerMechanic::LockOnBeam && tc.current_target != INVALID_ENTITY
            && gs.world.alive(tc.current_target) && tc.attack_timer >= lock_on) {
            Vec2 target_pos = gs.world.get<Position>(tc.current_target).pos;
            Vec2 dir = target_pos - pos.pos;
            f32 dist = length(dir);
            if (dist > 0) {
                Vec2 perp = {-dir.y / dist, dir.x / dist};
                f32 fire_time = tc.attack_timer - lock_on;
                f32 head_t = std::fmod(fire_time, 0.1f) / 0.1f;
                f32 bolt_len = std::min(20.0f / dist, head_t);
                f32 tail_t = std::max(0.0f, head_t - bolt_len);
                Vec2 head_s = world_to_screen_cam(pos.pos + dir * head_t);
                Vec2 tail_s = world_to_screen_cam(pos.pos + dir * tail_t);
                Vec2 perp_s = perp * z;
                // Glow trail from tail to head (not from tower origin)
                for (i32 g = -2; g <= 2; g++) {
                    Vec2 off = perp_s * static_cast<f32>(g);
                    u8 alpha = (g == 0) ? 60 : 30;
                    draw_line(tail_s + off, head_s + off, Color(255, 50, 50, alpha));
                }
                // Bright bolt core
                for (i32 g = -1; g <= 1; g++) {
                    Vec2 off = perp_s * static_cast<f32>(g);
                    draw_line(tail_s + off, head_s + off, Color(255, 80, 80, 220));
                }
                draw_line(tail_s, head_s, Color(255, 200, 200, 255));
            }
        }
        if (tdef.mechanic == TowerMechanic::Directional) {
            Vec2 dir = {std::cos(tc.direction_angle), std::sin(tc.direction_angle)};
            Vec2 tip_s = world_to_screen_cam(pos.pos + dir * tdef.range);
            draw_rect({std::min(sp.x, tip_s.x), std::min(sp.y, tip_s.y),
                       std::max(std::abs(tip_s.x - sp.x), 2.0f * z),
                       std::max(std::abs(tip_s.y - sp.y), 2.0f * z)}, Color(255, 140, 30, 100));
        }
    });
}

void GameScene::render_enemies() {
    f32 z = game_camera.zoom;
    f32 vis = scale_cam(ENEMY_VISUAL_SIZE);
    f32 half_vis = vis / 2.0f;
    gs.world.each<Position, Health, EnemyComp, StatusEffects>(
        [&](Entity e, Position& pos, Health& hp, EnemyComp& ec, StatusEffects& status) {
            // Compute hop Y-offset from shadow phase (enemies bob up and down)
            f32 hop_y = 0.0f;
            if (gs.world.has<ShadowComp>(e)) {
                auto& sc = gs.world.get<ShadowComp>(e);
                f32 hop_height = (std::sin(sc.hop_phase) + 1.0f) * 0.5f;
                hop_y = -hop_height * 3.0f;
            }
            Vec2 sp = world_to_screen_cam({pos.pos.x, pos.pos.y + hop_y});

            // Draw enemy: sprite if available, otherwise colored rect
            if (app.sprites.loaded && gs.world.has<SpriteComp>(e)) {
                auto& sc = gs.world.get<SpriteComp>(e);
                draw_enemy_sprite(app.sprites, ec.type, sc.animator, sp,
                                  status.frozen, status.mark_bonus > 0, z);
            } else {
                const EnemyDef& edef = get_enemy_def(ec.type);
                Color c = edef.color;
                if (status.frozen) c = Color(100, 200, 255);
                if (status.mark_bonus > 0) c = Color(255, 180, 200);
                draw_rect({sp.x - half_vis, sp.y - half_vis, vis, vis}, c);
            }

            // Health bar (always geometric)
            f32 bar_w = scale_cam(ENEMY_VISUAL_SIZE + 4);
            f32 frac = hp.current / hp.max;
            if (frac < 0) frac = 0;
            Color bar_c = frac > 0.5f ? Color(60, 200, 60) :
                          frac > 0.25f ? Color(220, 180, 30) : Color(220, 50, 50);
            draw_rect({sp.x - bar_w / 2, sp.y - half_vis - 6 * z, bar_w, 4 * z}, Color(30, 30, 30));
            draw_rect({sp.x - bar_w / 2, sp.y - half_vis - 6 * z, bar_w * frac, 4 * z}, bar_c);

            // Status effect indicators
            f32 ix = sp.x - half_vis;
            f32 si_y = sp.y + half_vis + 1 * z;
            if (app.sprites.loaded) {
                f32 si_sz = 8 * z;
                f32 si_step = 10 * z;
                if (status.slow_percent > 0) { draw_effect_sprite(app.sprites, "status_slow", {ix + 4 * z, si_y + 4 * z}, si_sz); ix += si_step; }
                if (status.dot_damage > 0) { draw_effect_sprite(app.sprites, "status_dot", {ix + 4 * z, si_y + 4 * z}, si_sz); ix += si_step; }
                if (status.sterilized) { draw_effect_sprite(app.sprites, "status_sterilized", {ix + 4 * z, si_y + 4 * z}, si_sz); ix += si_step; }
            } else {
                f32 si_sz = 4 * z;
                f32 si_step = 6 * z;
                if (status.slow_percent > 0) { draw_rect({ix, si_y, si_sz, si_sz}, Color(80, 120, 255)); ix += si_step; }
                if (status.dot_damage > 0) { draw_rect({ix, si_y, si_sz, si_sz}, Color(200, 50, 50)); ix += si_step; }
                if (status.sterilized) { draw_rect({ix, si_y, si_sz, si_sz}, Color(200, 200, 255)); ix += si_step; }
            }
            (void)ix;
        });
}

void GameScene::render_enemy_shadows() {
    f32 z = game_camera.zoom;
    gs.world.each<Position, ShadowComp>([&](Entity, Position& pos, ShadowComp& sc) {
        f32 w = sc.base_width * sc.scale * z;
        f32 h = sc.base_height * sc.scale * z;
        f32 hop_height = (std::sin(sc.hop_phase) + 1.0f) * 0.5f;
        u8 alpha = static_cast<u8>(40 - hop_height * 15);
        Vec2 shadow_pos = world_to_screen_cam({pos.pos.x, pos.pos.y + sc.offset_y});
        draw_shadow(shadow_pos, w, h, alpha);
    });
}

void GameScene::render_wave_scout() {
    f32 panel_x = app.layout.panel_x;
    f32 panel_w = static_cast<f32>(PANEL_WIDTH);

    // Clamp scout wave to valid range
    i32 total = gs.total_waves;
    if (wave_scout_wave < 0) wave_scout_wave = 0;
    if (wave_scout_wave >= total) wave_scout_wave = total - 1;
    if (total <= 0) return;

    f32 y = 36;

    // Wave header with nav arrows
    char wave_buf[32];
    std::snprintf(wave_buf, sizeof(wave_buf), "Wave %d / %d", wave_scout_wave + 1, total);

    wave_nav_prev_rect = {panel_x + 10, y, 20, 20};
    wave_nav_next_rect = {panel_x + panel_w - 30, y, 20, 20};

    // Prev arrow
    Color prev_c = (wave_scout_wave > 0) ? Color(180, 200, 220) : Color(60, 60, 70);
    draw_rect(wave_nav_prev_rect, Color(40, 45, 55));
    draw_rect_outline(wave_nav_prev_rect, Color(80, 85, 100));
    draw_text_aligned(app.font_small, "<", {wave_nav_prev_rect.x, wave_nav_prev_rect.y + 2}, 20,
                      TextAlign::Center, prev_c);

    // Next arrow
    Color next_c = (wave_scout_wave < total - 1) ? Color(180, 200, 220) : Color(60, 60, 70);
    draw_rect(wave_nav_next_rect, Color(40, 45, 55));
    draw_rect_outline(wave_nav_next_rect, Color(80, 85, 100));
    draw_text_aligned(app.font_small, ">", {wave_nav_next_rect.x, wave_nav_next_rect.y + 2}, 20,
                      TextAlign::Center, next_c);

    // Wave label centered between arrows
    draw_text_aligned(app.font_small, wave_buf, {panel_x + 32, y + 2},
                      panel_w - 64, TextAlign::Center, Color(200, 200, 220));
    y += 28;

    // Separator line
    draw_rect({panel_x + 10, y, panel_w - 20, 1}, Color(60, 65, 80));
    y += 6;

    // Show each enemy group in this wave
    const WaveDef& wave = gs.wave_defs[wave_scout_wave];
    for (const auto& group : wave.groups) {
        const EnemyDef& edef = get_enemy_def(group.type);
        f32 entry_x = panel_x + 10;

        // Large enemy sprite (32x32) or color fallback
        if (app.sprites.loaded) {
            i32 eidx = static_cast<i32>(group.type);
            const auto& aset = app.sprites.enemy_anims[eidx];
            if (!aset.idle.frames.empty()) {
                Recti rgn = aset.idle.frames[0].region;
                draw_texture_ex(app.sprites.enemy_atlas, rgn,
                    {entry_x, y, 32, 32}, 0, {0.5f, 0.5f}, false, false, Color::white());
            }
        } else {
            draw_rect({entry_x, y, 32, 32}, edef.color);
        }

        // Name and count
        f32 text_x = entry_x + 38;
        char name_buf[48];
        std::snprintf(name_buf, sizeof(name_buf), "%s x%d", edef.name, group.count);
        draw_text(app.font_small, name_buf, {text_x, y}, Color(220, 220, 240));

        // Weakness
        i32 weak_idx = static_cast<i32>(edef.weakness);
        if (edef.weakness != DamageCategory::None) {
            char weak_buf[32];
            std::snprintf(weak_buf, sizeof(weak_buf), "Weak: %s", DMG_NAMES_GLOBAL[weak_idx]);
            draw_text(app.font_small, weak_buf, {text_x, y + 14}, DMG_COLORS[weak_idx]);
        } else {
            draw_text(app.font_small, "Weak: None", {text_x, y + 14}, Color(100, 100, 110));
        }

        // Resistance
        i32 res_idx = static_cast<i32>(edef.resistance);
        if (edef.resistance != DamageCategory::None) {
            char res_buf[32];
            std::snprintf(res_buf, sizeof(res_buf), "Resist: %s", DMG_NAMES_GLOBAL[res_idx]);
            draw_text(app.font_small, res_buf, {text_x, y + 28}, DMG_COLORS[res_idx]);
        }

        // HP and Speed
        char stat_buf[32];
        std::snprintf(stat_buf, sizeof(stat_buf), "HP:%.0f Spd:%.0f", edef.hp, edef.speed);
        draw_text(app.font_small, stat_buf, {text_x, y + 42}, Color(150, 150, 170));

        // Ability (if any)
        const char* ability = get_ability_label(edef.abilities);
        if (ability) {
            draw_text(app.font_small, ability, {text_x, y + 56}, Color(255, 180, 100));
            y += 76;
        } else {
            y += 64;
        }

        // Separator between entries
        draw_rect({panel_x + 10, y - 4, panel_w - 20, 1}, Color(40, 42, 55));
    }
}

void GameScene::render_zones() {
    f32 z = game_camera.zoom;
    gs.world.each<Position, ZoneComp>([this, z](Entity, Position& pos, ZoneComp& zc) {
        if (app.sprites.loaded) {
            const char* name = "zone_acid";
            if (zc.dmg_cat == DamageCategory::Heat) name = "zone_fire";
            else if (zc.dmg_cat == DamageCategory::Cold) name = "zone_cryo";
            else if (zc.dmg_cat == DamageCategory::Chemical) name = "zone_acid";
            else name = "zone_steam";
            Vec2 sp = world_to_screen_cam(pos.pos);
            draw_effect_sprite(app.sprites, name, sp, zc.radius * 2 * z);
        } else {
            Vec2 sp = world_to_screen_cam(pos.pos);
            f32 r = zc.radius * z;
            draw_rect({sp.x - r, sp.y - r, r * 2, r * 2}, zc.color);
        }
    });
}

void GameScene::render_hud() {
    // HUD background: sprite or fallback
    f32 game_w = static_cast<f32>(app.layout.game_area_w);
    if (app.sprites.loaded) {
        draw_ui_sprite(app.sprites, "panel_hud_full", {0, 0, game_w, static_cast<f32>(HUD_HEIGHT)});
    } else {
        draw_rect({0, 0, static_cast<f32>(app.layout.win_w), static_cast<f32>(HUD_HEIGHT)}, Color(20, 22, 28));
        draw_rect({0, static_cast<f32>(HUD_HEIGHT) - 1, static_cast<f32>(app.layout.win_w), 1}, Color(60, 65, 80));
    }

    char buf[64];
    f32 font_h = app.font_small.line_height;
    f32 hud_text_y = (static_cast<f32>(HUD_HEIGHT) - font_h) * 0.5f;
    f32 icon_y = (static_cast<f32>(HUD_HEIGHT) - 16) * 0.5f;

    // Lives
    f32 x = 10;
    if (app.sprites.loaded) {
        draw_ui_sprite(app.sprites, "icon_heart", {x, icon_y, 16, 16});
    } else {
        draw_rect({x + 2, 8, 12, 12}, Color(220, 50, 50));
    }
    x += 20;
    f32 lives_frac = static_cast<f32>(gs.lives) / static_cast<f32>(gs.lives_max);
    draw_rect({x, 10, 50, 8}, Color(40, 40, 50));
    draw_rect({x, 10, 50 * lives_frac, 8}, Color(220, 50, 50));
    std::snprintf(buf, sizeof(buf), "%d", gs.lives);
    draw_text(app.font_small, buf, {x + 54, hud_text_y}, Color(220, 100, 100));
    x += 90;

    // Gold
    if (app.sprites.loaded) {
        draw_ui_sprite(app.sprites, "icon_coin", {x, icon_y, 16, 16});
    } else {
        draw_rect({x + 2, 8, 12, 12}, Color(255, 220, 50));
    }
    x += 20;
    std::snprintf(buf, sizeof(buf), "%d", gs.gold);
    draw_text(app.font_small, buf, {x, hud_text_y}, Color(255, 220, 80));
    x += 70;

    // Battery
    if (app.sprites.loaded) {
        draw_ui_sprite(app.sprites, "icon_battery", {x, icon_y, 16, 16});
    } else {
        draw_rect({x + 2, 8, 12, 12}, Color(100, 200, 255));
    }
    x += 20;
    f32 batt_frac = gs.battery / gs.battery_max;
    draw_rect({x, 10, 60, 8}, Color(40, 40, 50));
    draw_rect({x, 10, 60 * batt_frac, 8}, Color(100, 200, 255));
    std::snprintf(buf, sizeof(buf), "%.0f", gs.battery);
    draw_text(app.font_small, buf, {x + 64, hud_text_y}, Color(100, 200, 255));
    x += 110;

    // Wave
    if (app.sprites.loaded) {
        draw_ui_sprite(app.sprites, "icon_wave", {x, icon_y, 16, 16});
        x += 20;
    }
    std::snprintf(buf, sizeof(buf), "Wave %d/%d", gs.current_wave + 1, gs.total_waves);
    draw_text(app.font_small, buf, {x, hud_text_y}, Color(180, 180, 200));
    x += 110;

    // Speed control buttons
    speed_btn_x = x;
    for (i32 sp = 1; sp <= 3; sp++) {
        bool active = (static_cast<i32>(game_speed) == sp);
        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, active ? "btn_speed_active" : "btn_speed_normal",
                          {x, 5, 36, 30});
        } else {
            Color btn_bg = active ? Color(80, 60, 20) : Color(30, 32, 40);
            Color btn_border = active ? Color(255, 200, 80) : Color(50, 55, 65);
            draw_rect({x, 5, 36, 30}, btn_bg);
            draw_rect_outline({x, 5, 36, 30}, btn_border);
        }
        Color txt_c = active ? Color(255, 220, 100) : Color(100, 100, 120);
        char sp_buf[4];
        std::snprintf(sp_buf, sizeof(sp_buf), "%dx", sp);
        f32 sp_ty = 5.0f + (30.0f - font_h) * 0.5f;
        draw_text(app.font_small, sp_buf, {x + 6, sp_ty}, txt_c);
        x += 40;
    }
    x += 8;

    // Phase indicator
    f32 phase_x = app.layout.panel_x - 180;
    const char* phase_text = "PREP";
    Color phase_c = Color(100, 200, 100);
    if (gs.phase == GamePhase::Playing) { phase_text = "PLAYING"; phase_c = Color(200, 200, 100); }
    else if (gs.phase == GamePhase::Won) { phase_text = "VICTORY"; phase_c = Color(100, 255, 100); }
    else if (gs.phase == GamePhase::Lost) { phase_text = "DEFEAT"; phase_c = Color(255, 80, 80); }
    draw_text(app.font_small, phase_text, {phase_x, hud_text_y}, phase_c);
}

void GameScene::render_tower_panel() {
    f32 panel_x = app.layout.panel_x;
    f32 panel_w = static_cast<f32>(PANEL_WIDTH);
    f32 panel_h = static_cast<f32>(app.layout.win_h);

    // Sidebar background: sprite or fallback
    if (app.sprites.loaded) {
        draw_ui_sprite(app.sprites, "panel_sidebar", {panel_x, 0, panel_w, panel_h});
    } else {
        draw_rect({panel_x, 0, panel_w, panel_h}, Color(22, 24, 30));
        draw_rect({panel_x, 0, 1, panel_h}, Color(50, 55, 70));
    }

    // Header label and scout toggle button
    const char* header_label = wave_scout_open ? "SCOUT" : "TOWERS";
    draw_text(app.font_small, header_label, {panel_x + 10, 8}, Color(150, 150, 180));

    const char* toggle_label = wave_scout_open ? "TOWERS" : "SCOUT";
    wave_scout_btn_rect = {panel_x + panel_w - 70, 6, 60, 20};
    draw_rect(wave_scout_btn_rect, Color(40, 45, 55));
    draw_rect_outline(wave_scout_btn_rect, Color(100, 110, 140));
    f32 toggle_th = measure_text(app.font_small, toggle_label).y;
    draw_text_aligned(app.font_small, toggle_label,
        {wave_scout_btn_rect.x, wave_scout_btn_rect.y + (20 - toggle_th) * 0.5f},
        60, TextAlign::Center, Color(180, 200, 220));

    tower_btn_count = 0;

    if (wave_scout_open) {
        render_wave_scout();
    } else {

    f32 btn_start_y = 36;
    for (i32 i = 0; i < static_cast<i32>(TowerType::Count); i++) {
        TowerType tt = static_cast<TowerType>(i);
        if (!is_tower_available(app.save, tt)) continue;

        const TowerDef& tdef = get_tower_def(tt);
        i32 row = i / TOWER_BUTTONS_PER_ROW;
        i32 col = i % TOWER_BUTTONS_PER_ROW;
        f32 bx = panel_x + 10 + col * (TOWER_BUTTON_SIZE + TOWER_BUTTON_PADDING);
        f32 by = btn_start_y + row * (TOWER_BUTTON_SIZE + TOWER_BUTTON_PADDING + 12);

        tower_btn_rects[tower_btn_count] = {bx, by, static_cast<f32>(TOWER_BUTTON_SIZE), static_cast<f32>(TOWER_BUTTON_SIZE)};
        tower_btn_types[tower_btn_count] = tt;
        tower_btn_count++;

        bool selected = gs.has_tower_selected && gs.selected_tower_type == tt;
        bool affordable = gs.gold >= tdef.gold_cost;
        bool hovered = (hover_tower_btn == i);

        // Tower button: sprite or fallback
        if (app.sprites.loaded) {
            const char* btn_sprite = "btn_tower_normal";
            if (!affordable) btn_sprite = "btn_tower_disabled";
            else if (selected) btn_sprite = "btn_tower_pressed";
            else if (hovered) btn_sprite = "btn_tower_hover";
            draw_ui_sprite(app.sprites, btn_sprite,
                          {bx, by, static_cast<f32>(TOWER_BUTTON_SIZE), static_cast<f32>(TOWER_BUTTON_SIZE)});
        } else {
            Color btn_bg = selected ? Color(60, 70, 90) :
                           affordable ? Color(35, 38, 48) : Color(25, 25, 30);
            draw_rect({bx, by, static_cast<f32>(TOWER_BUTTON_SIZE), static_cast<f32>(TOWER_BUTTON_SIZE)}, btn_bg);
            draw_rect_outline({bx, by, static_cast<f32>(TOWER_BUTTON_SIZE),
                              static_cast<f32>(TOWER_BUTTON_SIZE)},
                              selected ? Color(200, 200, 255) : Color(50, 55, 65));
        }

        // Tower thumbnail on button: sprite or color swatch fallback
        if (app.sprites.loaded) {
            i32 key = tower_sprite_key(tt, 0);
            const auto& aset = app.sprites.tower_anims[key];
            if (!aset.idle.frames.empty()) {
                Recti rgn = aset.idle.frames[0].region;
                Color tint = affordable ? Color::white() : Color(80, 80, 80);
                draw_texture_ex(app.sprites.tower_atlas, rgn,
                               {bx + 9, by + 5, 32, 32}, 0, {0.5f, 0.5f}, false, false, tint);
            }
        } else {
            Color swatch = affordable ? tdef.color : Color(tdef.color.r / 3, tdef.color.g / 3, tdef.color.b / 3);
            draw_rect({bx + 10, by + 5, 30, 30}, swatch);
        }

        // Cost text
        char cost_buf[16];
        std::snprintf(cost_buf, sizeof(cost_buf), "%d", tdef.gold_cost);
        draw_text(app.font_small, cost_buf, {bx + 2, by + TOWER_BUTTON_SIZE - 2},
                  Color(255, 220, 50, affordable ? 200 : 80));
    }

    // Tower button hover tooltip
    {
        Vec2 mpos = app.input.mouse_pos();
        hover_tower_btn = -1;
        for (i32 i = 0; i < tower_btn_count; i++) {
            if (tower_btn_rects[i].contains(mpos)) {
                hover_tower_btn = static_cast<i32>(tower_btn_types[i]);
                break;
            }
        }

        if (hover_tower_btn >= 0) {
            const TowerDef& tdef = get_tower_def(static_cast<TowerType>(hover_tower_btn));
            static const char* DMG_NAMES[] = {"Heat", "Chemical", "Cold", "Light", "Physical", "Bio", "None"};
            const char* dmg_name = DMG_NAMES[static_cast<i32>(tdef.dmg_cat)];

            char tip_line1[64], tip_line2[64], tip_line3[64];
            std::snprintf(tip_line1, sizeof(tip_line1), "%s", tdef.name);
            std::snprintf(tip_line2, sizeof(tip_line2), "Damage: %s", dmg_name);
            std::snprintf(tip_line3, sizeof(tip_line3), "Range: %.0f  Cost: %d", tdef.range, tdef.gold_cost);

            f32 tip_w = 170;
            f32 tip_h = 54;
            f32 tip_x = panel_x - tip_w - 8;
            f32 tip_y = mpos.y - tip_h * 0.5f;
            if (tip_y < 0) tip_y = 0;
            if (tip_y + tip_h > app.layout.win_h) tip_y = app.layout.win_h - tip_h;

            draw_rect({tip_x, tip_y, tip_w, tip_h}, Color(20, 22, 30, 240));
            draw_rect_outline({tip_x, tip_y, tip_w, tip_h}, Color(100, 110, 140));
            draw_text(app.font_small, tip_line1, {tip_x + 6, tip_y + 4}, Color(220, 220, 240));
            draw_text(app.font_small, tip_line2, {tip_x + 6, tip_y + 22}, Color(180, 180, 200));
            draw_text(app.font_small, tip_line3, {tip_x + 6, tip_y + 38}, Color(150, 150, 170));
        }
    }

    } // end else (tower buttons view)

    // Reset interactive panel rects
    upgrade_btn_count = 0;
    sell_btn_rect = {};
    activate_btn_visible = false;

    // Info panel (inspected tower or selected tower type)
    if (inspected_tower != INVALID_ENTITY && gs.world.alive(inspected_tower)) {
        auto& tc = gs.world.get<TowerComp>(inspected_tower);
        const TowerDef& tdef = get_tower_tier_def(tc.type, tc.tier);
        f32 info_y = 440;

        // Info panel background: sprite or fallback
        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, "panel_info", {panel_x + 5, info_y, panel_w - 10, 260});
        } else {
            draw_rect({panel_x + 5, info_y, panel_w - 10, 260}, Color(30, 32, 40));
            draw_rect_outline({panel_x + 5, info_y, panel_w - 10, 260}, Color(80, 85, 100));
        }

        if (app.sprites.loaded) {
            i32 key = tower_sprite_key(tc.type, tc.tier);
            const auto& aset = app.sprites.tower_anims[key];
            if (!aset.idle.frames.empty()) {
                Recti rgn = aset.idle.frames[0].region;
                draw_texture_ex(app.sprites.tower_atlas, rgn,
                               {panel_x + 15, info_y + 4, 24, 24}, 0, {0.5f, 0.5f}, false, false, Color::white());
            }
        } else {
            draw_rect({panel_x + 15, info_y + 8, 18, 18}, tdef.color);
        }
        draw_text(app.font_small, tdef.name, {panel_x + 42, info_y + 8}, Color(220, 220, 240));

        char buf[64];
        f32 sy = info_y + 32;

        // Stat icons + text
        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, "icon_damage", {panel_x + 15, sy, 12, 12});
        }
        std::snprintf(buf, sizeof(buf), "%.0f", tdef.damage);
        draw_text(app.font_small, buf, {panel_x + 30, sy}, Color(220, 100, 80));
        sy += app.font_small.line_height;

        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, "icon_range", {panel_x + 15, sy, 12, 12});
        }
        std::snprintf(buf, sizeof(buf), "%.0f", tdef.range);
        draw_text(app.font_small, buf, {panel_x + 30, sy}, Color(80, 180, 220));
        sy += app.font_small.line_height;

        if (tdef.battery_drain > 0) {
            if (app.sprites.loaded) {
                draw_ui_sprite(app.sprites, "icon_power", {panel_x + 15, sy, 12, 12});
            }
            std::snprintf(buf, sizeof(buf), "-%.1f/s", tdef.battery_drain);
            draw_text(app.font_small, buf, {panel_x + 30, sy}, Color(100, 200, 255));
        } else if (tdef.battery_drain < 0) {
            if (app.sprites.loaded) {
                draw_ui_sprite(app.sprites, "icon_power", {panel_x + 15, sy, 12, 12});
            }
            std::snprintf(buf, sizeof(buf), "+%.1f/s", -tdef.battery_drain);
            draw_text(app.font_small, buf, {panel_x + 30, sy}, Color(100, 255, 100));
        }
        sy += app.font_small.line_height + 6;

        // Upgrade buttons
        if (tc.tier == UPGRADE_BASE && is_upgrade_researched(app.save, tc.type, UPGRADE_TIER2)) {
            i32 cost = get_upgrade_cost(tc.type, tc.tier, UPGRADE_TIER2);
            bool afford = gs.gold >= cost;
            const TowerDef& next = get_tower_tier_def(tc.type, UPGRADE_TIER2);
            upgrade_btn_rects[upgrade_btn_count] = {panel_x + 15, sy, panel_w - 40, 26};
            upgrade_btn_tiers[upgrade_btn_count] = UPGRADE_TIER2;
            upgrade_btn_count++;
            if (app.sprites.loaded) {
                draw_ui_sprite(app.sprites, afford ? "btn_upgrade_normal" : "btn_upgrade_disabled",
                              {panel_x + 15, sy, panel_w - 40, 26});
            } else {
                Color btn_c = afford ? Color(50, 70, 50) : Color(40, 35, 35);
                draw_rect({panel_x + 15, sy, panel_w - 40, 26}, btn_c);
                draw_rect_outline({panel_x + 15, sy, panel_w - 40, 26},
                                  afford ? Color(100, 200, 100) : Color(80, 60, 60));
            }
            if (app.sprites.loaded) {
                i32 key = tower_sprite_key(tc.type, UPGRADE_TIER2);
                const auto& aset = app.sprites.tower_anims[key];
                if (!aset.idle.frames.empty()) {
                    Recti rgn = aset.idle.frames[0].region;
                    draw_texture_ex(app.sprites.tower_atlas, rgn,
                                   {panel_x + 18, sy + 1, 20, 20}, 0, {0.5f, 0.5f}, false, false, Color::white());
                }
            } else {
                draw_rect({panel_x + 20, sy + 3, 16, 16}, next.color);
            }
            std::snprintf(buf, sizeof(buf), "%s (%d)", next.name, cost);
            draw_text(app.font_small, buf, {panel_x + 42, sy + 4},
                      afford ? Color(200, 255, 200) : Color(120, 100, 100));
        } else if (tc.tier == UPGRADE_TIER2) {
            i32 num_paths = get_num_paths(tc.type);
            for (i32 p = 0; p < num_paths; p++) {
                i32 target = UPGRADE_PATH_A + p;
                if (!is_upgrade_researched(app.save, tc.type, target)) continue;
                i32 cost = get_upgrade_cost(tc.type, tc.tier, target);
                bool afford = gs.gold >= cost;
                const TowerDef& pd = get_tower_tier_def(tc.type, target);
                if (pd.name[0] == '\0') continue;
                f32 btn_y = sy + p * 30.0f;
                upgrade_btn_rects[upgrade_btn_count] = {panel_x + 15, btn_y, panel_w - 40, 26};
                upgrade_btn_tiers[upgrade_btn_count] = target;
                upgrade_btn_count++;
                if (app.sprites.loaded) {
                    draw_ui_sprite(app.sprites, afford ? "btn_upgrade_normal" : "btn_upgrade_disabled",
                                  {panel_x + 15, btn_y, panel_w - 40, 26});
                } else {
                    Color btn_c = afford ? Color(50, 60, 70) : Color(35, 35, 40);
                    draw_rect({panel_x + 15, btn_y, panel_w - 40, 26}, btn_c);
                    draw_rect_outline({panel_x + 15, btn_y, panel_w - 40, 26},
                                      afford ? Color(100, 150, 200) : Color(60, 60, 70));
                }
                if (app.sprites.loaded) {
                    i32 key = tower_sprite_key(tc.type, target);
                    const auto& aset = app.sprites.tower_anims[key];
                    if (!aset.idle.frames.empty()) {
                        Recti rgn = aset.idle.frames[0].region;
                        draw_texture_ex(app.sprites.tower_atlas, rgn,
                                       {panel_x + 18, btn_y + 1, 20, 20}, 0, {0.5f, 0.5f}, false, false, Color::white());
                    }
                } else {
                    draw_rect({panel_x + 20, btn_y + 3, 16, 16}, pd.color);
                }
                std::snprintf(buf, sizeof(buf), "%s (%d)", pd.name, cost);
                draw_text(app.font_small, buf, {panel_x + 42, btn_y + 4},
                          afford ? Color(200, 220, 255) : Color(100, 100, 120));
            }
        }

        // Capacitor Bank: show Activate button
        if (tc.type == TowerType::SolarCellArray && tc.tier == UPGRADE_PATH_A) {
            f32 act_y = sy + 100;
            activate_btn_rect = {panel_x + 15, act_y, panel_w - 40, 22};
            activate_btn_visible = true;
            bool can_activate = tc.ability_cooldown <= 0 && !tc.ability_active;
            Color act_bg = tc.ability_active ? Color(80, 70, 20) :
                           can_activate ? Color(50, 70, 50) : Color(40, 35, 35);
            draw_rect(activate_btn_rect, act_bg);
            draw_rect_outline({panel_x + 15, act_y, panel_w - 40, 22},
                              can_activate ? Color(255, 220, 80) : Color(80, 80, 60));
            if (tc.ability_active) {
                std::snprintf(buf, sizeof(buf), "ACTIVE (%.1fs)", tc.ability_timer);
                draw_text(app.font_small, buf, {panel_x + 20, act_y + 3}, Color(255, 220, 100));
            } else if (can_activate) {
                draw_text(app.font_small, "OVERCHARGE", {panel_x + 20, act_y + 3}, Color(255, 220, 100));
            } else {
                std::snprintf(buf, sizeof(buf), "CD: %.0fs", tc.ability_cooldown);
                draw_text(app.font_small, buf, {panel_x + 20, act_y + 3}, Color(120, 100, 80));
            }
        }

        // Bunsen Burner: show Rotate hint
        if (tdef.mechanic == TowerMechanic::Directional) {
            draw_text(app.font_small, "Press R to rotate", {panel_x + 15, info_y + 210}, Color(120, 120, 150));
        }

        // Sell button: sprite or fallback
        f32 sell_y = info_y + 228;
        sell_btn_rect = {panel_x + 15, sell_y, panel_w - 40, 22};
        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, "btn_sell_normal", sell_btn_rect);
        } else {
            draw_rect(sell_btn_rect, Color(80, 35, 35));
            draw_rect_outline(sell_btn_rect, Color(180, 60, 60));
        }
        i32 total_inv = get_tower_def(tc.type).gold_cost;
        if (tc.tier >= UPGRADE_TIER2) total_inv += get_tower_tier_def(tc.type, UPGRADE_TIER2).gold_cost;
        if (tc.tier >= UPGRADE_PATH_A) total_inv += get_tower_tier_def(tc.type, tc.tier).gold_cost;
        std::snprintf(buf, sizeof(buf), "SELL (+%d)", total_inv / 2);
        draw_text(app.font_small, buf, {panel_x + 20, sell_y + 3}, Color(220, 100, 100));
    } else if (gs.has_tower_selected) {
        const TowerDef& tdef = get_tower_def(gs.selected_tower_type);
        f32 info_y = 520;

        // Selected tower info: sprite or fallback
        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, "panel_info", {panel_x + 5, info_y, panel_w - 10, 170});
        } else {
            draw_rect({panel_x + 5, info_y, panel_w - 10, 170}, Color(30, 32, 40));
            draw_rect_outline({panel_x + 5, info_y, panel_w - 10, 170}, Color(50, 55, 70));
        }
        if (app.sprites.loaded) {
            i32 key = tower_sprite_key(gs.selected_tower_type, 0);
            const auto& aset = app.sprites.tower_anims[key];
            if (!aset.idle.frames.empty()) {
                Recti rgn = aset.idle.frames[0].region;
                draw_texture_ex(app.sprites.tower_atlas, rgn,
                               {panel_x + 15, info_y + 4, 24, 24}, 0, {0.5f, 0.5f}, false, false, Color::white());
            }
        } else {
            draw_rect({panel_x + 15, info_y + 8, 18, 18}, tdef.color);
        }
        draw_text(app.font_small, tdef.name, {panel_x + 38, info_y + 8}, Color(200, 200, 220));

        char buf[64];
        f32 sy = info_y + 32;

        // Stat icons
        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, "icon_damage", {panel_x + 15, sy, 12, 12});
        }
        std::snprintf(buf, sizeof(buf), "%.0f", tdef.damage);
        draw_text(app.font_small, buf, {panel_x + 30, sy}, Color(220, 100, 80));

        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, "icon_range", {panel_x + 108, sy, 12, 12});
        }
        std::snprintf(buf, sizeof(buf), "%.0f", tdef.range);
        draw_text(app.font_small, buf, {panel_x + 123, sy}, Color(80, 180, 220));
        sy += app.font_small.line_height;

        if (app.sprites.loaded) {
            draw_ui_sprite(app.sprites, "icon_coin", {panel_x + 15, sy, 12, 12});
        }
        std::snprintf(buf, sizeof(buf), "%d", tdef.gold_cost);
        draw_text(app.font_small, buf, {panel_x + 30, sy}, Color(255, 220, 80));
        sy += app.font_small.line_height;

        if (tdef.battery_drain > 0) {
            if (app.sprites.loaded) {
                draw_ui_sprite(app.sprites, "icon_power", {panel_x + 15, sy, 12, 12});
            }
            std::snprintf(buf, sizeof(buf), "-%.1f/s", tdef.battery_drain);
            draw_text(app.font_small, buf, {panel_x + 30, sy}, Color(100, 200, 255));
        } else if (tdef.battery_drain < 0) {
            if (app.sprites.loaded) {
                draw_ui_sprite(app.sprites, "icon_power", {panel_x + 15, sy, 12, 12});
            }
            std::snprintf(buf, sizeof(buf), "+%.1f/s", -tdef.battery_drain);
            draw_text(app.font_small, buf, {panel_x + 30, sy}, Color(100, 255, 100));
        }
    }
}

void GameScene::render_placement_preview() {
    if (!gs.has_tower_selected) return;
    if (!grid_in_bounds(gs.hover_gx, gs.hover_gy)) return;

    Rect cell = rect_cam(grid_cell_rect(gs.hover_gx, gs.hover_gy));
    const TowerDef& tdef = get_tower_def(gs.selected_tower_type);
    f32 z = game_camera.zoom;

    if (gs.hover_valid) {
        // Green border on the tile
        draw_rect_outline(cell, Color(50, 200, 50, 180));

        // Transparent tower preview (matching render_towers style)
        Vec2 center = world_to_screen_cam(grid_to_world(gs.hover_gx, gs.hover_gy));
        f32 vs = scale_cam(TOWER_VISUAL_SIZE);
        f32 half = vs / 2.0f;
        if (app.sprites.loaded) {
            i32 key = tower_sprite_key(gs.selected_tower_type, 0);
            const auto& aset = app.sprites.tower_anims[key];
            if (!aset.idle.frames.empty()) {
                Recti rgn = aset.idle.frames[0].region;
                Color ghost(255, 255, 255, 120);
                draw_texture_ex(app.sprites.tower_atlas, rgn,
                               {center.x - half, center.y - half, vs, vs},
                               0, {0.5f, 0.5f}, false, false, ghost);
            }
        } else {
            Color tc(tdef.color.r, tdef.color.g, tdef.color.b, 120);
            Color oc(tdef.color.r / 2, tdef.color.g / 2, tdef.color.b / 2, 80);
            draw_rect({center.x - half, center.y - half, vs, vs}, tc);
            draw_rect_outline({center.x - half, center.y - half, vs, vs}, oc);
        }

        // Range circle (smoother with 64 segments)
        if (tdef.range > 0) {
            AppGlobals::draw_circle_approx(center, tdef.range * z, Color(100, 255, 100, 25), 64);
        }
    } else {
        draw_rect(cell, Color(200, 50, 50, 40));
        draw_rect_outline(cell, Color(200, 50, 50, 150));
    }
}

void GameScene::render_end_screen() {
    // Victory transitions immediately to results — no overlay needed
    if (gs.phase != GamePhase::Lost) return;

    f32 win_w = static_cast<f32>(app.layout.win_w);
    f32 win_h = static_cast<f32>(app.layout.win_h);
    draw_rect({0, 0, win_w, win_h}, Color(0, 0, 0, 150));
    f32 bx = win_w / 2.0f - 150;
    f32 by = win_h / 2.0f - 80;
    draw_rect({bx, by, 300, 160}, Color(80, 30, 30));
    draw_rect_outline({bx, by, 300, 160}, Color(200, 200, 200));

    draw_text_aligned(app.font, "DEFEAT", {bx, by + 30}, 300, TextAlign::Center, Color(255, 100, 100));
    draw_text_aligned(app.font_small, "Click to continue...", {bx, by + 100}, 300,
                     TextAlign::Center, Color(180, 180, 180));
}

void GameScene::render_pause_menu() {
    f32 win_w = static_cast<f32>(app.layout.win_w);
    f32 win_h = static_cast<f32>(app.layout.win_h);
    draw_rect({0, 0, win_w, win_h}, Color(0, 0, 0, 150));
    f32 bx = win_w / 2.0f - 120;
    f32 by = win_h / 2.0f - 80;
    draw_rect({bx, by, 240, 160}, Color(30, 32, 40));
    draw_rect_outline({bx, by, 240, 160}, Color(100, 100, 120));

    draw_text_aligned(app.font, "PAUSED", {bx + 120, by + 15}, 240, TextAlign::Center, Color(200, 200, 220));

    // Resume button
    draw_rect({bx + 30, by + 55, 180, 30}, Color(50, 70, 50));
    draw_rect_outline({bx + 30, by + 55, 180, 30}, Color(100, 200, 100));
    draw_text_aligned(app.font_small, "Resume (ESC)", {bx + 120, by + 60}, 180, TextAlign::Center, Color(200, 255, 200));

    // Quit to menu button
    draw_rect({bx + 30, by + 100, 180, 30}, Color(70, 40, 40));
    draw_rect_outline({bx + 30, by + 100, 180, 30}, Color(200, 100, 100));
    draw_text_aligned(app.font_small, "Quit to Menu", {bx + 120, by + 105}, 180, TextAlign::Center, Color(255, 180, 180));
}

// ============================================================
// Input
// ============================================================
void GameScene::handle_mouse_click(Vec2 mouse_pos) {
    // Click-to-continue tutorial steps
    if (tutorial_active(tutorial)) {
        TutorialStep s = tutorial.step;
        if (s == TutorialStep::WELCOME || s == TutorialStep::TOWER_PLACED ||
            s == TutorialStep::ENEMY_TRAITS || s == TutorialStep::UPGRADE_DONE ||
            s == TutorialStep::SELL_DONE || s == TutorialStep::FREE_PLAY) {
            tutorial_advance(tutorial, app.save);
            paused = tutorial.paused;
            app.save_dirty = true;
            return;
        }
    }

    if (paused) {
        f32 bx = app.layout.win_w / 2.0f - 120;
        f32 by = app.layout.win_h / 2.0f - 80;
        if (mouse_pos.x >= bx + 30 && mouse_pos.x < bx + 210) {
            if (mouse_pos.y >= by + 55 && mouse_pos.y < by + 85) { paused = false; return; }
            if (mouse_pos.y >= by + 100 && mouse_pos.y < by + 130) {
                // Include forward declaration workaround
                app.scene_mgr.pop({TransitionType::Fade, 0.3f});
                return;
            }
        }
        return;
    }

    if (mouse_pos.x >= app.layout.panel_x) {
        // Wave scout toggle button
        if (wave_scout_btn_rect.w > 0 && wave_scout_btn_rect.contains(mouse_pos)) {
            wave_scout_open = !wave_scout_open;
            if (wave_scout_open) {
                // Default to next upcoming wave
                wave_scout_wave = gs.current_wave;
                if (wave_scout_wave >= gs.total_waves) wave_scout_wave = gs.total_waves - 1;
            }
            return;
        }

        // Wave scout nav buttons
        if (wave_scout_open) {
            if (wave_nav_prev_rect.contains(mouse_pos) && wave_scout_wave > 0) {
                wave_scout_wave--;
                return;
            }
            if (wave_nav_next_rect.contains(mouse_pos) && wave_scout_wave < gs.total_waves - 1) {
                wave_scout_wave++;
                return;
            }
            return; // Absorb all other panel clicks when scout is open
        }

        // Check upgrade/sell buttons on inspected tower
        if (inspected_tower != INVALID_ENTITY && gs.world.alive(inspected_tower)) {
            auto& tc = gs.world.get<TowerComp>(inspected_tower);

            // Upgrade buttons (positions stored by render_tower_panel)
            for (i32 u = 0; u < upgrade_btn_count; u++) {
                if (upgrade_btn_rects[u].contains(mouse_pos)) {
                    if (game_upgrade_tower(gs, tc.grid_x, tc.grid_y, upgrade_btn_tiers[u])) {
                        if (sfx_upgrade != INVALID_SOUND) audio_play(sfx_upgrade, SoundGroup::SFX);
                    }
                    return;
                }
            }

            // Capacitor Bank activate button (position stored by render_tower_panel)
            if (activate_btn_visible && activate_btn_rect.contains(mouse_pos)) {
                if (tc.ability_cooldown <= 0 && !tc.ability_active) {
                    const TowerDef& tdef = get_tower_tier_def(tc.type, tc.tier);
                    tc.ability_active = true;
                    tc.ability_timer = tdef.special_param;
                    tc.ability_cooldown = tdef.fire_rate;
                }
                return;
            }

            // Sell button (position stored by render_tower_panel)
            if (sell_btn_rect.w > 0 && sell_btn_rect.contains(mouse_pos)) {
                i32 refund = game_sell_tower(gs, inspected_gx, inspected_gy);
                if (refund > 0 && sfx_sell != INVALID_SOUND) audio_play(sfx_sell, SoundGroup::SFX);
                inspected_tower = INVALID_ENTITY;
                inspected_gx = -1; inspected_gy = -1;
                return;
            }
        }

        // Tower type buttons (positions stored by render_tower_panel)
        for (i32 i = 0; i < tower_btn_count; i++) {
            if (tower_btn_rects[i].contains(mouse_pos)) {
                TowerType tt = tower_btn_types[i];
                if (gs.has_tower_selected && gs.selected_tower_type == tt) {
                    gs.has_tower_selected = false;
                } else {
                    gs.selected_tower_type = tt;
                    gs.has_tower_selected = true;
                }
                inspected_tower = INVALID_ENTITY;
                inspected_gx = -1; inspected_gy = -1;
                return;
            }
        }
        return;
    }

    if (mouse_pos.y < HUD_HEIGHT) {
        // Speed button clicks (positions stored by render_hud)
        f32 sx = speed_btn_x;
        for (i32 sp = 1; sp <= 3; sp++) {
            Rect btn = {sx, 5, 36, 30};
            if (btn.contains(mouse_pos)) {
                game_speed = static_cast<f32>(sp);
                return;
            }
            sx += 40;
        }
        return;
    }
    Vec2 world_mpos = screen_to_world_cam(mouse_pos);
    Vec2i gc = world_to_grid(world_mpos);
    if (!grid_in_bounds(gc.x, gc.y)) return;

    if (gs.grid[gc.y * GRID_COLS + gc.x] == 2) {
        inspected_tower = INVALID_ENTITY;
        gs.world.each<TowerComp>([&](Entity e, TowerComp& tc) {
            if (tc.grid_x == gc.x && tc.grid_y == gc.y) {
                inspected_tower = e;
                inspected_gx = gc.x;
                inspected_gy = gc.y;
            }
        });
        gs.has_tower_selected = false;
        return;
    }

    if (gs.has_tower_selected) {
        if (game_place_tower(gs, gs.selected_tower_type, gc.x, gc.y)) {
            if (sfx_place != INVALID_SOUND) audio_play(sfx_place, SoundGroup::SFX);
            inspected_tower = INVALID_ENTITY;
            inspected_gx = -1; inspected_gy = -1;
        }
    }
}

void GameScene::handle_right_click(Vec2 mouse_pos) {
    if (mouse_pos.y < HUD_HEIGHT) return;
    if (mouse_pos.x >= app.layout.panel_x) return;
    Vec2 world_mpos = screen_to_world_cam(mouse_pos);
    Vec2i gc = world_to_grid(world_mpos);
    if (!grid_in_bounds(gc.x, gc.y)) return;
    i32 refund = game_sell_tower(gs, gc.x, gc.y);
    if (refund > 0 && sfx_sell != INVALID_SOUND) audio_play(sfx_sell, SoundGroup::SFX);
    if (inspected_gx == gc.x && inspected_gy == gc.y) {
        inspected_tower = INVALID_ENTITY;
        inspected_gx = -1; inspected_gy = -1;
    }
}

// ============================================================
// Tutorial
// ============================================================
void GameScene::update_tutorial(f32 dt) {
    if (!tutorial_active(tutorial)) return;
    tutorial.step_timer += dt;

    f32 panel_x = app.layout.panel_x;
    f32 panel_w = static_cast<f32>(PANEL_WIDTH);

    // Count towers for detecting placement/sell
    i32 tower_count = 0;
    gs.world.each<TowerComp>([&](Entity, TowerComp&) { tower_count++; });

    switch (tutorial.step) {
        case TutorialStep::SELECT_TOWER: {
            // Spotlight first tower button
            tutorial.has_spotlight = true;
            tutorial.spotlight = {panel_x + 10, 36,
                                  static_cast<f32>(TOWER_BUTTON_SIZE),
                                  static_cast<f32>(TOWER_BUTTON_SIZE)};
            if (gs.has_tower_selected) {
                tutorial_advance(tutorial, app.save);
                app.save_dirty = true;
            }
            break;
        }
        case TutorialStep::PLACE_TOWER: {
            tutorial.has_spotlight = false; // Let them see the whole grid
            if (tower_count > prev_tower_count) {
                tutorial_advance(tutorial, app.save);
                paused = tutorial.paused;
                app.save_dirty = true;
            }
            break;
        }
        case TutorialStep::TOWER_PLACED: {
            // Spotlight the placed tower
            if (tower_count > 0) {
                tutorial.has_spotlight = true;
                Entity first_tower = INVALID_ENTITY;
                gs.world.each<Position, TowerComp>([&](Entity e, Position& pos, TowerComp&) {
                    if (first_tower == INVALID_ENTITY) first_tower = e;
                });
                if (first_tower != INVALID_ENTITY) {
                    auto& pos = gs.world.get<Position>(first_tower).pos;
                    auto& tc = gs.world.get<TowerComp>(first_tower);
                    f32 range = get_tower_tier_def(tc.type, tc.tier).range;
                    Vec2 sp = world_to_screen_cam(pos);
                    f32 sr = range * game_camera.zoom;
                    tutorial.spotlight = {sp.x - sr, sp.y - sr, sr * 2, sr * 2};
                }
            }
            break;
        }
        case TutorialStep::WAIT_ENEMIES: {
            // Spotlight wave counter in HUD
            tutorial.has_spotlight = true;
            tutorial.spotlight = {260, 0, 120, static_cast<f32>(HUD_HEIGHT)};
            if (gs.phase == GamePhase::Playing) {
                tutorial_advance(tutorial, app.save);
                app.save_dirty = true;
            }
            break;
        }
        case TutorialStep::COMBAT: {
            tutorial.has_spotlight = false;
            if (tutorial.step_timer > 3.0f) {
                tutorial_advance(tutorial, app.save);
                paused = tutorial.paused;
                app.save_dirty = true;
            }
            break;
        }
        case TutorialStep::ENEMY_TRAITS: {
            // Spotlight first alive enemy
            tutorial.has_spotlight = false;
            gs.world.each<Position, EnemyComp>([&](Entity, Position& pos, EnemyComp&) {
                if (!tutorial.has_spotlight) {
                    tutorial.has_spotlight = true;
                    Vec2 sp = world_to_screen_cam(pos.pos);
                    f32 s20 = 20.0f * game_camera.zoom;
                    tutorial.spotlight = {sp.x - s20, sp.y - s20, s20 * 2, s20 * 2};
                }
            });
            break;
        }
        case TutorialStep::TRY_SECOND: {
            // Spotlight Disinfectant Sprayer button (index 1, col 1)
            tutorial.has_spotlight = true;
            f32 bx = panel_x + 10 + 1 * (TOWER_BUTTON_SIZE + TOWER_BUTTON_PADDING);
            tutorial.spotlight = {bx, 36,
                                  static_cast<f32>(TOWER_BUTTON_SIZE),
                                  static_cast<f32>(TOWER_BUTTON_SIZE)};
            if (tower_count > prev_tower_count) {
                tutorial_advance(tutorial, app.save);
                app.save_dirty = true;
            }
            break;
        }
        case TutorialStep::INSPECT_TOWER: {
            tutorial.has_spotlight = false;
            // Spotlight any placed tower
            gs.world.each<Position, TowerComp>([&](Entity, Position& pos, TowerComp& tc) {
                if (!tutorial.has_spotlight) {
                    tutorial.has_spotlight = true;
                    tutorial.spotlight = rect_cam(grid_cell_rect(tc.grid_x, tc.grid_y));
                }
            });
            if (inspected_tower != INVALID_ENTITY) {
                tutorial_advance(tutorial, app.save);
                app.save_dirty = true;
            }
            break;
        }
        case TutorialStep::UPGRADE_TOWER: {
            // Spotlight the upgrade button area in info panel
            tutorial.has_spotlight = true;
            f32 info_y = 440;
            tutorial.spotlight = {panel_x + 15, info_y + 86, panel_w - 40, 26};
            // Detect upgrade: check if any tower has tier > 0
            bool has_upgraded = false;
            gs.world.each<TowerComp>([&](Entity, TowerComp& tc) {
                if (tc.tier > UPGRADE_BASE) has_upgraded = true;
            });
            if (has_upgraded) {
                tutorial_advance(tutorial, app.save);
                paused = tutorial.paused;
                app.save_dirty = true;
            }
            break;
        }
        case TutorialStep::SELL_PROMPT: {
            // Spotlight sell button area
            if (inspected_tower != INVALID_ENTITY) {
                tutorial.has_spotlight = true;
                f32 info_y = 440;
                tutorial.spotlight = {panel_x + 15, info_y + 228, panel_w - 40, 22};
            } else {
                tutorial.has_spotlight = false;
            }
            if (tower_count < prev_tower_count) {
                tutorial_advance(tutorial, app.save);
                paused = tutorial.paused;
                app.save_dirty = true;
            }
            break;
        }
        case TutorialStep::SELL_DONE: {
            // Spotlight gold in HUD
            tutorial.has_spotlight = true;
            tutorial.spotlight = {100, 0, 80, static_cast<f32>(HUD_HEIGHT)};
            break;
        }
        default:
            tutorial.has_spotlight = false;
            break;
    }
    prev_tower_count = tower_count;
}

void GameScene::render_tutorial() {
    if (!tutorial_active(tutorial)) return;
    Vec2 mpos = app.input.mouse_pos();
    tutorial_render(tutorial, app.font, app.font_small, mpos);
}

// ============================================================
// Particle Effects
// ============================================================
void GameScene::spawn_death_particles(Vec2 pos, Color color) {
    ParticleEmitterConfig cfg;
    cfg.position = pos;
    cfg.emit_offset = {8, 8};
    cfg.velocity_min = {-60, -60};
    cfg.velocity_max = {60, 60};
    cfg.gravity = 40.0f;
    cfg.life_min = 0.3f;
    cfg.life_max = 0.6f;
    cfg.size_start = 4.0f;
    cfg.size_end = 1.0f;
    cfg.color_start = color;
    cfg.color_end = Color(color.r, color.g, color.b, 0);
    cfg.burst_count = 12;
    cfg.max_particles = 16;
    cfg.looping = false;

    ParticleEmitter emitter;
    emitter.init(cfg);
    emitter.burst(12);
    particles.push_back(std::move(emitter));
}

void GameScene::spawn_hit_particles(Vec2 pos, Color color) {
    ParticleEmitterConfig cfg;
    cfg.position = pos;
    cfg.emit_offset = {4, 4};
    cfg.velocity_min = {-30, -30};
    cfg.velocity_max = {30, 30};
    cfg.life_min = 0.15f;
    cfg.life_max = 0.3f;
    cfg.size_start = 3.0f;
    cfg.size_end = 0.5f;
    cfg.color_start = color;
    cfg.color_end = Color(color.r, color.g, color.b, 0);
    cfg.burst_count = 4;
    cfg.max_particles = 6;
    cfg.looping = false;

    ParticleEmitter emitter;
    emitter.init(cfg);
    emitter.burst(4);
    particles.push_back(std::move(emitter));
}

void GameScene::spawn_tower_fire_particles(Vec2 from, Vec2 to, Color color) {
    Vec2 mid = {(from.x + to.x) * 0.5f, (from.y + to.y) * 0.5f};
    ParticleEmitterConfig cfg;
    cfg.position = mid;
    cfg.emit_offset = {2, 2};
    Vec2 dir = {to.x - from.x, to.y - from.y};
    f32 len = std::sqrt(dir.x * dir.x + dir.y * dir.y);
    if (len > 0) { dir.x /= len; dir.y /= len; }
    cfg.velocity_min = {dir.x * 40 - 10, dir.y * 40 - 10};
    cfg.velocity_max = {dir.x * 40 + 10, dir.y * 40 + 10};
    cfg.life_min = 0.1f;
    cfg.life_max = 0.25f;
    cfg.size_start = 3.0f;
    cfg.size_end = 1.0f;
    cfg.color_start = color;
    cfg.color_end = Color(color.r / 2, color.g / 2, color.b / 2, 0);
    cfg.burst_count = 3;
    cfg.max_particles = 4;
    cfg.looping = false;

    ParticleEmitter emitter;
    emitter.init(cfg);
    emitter.burst(3);
    particles.push_back(std::move(emitter));
}

void GameScene::update_particles(f32 dt) {
    for (auto& p : particles) {
        p.update(dt);
    }
    // Remove dead emitters
    particles.erase(
        std::remove_if(particles.begin(), particles.end(),
                       [](const ParticleEmitter& e) { return !e.is_alive(); }),
        particles.end());
}

void GameScene::render_wave_announcement() {
    if (!wave_announce_active) return;
    f32 t = wave_announce_timer;
    f32 alpha_f = 1.0f;
    if (t < WAVE_ANNOUNCE_FADE_IN)
        alpha_f = t / WAVE_ANNOUNCE_FADE_IN;
    else if (t > WAVE_ANNOUNCE_DURATION - WAVE_ANNOUNCE_FADE_OUT)
        alpha_f = (WAVE_ANNOUNCE_DURATION - t) / WAVE_ANNOUNCE_FADE_OUT;

    u8 alpha = static_cast<u8>(alpha_f * 220);
    f32 banner_y = app.layout.win_h * 0.35f;
    f32 game_w = static_cast<f32>(app.layout.game_area_w);
    draw_rect({0, banner_y, game_w, 50}, Color(10, 12, 20, alpha));
    draw_text_aligned(app.font, wave_announce_text,
                     {0, banner_y + 10}, game_w,
                     TextAlign::Center, Color(255, 220, 80, alpha));
}

void GameScene::render_particles() {
    Vec2 center_screen = {
        app.layout.game_area_w / 2.0f,
        HUD_HEIGHT + app.layout.game_area_h / 2.0f
    };
    Vec2 cam_offset = {center_screen.x / game_camera.zoom - game_camera.position.x,
                        center_screen.y / game_camera.zoom - game_camera.position.y};
    for (auto& p : particles) {
        p.render(cam_offset, game_camera.zoom);
    }
}
