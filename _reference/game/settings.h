#pragma once
#include <wander/core/types.h>
#include <wander/audio/audio.h>
#include <wander/save/save.h>
#include <cstdio>
#include <cstring>

using namespace wander;

struct GameSettings {
    f32 master_volume = 1.0f;
    f32 bgm_volume = 0.8f;
    f32 sfx_volume = 1.0f;
};

inline bool settings_load(GameSettings& s, const char* path = "labdefense_settings.bin") {
    std::vector<u8> data;
    if (!save_read(path, data)) return false;
    if (data.size() < sizeof(GameSettings)) return false;
    std::memcpy(&s, data.data(), sizeof(GameSettings));
    // Clamp values
    if (s.master_volume < 0) s.master_volume = 0;
    if (s.master_volume > 1) s.master_volume = 1;
    if (s.bgm_volume < 0) s.bgm_volume = 0;
    if (s.bgm_volume > 1) s.bgm_volume = 1;
    if (s.sfx_volume < 0) s.sfx_volume = 0;
    if (s.sfx_volume > 1) s.sfx_volume = 1;
    return true;
}

inline void settings_save(const GameSettings& s, const char* path = "labdefense_settings.bin") {
    save_write(path, reinterpret_cast<const u8*>(&s), sizeof(GameSettings));
}

inline void settings_apply(const GameSettings& s) {
    audio_set_volume(SoundGroup::Master, s.master_volume);
    audio_set_volume(SoundGroup::BGM, s.bgm_volume);
    audio_set_volume(SoundGroup::SFX, s.sfx_volume);
}
