extends Node

## Loads sprite frames from individual PNGs for AnimatedSprite2D entities.
## Caches SpriteFrames resources keyed by "{type}_{tier}" for towers
## and "{type}" for enemies.

# Tower directory names (must match TowerType enum order)
const TOWER_DIRS := [
	"halogen_lamp", "disinfectant_sprayer", "centrifuge", "microscope_laser",
	"autoclave", "pipette_dropper", "magnetic_stirrer", "bunsen_burner",
	"cryogenic_cooler", "antibody_injector", "ph_modulator", "solar_cell_array",
	"uv_c_sterilizer", "phage_deployer", "sonic_disruptor", "cryo_jet",
	"photocatalytic_oxidizer", "enzyme_sprayer", "electroporation_array", "containment_drone",
]

# Tower tier prefixes (must match upgrade tier indices)
const TIER_PREFIXES := ["base", "tier2", "path_a", "path_b", "path_c"]

# Tower animation names and frame counts
const TOWER_ANIMS := {
	"idle": 4,
	"attack": 5,
	"placement": 4,
	"destruction": 5,
	"power_down": 3,
}

# Enemy directory names (must match EnemyType enum order)
const ENEMY_DIRS := [
	"rhinovirus", "e_coli", "dust_mite", "candida_yeast", "pollen_spore",
	"staphylococcus", "influenza", "salmonella", "strep_chain", "aspergillus",
	"rotavirus", "giardia", "mrsa", "norovirus", "tuberculosis", "plasmodium",
	"hookworm", "h_pylori", "hiv", "rabies_virus", "anthrax_spore",
	"c_difficile", "prion", "necrotizing_fasciitis", "ebola_virus",
	"bubonic_plague", "smallpox", "biofilm_colony", "superbug",
	"pandemic_omega",
	# New regular enemies
	"ringworm", "amoeba", "tapeworm", "toxoplasma",
	"botulinum", "cordyceps", "naegleria", "prion_sprinter",
	# Spawned types
	"mini_yeast", "tiny_spore", "pox_node", "cordyceps_sporeling",
	# Boss enemies
	"boss_mega_rhinovirus", "boss_ultra_salmonella", "boss_omega_tuberculosis",
	"boss_prion_prime", "boss_superbug_supreme", "boss_pandemic_omega",
	"boss_cordyceps_colossus", "boss_naegleria_devourer",
	"boss_biofilm_leviathan", "boss_patient_zero",
]

# Enemy animation names and frame counts
const ENEMY_ANIMS := {
	"move": 4,
	"death": 5,
	"special": 4,
}

# Animation speeds (FPS)
const TOWER_IDLE_FPS := 3.3
const TOWER_ATTACK_FPS := 10.0
const TOWER_PLACEMENT_FPS := 12.5
const TOWER_DESTRUCTION_FPS := 8.3
const TOWER_POWERDOWN_FPS := 6.7
const ENEMY_MOVE_FPS := 6.7
const ENEMY_DEATH_FPS := 10.0
const ENEMY_SPECIAL_FPS := 8.3

var _tower_cache: Dictionary = {}  # "type_tier" -> SpriteFrames
var _enemy_cache: Dictionary = {}  # "type" -> SpriteFrames


func get_tower_frames(tower_type: int, tier: int) -> SpriteFrames:
	var key := "%d_%d" % [tower_type, tier]
	if _tower_cache.has(key):
		return _tower_cache[key]
	var frames := _load_tower_frames(tower_type, tier)
	_tower_cache[key] = frames
	return frames


func get_enemy_frames(enemy_type: int) -> SpriteFrames:
	var key := str(enemy_type)
	if _enemy_cache.has(key):
		return _enemy_cache[key]
	var frames := _load_enemy_frames(enemy_type)
	_enemy_cache[key] = frames
	return frames


func _load_tower_frames(tower_type: int, tier: int) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")

	if tower_type < 0 or tower_type >= TOWER_DIRS.size():
		return frames
	var dir_name: String = TOWER_DIRS[tower_type]
	var tier_prefix: String = TIER_PREFIXES[mini(tier, TIER_PREFIXES.size() - 1)]
	var base_path := "res://assets/sprites/towers/%s/" % dir_name

	for anim_name in TOWER_ANIMS:
		var frame_count: int = TOWER_ANIMS[anim_name]
		var fps := _get_tower_fps(anim_name)
		var loaded := _add_animation_from_files(
			frames, anim_name, base_path, tier_prefix, anim_name, frame_count, fps)
		if not loaded and anim_name == "idle":
			_add_fallback_animation(frames, "idle")

	return frames


func _load_enemy_frames(enemy_type: int) -> SpriteFrames:
	var frames := SpriteFrames.new()
	frames.remove_animation("default")

	if enemy_type < 0 or enemy_type >= ENEMY_DIRS.size():
		return frames
	var dir_name: String = ENEMY_DIRS[enemy_type]
	var base_path := "res://assets/sprites/enemies/%s/" % dir_name

	for anim_name in ENEMY_ANIMS:
		var frame_count: int = ENEMY_ANIMS[anim_name]
		var fps := _get_enemy_fps(anim_name)
		var loaded := _add_animation_from_files(
			frames, anim_name, base_path, "", anim_name, frame_count, fps)
		if not loaded and anim_name == "move":
			_add_fallback_animation(frames, "move")

	return frames


func _add_animation_from_files(frames: SpriteFrames, anim_name: String,
		base_path: String, prefix: String, file_anim: String,
		frame_count: int, fps: float) -> bool:
	var loaded_any := false
	frames.add_animation(anim_name)
	frames.set_animation_speed(anim_name, fps)
	frames.set_animation_loop(anim_name, anim_name != "death" and anim_name != "destruction")

	for i in frame_count:
		var file_name: String
		if prefix.is_empty():
			file_name = "%s_%d.png" % [file_anim, i]
		else:
			file_name = "%s_%s_%d.png" % [prefix, file_anim, i]
		var full_path := base_path + file_name

		if ResourceLoader.exists(full_path):
			var tex: Texture2D = load(full_path)
			frames.add_frame(anim_name, tex)
			loaded_any = true

	return loaded_any


func _add_fallback_animation(frames: SpriteFrames, anim_name: String) -> void:
	if not frames.has_animation(anim_name):
		frames.add_animation(anim_name)
	# Add a visible magenta square as fallback for missing sprites
	var size := 16
	var img := Image.create(size, size, false, Image.FORMAT_RGBA8)
	img.fill(Color(1.0, 0.0, 1.0, 0.8))
	var tex := ImageTexture.create_from_image(img)
	frames.add_frame(anim_name, tex)
	frames.set_animation_speed(anim_name, 1.0)


func _get_tower_fps(anim_name: String) -> float:
	match anim_name:
		"idle": return TOWER_IDLE_FPS
		"attack": return TOWER_ATTACK_FPS
		"placement": return TOWER_PLACEMENT_FPS
		"destruction": return TOWER_DESTRUCTION_FPS
		"power_down": return TOWER_POWERDOWN_FPS
	return TOWER_IDLE_FPS


func _get_enemy_fps(anim_name: String) -> float:
	match anim_name:
		"move": return ENEMY_MOVE_FPS
		"death": return ENEMY_DEATH_FPS
		"special": return ENEMY_SPECIAL_FPS
	return ENEMY_MOVE_FPS
