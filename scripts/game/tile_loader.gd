extends RefCounted

## Loads chapter tile textures for grid rendering.
## Falls back to null if tiles are missing (caller uses draw_rect colors).

## Cached tile textures per chapter: {chapter_id: {type_name: Texture2D}}
static var _cache: Dictionary = {}


static func get_chapter_tiles(chapter: int) -> Dictionary:
	if _cache.has(chapter):
		return _cache[chapter]

	var tiles: Dictionary = {}
	var base_path := "res://assets/sprites/tiles/ch%d_" % chapter

	for tile_name in ["floor", "floor_alt", "path", "blocked"]:
		var path: String = base_path + tile_name + ".png"
		if ResourceLoader.exists(path):
			var tex: Texture2D = load(path)
			if tex:
				tiles[tile_name] = tex

	_cache[chapter] = tiles
	return tiles


static func has_tiles(chapter: int) -> bool:
	var tiles := get_chapter_tiles(chapter)
	return tiles.has("floor") and tiles.has("path")


static func clear_cache() -> void:
	_cache.clear()
