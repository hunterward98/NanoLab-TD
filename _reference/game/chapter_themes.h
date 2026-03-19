#pragma once
#include <wander/core/types.h>
#include <wander/render/renderer.h>

using namespace wander;

static constexpr i32 NUM_CHAPTER_THEMES = 6;

struct ChapterTheme {
    const char* name;
    // Tile sprite names per cell type
    const char* floor_tile_0;
    const char* floor_tile_1;
    const char* path_tile;
    const char* blocked_tile;
    // Fallback colors (used when sprites not loaded)
    Color floor_color;
    Color floor_alt_color;
    Color path_color;
    Color blocked_color;
    Color grid_line_color;
    // Path dash overlay color
    Color path_dash_color;
};

// Get the chapter theme for a given chapter index (0-5)
const ChapterTheme& get_chapter_theme(i32 chapter);

// Get the chapter index for a given level number (1-60)
i32 get_level_chapter(i32 level_num);
