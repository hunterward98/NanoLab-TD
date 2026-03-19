extends Resource

## Definition for a single achievement.

@export var id: String = ""
@export var title_key: String = ""  # tr() key
@export var desc_key: String = ""   # tr() key
@export var rp_reward: int = 0
@export var category: int = 0  # Enums.AchievementCategory
@export var target_value: int = 1  # for incremental achievements


static func create(p_id: String, p_title: String, p_desc: String,
		p_rp: int, p_cat: int, p_target: int = 1) -> Resource:
	var script: GDScript = load("res://scripts/data/achievement_def.gd")
	var d: Resource = script.new()
	d.id = p_id
	d.title_key = p_title
	d.desc_key = p_desc
	d.rp_reward = p_rp
	d.category = p_cat
	d.target_value = p_target
	return d
