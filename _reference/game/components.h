#pragma once
#include <wander/core/types.h>
#include <wander/ecs/ecs.h>
#include <wander/input/input.h>
#include <wander/render/camera.h>
#include <wander/render/sprite.h>
#include <vector>
#include <array>
#include <cmath>

using namespace wander;

// ============================================================
// Constants
// ============================================================
static constexpr i32 CELL_SIZE = 40;
static constexpr i32 GRID_COLS = 26;
static constexpr i32 GRID_ROWS = 17;
static constexpr i32 HUD_HEIGHT = 40;
static constexpr i32 PANEL_WIDTH = 240;
static constexpr i32 GAME_OFFSET_X = 0;
static constexpr i32 GAME_OFFSET_Y = HUD_HEIGHT;
static constexpr i32 WINDOW_WIDTH = GRID_COLS * CELL_SIZE + PANEL_WIDTH;   // 1280
static constexpr i32 WINDOW_HEIGHT = GRID_ROWS * CELL_SIZE + HUD_HEIGHT;   // 720
static constexpr f32 TOWER_VISUAL_SIZE = 30.0f;
static constexpr f32 ENEMY_VISUAL_SIZE = 16.0f;

// ============================================================
// Enums
// ============================================================
enum class DamageCategory : u8 {
    Heat, Chemical, Cold, Light, Physical, Bio, None, Count
};

enum class TowerType : u8 {
    HalogenLamp = 0, DisinfectantSprayer, Centrifuge, MicroscopeLaser,
    Autoclave, PipetteDropper, MagneticStirrer, BunsenBurner,
    CryogenicCooler, AntibodyInjector, PhModulator, SolarCellArray,
    Count
};

enum class TowerMechanic : u8 {
    PassiveAOE, TargetedCone, KnockbackAura, LockOnBeam,
    BurstAOE, ZoneDrop, SlowAura, Directional,
    DartShooter, BatteryGen
};

enum class EnemyType : u8 {
    Rhinovirus = 0, EColi, DustMite, CandidaYeast, PollenSpore, Staphylococcus,
    Influenza, Salmonella, StrepChain, Aspergillus, Rotavirus, Giardia,
    MRSA, Norovirus, Tuberculosis, Plasmodium, Hookworm, HPylori,
    HIV, RabiesVirus, AnthraxSpore, CDifficile, Prion, NecrotizingFasciitis,
    EbolaVirus, BubonicPlague, Smallpox, BiofilmColony, Superbug, PandemicOmega,
    MiniYeast, TinySpore, PoxNode,
    Count
};

enum class TargetMode : u8 { Nearest, First, Strongest, Last };
enum class GamePhase : u8 { Prep, Playing, Won, Lost };

// Upgrade tier: 0=base, 1=tier2, 2=pathA, 3=pathB, 4=pathC
static constexpr i32 UPGRADE_BASE = 0;
static constexpr i32 UPGRADE_TIER2 = 1;
static constexpr i32 UPGRADE_PATH_A = 2;
static constexpr i32 UPGRADE_PATH_B = 3;
static constexpr i32 UPGRADE_PATH_C = 4;

// ============================================================
// Static Data Definitions
// ============================================================
struct TowerDef {
    TowerType type;
    const char* name;
    i32 gold_cost;
    f32 range;
    f32 damage;
    f32 fire_rate;          // Seconds between attacks, 0 = continuous
    DamageCategory dmg_cat;
    TowerMechanic mechanic;
    f32 battery_drain;
    Color color;
    // Upgrade-specific stats
    f32 slow_percent;       // For SlowAura towers
    f32 special_param;      // Multi-purpose: cone_angle, knockback_force, zone_radius, etc.
    f32 special_param2;     // Secondary: zone_duration, mark_bonus, etc.
};

// Enemy ability flags
enum class EnemyAbility : u32 {
    None            = 0,
    SplitOnDeath    = 1 << 0,  // Candida Yeast → spawns MiniYeast
    RangeDebuff     = 1 << 1,  // Pollen Spore → reduces tower range
    MutateAtHalf    = 1 << 2,  // Influenza → gains resistance at 50% HP
    ToxinTrail      = 1 << 3,  // Salmonella → debuffs nearby towers
    ChainLink       = 1 << 4,  // Strep Chain → speed buff per link
    SpawnOnDeath    = 1 << 5,  // Aspergillus → spawns TinySpore
    SpeedBuff       = 1 << 6,  // Rotavirus → speeds up enemies behind it
    PeriodicShield  = 1 << 7,  // Plasmodium → periodic immunity
    Regeneration    = 1 << 8,  // Hookworm → HP regen
    ChemicalHeals   = 1 << 9,  // C. difficile → chemical damage heals
    DisableTower    = 1 << 10, // HIV → disables nearby towers
    EnrageAura      = 1 << 11, // Rabies → speed buff aura
    ToxicDeath      = 1 << 12, // Anthrax → damages towers on death
    Unkillable      = 1 << 13, // Prion → must CC to kill
    Hemorrhage      = 1 << 14, // Ebola → spawns on damage milestones
    InfectTower     = 1 << 15, // Plague → disables towers permanently
    CreateNodes     = 1 << 16, // Smallpox → spawns pox nodes
    ShieldAura      = 1 << 17, // Biofilm → shields nearby enemies
    RequireDebuff   = 1 << 18, // Superbug → must debuff first
    PhaseShift      = 1 << 19, // Pandemic Omega → changes phases
    PowerScaling    = 1 << 20, // Nec. Fasciitis → grows stronger on breaches
};

inline EnemyAbility operator|(EnemyAbility a, EnemyAbility b) {
    return static_cast<EnemyAbility>(static_cast<u32>(a) | static_cast<u32>(b));
}
inline bool has_ability(EnemyAbility flags, EnemyAbility ability) {
    return (static_cast<u32>(flags) & static_cast<u32>(ability)) != 0;
}

struct EnemyDef {
    EnemyType type;
    const char* name;
    f32 hp;
    f32 speed;
    f32 armor;
    i32 life_damage;
    i32 gold_reward;
    DamageCategory weakness;
    DamageCategory resistance;
    Color color;
    u8 tier;
    EnemyAbility abilities;
    EnemyType spawn_type;   // What to spawn on death (for SplitOnDeath/SpawnOnDeath)
    i32 spawn_count;        // How many to spawn
    f32 regen_rate;         // HP/sec for Regeneration
    f32 ability_param;      // Multi-purpose: shield_interval, debuff_radius, etc.
};

// Tower upgrade definitions: indexed by [tower_type][upgrade_tier]
// special_param usage per mechanic:
//   PassiveAOE: (unused)
//   TargetedCone: cone_half_angle (radians)
//   KnockbackAura: knockback_force (pixels)
//   LockOnBeam: lock_on_time (seconds)
//   BurstAOE: (unused)
//   ZoneDrop: zone_radius
//   SlowAura: slow_percent (0-1)
//   Directional: beam_width (pixels)
//   DartShooter: mark_bonus (multiplier)
//   BatteryGen: (unused)
// special_param2: zone_duration, mark_duration, etc.

struct TowerUpgradeTable {
    TowerDef tiers[5]; // [base, tier2, pathA, pathB, pathC]
    i32 num_paths;      // 2 or 3
};

// Data tables — defined in tower_data.cpp and enemy_data.cpp
extern const TowerUpgradeTable TOWER_UPGRADES[];
extern const EnemyDef ENEMY_DEFS[];

const TowerDef& get_tower_def(TowerType type);
const TowerDef& get_tower_tier_def(TowerType type, i32 tier);
i32 get_upgrade_cost(TowerType type, i32 from_tier, i32 to_tier);
i32 get_num_paths(TowerType type);
const EnemyDef& get_enemy_def(EnemyType type);

// ============================================================
// Game Events (logic → scene communication)
// ============================================================
enum class GameEventType : u8 {
    EnemyDeath, EnemyBreach, TowerFired, TowerHit, WaveStart
};

struct GameEvent {
    GameEventType type;
    Vec2 pos;
    Vec2 pos2;      // Secondary position (target, etc.)
    Color color;
    f32 param;       // Radius, damage, etc.
    i32 iparam;      // Wave number, gold, etc.
};

// ============================================================
// ECS Components
// ============================================================
struct Position { Vec2 pos; };
struct Health { f32 current; f32 max; f32 armor; f32 shield; f32 shield_max; };
struct Velocity { Vec2 vel; };

struct PathFollower {
    i32 path_index;         // Which path (for multi-path levels)
    i32 waypoint_index;     // Index of NEXT waypoint to reach
    f32 distance_traveled;  // Total distance along path (for "First" targeting)
};

struct TowerComp {
    TowerType type;
    i32 tier;                   // 0=base, 1=tier2, 2=pathA, 3=pathB, 4=pathC
    i32 grid_x, grid_y;        // Grid cell position
    f32 attack_timer;           // For fire_rate-based towers
    Entity current_target;      // For single-target towers
    f32 direction_angle;        // For directional towers (Bunsen Burner)
    bool active;                // False if battery depleted
    // Activated ability (Capacitor Bank)
    f32 ability_cooldown = 0;
    bool ability_active = false;
    f32 ability_timer = 0;
};

// Tower buff/debuff state (from Capacitor Bank overcharge, Wireless Charger, ToxinTrail, etc.)
struct TowerBuffState {
    f32 fire_rate_mult = 1.0f;       // >1 = faster attacks (Capacitor Bank)
    f32 damage_mult = 1.0f;          // >1 = more damage (Capacitor Bank)
    f32 buff_timer = 0;
    f32 drain_reduction = 0;         // 0-1, from Wireless Charger
    f32 drain_reduce_timer = 0;
    f32 fire_rate_debuff = 0;        // 0-1, from ToxinTrail (-% fire rate)
    f32 fire_rate_debuff_timer = 0;
};

struct EnemyComp {
    EnemyType type;
    i32 spawn_group;            // Track which group this enemy belongs to
};

// Per-enemy ability state (for enemies with special abilities)
struct EnemyAbilityState {
    f32 ability_timer;          // Generic cooldown timer
    f32 ability_timer2;         // Secondary timer
    bool mutated;               // Influenza: already mutated?
    bool shielded;              // Plasmodium: currently immune?
    f32 last_hp_milestone;      // Ebola: last HP milestone for hemorrhage spawn
    f32 distance_milestone;     // Smallpox: last distance for pox node spawn
    i32 phase;                  // Pandemic Omega: current phase (0,1,2)
    bool vulnerable;            // Superbug: currently vulnerable?
    f32 vulnerable_timer;       // Superbug: time remaining in vulnerable state
};

struct StatusEffects {
    f32 slow_percent;           // 0.0 to 1.0 (stacks diminishing)
    f32 slow_timer;
    f32 dot_damage;             // Per second
    f32 dot_timer;
    DamageCategory dot_category;
    f32 mark_bonus;             // Extra damage multiplier
    f32 mark_timer;
    bool sterilized;            // +30% all damage
    f32 sterilize_timer;
    bool catalyzed;             // +50% all damage
    f32 catalyze_timer;
    bool frozen;                // Can't move
    f32 freeze_timer;
    bool silenced;              // Can't use abilities
    f32 silence_timer;
    f32 armor_reduction;        // Flat armor reduction
    f32 armor_reduce_timer;

    void clear() {
        slow_percent = 0; slow_timer = 0;
        dot_damage = 0; dot_timer = 0; dot_category = DamageCategory::None;
        mark_bonus = 0; mark_timer = 0;
        sterilized = false; sterilize_timer = 0;
        catalyzed = false; catalyze_timer = 0;
        frozen = false; freeze_timer = 0;
        silenced = false; silence_timer = 0;
        armor_reduction = 0; armor_reduce_timer = 0;
    }
};

// Sprite component for animated rendering
struct SpriteComp {
    wander::SpriteAnimator animator;
    const char* current_anim = "idle";
};

// Dynamic shadow (rendered as ellipse beneath entity)
struct ShadowComp {
    f32 base_width = 14.0f;
    f32 base_height = 6.0f;
    f32 offset_y = 6.0f;
    f32 scale = 1.0f;
    f32 hop_phase = 0.0f;  // 0 to 2*PI, advances with movement speed
};

// Zone entity (persistent ground effect from Pipette/pH/Fumigation)
struct ZoneComp {
    f32 damage_per_sec;
    f32 radius;
    f32 duration;
    DamageCategory dmg_cat;
    Color color;
};

// ============================================================
// Level / Wave Data
// ============================================================
struct WaveGroup {
    EnemyType type;
    i32 count;
    f32 interval;       // Seconds between spawns in this group
};

struct WaveDef {
    f32 delay;          // Seconds before this wave starts (after previous ends)
    std::vector<WaveGroup> groups;
};

struct PathDef {
    std::vector<Vec2i> waypoints;   // Grid coordinates
};

struct LevelDef {
    i32 id;
    const char* name;
    i32 starting_gold;
    i32 starting_lives;
    f32 battery_capacity;
    i32 chapter = 0;                      // 0-5, maps to ChapterTheme
    std::vector<Vec2i> blocked_cells;     // Grid coords of obstructions
    std::vector<PathDef> paths;
    std::vector<WaveDef> waves;
};

// ============================================================
// Game State
// ============================================================
struct GameState {
    World world;
    InputManager input;
    Camera2D camera;

    // Grid: 0=buildable, 1=path, 2=occupied by tower, 3=blocked
    std::array<u8, GRID_COLS * GRID_ROWS> grid;

    // Paths (world coordinates, computed from PathDef)
    struct Path {
        std::vector<Vec2> waypoints;
        std::vector<f32> segment_lengths;
        f32 total_length;
    };
    std::vector<Path> paths;

    // Wave state
    std::vector<WaveDef> wave_defs;
    i32 current_wave;
    i32 current_group;
    i32 enemies_spawned;        // In current group
    f32 spawn_timer;
    f32 wave_delay_timer;
    bool spawning_active;
    i32 enemies_alive;

    // Economy
    i32 gold;
    f32 battery;
    f32 battery_max;
    i32 lives;
    i32 lives_max;

    // Game phase
    GamePhase phase;
    f32 prep_timer;

    // UI state
    TowerType selected_tower_type;
    bool has_tower_selected;
    i32 hover_gx, hover_gy;
    bool hover_valid;

    // Stats
    i32 enemies_killed;
    i32 total_waves;
    i32 star_rating;            // Calculated at end

    // Event queue (drained by GameScene each frame for particles/audio)
    std::vector<GameEvent> events;
    i32 breach_count = 0;       // For PowerScaling mechanic
};

// ============================================================
// Coordinate Helpers
// ============================================================
inline Vec2 grid_to_world(i32 gx, i32 gy) {
    return {
        static_cast<f32>(GAME_OFFSET_X + gx * CELL_SIZE + CELL_SIZE / 2),
        static_cast<f32>(GAME_OFFSET_Y + gy * CELL_SIZE + CELL_SIZE / 2)
    };
}

inline Vec2i world_to_grid(Vec2 world_pos) {
    return {
        static_cast<i32>((world_pos.x - GAME_OFFSET_X) / CELL_SIZE),
        static_cast<i32>((world_pos.y - GAME_OFFSET_Y) / CELL_SIZE)
    };
}

inline bool grid_in_bounds(i32 gx, i32 gy) {
    return gx >= 0 && gx < GRID_COLS && gy >= 0 && gy < GRID_ROWS;
}

inline Rect grid_cell_rect(i32 gx, i32 gy) {
    return {
        static_cast<f32>(GAME_OFFSET_X + gx * CELL_SIZE),
        static_cast<f32>(GAME_OFFSET_Y + gy * CELL_SIZE),
        static_cast<f32>(CELL_SIZE),
        static_cast<f32>(CELL_SIZE)
    };
}
