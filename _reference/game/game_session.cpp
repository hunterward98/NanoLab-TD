#include "game_session.h"
#include <wander/app/app.h>
#include <cmath>
#include <algorithm>

// ============================================================
// Level Definition (hardcoded for Phase A)
// ============================================================
LevelDef get_level_01() {
    LevelDef level;
    level.id = 1;
    level.name = "First Contact";
    level.starting_gold = 400;
    level.starting_lives = 20;
    level.battery_capacity = 500;

    // Single path: left edge → S-curve → right edge
    PathDef path;
    path.waypoints = {{0,8}, {5,8}, {5,3}, {13,3}, {13,14}, {20,14}, {20,8}, {26,8}};
    level.paths.push_back(path);

    // Wave 1: 8 Rhinoviruses
    level.waves.push_back({5.0f, {{EnemyType::Rhinovirus, 8, 1.0f}}});
    // Wave 2: 12 Rhinoviruses, faster
    level.waves.push_back({8.0f, {{EnemyType::Rhinovirus, 12, 0.7f}}});
    // Wave 3: 6 E.coli + 5 Rhinoviruses
    level.waves.push_back({8.0f, {
        {EnemyType::EColi, 6, 1.2f},
        {EnemyType::Rhinovirus, 5, 0.8f}
    }});
    // Wave 4: 4 Candida Yeast (split on death) + 5 E.coli
    level.waves.push_back({10.0f, {
        {EnemyType::CandidaYeast, 4, 1.5f},
        {EnemyType::EColi, 5, 0.8f}
    }});
    // Wave 5: 8 Staphylococcus (armored) + 3 Pollen Spores
    level.waves.push_back({10.0f, {
        {EnemyType::Staphylococcus, 8, 1.0f},
        {EnemyType::PollenSpore, 3, 1.2f}
    }});

    return level;
}

// ============================================================
// Path Setup
// ============================================================
static void build_paths(GameState& gs, const std::vector<PathDef>& path_defs) {
    gs.paths.clear();
    for (auto& pdef : path_defs) {
        GameState::Path path;
        // Convert grid coords to world coords
        for (auto& wp : pdef.waypoints) {
            path.waypoints.push_back(grid_to_world(wp.x, wp.y));
        }
        // Compute segment lengths
        path.total_length = 0;
        for (size_t i = 0; i + 1 < path.waypoints.size(); i++) {
            f32 len = distance(path.waypoints[i], path.waypoints[i + 1]);
            path.segment_lengths.push_back(len);
            path.total_length += len;
        }
        gs.paths.push_back(std::move(path));
    }
}

static void mark_path_cells(GameState& gs) {
    for (auto& path : gs.paths) {
        for (size_t i = 0; i + 1 < path.waypoints.size(); i++) {
            Vec2 a = path.waypoints[i];
            Vec2 b = path.waypoints[i + 1];
            f32 len = distance(a, b);
            i32 steps = static_cast<i32>(len / (CELL_SIZE * 0.25f)) + 2;
            for (i32 s = 0; s <= steps; s++) {
                f32 t = static_cast<f32>(s) / static_cast<f32>(steps);
                Vec2 p = lerp(a, b, t);
                Vec2i gc = world_to_grid(p);
                if (grid_in_bounds(gc.x, gc.y)) {
                    gs.grid[gc.y * GRID_COLS + gc.x] = 1; // path
                }
            }
        }
    }
}

// ============================================================
// Damage Calculation
// ============================================================
f32 calc_damage(f32 base_damage, DamageCategory category,
                const Health& hp, const EnemyDef& edef,
                const StatusEffects& status) {
    f32 dmg = base_damage;

    // ChemicalHeals: C. difficile — chemical damage heals instead
    if (has_ability(edef.abilities, EnemyAbility::ChemicalHeals) && category == DamageCategory::Chemical) {
        return -dmg; // Negative = healing (caller subtracts, so negative means HP goes up)
    }

    // Weakness/resistance
    if (category != DamageCategory::None) {
        if (edef.weakness == category) dmg *= 1.5f;
        if (edef.resistance == category) dmg *= 0.5f;
    }

    // Status effect multipliers
    if (status.sterilized) dmg *= 1.3f;
    if (status.catalyzed) dmg *= 1.5f;
    if (status.mark_bonus > 0) dmg *= (1.0f + status.mark_bonus);

    // Armor (reduced by status)
    f32 effective_armor = hp.armor - status.armor_reduction;
    if (effective_armor < 0) effective_armor = 0;
    dmg -= effective_armor;

    return dmg > 0 ? dmg : 0;
}

// ============================================================
// Initialize
// ============================================================
void game_init(GameState& gs, const LevelDef& level) {
    gs.world = World();
    gs.grid.fill(0);

    // Build paths
    build_paths(gs, level.paths);
    mark_path_cells(gs);

    // Apply blocked cells from level definition
    for (auto& bc : level.blocked_cells) {
        if (grid_in_bounds(bc.x, bc.y) && gs.grid[bc.y * GRID_COLS + bc.x] == 0) {
            gs.grid[bc.y * GRID_COLS + bc.x] = 3;
        }
    }

    // Copy wave defs
    gs.wave_defs = level.waves;
    gs.current_wave = 0;
    gs.current_group = 0;
    gs.enemies_spawned = 0;
    gs.spawn_timer = 0;
    gs.wave_delay_timer = level.waves.empty() ? 0 : level.waves[0].delay;
    gs.spawning_active = false;
    gs.enemies_alive = 0;

    // Economy
    gs.gold = level.starting_gold;
    gs.battery = level.battery_capacity;
    gs.battery_max = level.battery_capacity;
    gs.lives = level.starting_lives;
    gs.lives_max = level.starting_lives;

    // Phase
    gs.phase = GamePhase::Prep;
    gs.prep_timer = level.waves.empty() ? 0 : level.waves[0].delay;

    // UI
    gs.has_tower_selected = false;
    gs.selected_tower_type = TowerType::HalogenLamp;
    gs.hover_gx = -1;
    gs.hover_gy = -1;
    gs.hover_valid = false;

    // Stats
    gs.enemies_killed = 0;
    gs.total_waves = static_cast<i32>(level.waves.size());
    gs.star_rating = 0;
    gs.breach_count = 0;
    gs.events.clear();

    // Camera (static for TD — uses actual window size)
    Vec2i ws = app_window_size();
    gs.camera.position = {ws.x / 2.0f, ws.y / 2.0f};
    gs.camera.viewport_size = {static_cast<f32>(ws.x), static_cast<f32>(ws.y)};
    gs.camera.zoom = 1.0f;

    LOG_INFO("Level '%s' loaded: %d waves, %d gold, %d lives",
             level.name, gs.total_waves, gs.gold, gs.lives);
}

// ============================================================
// Spawn Enemy
// ============================================================
static Entity spawn_enemy(GameState& gs, EnemyType type, i32 path_index) {
    const EnemyDef& edef = get_enemy_def(type);
    auto& path = gs.paths[path_index];

    Entity e = gs.world.create();
    gs.world.add<Position>(e, {path.waypoints[0]});
    gs.world.add<Health>(e, {edef.hp, edef.hp, edef.armor, 0, 0});
    gs.world.add<EnemyComp>(e, {type, 0});
    gs.world.add<PathFollower>(e, {path_index, 1, 0.0f}); // Start at wp[0], heading to wp[1]
    StatusEffects status;
    status.clear();
    gs.world.add<StatusEffects>(e, status);

    // Add ability state if enemy has special abilities
    if (edef.abilities != EnemyAbility::None) {
        EnemyAbilityState abs = {};
        abs.ability_timer = 0;
        abs.ability_timer2 = 0;
        abs.mutated = false;
        abs.shielded = false;
        abs.last_hp_milestone = edef.hp;
        abs.distance_milestone = 0;
        abs.phase = 0;
        abs.vulnerable = false;
        abs.vulnerable_timer = 0;
        gs.world.add<EnemyAbilityState>(e, abs);
    }

    // Biofilm Colony starts with shield
    if (type == EnemyType::BiofilmColony) {
        auto& hp = gs.world.get<Health>(e);
        hp.shield = 400;
        hp.shield_max = 400;
    }

    // Add empty sprite component (animation set up by scene)
    gs.world.add<SpriteComp>(e, {});

    // Dynamic shadow
    gs.world.add<ShadowComp>(e, {14.0f, 6.0f, 6.0f, 1.0f});

    gs.enemies_alive++;
    return e;
}

// Spawn an enemy at a specific position (for split/death spawns)
static Entity spawn_enemy_at(GameState& gs, EnemyType type, Vec2 pos, i32 path_index, f32 path_progress) {
    Entity e = spawn_enemy(gs, type, path_index);
    gs.world.get<Position>(e).pos = pos;
    gs.world.get<PathFollower>(e).distance_traveled = path_progress;
    // Find correct waypoint index for this progress
    if (path_index >= 0 && path_index < static_cast<i32>(gs.paths.size())) {
        auto& path = gs.paths[path_index];
        f32 accum = 0;
        for (size_t i = 0; i < path.segment_lengths.size(); i++) {
            accum += path.segment_lengths[i];
            if (accum >= path_progress) {
                gs.world.get<PathFollower>(e).waypoint_index = static_cast<i32>(i) + 1;
                break;
            }
        }
    }
    return e;
}

// ============================================================
// Wave System
// ============================================================
static void wave_update(GameState& gs, f32 dt) {
    if (gs.phase == GamePhase::Won || gs.phase == GamePhase::Lost) return;
    if (gs.current_wave >= static_cast<i32>(gs.wave_defs.size())) {
        // All waves spawned; check if all enemies dead
        if (gs.enemies_alive <= 0 && gs.phase == GamePhase::Playing) {
            gs.phase = GamePhase::Won;
            // Calculate stars
            if (gs.lives >= gs.lives_max) gs.star_rating = 3;
            else if (gs.lives >= gs.lives_max * 3 / 4) gs.star_rating = 2;
            else gs.star_rating = 1;
            LOG_INFO("Level complete! Stars: %d, Lives: %d/%d", gs.star_rating, gs.lives, gs.lives_max);
        }
        return;
    }

    auto& wave = gs.wave_defs[gs.current_wave];

    // Pre-wave delay
    if (!gs.spawning_active) {
        gs.wave_delay_timer -= dt;
        if (gs.wave_delay_timer <= 0) {
            gs.spawning_active = true;
            gs.current_group = 0;
            gs.enemies_spawned = 0;
            gs.spawn_timer = 0;
            if (gs.phase == GamePhase::Prep) gs.phase = GamePhase::Playing;
            LOG_INFO("Wave %d/%d starting", gs.current_wave + 1, gs.total_waves);
        }
        return;
    }

    // Spawn enemies
    if (gs.current_group < static_cast<i32>(wave.groups.size())) {
        auto& group = wave.groups[gs.current_group];
        gs.spawn_timer -= dt;
        if (gs.spawn_timer <= 0) {
            // Spawn one enemy
            spawn_enemy(gs, group.type, 0); // Path 0 for now
            gs.enemies_spawned++;
            gs.spawn_timer = group.interval;

            if (gs.enemies_spawned >= group.count) {
                // Move to next group
                gs.current_group++;
                gs.enemies_spawned = 0;
                gs.spawn_timer = 0;
            }
        }
    } else {
        // All groups in this wave spawned; wait for enemies to die/breach then advance
        if (gs.enemies_alive <= 0) {
            gs.current_wave++;
            gs.spawning_active = false;
            if (gs.current_wave < static_cast<i32>(gs.wave_defs.size())) {
                gs.wave_delay_timer = gs.wave_defs[gs.current_wave].delay;
            }
        }
    }
}

// ============================================================
// Path Following
// ============================================================
static void path_update(GameState& gs, f32 dt) {
    std::vector<Entity> to_breach;

    // Pre-compute aura sources for speed modifiers
    i32 strep_chain_count = 0;
    struct AuraSource { Vec2 pos; f32 radius; f32 progress; i32 path_index; };
    std::vector<AuraSource> enrage_sources;
    std::vector<AuraSource> speed_buff_sources;

    gs.world.each<Position, EnemyComp, PathFollower>(
        [&](Entity, Position& pos, EnemyComp& ec, PathFollower& pf) {
            const EnemyDef& edef = get_enemy_def(ec.type);
            if (ec.type == EnemyType::StrepChain) strep_chain_count++;
            if (has_ability(edef.abilities, EnemyAbility::EnrageAura))
                enrage_sources.push_back({pos.pos, edef.ability_param, pf.distance_traveled, pf.path_index});
            if (has_ability(edef.abilities, EnemyAbility::SpeedBuff))
                speed_buff_sources.push_back({pos.pos, edef.ability_param, pf.distance_traveled, pf.path_index});
        });

    gs.world.each<Position, PathFollower, EnemyComp, Health, StatusEffects>(
        [&](Entity e, Position& pos, PathFollower& pf, EnemyComp& ec,
            Health&, StatusEffects& status) {
            (void)e;
            if (pf.path_index < 0 || pf.path_index >= static_cast<i32>(gs.paths.size())) return;
            auto& path = gs.paths[pf.path_index];

            // Skip if frozen
            if (status.frozen) return;

            // Get speed with slow applied
            const EnemyDef& edef = get_enemy_def(ec.type);
            f32 speed = edef.speed;
            if (status.slow_percent > 0) speed *= (1.0f - status.slow_percent);

            // ChainLink: +15% speed per other StrepChain alive
            if (has_ability(edef.abilities, EnemyAbility::ChainLink) && strep_chain_count > 1) {
                speed *= (1.0f + edef.ability_param * (strep_chain_count - 1));
            }

            // PowerScaling: +5% speed per breach
            if (has_ability(edef.abilities, EnemyAbility::PowerScaling) && gs.breach_count > 0) {
                speed *= (1.0f + 0.05f * gs.breach_count);
            }

            // EnrageAura: +30% speed if near Rabies Virus
            for (auto& src : enrage_sources) {
                if (distance(pos.pos, src.pos) <= src.radius) {
                    speed *= 1.3f;
                    break;
                }
            }

            // SpeedBuff: +20% speed if behind Rotavirus and within radius
            for (auto& src : speed_buff_sources) {
                if (pf.path_index == src.path_index &&
                    pf.distance_traveled < src.progress &&
                    distance(pos.pos, src.pos) <= src.radius) {
                    speed *= 1.2f;
                    break;
                }
            }

            if (speed < 0) speed = 0;

            f32 dist_to_move = speed * dt;

            while (dist_to_move > 0 && pf.waypoint_index < static_cast<i32>(path.waypoints.size())) {
                Vec2 target = path.waypoints[pf.waypoint_index];
                Vec2 to_target = target - pos.pos;
                f32 dist_to_wp = length(to_target);

                if (dist_to_move >= dist_to_wp) {
                    // Reach this waypoint
                    pos.pos = target;
                    pf.distance_traveled += dist_to_wp;
                    dist_to_move -= dist_to_wp;
                    pf.waypoint_index++;
                } else {
                    // Move toward waypoint
                    Vec2 dir = normalize(to_target);
                    pos.pos = pos.pos + dir * dist_to_move;
                    pf.distance_traveled += dist_to_move;
                    dist_to_move = 0;
                }
            }

            // Update shadow hop phase and scale based on movement
            if (gs.world.has<ShadowComp>(e)) {
                auto& shadow = gs.world.get<ShadowComp>(e);
                // Advance hop phase proportional to movement speed
                shadow.hop_phase += speed * dt * 0.5f;
                if (shadow.hop_phase > 6.2831853f) shadow.hop_phase -= 6.2831853f;
                // Shadow grows at hop peak, shrinks at ground
                f32 hop_height = (std::sin(shadow.hop_phase) + 1.0f) * 0.5f;
                shadow.scale = 1.0f + hop_height * 0.4f;
            }

            // Check if past last waypoint (breached)
            if (pf.waypoint_index >= static_cast<i32>(path.waypoints.size())) {
                to_breach.push_back(e);
            }
        });

    // Handle breaches
    for (Entity e : to_breach) {
        if (!gs.world.alive(e)) continue;
        auto& ec = gs.world.get<EnemyComp>(e);
        auto& epos = gs.world.get<Position>(e);
        const EnemyDef& edef = get_enemy_def(ec.type);

        // PowerScaling: scale life_damage by breach count
        i32 life_dmg = edef.life_damage;
        if (has_ability(edef.abilities, EnemyAbility::PowerScaling)) {
            life_dmg = static_cast<i32>(life_dmg * (1.0f + 0.10f * gs.breach_count));
        }

        gs.lives -= life_dmg;
        gs.breach_count++;
        gs.enemies_alive--;
        gs.events.push_back({GameEventType::EnemyBreach, epos.pos, {}, edef.color,
                             static_cast<f32>(life_dmg), 0});
        gs.world.destroy(e);
        LOG_INFO("Breach: %s (lives: %d/%d, alive: %d)", edef.name, gs.lives, gs.lives_max, gs.enemies_alive);
        if (gs.lives <= 0) {
            gs.lives = 0;
            gs.phase = GamePhase::Lost;
            LOG_INFO("Game Over! All lives lost.");
        }
    }
}

// ============================================================
// Tower Targeting & Attacking
// ============================================================
static Entity find_target(GameState& gs, Vec2 tower_pos, f32 range, TargetMode mode) {
    Entity best = INVALID_ENTITY;
    f32 best_val = -1.0f;

    gs.world.each<Position, EnemyComp, PathFollower, Health>(
        [&](Entity e, Position& pos, EnemyComp&, PathFollower& pf, Health& hp) {
            f32 dist = distance(tower_pos, pos.pos);
            if (dist > range) return;

            f32 val = 0;
            switch (mode) {
                case TargetMode::Nearest: val = -dist; break;                     // Higher = better
                case TargetMode::First: val = pf.distance_traveled; break;
                case TargetMode::Strongest: val = hp.current; break;
                case TargetMode::Last: val = -pf.distance_traveled; break;
            }

            if (best == INVALID_ENTITY || val > best_val) {
                best = e;
                best_val = val;
            }
        });

    return best;
}

// Apply damage with Biofilm Colony shield redirect
static void apply_damage_shielded(GameState& gs, Entity target, const Vec2& target_pos,
                                   Health& hp, f32 dmg) {
    if (dmg <= 0) { hp.current -= dmg; return; } // allow healing (ChemicalHeals)
    gs.world.each<Position, Health, EnemyComp>(
        [&](Entity be, Position& bpos, Health& bhp, EnemyComp& bec) {
            if (be == target || dmg <= 0) return;
            const EnemyDef& bedef = get_enemy_def(bec.type);
            if (!has_ability(bedef.abilities, EnemyAbility::ShieldAura)) return;
            if (bhp.shield <= 0) return;
            if (distance(target_pos, bpos.pos) > bedef.ability_param) return;
            f32 absorbed = std::min(dmg, bhp.shield);
            bhp.shield -= absorbed;
            dmg -= absorbed;
        });
    hp.current -= dmg;
}

static void tower_update(GameState& gs, f32 dt) {
    gs.world.each<Position, TowerComp>([&](Entity e, Position& tpos, TowerComp& tc) {
        const TowerDef& tdef = get_tower_tier_def(tc.type, tc.tier);

        // Check battery
        if (tdef.battery_drain > 0 && gs.battery <= 0) {
            tc.active = false;
            return;
        }
        tc.active = true;

        // Battery drain (with Wireless Charger reduction)
        // LockOnBeam towers only drain while actively firing (handled in mechanic block)
        if (tdef.battery_drain > 0 && tdef.mechanic != TowerMechanic::LockOnBeam) {
            f32 drain = tdef.battery_drain;
            if (gs.world.has<TowerBuffState>(e)) {
                auto& tbs = gs.world.get<TowerBuffState>(e);
                drain *= (1.0f - tbs.drain_reduction);
            }
            gs.battery -= drain * dt;
            if (gs.battery < 0) gs.battery = 0;
        }

        // Battery generation (Solar Cell)
        if (tdef.battery_drain < 0) {
            gs.battery += (-tdef.battery_drain) * dt;
            if (gs.battery > gs.battery_max) gs.battery = gs.battery_max;

            // Capacitor Bank (Path A): overcharge ability
            if (tc.type == TowerType::SolarCellArray && tc.tier == UPGRADE_PATH_A) {
                if (tc.ability_active) {
                    tc.ability_timer -= dt;
                    // Buff all towers in range
                    gs.world.each<Position, TowerComp, TowerBuffState>(
                        [&](Entity te, Position& opos, TowerComp&, TowerBuffState& obs) {
                            (void)te;
                            if (distance(tpos.pos, opos.pos) <= tdef.range) {
                                obs.fire_rate_mult = 1.5f;
                                obs.damage_mult = 1.25f;
                                obs.buff_timer = 0.5f;
                            }
                        });
                    if (tc.ability_timer <= 0) {
                        tc.ability_active = false;
                    }
                }
                if (tc.ability_cooldown > 0) tc.ability_cooldown -= dt;
            }

            // Wireless Charger (Path B): reduce drain of nearby towers
            if (tc.type == TowerType::SolarCellArray && tc.tier == UPGRADE_PATH_B) {
                gs.world.each<Position, TowerComp, TowerBuffState>(
                    [&](Entity te, Position& opos, TowerComp&, TowerBuffState& obs) {
                        (void)te;
                        if (distance(tpos.pos, opos.pos) <= tdef.range) {
                            obs.drain_reduction = tdef.special_param; // 0.4
                            obs.drain_reduce_timer = 0.5f;
                        }
                    });
            }

            return; // Solar Cell does nothing else
        }

        // Apply tower buff/debuff to effective stats
        f32 effective_damage = tdef.damage;
        f32 effective_fire_rate = tdef.fire_rate;
        if (gs.world.has<TowerBuffState>(e)) {
            auto& tbs = gs.world.get<TowerBuffState>(e);
            effective_damage *= tbs.damage_mult;
            if (tbs.fire_rate_mult > 1.0f && effective_fire_rate > 0)
                effective_fire_rate /= tbs.fire_rate_mult;
            if (tbs.fire_rate_debuff > 0 && effective_fire_rate > 0)
                effective_fire_rate /= (1.0f - tbs.fire_rate_debuff);
        }

        switch (tdef.mechanic) {
            case TowerMechanic::PassiveAOE: {
                // Skip Steam Pipeline (handled in steam_pipeline_update)
                if (tc.type == TowerType::Autoclave && tc.tier == UPGRADE_PATH_B) break;

                // Damage all enemies in range continuously
                // Germicidal Array (PathB) applies Sterilized debuff (sp2 > 0 = sterilize bonus)
                gs.world.each<Position, Health, EnemyComp, StatusEffects>(
                    [&](Entity ee, Position& epos, Health& ehp, EnemyComp& ec, StatusEffects& es) {
                        f32 dist = distance(tpos.pos, epos.pos);
                        if (dist <= tdef.range) {
                            const EnemyDef& edef = get_enemy_def(ec.type);
                            f32 dmg = calc_damage(effective_damage * dt, tdef.dmg_cat, ehp, edef, es);
                            apply_damage_shielded(gs, ee, epos.pos, ehp, dmg);
                            // Germicidal Array: apply Sterilized debuff
                            if (tdef.special_param2 > 0) {
                                es.sterilized = true;
                                es.sterilize_timer = 2.0f;
                            }
                        }
                    });
                break;
            }

            case TowerMechanic::TargetedCone: {
                // Fire at interval, hitting enemies in cone
                tc.attack_timer -= dt;
                if (tc.attack_timer <= 0) {
                    Entity target = find_target(gs, tpos.pos, tdef.range, TargetMode::First);
                    if (target != INVALID_ENTITY && gs.world.alive(target)) {
                        Vec2 target_pos = gs.world.get<Position>(target).pos;
                        Vec2 dir = normalize(target_pos - tpos.pos);
                        f32 cone_angle = tdef.special_param > 0 ? tdef.special_param : 0.5f;

                        gs.events.push_back({GameEventType::TowerFired, tpos.pos, target_pos, tdef.color, 0, 0});

                        // Hit all enemies in cone
                        gs.world.each<Position, Health, EnemyComp, StatusEffects>(
                            [&](Entity ee, Position& epos, Health& ehp, EnemyComp& ec, StatusEffects& es) {
                                f32 dist = distance(tpos.pos, epos.pos);
                                if (dist > tdef.range) return;
                                Vec2 to_enemy = normalize(epos.pos - tpos.pos);
                                f32 d = dot(dir, to_enemy);
                                if (d >= std::cos(cone_angle)) {
                                    const EnemyDef& edef = get_enemy_def(ec.type);
                                    f32 dmg = calc_damage(effective_damage, tdef.dmg_cat, ehp, edef, es);
                                    apply_damage_shielded(gs, ee, epos.pos, ehp, dmg);
                                }
                            });
                        tc.attack_timer = effective_fire_rate;
                    }
                }
                break;
            }

            case TowerMechanic::KnockbackAura: {
                // Push enemies backward along their path
                tc.attack_timer -= dt;
                if (tc.attack_timer <= 0) {
                    f32 push_force = tdef.special_param > 0 ? tdef.special_param : 40.0f;
                    gs.world.each<Position, PathFollower, EnemyComp, Health>(
                        [&](Entity ee, Position& epos, PathFollower& pf, EnemyComp& ec, Health& ehp) {
                            f32 dist = distance(tpos.pos, epos.pos);
                            if (dist <= tdef.range && dist > 0) {
                                // Push backward by reducing distance_traveled
                                pf.distance_traveled -= push_force;
                                if (pf.distance_traveled < 0) pf.distance_traveled = 0;

                                // Also push position backward along path
                                if (pf.waypoint_index > 1) {
                                    auto& path = gs.paths[pf.path_index];
                                    Vec2 prev_wp = path.waypoints[pf.waypoint_index - 1];
                                    Vec2 push_dir = normalize(prev_wp - epos.pos);
                                    epos.pos = epos.pos + push_dir * (push_force * 0.75f);
                                }

                                // Density Separator: also deals damage
                                if (tdef.damage > 0) {
                                    const EnemyDef& edef = get_enemy_def(ec.type);
                                    StatusEffects empty_status;
                                    empty_status.clear();
                                    f32 dmg = calc_damage(tdef.damage * 0.1f, tdef.dmg_cat, ehp, edef, empty_status);
                                    apply_damage_shielded(gs, ee, epos.pos, ehp, dmg);
                                }
                            }
                        });
                    tc.attack_timer = effective_fire_rate;
                }
                break;
            }

            case TowerMechanic::LockOnBeam: {
                // Continuous beam damage on single target
                f32 lock_on_time = tdef.special_param > 0 ? tdef.special_param : 0.3f;
                if (tc.current_target != INVALID_ENTITY && gs.world.alive(tc.current_target)) {
                    f32 dist = distance(tpos.pos, gs.world.get<Position>(tc.current_target).pos);
                    if (dist > tdef.range) tc.current_target = INVALID_ENTITY;
                }
                if (tc.current_target == INVALID_ENTITY || !gs.world.alive(tc.current_target)) {
                    tc.current_target = find_target(gs, tpos.pos, tdef.range, TargetMode::Strongest);
                    tc.attack_timer = 0; // Reset lock-on
                }
                if (tc.current_target != INVALID_ENTITY && gs.world.alive(tc.current_target)) {
                    tc.attack_timer += dt;
                    if (tc.attack_timer >= lock_on_time) {
                        // Battery drain only while beam is active
                        f32 drain = tdef.battery_drain;
                        if (gs.world.has<TowerBuffState>(e)) {
                            auto& tbs = gs.world.get<TowerBuffState>(e);
                            drain *= (1.0f - tbs.drain_reduction);
                        }
                        gs.battery -= drain * dt;
                        if (gs.battery < 0) gs.battery = 0;

                        auto& ehp = gs.world.get<Health>(tc.current_target);
                        auto& ec = gs.world.get<EnemyComp>(tc.current_target);
                        auto& es = gs.world.get<StatusEffects>(tc.current_target);
                        Vec2 tgt_pos = gs.world.get<Position>(tc.current_target).pos;
                        const EnemyDef& edef = get_enemy_def(ec.type);
                        f32 dmg = calc_damage(effective_damage * dt, tdef.dmg_cat, ehp, edef, es);
                        apply_damage_shielded(gs, tc.current_target, tgt_pos, ehp, dmg);

                        // Scanning Array: chain to nearby enemies (sp2 = chain count)
                        i32 chain_count = static_cast<i32>(tdef.special_param2);
                        if (chain_count > 0) {
                            Vec2 chain_pos = tgt_pos;
                            f32 chain_dmg = effective_damage * 0.6f; // 60% per chain
                            // Simple chain: damage nearby enemies
                            i32 chained = 0;
                            gs.world.each<Position, Health, EnemyComp, StatusEffects>(
                                [&](Entity ce, Position& cepos, Health& cehp, EnemyComp& cec, StatusEffects& ces) {
                                    if (ce == tc.current_target || chained >= chain_count) return;
                                    f32 cdist = distance(chain_pos, cepos.pos);
                                    if (cdist <= 80.0f) {
                                        const EnemyDef& cedef = get_enemy_def(cec.type);
                                        f32 cd = calc_damage(chain_dmg * dt, tdef.dmg_cat, cehp, cedef, ces);
                                        apply_damage_shielded(gs, ce, cepos.pos, cehp, cd);
                                        chained++;
                                    }
                                });
                        }
                    }
                }
                break;
            }

            case TowerMechanic::BurstAOE: {
                // Periodic burst
                // Pressure Chamber (pathA): continuous damage while pressurizing (sp1 > 0)
                if (tdef.special_param > 0) {
                    // Continuous damage between bursts
                    gs.world.each<Position, Health, EnemyComp, StatusEffects>(
                        [&](Entity ee, Position& epos, Health& ehp, EnemyComp& ec, StatusEffects& es) {
                            f32 dist = distance(tpos.pos, epos.pos);
                            if (dist <= tdef.range) {
                                const EnemyDef& edef = get_enemy_def(ec.type);
                                f32 dmg = calc_damage(tdef.special_param * dt / 3.0f, tdef.dmg_cat, ehp, edef, es);
                                apply_damage_shielded(gs, ee, epos.pos, ehp, dmg);
                            }
                        });
                }
                tc.attack_timer -= dt;
                if (tc.attack_timer <= 0) {
                    gs.world.each<Position, Health, EnemyComp, StatusEffects>(
                        [&](Entity ee, Position& epos, Health& ehp, EnemyComp& ec, StatusEffects& es) {
                            f32 dist = distance(tpos.pos, epos.pos);
                            if (dist <= tdef.range) {
                                const EnemyDef& edef = get_enemy_def(ec.type);
                                f32 dmg = calc_damage(effective_damage, tdef.dmg_cat, ehp, edef, es);
                                apply_damage_shielded(gs, ee, epos.pos, ehp, dmg);
                            }
                        });
                    tc.attack_timer = effective_fire_rate;
                }
                break;
            }

            case TowerMechanic::ZoneDrop: {
                // Create damage zone at target location
                tc.attack_timer -= dt;
                if (tc.attack_timer <= 0) {
                    Entity target = find_target(gs, tpos.pos, tdef.range, TargetMode::First);
                    if (target != INVALID_ENTITY && gs.world.alive(target)) {
                        Vec2 target_pos = gs.world.get<Position>(target).pos;
                        f32 zone_radius = tdef.special_param > 0 ? tdef.special_param : 35.0f;
                        f32 zone_duration = tdef.special_param2 > 0 ? tdef.special_param2 : 3.0f;
                        Entity zone = gs.world.create();
                        gs.world.add<Position>(zone, {target_pos});
                        gs.world.add<ZoneComp>(zone, {
                            effective_damage, zone_radius, zone_duration, tdef.dmg_cat,
                            Color(tdef.color.r, tdef.color.g, tdef.color.b, 80)
                        });
                        gs.events.push_back({GameEventType::TowerFired, tpos.pos, target_pos, tdef.color, 0, 0});
                        tc.attack_timer = effective_fire_rate;
                    }
                }
                break;
            }

            case TowerMechanic::SlowAura: {
                // Apply slow to all enemies in range
                f32 slow = tdef.slow_percent > 0 ? tdef.slow_percent : 0.20f;
                gs.world.each<Position, EnemyComp, StatusEffects>(
                    [&](Entity, Position& epos, EnemyComp&, StatusEffects& es) {
                        f32 dist = distance(tpos.pos, epos.pos);
                        if (dist <= tdef.range) {
                            if (es.slow_percent < slow) {
                                es.slow_percent = slow;
                            }
                            es.slow_timer = 0.5f; // Refreshed while in range
                        }
                    });
                // Flash Freeze (Cryo PathA): periodic freeze (sp1 = freeze duration)
                if (tc.type == TowerType::CryogenicCooler && tc.tier == UPGRADE_PATH_A && tdef.special_param > 0) {
                    tc.attack_timer -= dt;
                    if (tc.attack_timer <= 0) {
                        gs.world.each<Position, StatusEffects>(
                            [&](Entity, Position& epos, StatusEffects& es) {
                                if (distance(tpos.pos, epos.pos) <= tdef.range) {
                                    es.frozen = true;
                                    es.freeze_timer = tdef.special_param;
                                }
                            });
                        tc.attack_timer = tdef.fire_rate;
                    }
                }
                // EMP Pulse (Magnetic Stirrer PathA): periodic stun (sp1 = stun duration)
                if (tc.type == TowerType::MagneticStirrer && tc.tier == UPGRADE_PATH_A && tdef.special_param > 0) {
                    tc.attack_timer -= dt;
                    if (tc.attack_timer <= 0) {
                        gs.world.each<Position, StatusEffects>(
                            [&](Entity, Position& epos, StatusEffects& es) {
                                if (distance(tpos.pos, epos.pos) <= tdef.range) {
                                    es.frozen = true; // Stun = freeze
                                    es.freeze_timer = tdef.special_param;
                                }
                            });
                        tc.attack_timer = tdef.fire_rate;
                        // EMP drains battery
                        gs.battery -= tdef.battery_drain;
                        if (gs.battery < 0) gs.battery = 0;
                    }
                }
                break;
            }

            case TowerMechanic::Directional: {
                // Damage in a line in fixed direction
                f32 angle = tc.direction_angle;
                Vec2 dir = {std::cos(angle), std::sin(angle)};
                f32 beam_width = tdef.special_param > 0 ? tdef.special_param : 20.0f;
                // Inferno Jet: cone mode (sp1 = angle in degrees, sp2 = burn DOT)
                bool is_cone = (tc.tier == UPGRADE_PATH_A && tdef.special_param > 30.0f);
                gs.world.each<Position, Health, EnemyComp, StatusEffects>(
                    [&](Entity ee, Position& epos, Health& ehp, EnemyComp& ec, StatusEffects& es) {
                        Vec2 to_enemy = epos.pos - tpos.pos;
                        f32 dist = length(to_enemy);
                        if (dist > tdef.range || dist < 1.0f) return;

                        bool in_area = false;
                        if (is_cone) {
                            // Cone check
                            Vec2 n = normalize(to_enemy);
                            f32 d = dot(n, dir);
                            f32 cone_half = tdef.special_param * 3.14159f / 360.0f;
                            in_area = (d >= std::cos(cone_half));
                        } else {
                            // Line/beam check
                            Vec2 n = normalize(to_enemy);
                            f32 along = dot(n, dir);
                            if (along < 0) return;
                            f32 perp = std::abs(cross(dir, to_enemy));
                            in_area = (perp < beam_width);
                        }

                        if (in_area) {
                            const EnemyDef& edef = get_enemy_def(ec.type);
                            f32 dmg = calc_damage(effective_damage * dt, tdef.dmg_cat, ehp, edef, es);
                            apply_damage_shielded(gs, ee, epos.pos, ehp, dmg);
                            // Inferno Jet burn DOT
                            if (tdef.special_param2 > 0 && es.dot_timer <= 0) {
                                es.dot_damage = tdef.special_param2;
                                es.dot_timer = 3.0f;
                                es.dot_category = DamageCategory::Heat;
                            }
                        }
                    });
                break;
            }

            case TowerMechanic::DartShooter: {
                // Fire marking darts at enemies
                tc.attack_timer -= dt;
                if (tc.attack_timer <= 0) {
                    Entity target = find_target(gs, tpos.pos, tdef.range, TargetMode::Strongest);
                    if (target != INVALID_ENTITY && gs.world.alive(target)) {
                        auto& es = gs.world.get<StatusEffects>(target);
                        es.mark_bonus = tdef.special_param > 0 ? tdef.special_param : 0.2f;
                        es.mark_timer = tdef.special_param2 > 0 ? tdef.special_param2 : 4.0f;
                        // Vaccine Protocol (PathB): also silence enemies
                        if (tc.tier == UPGRADE_PATH_B) {
                            es.silenced = true;
                            es.silence_timer = es.mark_timer;
                        }
                        Vec2 tgt_pos = gs.world.get<Position>(target).pos;
                        gs.events.push_back({GameEventType::TowerFired, tpos.pos, tgt_pos, tdef.color, 0, 0});
                        tc.attack_timer = effective_fire_rate;
                    }
                }
                break;
            }

            case TowerMechanic::BatteryGen:
                // Handled above (negative battery_drain)
                break;
        }
    });
}

// ============================================================
// Zone Update (persistent ground effects)
// ============================================================
static void zone_update(GameState& gs, f32 dt) {
    std::vector<Entity> expired_zones;

    gs.world.each<Position, ZoneComp>([&](Entity ze, Position& zpos, ZoneComp& zc) {
        (void)ze;
        zc.duration -= dt;
        if (zc.duration <= 0) {
            expired_zones.push_back(ze);
            return;
        }

        // Damage enemies in zone
        gs.world.each<Position, Health, EnemyComp, StatusEffects>(
            [&](Entity ee, Position& epos, Health& ehp, EnemyComp& ec, StatusEffects& es) {
                f32 dist = distance(zpos.pos, epos.pos);
                if (dist <= zc.radius) {
                    const EnemyDef& edef = get_enemy_def(ec.type);
                    f32 dmg = calc_damage(zc.damage_per_sec * dt, zc.dmg_cat, ehp, edef, es);
                    apply_damage_shielded(gs, ee, epos.pos, ehp, dmg);
                }
            });
    });

    for (Entity e : expired_zones) {
        if (gs.world.alive(e)) gs.world.destroy(e);
    }
}

// ============================================================
// Enemy Ability System
// ============================================================
static void enemy_ability_update(GameState& gs, f32 dt) {
    // Collect entities to process (avoid modifying world during iteration)
    struct SpawnRequest { EnemyType type; Vec2 pos; i32 path_index; f32 path_progress; };
    std::vector<SpawnRequest> spawns;

    gs.world.each<Position, Health, EnemyComp, PathFollower, StatusEffects, EnemyAbilityState>(
        [&](Entity e, Position& pos, Health& hp, EnemyComp& ec, PathFollower& pf,
            StatusEffects& status, EnemyAbilityState& abs) {
            const EnemyDef& edef = get_enemy_def(ec.type);
            if (status.silenced) return; // Silenced enemies can't use abilities

            // --- Pollen Spore: RangeDebuff ---
            // (Handled implicitly: towers check for nearby pollen spores when targeting)

            // --- Influenza: MutateAtHalf ---
            if (has_ability(edef.abilities, EnemyAbility::MutateAtHalf) && !abs.mutated) {
                if (hp.current <= hp.max * 0.5f) {
                    abs.mutated = true;
                    // Gain a random resistance (deterministic based on entity)
                    // For simplicity, gain Chemical resistance (stored as armor boost)
                    hp.armor += 5;
                    LOG_INFO("%s mutated! +5 armor", edef.name);
                }
            }

            // --- Salmonella: ToxinTrail — debuff nearby towers ---
            if (has_ability(edef.abilities, EnemyAbility::ToxinTrail)) {
                gs.world.each<Position, TowerComp, TowerBuffState>(
                    [&](Entity, Position& tpos, TowerComp&, TowerBuffState& tbs) {
                        if (distance(pos.pos, tpos.pos) <= edef.ability_param) {
                            tbs.fire_rate_debuff = 0.25f;
                            tbs.fire_rate_debuff_timer = 3.0f;
                        }
                    });
            }

            // --- Rotavirus: SpeedBuff aura ---
            // (Handled in path_update by checking nearby Rotavirus entities)

            // --- Plasmodium: PeriodicShield ---
            if (has_ability(edef.abilities, EnemyAbility::PeriodicShield)) {
                abs.ability_timer += dt;
                if (!abs.shielded && abs.ability_timer >= edef.ability_param) {
                    abs.shielded = true;
                    abs.ability_timer = 0;
                    abs.ability_timer2 = 2.0f; // Shield lasts 2s
                }
                if (abs.shielded) {
                    abs.ability_timer2 -= dt;
                    if (abs.ability_timer2 <= 0) {
                        abs.shielded = false;
                        abs.ability_timer = 0;
                    }
                }
            }

            // --- Hookworm / C. difficile: Regeneration ---
            if (has_ability(edef.abilities, EnemyAbility::Regeneration)) {
                if (hp.current < hp.max && hp.current > 0) {
                    hp.current += edef.regen_rate * dt;
                    if (hp.current > hp.max) hp.current = hp.max;
                }
            }

            // --- HIV: DisableTower ---
            if (has_ability(edef.abilities, EnemyAbility::DisableTower)) {
                gs.world.each<Position, TowerComp>(
                    [&](Entity, Position& tpos, TowerComp& tc) {
                        f32 dist = distance(pos.pos, tpos.pos);
                        if (dist <= edef.ability_param) {
                            tc.active = false;
                            // Timer-based disable: we just suppress each frame
                        }
                    });
            }

            // --- Rabies: EnrageAura ---
            // (Handled in path_update by checking nearby Rabies entities for speed boost)

            // --- Prion: Unkillable ---
            if (has_ability(edef.abilities, EnemyAbility::Unkillable)) {
                // Prion can only be killed by being frozen/stopped for ability_param seconds
                if (status.frozen) {
                    abs.ability_timer += dt;
                    if (abs.ability_timer >= edef.ability_param) {
                        // Can be killed now — set HP to 0
                        hp.current = 0;
                        LOG_INFO("Prion destroyed by sustained CC!");
                    }
                } else {
                    abs.ability_timer = 0; // Reset counter
                    // Prevent death: clamp HP to 1 if not frozen long enough
                    if (hp.current <= 0) hp.current = 1;
                }
            }

            // --- Ebola: Hemorrhage ---
            if (has_ability(edef.abilities, EnemyAbility::Hemorrhage)) {
                f32 interval = edef.ability_param; // 200 HP
                while (abs.last_hp_milestone - hp.current >= interval && hp.current > 0) {
                    abs.last_hp_milestone -= interval;
                    spawns.push_back({edef.spawn_type, pos.pos, pf.path_index, pf.distance_traveled});
                }
            }

            // --- Bubonic Plague: InfectTower ---
            if (has_ability(edef.abilities, EnemyAbility::InfectTower)) {
                gs.world.each<Position, TowerComp>(
                    [&](Entity, Position& tpos, TowerComp& tc) {
                        f32 dist = distance(pos.pos, tpos.pos);
                        if (dist <= edef.ability_param) {
                            tc.active = false; // Permanently disabled until level end
                        }
                    });
            }

            // --- Smallpox: CreateNodes ---
            if (has_ability(edef.abilities, EnemyAbility::CreateNodes)) {
                f32 interval = edef.ability_param; // 200px
                while (pf.distance_traveled - abs.distance_milestone >= interval) {
                    abs.distance_milestone += interval;
                    spawns.push_back({EnemyType::PoxNode, pos.pos, pf.path_index, pf.distance_traveled});
                }
            }

            // --- Superbug: RequireDebuff ---
            if (has_ability(edef.abilities, EnemyAbility::RequireDebuff)) {
                if (!abs.vulnerable) {
                    // Check if both marked and catalyzed
                    if (status.mark_bonus > 0 && status.catalyzed) {
                        abs.vulnerable = true;
                        abs.vulnerable_timer = edef.ability_param; // 8s vulnerability
                        LOG_INFO("Superbug became vulnerable!");
                    } else {
                        // Prevent damage: clamp HP
                        if (hp.current < hp.max * 0.99f) hp.current = hp.max;
                    }
                } else {
                    abs.vulnerable_timer -= dt;
                    if (abs.vulnerable_timer <= 0) {
                        abs.vulnerable = false;
                        LOG_INFO("Superbug is invulnerable again!");
                    }
                }
            }

            // --- Pandemic Omega: PhaseShift ---
            if (has_ability(edef.abilities, EnemyAbility::PhaseShift)) {
                i32 new_phase = 0;
                if (hp.current <= hp.max * (1.0f / 3.0f)) new_phase = 2;
                else if (hp.current <= hp.max * (2.0f / 3.0f)) new_phase = 1;

                if (new_phase != abs.phase) {
                    abs.phase = new_phase;
                    LOG_INFO("Pandemic Omega enters phase %d!", new_phase + 1);
                    if (new_phase == 1) {
                        // Phase 2: regeneration kicks in
                        // (Handled by checking phase in regen code below)
                    }
                    if (new_phase == 2) {
                        // Phase 3: spawn mini-enemies
                        for (i32 i = 0; i < 3; i++) {
                            Vec2 offset = {static_cast<f32>(i * 20 - 20), 0};
                            spawns.push_back({EnemyType::Rhinovirus, pos.pos + offset, pf.path_index, pf.distance_traveled});
                        }
                    }
                }
                // Phase 2 regen
                if (abs.phase >= 1 && hp.current > 0 && hp.current < hp.max) {
                    hp.current += edef.regen_rate * dt; // 15 HP/sec
                    if (hp.current > hp.max) hp.current = hp.max;
                }
            }

            // --- Necrotizing Fasciitis: PowerScaling ---
            // (Tracked globally: each breach increases a counter, applied in damage calc)

            (void)e; // Unused
        });

    // Process deferred spawns
    for (auto& sr : spawns) {
        spawn_enemy_at(gs, sr.type, sr.pos, sr.path_index, sr.path_progress);
    }
}

// ============================================================
// Status Effect Tick
// ============================================================
static void status_update(GameState& gs, f32 dt) {
    gs.world.each<Position, Health, StatusEffects, EnemyComp>(
        [&](Entity ee, Position& epos, Health& hp, StatusEffects& s, EnemyComp& ec) {
            // DOT
            if (s.dot_timer > 0) {
                const EnemyDef& edef = get_enemy_def(ec.type);
                f32 dmg = calc_damage(s.dot_damage * dt, s.dot_category, hp, edef, s);
                apply_damage_shielded(gs, ee, epos.pos, hp, dmg);
                s.dot_timer -= dt;
                if (s.dot_timer <= 0) { s.dot_damage = 0; s.dot_timer = 0; }
            }

            // Slow decay
            if (s.slow_timer > 0) {
                s.slow_timer -= dt;
                if (s.slow_timer <= 0) { s.slow_percent = 0; s.slow_timer = 0; }
            }

            // Mark decay
            if (s.mark_timer > 0) {
                s.mark_timer -= dt;
                if (s.mark_timer <= 0) { s.mark_bonus = 0; s.mark_timer = 0; }
            }

            // Sterilize decay
            if (s.sterilize_timer > 0) {
                s.sterilize_timer -= dt;
                if (s.sterilize_timer <= 0) { s.sterilized = false; }
            }

            // Catalyze decay
            if (s.catalyze_timer > 0) {
                s.catalyze_timer -= dt;
                if (s.catalyze_timer <= 0) { s.catalyzed = false; }
            }

            // Freeze decay
            if (s.freeze_timer > 0) {
                s.freeze_timer -= dt;
                if (s.freeze_timer <= 0) { s.frozen = false; }
            }

            // Armor reduction decay
            if (s.armor_reduce_timer > 0) {
                s.armor_reduce_timer -= dt;
                if (s.armor_reduce_timer <= 0) { s.armor_reduction = 0; }
            }
        });
}

// ============================================================
// Death System
// ============================================================
static void death_update(GameState& gs) {
    struct DeathSpawn { EnemyType type; Vec2 pos; i32 path_index; f32 path_progress; i32 count; };
    std::vector<Entity> dead;
    std::vector<DeathSpawn> death_spawns;

    gs.world.each<Health, EnemyComp>([&](Entity e, Health& hp, EnemyComp&) {
        if (hp.current <= 0) {
            dead.push_back(e);
        }
    });

    for (Entity e : dead) {
        if (!gs.world.alive(e)) continue;
        auto& ec = gs.world.get<EnemyComp>(e);
        auto& pos = gs.world.get<Position>(e);
        auto& pf = gs.world.get<PathFollower>(e);
        const EnemyDef& edef = get_enemy_def(ec.type);

        // SplitOnDeath: Candida Yeast → MiniYeast
        if (has_ability(edef.abilities, EnemyAbility::SplitOnDeath) && edef.spawn_count > 0) {
            death_spawns.push_back({edef.spawn_type, pos.pos, pf.path_index, pf.distance_traveled, edef.spawn_count});
        }

        // SpawnOnDeath: Aspergillus → TinySpore
        if (has_ability(edef.abilities, EnemyAbility::SpawnOnDeath) && edef.spawn_count > 0) {
            death_spawns.push_back({edef.spawn_type, pos.pos, pf.path_index, pf.distance_traveled, edef.spawn_count});
        }

        // ToxicDeath: Anthrax → damages towers in radius
        if (has_ability(edef.abilities, EnemyAbility::ToxicDeath)) {
            f32 cloud_radius = edef.ability_param;
            // Create a toxic zone that damages... for simplicity just log it
            // Could create a harmful zone entity, but towers don't have HP
            // Instead: disable nearby towers for 4 seconds
            gs.world.each<Position, TowerComp>(
                [&](Entity, Position& tpos, TowerComp& tc) {
                    if (distance(pos.pos, tpos.pos) <= cloud_radius) {
                        tc.active = false; // Will re-activate next frame unless battery issue
                    }
                });
            LOG_INFO("Anthrax toxic cloud! Radius: %.0f", cloud_radius);
        }

        // Emit death event for particles/audio
        gs.events.push_back({GameEventType::EnemyDeath, pos.pos, {}, edef.color, 0, edef.gold_reward});

        gs.gold += edef.gold_reward;
        gs.enemies_killed++;
        gs.enemies_alive--;
        gs.world.destroy(e);
        LOG_INFO("Kill: %s (+%d gold, total kills: %d, alive: %d)", edef.name, edef.gold_reward, gs.enemies_killed, gs.enemies_alive);
    }

    // Process death spawns
    for (auto& ds : death_spawns) {
        for (i32 i = 0; i < ds.count; i++) {
            Vec2 offset = {static_cast<f32>(i * 15 - (ds.count * 7)), static_cast<f32>(i * 5)};
            spawn_enemy_at(gs, ds.type, ds.pos + offset, ds.path_index, ds.path_progress);
        }
    }
}

// ============================================================
// Tower Buff/Debuff Decay
// ============================================================
static void tower_buff_update(GameState& gs, f32 dt) {
    gs.world.each<TowerBuffState>([&](Entity, TowerBuffState& bs) {
        if (bs.buff_timer > 0) {
            bs.buff_timer -= dt;
            if (bs.buff_timer <= 0) {
                bs.fire_rate_mult = 1.0f;
                bs.damage_mult = 1.0f;
            }
        }
        if (bs.drain_reduce_timer > 0) {
            bs.drain_reduce_timer -= dt;
            if (bs.drain_reduce_timer <= 0) {
                bs.drain_reduction = 0;
            }
        }
        if (bs.fire_rate_debuff_timer > 0) {
            bs.fire_rate_debuff_timer -= dt;
            if (bs.fire_rate_debuff_timer <= 0) {
                bs.fire_rate_debuff = 0;
            }
        }
    });
}

// ============================================================
// Steam Pipeline (Autoclave Path B) — damage walls between linked autoclaves
// ============================================================
static void steam_pipeline_update(GameState& gs, f32 dt) {
    struct PipelineNode { Vec2 pos; f32 range; };
    std::vector<PipelineNode> nodes;

    gs.world.each<Position, TowerComp>([&](Entity, Position& pos, TowerComp& tc) {
        if (tc.type == TowerType::Autoclave && tc.tier == UPGRADE_PATH_B && tc.active) {
            const TowerDef& tdef = get_tower_tier_def(tc.type, tc.tier);
            nodes.push_back({pos.pos, tdef.range});
        }
    });

    // For each pair of pipeline nodes in range, damage enemies near the line segment
    for (size_t i = 0; i < nodes.size(); i++) {
        for (size_t j = i + 1; j < nodes.size(); j++) {
            f32 link_dist = distance(nodes[i].pos, nodes[j].pos);
            if (link_dist > nodes[i].range) continue;

            Vec2 a = nodes[i].pos;
            Vec2 b = nodes[j].pos;
            Vec2 ab = b - a;
            f32 ab_len = link_dist;
            if (ab_len < 1.0f) continue;

            // Damage enemies within 15px of the line segment
            gs.world.each<Position, Health, EnemyComp, StatusEffects>(
                [&](Entity ee, Position& epos, Health& ehp, EnemyComp& ec, StatusEffects& es) {
                    Vec2 ae = epos.pos - a;
                    f32 t = dot(ae, ab) / (ab_len * ab_len);
                    t = std::max(0.0f, std::min(1.0f, t));
                    Vec2 closest = a + ab * t;
                    f32 perp_dist = distance(epos.pos, closest);
                    if (perp_dist <= 15.0f) {
                        const EnemyDef& edef = get_enemy_def(ec.type);
                        f32 dmg = calc_damage(20.0f * dt, DamageCategory::Heat, ehp, edef, es);
                        apply_damage_shielded(gs, ee, epos.pos, ehp, dmg);
                    }
                });
        }
    }
}

// ============================================================
// Main Update
// ============================================================
void game_update(GameState& gs, f32 dt) {
    if (gs.phase == GamePhase::Won || gs.phase == GamePhase::Lost) return;

    wave_update(gs, dt);
    path_update(gs, dt);
    enemy_ability_update(gs, dt);
    tower_update(gs, dt);
    tower_buff_update(gs, dt);
    steam_pipeline_update(gs, dt);
    zone_update(gs, dt);
    status_update(gs, dt);
    death_update(gs);
}

// ============================================================
// Tower Placement
// ============================================================
bool game_place_tower(GameState& gs, TowerType type, i32 gx, i32 gy) {
    if (!grid_in_bounds(gx, gy)) return false;
    if (gs.grid[gy * GRID_COLS + gx] != 0) return false; // Not buildable

    const TowerDef& tdef = get_tower_def(type);
    if (gs.gold < tdef.gold_cost) return false;

    gs.gold -= tdef.gold_cost;
    gs.grid[gy * GRID_COLS + gx] = 2; // Occupied

    Entity e = gs.world.create();
    Vec2 world_pos = grid_to_world(gx, gy);
    gs.world.add<Position>(e, {world_pos});

    TowerComp tc;
    tc.type = type;
    tc.tier = 0;
    tc.grid_x = gx;
    tc.grid_y = gy;
    tc.attack_timer = 0;
    tc.current_target = INVALID_ENTITY;
    tc.direction_angle = 0; // Default: right
    tc.active = true;
    // Auto-aim Bunsen Burner toward nearest path point
    if (type == TowerType::BunsenBurner) {
        Vec2 tower_pos = world_pos;
        Vec2 closest = tower_pos;
        f32 best_dist = 1e9f;
        for (auto& path : gs.paths) {
            for (auto& wp : path.waypoints) {
                f32 d = distance(tower_pos, wp);
                if (d < best_dist) { best_dist = d; closest = wp; }
            }
        }
        Vec2 dir = closest - tower_pos;
        tc.direction_angle = std::atan2(dir.y, dir.x);
    }

    gs.world.add<TowerComp>(e, tc);
    gs.world.add<TowerBuffState>(e, {});
    gs.world.add<SpriteComp>(e, {});

    LOG_INFO("Placed %s at (%d,%d) for %d gold", tdef.name, gx, gy, tdef.gold_cost);
    return true;
}

void game_rotate_tower(GameState& gs, i32 gx, i32 gy, f32 angle) {
    gs.world.each<TowerComp>([&](Entity, TowerComp& tc) {
        if (tc.grid_x == gx && tc.grid_y == gy) {
            tc.direction_angle = angle;
        }
    });
}

i32 game_sell_tower(GameState& gs, i32 gx, i32 gy) {
    if (!grid_in_bounds(gx, gy)) return 0;
    if (gs.grid[gy * GRID_COLS + gx] != 2) return 0;

    i32 refund = 0;
    Entity to_remove = INVALID_ENTITY;

    gs.world.each<TowerComp>([&](Entity e, TowerComp& tc) {
        if (tc.grid_x == gx && tc.grid_y == gy) {
            // Calculate total invested gold for refund
            i32 total_invested = get_tower_def(tc.type).gold_cost; // Base cost
            if (tc.tier >= UPGRADE_TIER2) total_invested += get_tower_tier_def(tc.type, UPGRADE_TIER2).gold_cost;
            if (tc.tier >= UPGRADE_PATH_A) total_invested += get_tower_tier_def(tc.type, tc.tier).gold_cost;
            refund = total_invested / 2; // 50% refund of total investment
            to_remove = e;
        }
    });

    if (to_remove != INVALID_ENTITY) {
        gs.world.destroy(to_remove);
        gs.grid[gy * GRID_COLS + gx] = 0;
        gs.gold += refund;
        LOG_INFO("Sold tower at (%d,%d) for %d gold", gx, gy, refund);
    }
    return refund;
}

// ============================================================
// Tower Upgrade
// ============================================================
bool game_upgrade_tower(GameState& gs, i32 gx, i32 gy, i32 target_tier) {
    if (!grid_in_bounds(gx, gy)) return false;
    if (gs.grid[gy * GRID_COLS + gx] != 2) return false;

    Entity tower_entity = INVALID_ENTITY;
    gs.world.each<TowerComp>([&](Entity e, TowerComp& tc) {
        if (tc.grid_x == gx && tc.grid_y == gy) tower_entity = e;
    });
    if (tower_entity == INVALID_ENTITY) return false;

    auto& tc = gs.world.get<TowerComp>(tower_entity);

    // Validate upgrade path
    if (target_tier <= tc.tier) return false;
    if (target_tier > 4) return false;

    // Can only go base→tier2, tier2→pathA/B/C
    if (tc.tier == UPGRADE_BASE && target_tier != UPGRADE_TIER2) return false;
    if (tc.tier == UPGRADE_TIER2 && target_tier < UPGRADE_PATH_A) return false;
    if (tc.tier >= UPGRADE_PATH_A) return false; // Already at max

    // Check path exists
    i32 num_paths = get_num_paths(tc.type);
    if (target_tier == UPGRADE_PATH_C && num_paths < 3) return false;

    // Check cost
    i32 cost = get_upgrade_cost(tc.type, tc.tier, target_tier);
    if (gs.gold < cost) return false;

    const char* old_name = get_tower_tier_def(tc.type, tc.tier).name;
    gs.gold -= cost;
    tc.tier = target_tier;
    const TowerDef& new_def = get_tower_tier_def(tc.type, tc.tier);
    LOG_INFO("Upgraded %s → %s at (%d,%d) for %d gold", old_name, new_def.name, gx, gy, cost);
    return true;
}
