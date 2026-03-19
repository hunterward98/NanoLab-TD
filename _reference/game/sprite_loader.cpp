#include "sprite_loader.h"
#include <json.hpp>
#include <fstream>
#include <cstdio>

using json = nlohmann::json;

// Tower type name mapping (must match Python generator order)
static const char* TOWER_NAMES[] = {
    "halogen_lamp", "disinfectant_sprayer", "centrifuge", "microscope_laser",
    "autoclave", "pipette_dropper", "magnetic_stirrer", "bunsen_burner",
    "cryogenic_cooler", "antibody_injector", "ph_modulator", "solar_cell_array",
};

// Tier suffix mapping
static const char* TIER_SUFFIXES[] = {
    "base", "tier2", "path_a", "path_b", "path_c"
};

// Enemy type name mapping (must match Python generator order)
static const char* ENEMY_NAMES[] = {
    "rhinovirus", "e_coli", "dust_mite", "candida_yeast", "pollen_spore",
    "staphylococcus", "influenza", "salmonella", "strep_chain", "aspergillus",
    "rotavirus", "giardia", "mrsa", "norovirus", "tuberculosis", "plasmodium",
    "hookworm", "h_pylori", "hiv", "rabies_virus", "anthrax_spore",
    "c_difficile", "prion", "necrotizing_fasciitis", "ebola_virus",
    "bubonic_plague", "smallpox", "biofilm_colony", "superbug",
    "pandemic_omega", "mini_yeast", "tiny_spore", "pox_node",
};

// Load sprite regions from an atlas JSON file into a map
static bool load_atlas_regions(const std::string& json_path,
                                std::unordered_map<std::string, Recti>& regions) {
    std::ifstream file(json_path);
    if (!file.is_open()) {
        LOG_WARN("Could not open atlas JSON: %s", json_path.c_str());
        return false;
    }
    json data = json::parse(file, nullptr, false);
    if (data.is_discarded() || !data.contains("sprites")) return false;

    for (auto& [name, rect] : data["sprites"].items()) {
        regions[name] = {
            rect["x"].get<i32>(), rect["y"].get<i32>(),
            rect["w"].get<i32>(), rect["h"].get<i32>()
        };
    }
    return true;
}

// Build a SpriteAnimation from the animations JSON + atlas regions
static SpriteAnimation build_animation(
        const json& anim_data,
        const std::unordered_map<std::string, Recti>& regions) {
    SpriteAnimation anim;
    if (anim_data.contains("looping")) anim.looping = anim_data["looping"];

    if (!anim_data.contains("frames")) return anim;
    for (auto& frame_data : anim_data["frames"]) {
        std::string sprite_name = frame_data["sprite"];
        auto it = regions.find(sprite_name);
        if (it == regions.end()) continue;

        SpriteFrame frame;
        frame.region = it->second;
        frame.duration = frame_data.value("duration", 0.15f);
        if (frame_data.contains("pivot")) {
            frame.pivot = {
                frame_data["pivot"][0].get<f32>(),
                frame_data["pivot"][1].get<f32>()
            };
        } else {
            frame.pivot = {0.5f, 0.5f};
        }
        anim.frames.push_back(frame);
    }
    return anim;
}

// Load animations JSON and populate AnimationSets
static bool load_animations(const std::string& json_path,
                             SpriteDB& db) {
    std::ifstream file(json_path);
    if (!file.is_open()) {
        LOG_WARN("Could not open animations JSON: %s", json_path.c_str());
        return false;
    }
    json data = json::parse(file, nullptr, false);
    if (data.is_discarded() || !data.contains("animations")) return false;

    auto& anims = data["animations"];

    // Load tower animations
    for (i32 t = 0; t < static_cast<i32>(TowerType::Count); t++) {
        for (i32 tier = 0; tier < 5; tier++) {
            std::string key = std::string(TOWER_NAMES[t]) + "_" + TIER_SUFFIXES[tier];
            if (!anims.contains(key)) continue;

            i32 idx = tower_sprite_key(static_cast<TowerType>(t), tier);
            auto& aset = db.tower_anims[idx];
            auto& anim_data = anims[key];

            if (anim_data.contains("idle"))
                aset.idle = build_animation(anim_data["idle"], db.tower_regions);
            if (anim_data.contains("attack"))
                aset.attack = build_animation(anim_data["attack"], db.tower_regions);
            if (anim_data.contains("placement"))
                aset.placement = build_animation(anim_data["placement"], db.tower_regions);
            if (anim_data.contains("destruction"))
                aset.destruction = build_animation(anim_data["destruction"], db.tower_regions);
            if (anim_data.contains("power_down"))
                aset.power_down = build_animation(anim_data["power_down"], db.tower_regions);
        }
    }

    // Load enemy animations
    for (i32 e = 0; e < static_cast<i32>(EnemyType::Count); e++) {
        std::string key = ENEMY_NAMES[e];
        if (!anims.contains(key)) continue;

        auto& aset = db.enemy_anims[e];
        auto& anim_data = anims[key];

        if (anim_data.contains("move"))
            aset.move = build_animation(anim_data["move"], db.enemy_regions);
        if (anim_data.contains("death"))
            aset.death = build_animation(anim_data["death"], db.enemy_regions);
        if (anim_data.contains("special"))
            aset.special = build_animation(anim_data["special"], db.enemy_regions);
    }

    return true;
}

bool sprite_db_load(SpriteDB& db, const char* asset_dir) {
    std::string dir(asset_dir);

    // Load atlas textures
    db.tower_atlas = texture_load((dir + "/towers.png").c_str());
    db.enemy_atlas = texture_load((dir + "/enemies.png").c_str());
    db.tile_atlas = texture_load((dir + "/tiles.png").c_str());
    db.ui_atlas = texture_load((dir + "/ui.png").c_str());
    db.effect_atlas = texture_load((dir + "/effects.png").c_str());

    // Load atlas region metadata
    load_atlas_regions(dir + "/towers.json", db.tower_regions);
    load_atlas_regions(dir + "/enemies.json", db.enemy_regions);
    load_atlas_regions(dir + "/tiles.json", db.tile_regions);
    load_atlas_regions(dir + "/ui.json", db.ui_regions);
    load_atlas_regions(dir + "/effects.json", db.effect_regions);

    // Load animation definitions
    load_animations(dir + "/animations.json", db);

    db.loaded = db.tower_atlas.handle != nullptr;
    if (db.loaded) {
        LOG_INFO("Sprite DB loaded: towers=%d enemies=%d tiles=%d ui=%d effects=%d regions",
                 (i32)db.tower_regions.size(), (i32)db.enemy_regions.size(),
                 (i32)db.tile_regions.size(), (i32)db.ui_regions.size(),
                 (i32)db.effect_regions.size());
    } else {
        LOG_WARN("Sprite DB: atlas textures not loaded (files may be missing)");
    }
    return db.loaded;
}

void sprite_db_destroy(SpriteDB& db) {
    texture_destroy(db.tower_atlas);
    texture_destroy(db.enemy_atlas);
    texture_destroy(db.tile_atlas);
    texture_destroy(db.ui_atlas);
    texture_destroy(db.effect_atlas);
    db.loaded = false;
}
