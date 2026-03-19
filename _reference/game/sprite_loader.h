#pragma once
#include "sprite_data.h"

// Load all sprite atlases and animation metadata from JSON files
// asset_dir should point to the sprites directory containing .png and .json files
bool sprite_db_load(SpriteDB& db, const char* asset_dir);

// Free all loaded textures
void sprite_db_destroy(SpriteDB& db);
