class_name LevelDB

# E shorthand for EnemyType
const E := Enums.EnemyType

static func get_level(level_num: int) -> LevelDef:
	var lv := LevelDef.new()
	match level_num:
		1:
			lv.id = 1; lv.level_name = "First Contact"
			lv.starting_gold = 300; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = []
			lv.paths = [[[0,3],[6,3],[6,8],[18,8],[18,13],[25,13]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 5, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 6, "interval": 1.1}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 6, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 1.0}, {"type": E.DUST_MITE, "count": 8, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 0.9}, {"type": E.E_COLI, "count": 6, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 8, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 5, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 0.8}, {"type": E.DUST_MITE, "count": 11, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.7}, {"type": E.E_COLI, "count": 8, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 7, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 13, "interval": 0.6}, {"type": E.DUST_MITE, "count": 18, "interval": 0.5}, {"type": E.E_COLI, "count": 13, "interval": 0.6}]},
			]
		2:
			lv.id = 2; lv.level_name = "Petri Dish"
			lv.starting_gold = 300; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = []
			lv.paths = [[[0,8],[7,8],[7,3],[18,3],[18,8],[25,8]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 5, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 6, "interval": 1.1}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 1.0}, {"type": E.DUST_MITE, "count": 8, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 1.0}, {"type": E.E_COLI, "count": 6, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 8, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 5, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 0.9}, {"type": E.DUST_MITE, "count": 11, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.8}, {"type": E.E_COLI, "count": 8, "interval": 1.0}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 10, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 6, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 12, "interval": 0.7}, {"type": E.DUST_MITE, "count": 17, "interval": 0.6}, {"type": E.E_COLI, "count": 12, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 13, "interval": 0.7}, {"type": E.E_COLI, "count": 13, "interval": 0.7}, {"type": E.RHINOVIRUS, "count": 18, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 8, "interval": 0.9}]},
			]
		3:
			lv.id = 3; lv.level_name = "Dust Storm"
			lv.starting_gold = 300; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = []
			lv.paths = [[[0,14],[8,14],[8,8],[17,8],[17,2],[25,2]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 6, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 7, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.POLLEN_SPORE, "count": 5, "interval": 1.2}, {"type": E.RHINOVIRUS, "count": 8, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 1.0}, {"type": E.DUST_MITE, "count": 9, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.E_COLI, "count": 7, "interval": 1.1}, {"type": E.POLLEN_SPORE, "count": 7, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.POLLEN_SPORE, "count": 8, "interval": 1.0}, {"type": E.RHINOVIRUS, "count": 11, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 10, "interval": 0.3}, {"type": E.DUST_MITE, "count": 6, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 13, "interval": 0.8}, {"type": E.E_COLI, "count": 9, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 10, "interval": 0.9}, {"type": E.POLLEN_SPORE, "count": 10, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 7, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 14, "interval": 0.7}, {"type": E.DUST_MITE, "count": 20, "interval": 0.5}, {"type": E.E_COLI, "count": 14, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.POLLEN_SPORE, "count": 16, "interval": 0.6}, {"type": E.E_COLI, "count": 16, "interval": 0.6}, {"type": E.POLLEN_SPORE, "count": 16, "interval": 0.6}]},
			]
		4:
			lv.id = 4; lv.level_name = "Culture Medium"
			lv.starting_gold = 320; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = []
			lv.paths = [[[0,2],[12,2],[12,14],[25,14]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 6, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 7, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.POLLEN_SPORE, "count": 5, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 1.1}, {"type": E.DUST_MITE, "count": 9, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.E_COLI, "count": 7, "interval": 1.1}, {"type": E.POLLEN_SPORE, "count": 7, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.POLLEN_SPORE, "count": 8, "interval": 1.1}, {"type": E.RHINOVIRUS, "count": 11, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 10, "interval": 0.3}, {"type": E.DUST_MITE, "count": 6, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.9}, {"type": E.E_COLI, "count": 9, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.E_COLI, "count": 9, "interval": 1.0}, {"type": E.POLLEN_SPORE, "count": 9, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 7, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 0.8}, {"type": E.DUST_MITE, "count": 15, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 14, "interval": 0.7}, {"type": E.E_COLI, "count": 14, "interval": 0.7}, {"type": E.POLLEN_SPORE, "count": 14, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 8, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.POLLEN_SPORE, "count": 16, "interval": 0.6}, {"type": E.RHINOVIRUS, "count": 22, "interval": 0.5}, {"type": E.DUST_MITE, "count": 22, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 16, "interval": 0.6}, {"type": E.DUST_MITE, "count": 22, "interval": 0.5}, {"type": E.E_COLI, "count": 16, "interval": 0.6}]},
			]
		5:
			lv.id = 5; lv.level_name = "Allergen Alert"
			lv.starting_gold = 320; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = []
			lv.paths = [[[0,8],[5,8],[5,2],[13,2],[13,14],[20,14],[20,8],[25,8]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 7, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.POLLEN_SPORE, "count": 5, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 1.1}, {"type": E.DUST_MITE, "count": 9, "interval": 1.1}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 10, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.E_COLI, "count": 7, "interval": 1.2}, {"type": E.POLLEN_SPORE, "count": 7, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.POLLEN_SPORE, "count": 8, "interval": 1.1}, {"type": E.RHINOVIRUS, "count": 11, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 0.3}, {"type": E.DUST_MITE, "count": 6, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 13, "interval": 0.9}, {"type": E.E_COLI, "count": 9, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.E_COLI, "count": 9, "interval": 1.0}, {"type": E.POLLEN_SPORE, "count": 9, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 7, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 0.8}, {"type": E.DUST_MITE, "count": 15, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 0.8}, {"type": E.E_COLI, "count": 11, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 8, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 16, "interval": 0.7}, {"type": E.RHINOVIRUS, "count": 21, "interval": 0.6}, {"type": E.DUST_MITE, "count": 21, "interval": 0.6}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 16, "interval": 0.7}, {"type": E.DUST_MITE, "count": 22, "interval": 0.6}, {"type": E.E_COLI, "count": 16, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 0.3}, {"type": E.E_COLI, "count": 9, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 17, "interval": 0.6}, {"type": E.POLLEN_SPORE, "count": 17, "interval": 0.6}, {"type": E.RHINOVIRUS, "count": 23, "interval": 0.5}]},
			]
		6:
			lv.id = 6; lv.level_name = "Bacterial Basics"
			lv.starting_gold = 340; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = []
			lv.paths = [[[0,12],[6,12],[6,5],[19,5],[19,12],[25,12]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 8, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.POLLEN_SPORE, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 6, "interval": 1.3}, {"type": E.RHINOVIRUS, "count": 10, "interval": 1.1}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 10, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 1.0}, {"type": E.E_COLI, "count": 7, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.E_COLI, "count": 8, "interval": 1.2}, {"type": E.POLLEN_SPORE, "count": 8, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 9, "interval": 1.1}, {"type": E.RHINOVIRUS, "count": 13, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.9}, {"type": E.DUST_MITE, "count": 13, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.3}, {"type": E.E_COLI, "count": 7, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.E_COLI, "count": 10, "interval": 1.0}, {"type": E.POLLEN_SPORE, "count": 10, "interval": 1.0}, {"type": E.STAPHYLOCOCCUS, "count": 10, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.POLLEN_SPORE, "count": 11, "interval": 0.9}, {"type": E.STAPHYLOCOCCUS, "count": 11, "interval": 0.9}, {"type": E.RHINOVIRUS, "count": 15, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 8, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.8}, {"type": E.DUST_MITE, "count": 16, "interval": 0.8}, {"type": E.E_COLI, "count": 12, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 16, "interval": 0.7}, {"type": E.E_COLI, "count": 16, "interval": 0.7}, {"type": E.POLLEN_SPORE, "count": 16, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 9, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 17, "interval": 0.7}, {"type": E.STAPHYLOCOCCUS, "count": 17, "interval": 0.7}, {"type": E.RHINOVIRUS, "count": 23, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.POLLEN_SPORE, "count": 18, "interval": 0.6}, {"type": E.RHINOVIRUS, "count": 25, "interval": 0.5}, {"type": E.DUST_MITE, "count": 25, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.3}, {"type": E.DUST_MITE, "count": 10, "interval": 0.9}]},
			]
		7:
			lv.id = 7; lv.level_name = "Spore Cloud"
			lv.starting_gold = 340; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = []
			lv.paths = [[[0,1],[10,1],[10,8],[3,8],[3,15],[25,15]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 8, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 10, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.POLLEN_SPORE, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 1.0}, {"type": E.E_COLI, "count": 7, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.E_COLI, "count": 8, "interval": 1.2}, {"type": E.POLLEN_SPORE, "count": 8, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 12, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 9, "interval": 1.1}, {"type": E.RHINOVIRUS, "count": 13, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.9}, {"type": E.DUST_MITE, "count": 13, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 13, "interval": 0.3}, {"type": E.E_COLI, "count": 7, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.E_COLI, "count": 10, "interval": 1.0}, {"type": E.POLLEN_SPORE, "count": 10, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.POLLEN_SPORE, "count": 11, "interval": 1.0}, {"type": E.STAPHYLOCOCCUS, "count": 11, "interval": 1.0}, {"type": E.RHINOVIRUS, "count": 15, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 14, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 8, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.8}, {"type": E.DUST_MITE, "count": 16, "interval": 0.8}, {"type": E.E_COLI, "count": 12, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 17, "interval": 0.8}, {"type": E.E_COLI, "count": 12, "interval": 0.9}, {"type": E.POLLEN_SPORE, "count": 12, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 9, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 17, "interval": 0.7}, {"type": E.STAPHYLOCOCCUS, "count": 17, "interval": 0.7}, {"type": E.RHINOVIRUS, "count": 23, "interval": 0.6}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 17, "interval": 0.7}, {"type": E.RHINOVIRUS, "count": 25, "interval": 0.6}, {"type": E.DUST_MITE, "count": 25, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.3}, {"type": E.DUST_MITE, "count": 10, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 18, "interval": 0.6}, {"type": E.E_COLI, "count": 18, "interval": 0.6}, {"type": E.POLLEN_SPORE, "count": 18, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.POLLEN_SPORE, "count": 20, "interval": 0.6}, {"type": E.POLLEN_SPORE, "count": 20, "interval": 0.6}, {"type": E.STAPHYLOCOCCUS, "count": 20, "interval": 0.6}]},
			]
		8:
			lv.id = 8; lv.level_name = "Mixed Culture"
			lv.starting_gold = 360; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = [[24,1]]
			lv.paths = [[[0,8],[4,8],[4,2],[12,2],[12,14],[20,14],[20,8],[25,8]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 8, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.POLLEN_SPORE, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 1.1}, {"type": E.E_COLI, "count": 7, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 8, "interval": 1.2}, {"type": E.POLLEN_SPORE, "count": 8, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 12, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 9, "interval": 1.1}, {"type": E.RHINOVIRUS, "count": 13, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 1.0}, {"type": E.DUST_MITE, "count": 13, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 13, "interval": 0.3}, {"type": E.E_COLI, "count": 7, "interval": 0.9}]},
				{"delay": 4.5, "groups": [{"type": E.E_COLI, "count": 10, "interval": 1.1}, {"type": E.POLLEN_SPORE, "count": 10, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.POLLEN_SPORE, "count": 10, "interval": 1.0}, {"type": E.STAPHYLOCOCCUS, "count": 10, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 14, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 8, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.8}, {"type": E.DUST_MITE, "count": 16, "interval": 0.8}, {"type": E.E_COLI, "count": 11, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 17, "interval": 0.8}, {"type": E.E_COLI, "count": 12, "interval": 1.0}, {"type": E.POLLEN_SPORE, "count": 12, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 9, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 13, "interval": 0.9}, {"type": E.STAPHYLOCOCCUS, "count": 13, "interval": 0.9}, {"type": E.RHINOVIRUS, "count": 18, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 13, "interval": 0.9}, {"type": E.RHINOVIRUS, "count": 18, "interval": 0.7}, {"type": E.DUST_MITE, "count": 18, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.3}, {"type": E.DUST_MITE, "count": 10, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 18, "interval": 0.7}, {"type": E.E_COLI, "count": 18, "interval": 0.7}, {"type": E.POLLEN_SPORE, "count": 18, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 18, "interval": 0.7}, {"type": E.POLLEN_SPORE, "count": 18, "interval": 0.7}, {"type": E.STAPHYLOCOCCUS, "count": 18, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.DUST_MITE, "count": 17, "interval": 0.3}, {"type": E.STAPHYLOCOCCUS, "count": 10, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 20, "interval": 0.6}, {"type": E.RHINOVIRUS, "count": 27, "interval": 0.5}, {"type": E.DUST_MITE, "count": 27, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.POLLEN_SPORE, "count": 21, "interval": 0.6}, {"type": E.DUST_MITE, "count": 29, "interval": 0.5}, {"type": E.E_COLI, "count": 21, "interval": 0.6}]},
			]
		9:
			lv.id = 9; lv.level_name = "Contamination"
			lv.starting_gold = 380; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = [[1,14],[2,2]]
			lv.paths = [[[0,4],[8,4],[8,12],[17,12],[17,4],[25,4]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.POLLEN_SPORE, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 1.1}, {"type": E.DUST_MITE, "count": 11, "interval": 1.1}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 1.0}, {"type": E.E_COLI, "count": 8, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.POLLEN_SPORE, "count": 9, "interval": 1.2}, {"type": E.STAPHYLOCOCCUS, "count": 9, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 9, "interval": 1.1}, {"type": E.CANDIDA_YEAST, "count": 6, "interval": 1.5}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 8, "interval": 0.9}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 0.9}, {"type": E.DUST_MITE, "count": 15, "interval": 0.9}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 0.9}, {"type": E.E_COLI, "count": 10, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 8, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.POLLEN_SPORE, "count": 11, "interval": 1.0}, {"type": E.STAPHYLOCOCCUS, "count": 11, "interval": 1.0}, {"type": E.CANDIDA_YEAST, "count": 7, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 12, "interval": 1.0}, {"type": E.CANDIDA_YEAST, "count": 7, "interval": 1.3}, {"type": E.RHINOVIRUS, "count": 17, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 16, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 9, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 18, "interval": 0.8}, {"type": E.DUST_MITE, "count": 18, "interval": 0.8}, {"type": E.E_COLI, "count": 13, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 19, "interval": 0.8}, {"type": E.E_COLI, "count": 13, "interval": 0.9}, {"type": E.POLLEN_SPORE, "count": 13, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 17, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 10, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 14, "interval": 0.9}, {"type": E.STAPHYLOCOCCUS, "count": 14, "interval": 0.9}, {"type": E.CANDIDA_YEAST, "count": 8, "interval": 1.2}]},
				{"delay": 3.5, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 18, "interval": 0.7}, {"type": E.CANDIDA_YEAST, "count": 12, "interval": 1.0}, {"type": E.RHINOVIRUS, "count": 26, "interval": 0.6}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 18, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 11, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 20, "interval": 0.7}, {"type": E.DUST_MITE, "count": 27, "interval": 0.6}, {"type": E.E_COLI, "count": 20, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.POLLEN_SPORE, "count": 21, "interval": 0.7}, {"type": E.E_COLI, "count": 21, "interval": 0.7}, {"type": E.POLLEN_SPORE, "count": 21, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 18, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 11, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.CANDIDA_YEAST, "count": 13, "interval": 0.9}, {"type": E.STAPHYLOCOCCUS, "count": 21, "interval": 0.6}, {"type": E.CANDIDA_YEAST, "count": 13, "interval": 0.9}]},
			]
		10:
			lv.id = 10; lv.level_name = "Orientation Exam"
			lv.starting_gold = 400; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 0
			lv.blocked_cells = [[2,1],[24,1],[23,15]]
			lv.paths = [[[0,8],[6,8],[6,2],[13,2],[13,14],[20,14],[20,6],[25,6]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 12, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.POLLEN_SPORE, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 13, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 12, "interval": 1.1}, {"type": E.DUST_MITE, "count": 12, "interval": 1.1}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 1.1}, {"type": E.E_COLI, "count": 8, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 14, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.POLLEN_SPORE, "count": 9, "interval": 1.2}, {"type": E.STAPHYLOCOCCUS, "count": 9, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 9, "interval": 1.2}, {"type": E.CANDIDA_YEAST, "count": 6, "interval": 1.5}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 1.0}, {"type": E.DUST_MITE, "count": 15, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 16, "interval": 0.9}, {"type": E.E_COLI, "count": 11, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 8, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.POLLEN_SPORE, "count": 11, "interval": 1.0}, {"type": E.STAPHYLOCOCCUS, "count": 11, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 12, "interval": 1.0}, {"type": E.CANDIDA_YEAST, "count": 7, "interval": 1.4}, {"type": E.RHINOVIRUS, "count": 17, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 16, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 9, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 18, "interval": 0.8}, {"type": E.DUST_MITE, "count": 18, "interval": 0.8}, {"type": E.E_COLI, "count": 13, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 19, "interval": 0.8}, {"type": E.E_COLI, "count": 13, "interval": 0.9}, {"type": E.POLLEN_SPORE, "count": 13, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 17, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 10, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 14, "interval": 0.9}, {"type": E.STAPHYLOCOCCUS, "count": 14, "interval": 0.9}, {"type": E.CANDIDA_YEAST, "count": 8, "interval": 1.2}]},
				{"delay": 3.5, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 14, "interval": 0.9}, {"type": E.CANDIDA_YEAST, "count": 9, "interval": 1.2}, {"type": E.RHINOVIRUS, "count": 20, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 18, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 11, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 20, "interval": 0.7}, {"type": E.DUST_MITE, "count": 27, "interval": 0.6}, {"type": E.E_COLI, "count": 20, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.POLLEN_SPORE, "count": 21, "interval": 0.7}, {"type": E.E_COLI, "count": 21, "interval": 0.7}, {"type": E.POLLEN_SPORE, "count": 21, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 19, "interval": 0.3}, {"type": E.POLLEN_SPORE, "count": 11, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.CANDIDA_YEAST, "count": 13, "interval": 1.0}, {"type": E.STAPHYLOCOCCUS, "count": 21, "interval": 0.6}, {"type": E.CANDIDA_YEAST, "count": 13, "interval": 1.0}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 22, "interval": 0.6}, {"type": E.CANDIDA_YEAST, "count": 13, "interval": 0.9}, {"type": E.RHINOVIRUS, "count": 31, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.DUST_MITE, "count": 20, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 12, "interval": 0.9}]},
			]
		11:
			lv.id = 11; lv.level_name = "Viral Load"
			lv.starting_gold = 350; lv.starting_lives = 20
			lv.battery_capacity = 500.0; lv.chapter = 1
			lv.blocked_cells = [[3,1],[4,4],[9,9]]
			lv.paths = [[[0,2],[5,2],[5,8],[10,8],[10,2],[16,2],[16,14],[25,14]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 6, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 7, "interval": 1.1}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 1.0}, {"type": E.DUST_MITE, "count": 9, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 10, "interval": 0.9}, {"type": E.STREP_CHAIN, "count": 10, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 6, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.8}, {"type": E.DUST_MITE, "count": 13, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 0.7}, {"type": E.STREP_CHAIN, "count": 14, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.STREP_CHAIN, "count": 11, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 8, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 21, "interval": 0.5}, {"type": E.DUST_MITE, "count": 21, "interval": 0.5}, {"type": E.STREP_CHAIN, "count": 21, "interval": 0.5}]},
			]
		12:
			lv.id = 12; lv.level_name = "Salmonella Surge"
			lv.starting_gold = 360; lv.starting_lives = 20
			lv.battery_capacity = 520.0; lv.chapter = 1
			lv.blocked_cells = [[21,1],[19,4],[22,12],[19,7]]
			lv.paths = [[[0,14],[7,14],[7,8],[14,8],[14,2],[21,2],[21,14],[25,14]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 6, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 7, "interval": 1.1}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 6, "interval": 1.2}, {"type": E.RHINOVIRUS, "count": 9, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 10, "interval": 1.0}, {"type": E.DUST_MITE, "count": 10, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 0.3}, {"type": E.STREP_CHAIN, "count": 6, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.STREP_CHAIN, "count": 12, "interval": 0.9}, {"type": E.E_COLI, "count": 8, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.E_COLI, "count": 9, "interval": 1.0}, {"type": E.RHINOVIRUS, "count": 13, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.STREP_CHAIN, "count": 11, "interval": 0.3}, {"type": E.DUST_MITE, "count": 7, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 14, "interval": 0.7}, {"type": E.STREP_CHAIN, "count": 20, "interval": 0.6}, {"type": E.E_COLI, "count": 14, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 16, "interval": 0.7}, {"type": E.E_COLI, "count": 16, "interval": 0.7}, {"type": E.RHINOVIRUS, "count": 21, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 9, "interval": 0.9}]},
			]
		13:
			lv.id = 13; lv.level_name = "Chain Reaction"
			lv.starting_gold = 370; lv.starting_lives = 20
			lv.battery_capacity = 520.0; lv.chapter = 1
			lv.blocked_cells = [[9,8],[20,5],[2,13],[7,12],[15,6]]
			lv.paths = [[[0,8],[4,8],[4,3],[10,3],[10,13],[16,13],[16,3],[22,3],[22,8],[25,8]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 7, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 6, "interval": 1.2}, {"type": E.INFLUENZA, "count": 6, "interval": 1.2}]},
				{"delay": 4.5, "groups": [{"type": E.INFLUENZA, "count": 7, "interval": 1.2}, {"type": E.RHINOVIRUS, "count": 10, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 10, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.9}, {"type": E.STREP_CHAIN, "count": 12, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.STREP_CHAIN, "count": 13, "interval": 0.9}, {"type": E.E_COLI, "count": 9, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.STREP_CHAIN, "count": 11, "interval": 0.3}, {"type": E.INFLUENZA, "count": 7, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.INFLUENZA, "count": 10, "interval": 0.9}, {"type": E.RHINOVIRUS, "count": 15, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.7}, {"type": E.DUST_MITE, "count": 16, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}, {"type": E.STREP_CHAIN, "count": 8, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 16, "interval": 0.7}, {"type": E.E_COLI, "count": 16, "interval": 0.7}, {"type": E.INFLUENZA, "count": 16, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.INFLUENZA, "count": 17, "interval": 0.6}, {"type": E.INFLUENZA, "count": 17, "interval": 0.6}, {"type": E.RHINOVIRUS, "count": 23, "interval": 0.5}]},
			]
		14:
			lv.id = 14; lv.level_name = "Fungal Bloom"
			lv.starting_gold = 380; lv.starting_lives = 19
			lv.battery_capacity = 540.0; lv.chapter = 1
			lv.blocked_cells = [[10,3],[8,13],[12,2],[4,7],[5,6],[13,10]]
			lv.paths = [[[0,4],[8,4],[8,12],[16,12],[16,4],[25,4]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 8, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.INFLUENZA, "count": 7, "interval": 1.2}, {"type": E.RHINOVIRUS, "count": 10, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 10, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 1.0}, {"type": E.STREP_CHAIN, "count": 12, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 12, "interval": 0.9}, {"type": E.E_COLI, "count": 8, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.STREP_CHAIN, "count": 11, "interval": 0.3}, {"type": E.INFLUENZA, "count": 7, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.INFLUENZA, "count": 10, "interval": 1.0}, {"type": E.RHINOVIRUS, "count": 14, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 0.8}, {"type": E.DUST_MITE, "count": 15, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}, {"type": E.STREP_CHAIN, "count": 8, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.STREP_CHAIN, "count": 16, "interval": 0.8}, {"type": E.E_COLI, "count": 11, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.INFLUENZA, "count": 16, "interval": 0.7}, {"type": E.INFLUENZA, "count": 16, "interval": 0.7}, {"type": E.RHINOVIRUS, "count": 22, "interval": 0.6}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 9, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.INFLUENZA, "count": 17, "interval": 0.6}, {"type": E.DUST_MITE, "count": 25, "interval": 0.5}, {"type": E.STREP_CHAIN, "count": 25, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 18, "interval": 0.6}, {"type": E.STREP_CHAIN, "count": 25, "interval": 0.5}, {"type": E.E_COLI, "count": 18, "interval": 0.6}]},
			]
		15:
			lv.id = 15; lv.level_name = "Spinning Wheels"
			lv.starting_gold = 400; lv.starting_lives = 19
			lv.battery_capacity = 540.0; lv.chapter = 1
			lv.blocked_cells = [[10,13],[3,12],[16,9],[5,15],[14,2],[19,5],[22,10]]
			lv.paths = [[[0,8],[3,8],[3,2],[9,2],[9,14],[15,14],[15,2],[21,2],[21,8],[25,8]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 7, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 8, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.INFLUENZA, "count": 7, "interval": 1.2}, {"type": E.SALMONELLA, "count": 7, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 12, "interval": 1.0}, {"type": E.DUST_MITE, "count": 12, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 1.0}, {"type": E.STREP_CHAIN, "count": 12, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 12, "interval": 0.3}, {"type": E.E_COLI, "count": 7, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.E_COLI, "count": 10, "interval": 1.0}, {"type": E.INFLUENZA, "count": 10, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.INFLUENZA, "count": 10, "interval": 1.0}, {"type": E.SALMONELLA, "count": 10, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 8, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.8}, {"type": E.DUST_MITE, "count": 16, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 17, "interval": 0.8}, {"type": E.STREP_CHAIN, "count": 17, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 0.3}, {"type": E.E_COLI, "count": 9, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 17, "interval": 0.7}, {"type": E.INFLUENZA, "count": 17, "interval": 0.7}, {"type": E.SALMONELLA, "count": 17, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.INFLUENZA, "count": 18, "interval": 0.7}, {"type": E.SALMONELLA, "count": 18, "interval": 0.7}, {"type": E.RHINOVIRUS, "count": 25, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.STREP_CHAIN, "count": 15, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 10, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 20, "interval": 0.6}, {"type": E.DUST_MITE, "count": 27, "interval": 0.5}, {"type": E.STREP_CHAIN, "count": 27, "interval": 0.5}]},
			]
		16:
			lv.id = 16; lv.level_name = "Armored Advance"
			lv.starting_gold = 420; lv.starting_lives = 19
			lv.battery_capacity = 560.0; lv.chapter = 1
			lv.blocked_cells = [[13,10],[8,12],[4,1],[23,4],[11,2],[9,14],[5,7],[10,8]]
			lv.paths = [[[0,14],[6,14],[6,8],[12,8],[12,2],[20,2],[20,14],[25,14]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 8, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RHINOVIRUS, "count": 10, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.INFLUENZA, "count": 7, "interval": 1.3}, {"type": E.SALMONELLA, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 11, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.ROTAVIRUS, "count": 8, "interval": 1.2}, {"type": E.RHINOVIRUS, "count": 12, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 1.0}, {"type": E.DUST_MITE, "count": 13, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 12, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 14, "interval": 0.9}, {"type": E.E_COLI, "count": 10, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.E_COLI, "count": 10, "interval": 1.0}, {"type": E.INFLUENZA, "count": 10, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 14, "interval": 0.3}, {"type": E.SALMONELLA, "count": 8, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.SALMONELLA, "count": 11, "interval": 1.0}, {"type": E.ROTAVIRUS, "count": 11, "interval": 1.0}, {"type": E.RHINOVIRUS, "count": 16, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.ROTAVIRUS, "count": 12, "interval": 0.9}, {"type": E.RHINOVIRUS, "count": 17, "interval": 0.8}, {"type": E.DUST_MITE, "count": 17, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 0.3}, {"type": E.DUST_MITE, "count": 9, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 18, "interval": 0.8}, {"type": E.STREP_CHAIN, "count": 18, "interval": 0.8}, {"type": E.E_COLI, "count": 13, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 17, "interval": 0.7}, {"type": E.E_COLI, "count": 17, "interval": 0.7}, {"type": E.INFLUENZA, "count": 17, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.STREP_CHAIN, "count": 16, "interval": 0.3}, {"type": E.INFLUENZA, "count": 10, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.SALMONELLA, "count": 18, "interval": 0.7}, {"type": E.SALMONELLA, "count": 18, "interval": 0.7}, {"type": E.ROTAVIRUS, "count": 18, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.ROTAVIRUS, "count": 20, "interval": 0.6}, {"type": E.ROTAVIRUS, "count": 20, "interval": 0.6}, {"type": E.RHINOVIRUS, "count": 27, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 17, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 11, "interval": 0.9}]},
			]
		17:
			lv.id = 17; lv.level_name = "Toxic Trails"
			lv.starting_gold = 440; lv.starting_lives = 18
			lv.battery_capacity = 560.0; lv.chapter = 1
			lv.blocked_cells = [[22,14],[13,3],[13,6],[8,11],[10,12],[23,11],[4,10],[22,3]]
			lv.paths = [[[0,2],[7,2],[7,10],[14,10],[14,2],[21,2],[21,14],[25,14]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 8, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 6, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.INFLUENZA, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.ROTAVIRUS, "count": 8, "interval": 1.2}, {"type": E.ASPERGILLUS, "count": 5, "interval": 1.6}]},
				{"delay": 4.5, "groups": [{"type": E.ASPERGILLUS, "count": 5, "interval": 1.5}, {"type": E.RHINOVIRUS, "count": 13, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 13, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 1.0}, {"type": E.STREP_CHAIN, "count": 14, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 15, "interval": 0.9}, {"type": E.E_COLI, "count": 10, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 14, "interval": 0.3}, {"type": E.INFLUENZA, "count": 8, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.INFLUENZA, "count": 11, "interval": 1.0}, {"type": E.SALMONELLA, "count": 11, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.SALMONELLA, "count": 12, "interval": 1.0}, {"type": E.ROTAVIRUS, "count": 12, "interval": 1.0}, {"type": E.ASPERGILLUS, "count": 7, "interval": 1.3}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 0.3}, {"type": E.ASPERGILLUS, "count": 9, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.ASPERGILLUS, "count": 8, "interval": 1.3}, {"type": E.RHINOVIRUS, "count": 18, "interval": 0.8}, {"type": E.DUST_MITE, "count": 18, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 19, "interval": 0.8}, {"type": E.DUST_MITE, "count": 19, "interval": 0.8}, {"type": E.STREP_CHAIN, "count": 19, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.STREP_CHAIN, "count": 16, "interval": 0.3}, {"type": E.STREP_CHAIN, "count": 10, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.ROTAVIRUS, "count": 18, "interval": 0.7}, {"type": E.E_COLI, "count": 18, "interval": 0.7}, {"type": E.INFLUENZA, "count": 18, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.ASPERGILLUS, "count": 12, "interval": 1.0}, {"type": E.INFLUENZA, "count": 20, "interval": 0.7}, {"type": E.SALMONELLA, "count": 20, "interval": 0.7}]},
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 17, "interval": 0.3}, {"type": E.SALMONELLA, "count": 11, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.INFLUENZA, "count": 21, "interval": 0.6}, {"type": E.ROTAVIRUS, "count": 21, "interval": 0.6}, {"type": E.ASPERGILLUS, "count": 12, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.SALMONELLA, "count": 21, "interval": 0.6}, {"type": E.ASPERGILLUS, "count": 13, "interval": 0.9}, {"type": E.RHINOVIRUS, "count": 30, "interval": 0.5}]},
			]
		18:
			lv.id = 18; lv.level_name = "Contagion"
			lv.starting_gold = 460; lv.starting_lives = 18
			lv.battery_capacity = 580.0; lv.chapter = 1
			lv.blocked_cells = [[19,12],[9,3],[16,7],[10,15],[22,12],[19,4],[23,6],[3,4]]
			lv.paths = [[[0,8],[4,8],[4,2],[10,2],[10,14],[18,14],[18,4],[25,4]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 9, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 11, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.INFLUENZA, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 12, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.ROTAVIRUS, "count": 8, "interval": 1.2}, {"type": E.ASPERGILLUS, "count": 5, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.ASPERGILLUS, "count": 5, "interval": 1.6}, {"type": E.RHINOVIRUS, "count": 13, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 13, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 1.0}, {"type": E.STREP_CHAIN, "count": 14, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 15, "interval": 1.0}, {"type": E.E_COLI, "count": 10, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 14, "interval": 0.3}, {"type": E.INFLUENZA, "count": 8, "interval": 0.9}]},
				{"delay": 4.5, "groups": [{"type": E.INFLUENZA, "count": 11, "interval": 1.1}, {"type": E.SALMONELLA, "count": 11, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.SALMONELLA, "count": 11, "interval": 1.0}, {"type": E.ROTAVIRUS, "count": 11, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 0.3}, {"type": E.ASPERGILLUS, "count": 9, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.ASPERGILLUS, "count": 8, "interval": 1.3}, {"type": E.RHINOVIRUS, "count": 18, "interval": 0.8}, {"type": E.DUST_MITE, "count": 18, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 18, "interval": 0.8}, {"type": E.DUST_MITE, "count": 18, "interval": 0.8}, {"type": E.STREP_CHAIN, "count": 18, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.STREP_CHAIN, "count": 16, "interval": 0.3}, {"type": E.STREP_CHAIN, "count": 10, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.STREP_CHAIN, "count": 20, "interval": 0.8}, {"type": E.E_COLI, "count": 14, "interval": 0.9}, {"type": E.INFLUENZA, "count": 14, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 14, "interval": 0.9}, {"type": E.INFLUENZA, "count": 14, "interval": 0.9}, {"type": E.SALMONELLA, "count": 14, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 17, "interval": 0.3}, {"type": E.SALMONELLA, "count": 11, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.INFLUENZA, "count": 20, "interval": 0.7}, {"type": E.ROTAVIRUS, "count": 20, "interval": 0.7}, {"type": E.ASPERGILLUS, "count": 12, "interval": 1.0}]},
				{"delay": 3.5, "groups": [{"type": E.SALMONELLA, "count": 21, "interval": 0.7}, {"type": E.ASPERGILLUS, "count": 12, "interval": 1.0}, {"type": E.RHINOVIRUS, "count": 29, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.DUST_MITE, "count": 19, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 11, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.ASPERGILLUS, "count": 13, "interval": 0.9}, {"type": E.DUST_MITE, "count": 30, "interval": 0.5}, {"type": E.STREP_CHAIN, "count": 30, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 22, "interval": 0.6}, {"type": E.STREP_CHAIN, "count": 31, "interval": 0.5}, {"type": E.E_COLI, "count": 22, "interval": 0.6}]},
			]
		19:
			lv.id = 19; lv.level_name = "Outbreak Ward"
			lv.starting_gold = 480; lv.starting_lives = 18
			lv.battery_capacity = 580.0; lv.chapter = 1
			lv.blocked_cells = [[3,13],[12,7],[10,2],[8,15],[20,15],[12,4],[22,8],[14,15]]
			lv.paths = [[[0,4],[5,4],[5,12],[11,12],[11,4],[17,4],[17,12],[22,12],[22,4],[25,4]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 10, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 12, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.INFLUENZA, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 13, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.ROTAVIRUS, "count": 8, "interval": 1.2}, {"type": E.ASPERGILLUS, "count": 5, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.ASPERGILLUS, "count": 5, "interval": 1.6}, {"type": E.GIARDIA, "count": 5, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.STREP_CHAIN, "count": 14, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 14, "interval": 1.0}, {"type": E.DUST_MITE, "count": 14, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 15, "interval": 1.0}, {"type": E.STREP_CHAIN, "count": 15, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 0.3}, {"type": E.E_COLI, "count": 8, "interval": 0.9}]},
				{"delay": 4.5, "groups": [{"type": E.E_COLI, "count": 11, "interval": 1.1}, {"type": E.INFLUENZA, "count": 11, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.INFLUENZA, "count": 11, "interval": 1.1}, {"type": E.SALMONELLA, "count": 11, "interval": 1.1}]},
				{"delay": 4.0, "groups": [{"type": E.DUST_MITE, "count": 16, "interval": 0.3}, {"type": E.ROTAVIRUS, "count": 9, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.ROTAVIRUS, "count": 12, "interval": 1.0}, {"type": E.ASPERGILLUS, "count": 8, "interval": 1.4}, {"type": E.GIARDIA, "count": 8, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.ASPERGILLUS, "count": 8, "interval": 1.3}, {"type": E.GIARDIA, "count": 8, "interval": 1.3}, {"type": E.RHINOVIRUS, "count": 18, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.STREP_CHAIN, "count": 17, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 10, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 20, "interval": 0.8}, {"type": E.DUST_MITE, "count": 20, "interval": 0.8}, {"type": E.STREP_CHAIN, "count": 20, "interval": 0.8}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 20, "interval": 0.8}, {"type": E.STREP_CHAIN, "count": 20, "interval": 0.8}, {"type": E.E_COLI, "count": 14, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.RHINOVIRUS, "count": 18, "interval": 0.3}, {"type": E.E_COLI, "count": 11, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 15, "interval": 0.9}, {"type": E.INFLUENZA, "count": 15, "interval": 0.9}, {"type": E.SALMONELLA, "count": 15, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.ASPERGILLUS, "count": 12, "interval": 1.0}, {"type": E.SALMONELLA, "count": 21, "interval": 0.7}, {"type": E.ROTAVIRUS, "count": 21, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 19, "interval": 0.3}, {"type": E.ROTAVIRUS, "count": 11, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.E_COLI, "count": 22, "interval": 0.7}, {"type": E.ASPERGILLUS, "count": 13, "interval": 1.0}, {"type": E.GIARDIA, "count": 13, "interval": 1.0}]},
				{"delay": 3.0, "groups": [{"type": E.INFLUENZA, "count": 22, "interval": 0.7}, {"type": E.GIARDIA, "count": 13, "interval": 1.0}, {"type": E.RHINOVIRUS, "count": 31, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.STREP_CHAIN, "count": 20, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 12, "interval": 0.9}]},
				{"delay": 3.0, "groups": [{"type": E.ROTAVIRUS, "count": 23, "interval": 0.6}, {"type": E.DUST_MITE, "count": 32, "interval": 0.5}, {"type": E.STREP_CHAIN, "count": 32, "interval": 0.5}]},
			]
		20:
			lv.id = 20; lv.level_name = "Escalation Finale"
			lv.starting_gold = 500; lv.starting_lives = 18
			lv.battery_capacity = 600.0; lv.chapter = 1
			lv.blocked_cells = [[22,8],[6,5],[6,4],[19,9],[10,12],[20,7],[13,4]]
			lv.paths = [[[0,8],[3,8],[3,2],[8,2],[8,14],[14,14],[14,2],[20,2],[20,14],[25,14]]]
			lv.waves = [
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 9, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.DUST_MITE, "count": 10, "interval": 1.2}]},
				{"delay": 5.5, "groups": [{"type": E.RHINOVIRUS, "count": 13, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.E_COLI, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.INFLUENZA, "count": 7, "interval": 1.3}]},
				{"delay": 5.0, "groups": [{"type": E.DUST_MITE, "count": 14, "interval": 0.3}]},
				{"delay": 5.0, "groups": [{"type": E.ROTAVIRUS, "count": 8, "interval": 1.3}, {"type": E.ASPERGILLUS, "count": 5, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.ASPERGILLUS, "count": 6, "interval": 1.6}, {"type": E.GIARDIA, "count": 6, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.STREP_CHAIN, "count": 15, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.CANDIDA_YEAST, "count": 6, "interval": 1.6}, {"type": E.RHINOVIRUS, "count": 15, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 15, "interval": 1.0}, {"type": E.DUST_MITE, "count": 15, "interval": 1.0}]},
				{"delay": 4.5, "groups": [{"type": E.RHINOVIRUS, "count": 16, "interval": 0.3}]},
				{"delay": 4.5, "groups": [{"type": E.STREP_CHAIN, "count": 16, "interval": 1.0}, {"type": E.E_COLI, "count": 11, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.E_COLI, "count": 11, "interval": 1.1}, {"type": E.INFLUENZA, "count": 11, "interval": 1.1}]},
				{"delay": 4.5, "groups": [{"type": E.DUST_MITE, "count": 17, "interval": 0.3}, {"type": E.SALMONELLA, "count": 9, "interval": 0.9}]},
				{"delay": 4.0, "groups": [{"type": E.SALMONELLA, "count": 12, "interval": 1.0}, {"type": E.ROTAVIRUS, "count": 12, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.ROTAVIRUS, "count": 13, "interval": 1.0}, {"type": E.ASPERGILLUS, "count": 8, "interval": 1.4}, {"type": E.GIARDIA, "count": 8, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.STREP_CHAIN, "count": 18, "interval": 0.3}, {"type": E.GIARDIA, "count": 10, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.GIARDIA, "count": 8, "interval": 1.3}, {"type": E.CANDIDA_YEAST, "count": 8, "interval": 1.3}, {"type": E.RHINOVIRUS, "count": 20, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.CANDIDA_YEAST, "count": 9, "interval": 1.3}, {"type": E.RHINOVIRUS, "count": 20, "interval": 0.8}, {"type": E.DUST_MITE, "count": 20, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.RHINOVIRUS, "count": 18, "interval": 0.3}, {"type": E.DUST_MITE, "count": 11, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 22, "interval": 0.8}, {"type": E.STREP_CHAIN, "count": 22, "interval": 0.8}, {"type": E.E_COLI, "count": 15, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.STREP_CHAIN, "count": 22, "interval": 0.7}, {"type": E.E_COLI, "count": 16, "interval": 0.9}, {"type": E.INFLUENZA, "count": 16, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.DUST_MITE, "count": 19, "interval": 0.3}, {"type": E.INFLUENZA, "count": 12, "interval": 0.9}]},
				{"delay": 3.5, "groups": [{"type": E.ROTAVIRUS, "count": 21, "interval": 0.7}, {"type": E.SALMONELLA, "count": 21, "interval": 0.7}, {"type": E.ROTAVIRUS, "count": 21, "interval": 0.7}]},
				{"delay": 3.5, "groups": [{"type": E.ASPERGILLUS, "count": 13, "interval": 1.0}, {"type": E.ROTAVIRUS, "count": 22, "interval": 0.7}, {"type": E.ASPERGILLUS, "count": 13, "interval": 1.0}]},
				{"delay": 3.5, "groups": [{"type": E.STREP_CHAIN, "count": 20, "interval": 0.3}, {"type": E.ASPERGILLUS, "count": 12, "interval": 1.2}]},
				{"delay": 3.0, "groups": [{"type": E.CANDIDA_YEAST, "count": 14, "interval": 1.0}, {"type": E.GIARDIA, "count": 14, "interval": 1.0}, {"type": E.CANDIDA_YEAST, "count": 14, "interval": 1.0}]},
				{"delay": 3.0, "groups": [{"type": E.E_COLI, "count": 23, "interval": 0.6}, {"type": E.CANDIDA_YEAST, "count": 14, "interval": 0.9}, {"type": E.RHINOVIRUS, "count": 34, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 21, "interval": 0.3}, {"type": E.RHINOVIRUS, "count": 13, "interval": 0.9}]},
			]
		21:
			lv.id = 21; lv.level_name = "Resistance"
			lv.starting_gold = 400; lv.starting_lives = 20
			lv.battery_capacity = 600.0; lv.chapter = 2
			lv.blocked_cells = [[6,9],[17,2],[3,14],[5,3],[22,3],[23,7]]
			lv.paths = [[[0,4],[6,4],[6,12],[18,12],[18,4],[25,4]]]
			lv.waves = [
				{"delay": 4.0, "groups": [{"type": E.MRSA, "count": 3, "interval": 2.0}]},
				{"delay": 5.0, "groups": [{"type": E.STAPHYLOCOCCUS, "count": 8, "interval": 1.0}, {"type": E.MRSA, "count": 2, "interval": 2.0}]},
				{"delay": 5.0, "groups": [{"type": E.MRSA, "count": 4, "interval": 1.6}, {"type": E.INFLUENZA, "count": 5, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.MRSA, "count": 5, "interval": 1.4}, {"type": E.GIARDIA, "count": 3, "interval": 1.6}]},
				{"delay": 6.0, "groups": [{"type": E.MRSA, "count": 6, "interval": 1.2}, {"type": E.SALMONELLA, "count": 6, "interval": 1.0}]},
			]
		22:
			lv.id = 22; lv.level_name = "Stomach Bug"
			lv.starting_gold = 420; lv.starting_lives = 19
			lv.battery_capacity = 600.0; lv.chapter = 2
			lv.blocked_cells = [[21,2],[14,7],[21,8],[18,5],[19,14],[2,11],[5,11]]
			lv.paths = [[[0,8],[5,8],[5,2],[13,2],[13,14],[20,14],[20,8],[25,8]]]
			lv.waves = [
				{"delay": 4.0, "groups": [{"type": E.NOROVIRUS, "count": 5, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.NOROVIRUS, "count": 6, "interval": 1.0}, {"type": E.ROTAVIRUS, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.NOROVIRUS, "count": 8, "interval": 0.8}, {"type": E.STREP_CHAIN, "count": 8, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.NOROVIRUS, "count": 6, "interval": 0.8}, {"type": E.MRSA, "count": 3, "interval": 1.8}]},
				{"delay": 5.0, "groups": [{"type": E.NOROVIRUS, "count": 8, "interval": 0.7}, {"type": E.INFLUENZA, "count": 6, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.NOROVIRUS, "count": 10, "interval": 0.6}, {"type": E.MRSA, "count": 4, "interval": 1.4}]},
			]
		23:
			lv.id = 23; lv.level_name = "Slow Burn"
			lv.starting_gold = 440; lv.starting_lives = 19
			lv.battery_capacity = 620.0; lv.chapter = 2
			lv.blocked_cells = [[19,13],[10,13],[22,6],[5,5],[15,3],[16,1],[10,9],[7,9]]
			lv.paths = [[[0,2],[10,2],[10,14],[25,14]]]
			lv.waves = [
				{"delay": 4.0, "groups": [{"type": E.TUBERCULOSIS, "count": 2, "interval": 3.0}]},
				{"delay": 5.0, "groups": [{"type": E.GIARDIA, "count": 4, "interval": 1.4}, {"type": E.TUBERCULOSIS, "count": 1, "interval": 3.0}]},
				{"delay": 5.0, "groups": [{"type": E.MRSA, "count": 4, "interval": 1.4}, {"type": E.TUBERCULOSIS, "count": 2, "interval": 2.5}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 2.0}, {"type": E.INFLUENZA, "count": 6, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 2.0}, {"type": E.MRSA, "count": 4, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.TUBERCULOSIS, "count": 4, "interval": 1.8}, {"type": E.SALMONELLA, "count": 6, "interval": 0.8}]},
			]
		24:
			lv.id = 24; lv.level_name = "Fork in the Road"
			lv.starting_gold = 460; lv.starting_lives = 18
			lv.battery_capacity = 620.0; lv.chapter = 2
			lv.blocked_cells = [[5,14],[22,5],[22,9],[21,4],[6,6],[7,9],[18,15],[2,10],[12,8]]
			lv.paths = [[[0,4],[8,4],[8,8],[16,8],[16,4],[25,4]],[[0,12],[8,12],[8,8],[16,8],[16,12],[25,12]]]
			lv.waves = [
				{"delay": 4.0, "groups": [{"type": E.INFLUENZA, "count": 6, "interval": 1.0}, {"type": E.SALMONELLA, "count": 6, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.NOROVIRUS, "count": 5, "interval": 1.0}, {"type": E.ROTAVIRUS, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.MRSA, "count": 3, "interval": 1.6}, {"type": E.ASPERGILLUS, "count": 4, "interval": 1.4}]},
				{"delay": 5.0, "groups": [{"type": E.STREP_CHAIN, "count": 10, "interval": 0.5}, {"type": E.GIARDIA, "count": 3, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.NOROVIRUS, "count": 6, "interval": 0.8}, {"type": E.MRSA, "count": 4, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.INFLUENZA, "count": 8, "interval": 0.6}, {"type": E.SALMONELLA, "count": 6, "interval": 0.8}, {"type": E.MRSA, "count": 3, "interval": 1.4}]},
			]
		25:
			lv.id = 25; lv.level_name = "Parasite Protocol"
			lv.starting_gold = 480; lv.starting_lives = 18
			lv.battery_capacity = 640.0; lv.chapter = 2
			lv.blocked_cells = [[2,2],[13,15],[11,4],[3,4],[20,2],[4,12],[17,14],[4,13],[19,13],[6,3]]
			lv.paths = [[[0,8],[4,8],[4,2],[12,2],[12,14],[20,14],[20,8],[25,8]]]
			lv.waves = [
				{"delay": 4.0, "groups": [{"type": E.PLASMODIUM, "count": 4, "interval": 1.6}]},
				{"delay": 4.0, "groups": [{"type": E.PLASMODIUM, "count": 3, "interval": 1.6}, {"type": E.HOOKWORM, "count": 3, "interval": 1.8}]},
				{"delay": 5.0, "groups": [{"type": E.HOOKWORM, "count": 5, "interval": 1.4}, {"type": E.MRSA, "count": 3, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.PLASMODIUM, "count": 5, "interval": 1.2}, {"type": E.NOROVIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.HOOKWORM, "count": 4, "interval": 1.2}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.2}, {"type": E.GIARDIA, "count": 3, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.PLASMODIUM, "count": 6, "interval": 1.0}, {"type": E.HOOKWORM, "count": 5, "interval": 1.0}]},
			]
		26:
			lv.id = 26; lv.level_name = "Ulcer Alley"
			lv.starting_gold = 500; lv.starting_lives = 17
			lv.battery_capacity = 640.0; lv.chapter = 2
			lv.blocked_cells = [[23,8],[19,3],[10,9],[21,7],[8,15],[19,13],[8,12],[11,7],[23,11],[13,8],[18,8]]
			lv.paths = [[[0,3],[6,3],[6,13],[13,13],[13,3],[19,3],[19,13],[25,13]]]
			lv.waves = [
				{"delay": 4.0, "groups": [{"type": E.H_PYLORI, "count": 5, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.H_PYLORI, "count": 4, "interval": 1.2}, {"type": E.SALMONELLA, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.H_PYLORI, "count": 6, "interval": 1.0}, {"type": E.MRSA, "count": 3, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 2, "interval": 2.5}, {"type": E.H_PYLORI, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.H_PYLORI, "count": 5, "interval": 1.0}, {"type": E.HOOKWORM, "count": 4, "interval": 1.2}, {"type": E.PLASMODIUM, "count": 3, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.H_PYLORI, "count": 8, "interval": 0.8}, {"type": E.MRSA, "count": 4, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 2.0}, {"type": E.H_PYLORI, "count": 5, "interval": 0.8}]},
			]
		27:
			lv.id = 27; lv.level_name = "Twin Channels"
			lv.starting_gold = 520; lv.starting_lives = 17
			lv.battery_capacity = 660.0; lv.chapter = 2
			lv.blocked_cells = [[5,4],[9,2],[12,1],[20,9],[9,10],[9,1],[4,12],[22,1],[3,14],[12,2],[18,4]]
			lv.paths = [[[0,3],[10,3],[10,8],[20,8],[20,3],[25,3]],[[0,13],[10,13],[10,8],[20,8],[20,13],[25,13]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.INFLUENZA, "count": 8, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.MRSA, "count": 3, "interval": 1.6}, {"type": E.NOROVIRUS, "count": 5, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.PLASMODIUM, "count": 4, "interval": 1.4}, {"type": E.HOOKWORM, "count": 4, "interval": 1.4}]},
				{"delay": 5.0, "groups": [{"type": E.STREP_CHAIN, "count": 12, "interval": 0.5}, {"type": E.TUBERCULOSIS, "count": 2, "interval": 2.5}]},
				{"delay": 5.0, "groups": [{"type": E.H_PYLORI, "count": 5, "interval": 1.0}, {"type": E.MRSA, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.NOROVIRUS, "count": 8, "interval": 0.6}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 1.8}, {"type": E.MRSA, "count": 5, "interval": 1.0}, {"type": E.HOOKWORM, "count": 4, "interval": 1.0}]},
			]
		28:
			lv.id = 28; lv.level_name = "Regen Ward"
			lv.starting_gold = 540; lv.starting_lives = 16
			lv.battery_capacity = 660.0; lv.chapter = 2
			lv.blocked_cells = [[10,11],[17,4],[19,3],[20,10],[17,13],[15,4],[5,2],[23,7],[13,7],[15,8],[3,11]]
			lv.paths = [[[0,8],[5,8],[5,2],[11,2],[11,14],[17,14],[17,6],[25,6]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.HOOKWORM, "count": 5, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.HOOKWORM, "count": 4, "interval": 1.2}, {"type": E.GIARDIA, "count": 4, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.MRSA, "count": 5, "interval": 1.2}, {"type": E.HOOKWORM, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.HOOKWORM, "count": 6, "interval": 1.0}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 2.0}, {"type": E.HOOKWORM, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.H_PYLORI, "count": 6, "interval": 0.8}, {"type": E.HOOKWORM, "count": 5, "interval": 0.8}, {"type": E.MRSA, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.HOOKWORM, "count": 8, "interval": 0.8}, {"type": E.PLASMODIUM, "count": 5, "interval": 1.0}, {"type": E.TUBERCULOSIS, "count": 2, "interval": 2.0}]},
			]
		29:
			lv.id = 29; lv.level_name = "Arms Race"
			lv.starting_gold = 560; lv.starting_lives = 16
			lv.battery_capacity = 680.0; lv.chapter = 2
			lv.blocked_cells = [[22,11],[5,1],[14,12],[12,13],[5,4],[8,4],[19,8],[6,7],[7,5],[16,4],[4,8],[19,2]]
			lv.paths = [[[0,2],[7,2],[7,8],[18,8],[18,2],[25,2]],[[0,14],[7,14],[7,8],[18,8],[18,14],[25,14]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.NOROVIRUS, "count": 8, "interval": 0.8}, {"type": E.ROTAVIRUS, "count": 6, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.MRSA, "count": 4, "interval": 1.4}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.TUBERCULOSIS, "count": 2, "interval": 2.5}, {"type": E.H_PYLORI, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.HOOKWORM, "count": 5, "interval": 1.0}, {"type": E.MRSA, "count": 5, "interval": 1.0}, {"type": E.NOROVIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.PLASMODIUM, "count": 6, "interval": 1.0}, {"type": E.ASPERGILLUS, "count": 5, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 1.8}, {"type": E.GIARDIA, "count": 5, "interval": 1.0}, {"type": E.H_PYLORI, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.MRSA, "count": 6, "interval": 0.8}, {"type": E.HOOKWORM, "count": 6, "interval": 0.8}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.TUBERCULOSIS, "count": 4, "interval": 1.5}, {"type": E.MRSA, "count": 6, "interval": 0.8}]},
			]
		30:
			lv.id = 30; lv.level_name = "Research Gauntlet"
			lv.starting_gold = 600; lv.starting_lives = 15
			lv.battery_capacity = 700.0; lv.chapter = 2
			lv.blocked_cells = [[3,11],[19,14],[2,2],[9,3],[15,8],[17,4],[14,15],[3,3],[14,1],[14,5],[16,5],[15,12]]
			lv.paths = [[[0,4],[5,4],[5,12],[10,12],[10,4],[16,4],[16,12],[22,12],[22,4],[25,4]],[[0,12],[5,12],[5,4],[10,4],[10,12],[16,12],[16,4],[22,4],[22,12],[25,12]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.DUST_MITE, "count": 20, "interval": 0.4}]},
				{"delay": 3.0, "groups": [{"type": E.MRSA, "count": 5, "interval": 1.2}, {"type": E.NOROVIRUS, "count": 6, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 2.0}, {"type": E.PLASMODIUM, "count": 5, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.HOOKWORM, "count": 6, "interval": 1.0}, {"type": E.H_PYLORI, "count": 6, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.MRSA, "count": 6, "interval": 0.8}, {"type": E.ASPERGILLUS, "count": 5, "interval": 1.0}, {"type": E.GIARDIA, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.PLASMODIUM, "count": 6, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.6}, {"type": E.NOROVIRUS, "count": 8, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.HOOKWORM, "count": 6, "interval": 0.8}, {"type": E.H_PYLORI, "count": 6, "interval": 0.8}, {"type": E.MRSA, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.TUBERCULOSIS, "count": 4, "interval": 1.4}, {"type": E.MRSA, "count": 6, "interval": 0.6}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}, {"type": E.HOOKWORM, "count": 5, "interval": 0.8}]},
			]
		31:
			lv.id = 31; lv.level_name = "Immunodeficiency"
			lv.starting_gold = 500; lv.starting_lives = 18
			lv.battery_capacity = 700.0; lv.chapter = 3
			lv.blocked_cells = [[24,13],[18,11],[23,8],[5,4],[10,4],[2,10],[24,9],[2,12]]
			lv.paths = [[[0,4],[8,4],[8,12],[16,12],[16,4],[25,4]],[[0,12],[8,12],[8,4],[16,4],[16,12],[25,12]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.HIV, "count": 2, "interval": 2.5}]},
				{"delay": 4.0, "groups": [{"type": E.MRSA, "count": 5, "interval": 1.2}, {"type": E.HIV, "count": 2, "interval": 2.5}]},
				{"delay": 4.0, "groups": [{"type": E.HIV, "count": 3, "interval": 2.0}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 1.8}, {"type": E.HIV, "count": 2, "interval": 2.0}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.8}, {"type": E.HOOKWORM, "count": 5, "interval": 1.0}, {"type": E.MRSA, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 4, "interval": 1.6}, {"type": E.NOROVIRUS, "count": 6, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.HIV, "count": 4, "interval": 1.4}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.6}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.0}]},
			]
		32:
			lv.id = 32; lv.level_name = "Rabid Rush"
			lv.starting_gold = 520; lv.starting_lives = 17
			lv.battery_capacity = 710.0; lv.chapter = 3
			lv.blocked_cells = [[11,1],[2,10],[16,9],[17,3],[2,9],[3,14],[6,2],[20,2],[22,14]]
			lv.paths = [[[0,2],[6,2],[6,8],[12,8],[12,2],[18,2],[18,14],[25,14]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.RABIES_VIRUS, "count": 3, "interval": 1.8}]},
				{"delay": 4.0, "groups": [{"type": E.RABIES_VIRUS, "count": 4, "interval": 1.4}, {"type": E.NOROVIRUS, "count": 5, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.RABIES_VIRUS, "count": 5, "interval": 1.2}, {"type": E.ROTAVIRUS, "count": 6, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.MRSA, "count": 4, "interval": 1.2}, {"type": E.RABIES_VIRUS, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.RABIES_VIRUS, "count": 6, "interval": 1.0}, {"type": E.H_PYLORI, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}, {"type": E.HIV, "count": 2, "interval": 2.0}]},
				{"delay": 6.0, "groups": [{"type": E.RABIES_VIRUS, "count": 8, "interval": 0.8}, {"type": E.MRSA, "count": 5, "interval": 0.8}]},
			]
		33:
			lv.id = 33; lv.level_name = "Spore Bomb"
			lv.starting_gold = 540; lv.starting_lives = 17
			lv.battery_capacity = 720.0; lv.chapter = 3
			lv.blocked_cells = [[8,7],[4,15],[19,4],[19,10],[2,10],[3,7],[22,10],[19,9],[11,15],[9,4]]
			lv.paths = [[[0,8],[4,8],[4,3],[10,3],[10,13],[17,13],[17,3],[22,3],[22,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 2, "interval": 3.0}]},
				{"delay": 4.0, "groups": [{"type": E.ASPERGILLUS, "count": 5, "interval": 1.2}, {"type": E.ANTHRAX_SPORE, "count": 2, "interval": 2.5}]},
				{"delay": 4.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 3, "interval": 2.0}, {"type": E.MRSA, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.8}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 1.8}, {"type": E.ANTHRAX_SPORE, "count": 2, "interval": 2.0}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.6}, {"type": E.HIV, "count": 2, "interval": 2.0}, {"type": E.HOOKWORM, "count": 4, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.4}, {"type": E.MRSA, "count": 6, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 5, "interval": 1.2}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.6}]},
			]
		34:
			lv.id = 34; lv.level_name = "Gut Reaction"
			lv.starting_gold = 560; lv.starting_lives = 16
			lv.battery_capacity = 730.0; lv.chapter = 3
			lv.blocked_cells = [[22,12],[11,4],[9,7],[5,11],[21,5],[15,6],[3,1],[15,10],[19,2],[3,9],[7,9]]
			lv.paths = [[[0,3],[7,3],[7,8],[14,8],[14,3],[25,3]],[[0,13],[7,13],[7,8],[14,8],[14,13],[25,13]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.C_DIFFICILE, "count": 3, "interval": 2.0}]},
				{"delay": 4.0, "groups": [{"type": E.C_DIFFICILE, "count": 4, "interval": 1.6}, {"type": E.SALMONELLA, "count": 6, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.H_PYLORI, "count": 5, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 3, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.C_DIFFICILE, "count": 4, "interval": 1.4}, {"type": E.MRSA, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 2, "interval": 2.0}, {"type": E.C_DIFFICILE, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.C_DIFFICILE, "count": 5, "interval": 1.0}, {"type": E.HOOKWORM, "count": 5, "interval": 1.0}, {"type": E.PLASMODIUM, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.C_DIFFICILE, "count": 5, "interval": 1.0}, {"type": E.HIV, "count": 2, "interval": 1.8}, {"type": E.RABIES_VIRUS, "count": 3, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.C_DIFFICILE, "count": 6, "interval": 0.8}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.6}]},
			]
		35:
			lv.id = 35; lv.level_name = "Misfolded"
			lv.starting_gold = 580; lv.starting_lives = 16
			lv.battery_capacity = 740.0; lv.chapter = 3
			lv.blocked_cells = [[9,3],[12,15],[3,15],[8,6],[10,3],[15,14],[18,12],[10,10],[21,9],[1,11],[18,5],[22,2]]
			lv.paths = [[[0,8],[6,8],[6,2],[13,2],[13,14],[20,14],[20,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.PRION, "count": 2, "interval": 2.5}]},
				{"delay": 4.0, "groups": [{"type": E.MRSA, "count": 5, "interval": 1.0}, {"type": E.PRION, "count": 2, "interval": 2.5}]},
				{"delay": 4.0, "groups": [{"type": E.PRION, "count": 3, "interval": 2.0}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.8}, {"type": E.PRION, "count": 2, "interval": 2.0}]},
				{"delay": 5.0, "groups": [{"type": E.PRION, "count": 3, "interval": 1.8}, {"type": E.HOOKWORM, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.PRION, "count": 3, "interval": 1.6}, {"type": E.RABIES_VIRUS, "count": 4, "interval": 1.2}, {"type": E.C_DIFFICILE, "count": 3, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.PRION, "count": 4, "interval": 1.4}, {"type": E.MRSA, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.PRION, "count": 4, "interval": 1.2}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.6}, {"type": E.ANTHRAX_SPORE, "count": 2, "interval": 2.0}]},
			]
		36:
			lv.id = 36; lv.level_name = "Flesh Eater"
			lv.starting_gold = 600; lv.starting_lives = 15
			lv.battery_capacity = 750.0; lv.chapter = 3
			lv.blocked_cells = [[5,5],[4,15],[4,12],[18,3],[9,5],[20,4],[23,6],[7,11],[21,14],[9,9],[16,5],[2,2],[21,7]]
			lv.paths = [[[0,2],[8,2],[8,8],[18,8],[25,8]],[[0,8],[8,8],[18,8],[25,8]],[[0,14],[8,14],[8,8],[18,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 2, "interval": 2.5}]},
				{"delay": 4.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 3, "interval": 2.0}, {"type": E.MRSA, "count": 4, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.NOROVIRUS, "count": 8, "interval": 0.6}, {"type": E.NECROTIZING_FASCIITIS, "count": 2, "interval": 2.0}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 3, "interval": 1.6}, {"type": E.PLASMODIUM, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.8}, {"type": E.NECROTIZING_FASCIITIS, "count": 3, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.4}, {"type": E.C_DIFFICILE, "count": 4, "interval": 1.2}, {"type": E.PRION, "count": 2, "interval": 2.0}]},
				{"delay": 6.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.2}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.6}]},
				{"delay": 6.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 1.0}, {"type": E.HIV, "count": 3, "interval": 1.4}, {"type": E.RABIES_VIRUS, "count": 4, "interval": 1.0}]},
			]
		37:
			lv.id = 37; lv.level_name = "Triple Threat"
			lv.starting_gold = 620; lv.starting_lives = 14
			lv.battery_capacity = 760.0; lv.chapter = 3
			lv.blocked_cells = [[9,1],[1,6],[5,11],[9,3],[24,8],[18,12],[14,9],[1,2],[3,15],[23,15],[5,9],[2,14],[12,10],[18,3]]
			lv.paths = [[[0,2],[8,2],[16,2],[25,2]],[[0,8],[8,8],[16,8],[25,8]],[[0,14],[8,14],[16,14],[25,14]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.RABIES_VIRUS, "count": 6, "interval": 1.0}, {"type": E.NOROVIRUS, "count": 6, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.8}, {"type": E.MRSA, "count": 5, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.PRION, "count": 3, "interval": 1.8}, {"type": E.C_DIFFICILE, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.6}, {"type": E.NECROTIZING_FASCIITIS, "count": 3, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 1.6}, {"type": E.PLASMODIUM, "count": 5, "interval": 1.0}, {"type": E.HOOKWORM, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}, {"type": E.HIV, "count": 3, "interval": 1.4}, {"type": E.C_DIFFICILE, "count": 4, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.PRION, "count": 3, "interval": 1.4}, {"type": E.MRSA, "count": 6, "interval": 0.6}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.0}, {"type": E.HIV, "count": 4, "interval": 1.2}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.4}]},
			]
		38:
			lv.id = 38; lv.level_name = "Critical Ward"
			lv.starting_gold = 650; lv.starting_lives = 14
			lv.battery_capacity = 770.0; lv.chapter = 3
			lv.blocked_cells = [[14,3],[2,5],[12,15],[2,15],[12,4],[22,4],[22,2],[12,13],[18,15],[14,10],[24,3],[8,14],[6,13],[6,15],[14,1]]
			lv.paths = [[[0,4],[5,4],[5,12],[11,12],[11,4],[17,4],[17,12],[25,12]],[[0,12],[5,12],[5,4],[11,4],[11,12],[17,12],[17,4],[25,4]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.MRSA, "count": 6, "interval": 0.8}, {"type": E.H_PYLORI, "count": 6, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.6}, {"type": E.C_DIFFICILE, "count": 4, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.RABIES_VIRUS, "count": 5, "interval": 1.0}, {"type": E.PRION, "count": 3, "interval": 1.6}]},
				{"delay": 4.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.6}, {"type": E.NECROTIZING_FASCIITIS, "count": 3, "interval": 1.6}]},
				{"delay": 5.0, "groups": [{"type": E.PLASMODIUM, "count": 5, "interval": 0.8}, {"type": E.HOOKWORM, "count": 5, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.4}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 4, "interval": 1.2}, {"type": E.C_DIFFICILE, "count": 5, "interval": 1.0}, {"type": E.MRSA, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.PRION, "count": 4, "interval": 1.2}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 1.0}, {"type": E.HIV, "count": 4, "interval": 1.0}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.PRION, "count": 4, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}, {"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.2}]},
			]
		39:
			lv.id = 39; lv.level_name = "Biohazard"
			lv.starting_gold = 680; lv.starting_lives = 13
			lv.battery_capacity = 780.0; lv.chapter = 3
			lv.blocked_cells = [[6,12],[11,13],[14,13],[22,14],[24,13],[8,5],[6,13],[23,2],[13,14],[2,14],[16,4],[7,14],[15,6],[10,14],[8,4],[1,11]]
			lv.paths = [[[0,2],[6,2],[6,8],[12,8],[12,2],[18,2],[18,14],[25,14]],[[0,14],[6,14],[6,8],[12,8],[12,14],[18,14],[18,2],[25,2]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.NOROVIRUS, "count": 10, "interval": 0.5}, {"type": E.ROTAVIRUS, "count": 8, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.MRSA, "count": 6, "interval": 0.8}, {"type": E.PLASMODIUM, "count": 5, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.4}, {"type": E.RABIES_VIRUS, "count": 4, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.4}, {"type": E.C_DIFFICILE, "count": 5, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.PRION, "count": 3, "interval": 1.4}, {"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.TUBERCULOSIS, "count": 4, "interval": 1.4}, {"type": E.HOOKWORM, "count": 5, "interval": 0.8}, {"type": E.MRSA, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 4, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.2}, {"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.0}, {"type": E.PRION, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.HIV, "count": 4, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 1.2}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}, {"type": E.MRSA, "count": 6, "interval": 0.6}]},
			]
		40:
			lv.id = 40; lv.level_name = "Critical Mass"
			lv.starting_gold = 700; lv.starting_lives = 12
			lv.battery_capacity = 800.0; lv.chapter = 3
			lv.blocked_cells = [[7,7],[11,5],[3,13],[9,6],[21,9],[13,11],[18,6],[1,2],[9,3],[19,5],[2,2],[20,7],[12,12],[11,7],[20,9],[4,7]]
			lv.paths = [[[0,2],[5,2],[5,8],[13,8],[13,2],[25,2]],[[0,8],[5,8],[13,8],[20,8],[25,8]],[[0,14],[5,14],[5,8],[13,8],[13,14],[25,14]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.MRSA, "count": 8, "interval": 0.6}, {"type": E.NOROVIRUS, "count": 8, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.4}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.4}, {"type": E.PRION, "count": 3, "interval": 1.6}]},
				{"delay": 4.0, "groups": [{"type": E.C_DIFFICILE, "count": 6, "interval": 0.8}, {"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.TUBERCULOSIS, "count": 4, "interval": 1.4}, {"type": E.PLASMODIUM, "count": 6, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 4, "interval": 1.0}, {"type": E.HOOKWORM, "count": 6, "interval": 0.8}, {"type": E.MRSA, "count": 6, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.RABIES_VIRUS, "count": 6, "interval": 0.8}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.PRION, "count": 4, "interval": 1.2}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 1.0}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.HIV, "count": 5, "interval": 0.8}, {"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.0}, {"type": E.PRION, "count": 4, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 1.0}, {"type": E.RABIES_VIRUS, "count": 6, "interval": 0.6}, {"type": E.MRSA, "count": 8, "interval": 0.5}]},
			]
		41:
			lv.id = 41; lv.level_name = "Hemorrhagic Fever"
			lv.starting_gold = 600; lv.starting_lives = 15
			lv.battery_capacity = 800.0; lv.chapter = 4
			lv.blocked_cells = [[19,4],[9,1],[23,7],[1,9],[18,11],[24,12],[24,11],[7,6],[14,2],[22,15]]
			lv.paths = [[[0,4],[6,4],[6,12],[13,12],[13,4],[19,4],[19,12],[25,12]],[[0,12],[6,12],[6,4],[13,4],[13,12],[19,12],[19,4],[25,4]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 1, "interval": 3.0}]},
				{"delay": 4.0, "groups": [{"type": E.MRSA, "count": 6, "interval": 0.8}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 1, "interval": 3.0}, {"type": E.HIV, "count": 3, "interval": 1.4}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.2}, {"type": E.C_DIFFICILE, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 2.5}, {"type": E.PRION, "count": 3, "interval": 1.4}]},
				{"delay": 5.0, "groups": [{"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 2.0}, {"type": E.HIV, "count": 4, "interval": 1.0}, {"type": E.MRSA, "count": 6, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.8}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.4}, {"type": E.HOOKWORM, "count": 5, "interval": 0.8}]},
			]
		42:
			lv.id = 42; lv.level_name = "Black Death"
			lv.starting_gold = 620; lv.starting_lives = 15
			lv.battery_capacity = 820.0; lv.chapter = 4
			lv.blocked_cells = [[11,10],[11,11],[4,12],[10,9],[10,11],[14,6],[13,12],[5,4],[14,11],[13,11]]
			lv.paths = [[[0,3],[7,3],[7,13],[14,13],[14,3],[21,3],[21,8],[25,8]],[[0,13],[7,13],[7,3],[14,3],[14,13],[21,13],[21,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 1, "interval": 3.0}]},
				{"delay": 4.0, "groups": [{"type": E.TUBERCULOSIS, "count": 3, "interval": 1.4}, {"type": E.MRSA, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 1, "interval": 3.0}, {"type": E.PLASMODIUM, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}, {"type": E.HIV, "count": 3, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 1, "interval": 3.0}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.4}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.0}, {"type": E.RABIES_VIRUS, "count": 4, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 2.5}, {"type": E.PRION, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 2.0}, {"type": E.EBOLA_VIRUS, "count": 1, "interval": 3.0}, {"type": E.MRSA, "count": 6, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.8}, {"type": E.HIV, "count": 4, "interval": 1.0}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.2}]},
			]
		43:
			lv.id = 43; lv.level_name = "Pox Marks"
			lv.starting_gold = 640; lv.starting_lives = 14
			lv.battery_capacity = 840.0; lv.chapter = 4
			lv.blocked_cells = [[24,15],[6,10],[19,5],[13,9],[1,5],[10,4],[14,13],[19,10],[21,6],[15,8],[15,11],[7,9]]
			lv.paths = [[[0,8],[5,8],[5,2],[12,2],[12,14],[19,14],[19,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.SMALLPOX, "count": 1, "interval": 3.0}]},
				{"delay": 4.0, "groups": [{"type": E.PLASMODIUM, "count": 5, "interval": 1.0}, {"type": E.HOOKWORM, "count": 5, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.SMALLPOX, "count": 1, "interval": 3.0}, {"type": E.MRSA, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.2}, {"type": E.NECROTIZING_FASCIITIS, "count": 3, "interval": 1.4}]},
				{"delay": 5.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 2.5}, {"type": E.C_DIFFICILE, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.2}, {"type": E.PRION, "count": 3, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 2.0}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 1.8}, {"type": E.EBOLA_VIRUS, "count": 1, "interval": 3.0}, {"type": E.BUBONIC_PLAGUE, "count": 1, "interval": 3.0}]},
				{"delay": 6.0, "groups": [{"type": E.SMALLPOX, "count": 3, "interval": 1.6}, {"type": E.HIV, "count": 4, "interval": 1.0}, {"type": E.MRSA, "count": 6, "interval": 0.6}]},
			]
		44:
			lv.id = 44; lv.level_name = "Biofilm Fortress"
			lv.starting_gold = 660; lv.starting_lives = 13
			lv.battery_capacity = 860.0; lv.chapter = 4
			lv.blocked_cells = [[16,13],[24,3],[22,2],[10,9],[22,11],[20,6],[3,14],[8,11],[10,4],[7,3],[1,1],[8,8],[20,14]]
			lv.paths = [[[0,2],[8,2],[8,8],[25,8]],[[0,8],[8,8],[25,8]],[[0,14],[8,14],[8,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 1, "interval": 3.0}, {"type": E.MRSA, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.NOROVIRUS, "count": 8, "interval": 0.5}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 2, "interval": 2.5}, {"type": E.HOOKWORM, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.2}, {"type": E.C_DIFFICILE, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 2, "interval": 2.0}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.0}, {"type": E.PRION, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 2, "interval": 1.8}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.6}, {"type": E.EBOLA_VIRUS, "count": 1, "interval": 3.0}, {"type": E.HIV, "count": 3, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.4}, {"type": E.SMALLPOX, "count": 1, "interval": 3.0}, {"type": E.BUBONIC_PLAGUE, "count": 1, "interval": 3.0}]},
			]
		45:
			lv.id = 45; lv.level_name = "Drug Resistant"
			lv.starting_gold = 680; lv.starting_lives = 13
			lv.battery_capacity = 880.0; lv.chapter = 4
			lv.blocked_cells = [[3,8],[14,15],[21,10],[7,12],[23,7],[16,7],[8,3],[21,12],[1,15],[4,13],[14,4],[6,13],[23,9],[15,1]]
			lv.paths = [[[0,4],[5,4],[5,12],[12,12],[12,2],[19,2],[19,12],[25,12]],[[0,12],[5,12],[5,4],[12,4],[12,14],[19,14],[19,4],[25,4]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.SUPERBUG, "count": 1, "interval": 3.0}]},
				{"delay": 3.0, "groups": [{"type": E.MRSA, "count": 6, "interval": 0.6}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.SUPERBUG, "count": 1, "interval": 3.0}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.2}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 1, "interval": 3.0}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}, {"type": E.NECROTIZING_FASCIITIS, "count": 3, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 2, "interval": 2.0}, {"type": E.PRION, "count": 3, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 2.5}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 2.0}, {"type": E.EBOLA_VIRUS, "count": 1, "interval": 3.0}, {"type": E.MRSA, "count": 6, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.8}, {"type": E.BUBONIC_PLAGUE, "count": 1, "interval": 3.0}, {"type": E.HIV, "count": 3, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 1.6}, {"type": E.SMALLPOX, "count": 1, "interval": 3.0}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.0}]},
			]
		46:
			lv.id = 46; lv.level_name = "Containment Failure"
			lv.starting_gold = 700; lv.starting_lives = 12
			lv.battery_capacity = 900.0; lv.chapter = 4
			lv.blocked_cells = [[18,4],[4,8],[5,13],[15,11],[17,9],[20,6],[15,10],[24,15],[17,7],[18,8],[6,12],[16,8],[9,13],[8,14],[21,5]]
			lv.paths = [[[0,2],[6,2],[6,6],[13,6],[13,2],[25,2]],[[0,8],[6,8],[13,8],[20,8],[25,8]],[[0,14],[6,14],[6,10],[13,10],[13,14],[25,14]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 1, "interval": 3.0}, {"type": E.BUBONIC_PLAGUE, "count": 1, "interval": 3.0}]},
				{"delay": 3.0, "groups": [{"type": E.MRSA, "count": 8, "interval": 0.5}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.SUPERBUG, "count": 1, "interval": 3.0}, {"type": E.HIV, "count": 3, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 2, "interval": 2.0}, {"type": E.SMALLPOX, "count": 1, "interval": 3.0}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.0}, {"type": E.PRION, "count": 4, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 2.0}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 2.0}, {"type": E.HIV, "count": 4, "interval": 1.0}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 2.0}, {"type": E.EBOLA_VIRUS, "count": 1, "interval": 2.5}, {"type": E.SMALLPOX, "count": 1, "interval": 2.5}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.6}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.8}, {"type": E.MRSA, "count": 8, "interval": 0.5}]},
			]
		47:
			lv.id = 47; lv.level_name = "Quarantine Zone"
			lv.starting_gold = 720; lv.starting_lives = 11
			lv.battery_capacity = 920.0; lv.chapter = 4
			lv.blocked_cells = [[17,8],[21,4],[9,8],[3,12],[10,4],[9,6],[11,15],[18,2],[5,3],[8,7],[23,3],[23,4],[3,7],[14,6],[18,8],[14,1]]
			lv.paths = [[[0,3],[4,3],[4,8],[10,8],[10,3],[16,3],[16,13],[22,13],[22,8],[25,8]],[[0,13],[4,13],[4,8],[10,8],[10,13],[16,13],[16,3],[22,3],[22,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 2.0}, {"type": E.MRSA, "count": 6, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.HIV, "count": 3, "interval": 1.2}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 2.0}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 2.0}, {"type": E.PRION, "count": 3, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 2.0}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 2, "interval": 1.8}, {"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}, {"type": E.HOOKWORM, "count": 5, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.2}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.8}, {"type": E.SMALLPOX, "count": 2, "interval": 1.8}, {"type": E.HIV, "count": 4, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.6}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.8}, {"type": E.BIOFILM_COLONY, "count": 2, "interval": 1.6}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.6}, {"type": E.PRION, "count": 4, "interval": 1.0}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.8}, {"type": E.MRSA, "count": 8, "interval": 0.5}]},
			]
		48:
			lv.id = 48; lv.level_name = "Necropolis"
			lv.starting_gold = 750; lv.starting_lives = 11
			lv.battery_capacity = 940.0; lv.chapter = 4
			lv.blocked_cells = [[7,14],[14,7],[19,12],[1,14],[19,7],[16,1],[12,5],[13,14],[14,9],[24,12],[18,13],[20,15],[8,8],[8,5],[14,8],[1,7],[11,11]]
			lv.paths = [[[0,2],[7,2],[7,8],[14,8],[14,2],[25,2]],[[0,8],[7,8],[14,8],[21,8],[25,8]],[[0,14],[7,14],[7,8],[14,8],[14,14],[25,14]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.2}, {"type": E.MRSA, "count": 6, "interval": 0.6}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 2.0}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 2.0}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 2.0}, {"type": E.HIV, "count": 3, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.8}, {"type": E.ANTHRAX_SPORE, "count": 3, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.6}, {"type": E.PRION, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.8}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.6}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.6}, {"type": E.SMALLPOX, "count": 2, "interval": 1.6}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.4}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.4}, {"type": E.HIV, "count": 4, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.4}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.6}, {"type": E.PRION, "count": 4, "interval": 0.8}, {"type": E.MRSA, "count": 8, "interval": 0.4}]},
			]
		49:
			lv.id = 49; lv.level_name = "Breach Protocol"
			lv.starting_gold = 780; lv.starting_lives = 10
			lv.battery_capacity = 960.0; lv.chapter = 4
			lv.blocked_cells = [[22,13],[13,12],[6,14],[15,15],[5,10],[18,1],[13,10],[19,11],[1,2],[21,7],[5,14],[15,3],[2,5],[13,6],[7,8],[11,6],[13,5],[14,5]]
			lv.paths = [[[0,2],[4,2],[4,8],[10,8],[10,2],[16,2],[16,14],[22,14],[22,8],[25,8]],[[0,14],[4,14],[4,8],[10,8],[10,14],[16,14],[16,2],[22,2],[22,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.MRSA, "count": 8, "interval": 0.4}, {"type": E.NOROVIRUS, "count": 10, "interval": 0.4}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.8}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.8}, {"type": E.HIV, "count": 4, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 1.8}, {"type": E.SUPERBUG, "count": 2, "interval": 1.8}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.4}, {"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}, {"type": E.PRION, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.6}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.6}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.4}, {"type": E.SMALLPOX, "count": 2, "interval": 1.4}, {"type": E.HIV, "count": 4, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.2}, {"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.4}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 1.2}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.4}, {"type": E.SMALLPOX, "count": 2, "interval": 1.4}, {"type": E.PRION, "count": 4, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.2}, {"type": E.HIV, "count": 5, "interval": 0.8}, {"type": E.MRSA, "count": 10, "interval": 0.3}]},
			]
		50:
			lv.id = 50; lv.level_name = "Containment Breach"
			lv.starting_gold = 800; lv.starting_lives = 10
			lv.battery_capacity = 1000.0; lv.chapter = 4
			lv.blocked_cells = [[3,8],[1,12],[18,1],[12,4],[21,2],[21,1],[1,4],[7,14],[1,10],[5,4],[5,8],[22,2],[19,4],[15,12],[9,13],[12,3],[20,10],[24,12]]
			lv.paths = [[[0,2],[5,2],[5,6],[12,6],[12,2],[19,2],[19,8],[25,8]],[[0,8],[5,8],[12,8],[19,8],[25,8]],[[0,14],[5,14],[5,10],[12,10],[12,14],[19,14],[19,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.NOROVIRUS, "count": 12, "interval": 0.3}, {"type": E.ROTAVIRUS, "count": 10, "interval": 0.4}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.6}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.6}]},
				{"delay": 3.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 1.6}, {"type": E.SUPERBUG, "count": 2, "interval": 1.6}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.4}, {"type": E.HIV, "count": 4, "interval": 1.0}, {"type": E.MRSA, "count": 6, "interval": 0.5}]},
				{"delay": 4.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.8}, {"type": E.PRION, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 6, "interval": 0.8}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.4}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.4}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.4}, {"type": E.SMALLPOX, "count": 2, "interval": 1.4}, {"type": E.BIOFILM_COLONY, "count": 2, "interval": 1.4}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.2}, {"type": E.HIV, "count": 5, "interval": 0.8}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 1.2}, {"type": E.SUPERBUG, "count": 3, "interval": 1.2}, {"type": E.PRION, "count": 4, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.SMALLPOX, "count": 3, "interval": 1.0}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.0}, {"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.2}, {"type": E.MRSA, "count": 10, "interval": 0.3}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 1.0}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 1.0}, {"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.0}, {"type": E.HIV, "count": 5, "interval": 0.6}]},
			]
		51:
			lv.id = 51; lv.level_name = "Patient Zero"
			lv.starting_gold = 700; lv.starting_lives = 15
			lv.battery_capacity = 1000.0; lv.chapter = 5
			lv.blocked_cells = [[4,13],[6,5],[4,10],[1,15],[10,10],[22,15],[13,7],[23,4],[3,10],[23,14],[21,4],[4,12]]
			lv.paths = [[[0,3],[4,3],[4,8],[10,8],[10,3],[16,3],[16,13],[22,13],[22,8],[25,8]],[[0,13],[4,13],[4,8],[10,8],[10,13],[16,13],[16,3],[22,3],[22,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.6}, {"type": E.MRSA, "count": 6, "interval": 0.5}]},
				{"delay": 3.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.6}, {"type": E.HIV, "count": 3, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.6}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 1.6}, {"type": E.PRION, "count": 4, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.4}, {"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.2}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.4}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.4}, {"type": E.SMALLPOX, "count": 2, "interval": 1.4}, {"type": E.HIV, "count": 4, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.2}, {"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.2}, {"type": E.HOOKWORM, "count": 6, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 1.0}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.2}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.0}, {"type": E.SMALLPOX, "count": 3, "interval": 1.0}, {"type": E.PRION, "count": 4, "interval": 0.8}, {"type": E.HIV, "count": 5, "interval": 0.6}]},
			]
		52:
			lv.id = 52; lv.level_name = "Plague Ward"
			lv.starting_gold = 720; lv.starting_lives = 14
			lv.battery_capacity = 1020.0; lv.chapter = 5
			lv.blocked_cells = [[10,14],[22,10],[4,13],[19,13],[2,6],[18,7],[22,6],[3,9],[21,6],[1,14],[14,14],[16,2],[14,6]]
			lv.paths = [[[0,2],[6,2],[6,6],[12,6],[12,2],[18,2],[18,8],[25,8]],[[0,8],[6,8],[12,8],[18,8],[25,8]],[[0,14],[6,14],[6,10],[12,10],[12,14],[18,14],[18,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.4}, {"type": E.NOROVIRUS, "count": 10, "interval": 0.4}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.4}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 1.4}, {"type": E.HIV, "count": 4, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.4}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.2}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.2}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.8}, {"type": E.ANTHRAX_SPORE, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.0}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 3, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 1.0}, {"type": E.SUPERBUG, "count": 2, "interval": 1.2}, {"type": E.PRION, "count": 4, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.SMALLPOX, "count": 3, "interval": 1.0}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.0}, {"type": E.HIV, "count": 5, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}, {"type": E.SUPERBUG, "count": 3, "interval": 0.8}, {"type": E.MRSA, "count": 10, "interval": 0.3}]},
			]
		53:
			lv.id = 53; lv.level_name = "Viral Storm"
			lv.starting_gold = 740; lv.starting_lives = 13
			lv.battery_capacity = 1040.0; lv.chapter = 5
			lv.blocked_cells = [[21,15],[15,12],[5,7],[6,12],[17,11],[9,10],[18,13],[16,8],[14,14],[24,10],[9,6],[8,14],[3,5],[15,4]]
			lv.paths = [[[0,4],[5,4],[5,12],[11,12],[11,4],[17,4],[17,12],[22,12],[22,4],[25,4]],[[0,12],[5,12],[5,4],[11,4],[11,12],[17,12],[17,4],[22,4],[22,12],[25,12]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.INFLUENZA, "count": 15, "interval": 0.3}, {"type": E.ROTAVIRUS, "count": 10, "interval": 0.4}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.4}, {"type": E.RABIES_VIRUS, "count": 5, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.SMALLPOX, "count": 2, "interval": 1.4}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.4}]},
				{"delay": 4.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.4}, {"type": E.HIV, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.2}, {"type": E.NECROTIZING_FASCIITIS, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.0}, {"type": E.PRION, "count": 4, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 1.0}, {"type": E.PLASMODIUM, "count": 5, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 1.0}, {"type": E.SMALLPOX, "count": 3, "interval": 1.0}, {"type": E.HIV, "count": 5, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 1.0}, {"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.6}, {"type": E.PRION, "count": 4, "interval": 0.6}]},
			]
		54:
			lv.id = 54; lv.level_name = "Isolation Protocol"
			lv.starting_gold = 760; lv.starting_lives = 12
			lv.battery_capacity = 1060.0; lv.chapter = 5
			lv.blocked_cells = [[15,10],[20,11],[13,6],[1,8],[11,3],[16,4],[12,13],[9,6],[9,15],[20,12],[9,9],[1,9],[7,2],[8,12],[14,8]]
			lv.paths = [[[0,2],[5,2],[5,6],[11,6],[11,2],[17,2],[17,8],[25,8]],[[0,8],[5,8],[11,8],[17,8],[25,8]],[[0,14],[5,14],[5,10],[11,10],[11,14],[17,14],[17,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.4}, {"type": E.MRSA, "count": 8, "interval": 0.4}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.2}, {"type": E.HIV, "count": 4, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.2}, {"type": E.SMALLPOX, "count": 2, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.2}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 4, "interval": 0.8}, {"type": E.C_DIFFICILE, "count": 6, "interval": 0.6}, {"type": E.PRION, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.0}, {"type": E.RABIES_VIRUS, "count": 6, "interval": 0.6}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 1.0}]},
				{"delay": 5.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 1.0}, {"type": E.SUPERBUG, "count": 3, "interval": 1.0}, {"type": E.HOOKWORM, "count": 6, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.SMALLPOX, "count": 3, "interval": 0.8}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 0.8}, {"type": E.HIV, "count": 5, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.6}, {"type": E.PRION, "count": 5, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 0.8}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}, {"type": E.SMALLPOX, "count": 3, "interval": 0.8}, {"type": E.EBOLA_VIRUS, "count": 2, "interval": 1.0}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 0.6}, {"type": E.SUPERBUG, "count": 3, "interval": 0.6}, {"type": E.HIV, "count": 5, "interval": 0.5}, {"type": E.MRSA, "count": 10, "interval": 0.3}]},
			]
		55:
			lv.id = 55; lv.level_name = "Mutagen Lab"
			lv.starting_gold = 780; lv.starting_lives = 12
			lv.battery_capacity = 1080.0; lv.chapter = 5
			lv.blocked_cells = [[18,13],[8,12],[16,11],[23,8],[15,13],[1,2],[10,4],[13,12],[8,5],[22,10],[12,8],[18,9],[12,7],[24,9],[11,6]]
			lv.paths = [[[0,3],[5,3],[5,8],[10,8],[10,3],[15,3],[15,13],[20,13],[20,8],[25,8]],[[0,13],[5,13],[5,8],[10,8],[10,13],[15,13],[15,3],[20,3],[20,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.INFLUENZA, "count": 12, "interval": 0.3}, {"type": E.ASPERGILLUS, "count": 6, "interval": 0.8}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.2}, {"type": E.PLASMODIUM, "count": 6, "interval": 0.6}]},
				{"delay": 4.0, "groups": [{"type": E.SUPERBUG, "count": 2, "interval": 1.2}, {"type": E.BUBONIC_PLAGUE, "count": 2, "interval": 1.2}]},
				{"delay": 4.0, "groups": [{"type": E.SMALLPOX, "count": 3, "interval": 1.0}, {"type": E.HIV, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 1.0}, {"type": E.C_DIFFICILE, "count": 6, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.6}, {"type": E.ANTHRAX_SPORE, "count": 4, "interval": 0.8}, {"type": E.PRION, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.RABIES_VIRUS, "count": 6, "interval": 0.6}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 0.8}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}, {"type": E.SUPERBUG, "count": 3, "interval": 0.8}, {"type": E.HOOKWORM, "count": 6, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.SMALLPOX, "count": 3, "interval": 0.8}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 0.8}, {"type": E.HIV, "count": 5, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.6}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.5}, {"type": E.SUPERBUG, "count": 3, "interval": 0.6}, {"type": E.PRION, "count": 4, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.6}, {"type": E.SMALLPOX, "count": 3, "interval": 0.6}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 0.6}, {"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.6}]},
			]
		56:
			lv.id = 56; lv.level_name = "Total Lockdown"
			lv.starting_gold = 800; lv.starting_lives = 11
			lv.battery_capacity = 1100.0; lv.chapter = 5
			lv.blocked_cells = [[9,5],[9,4],[4,12],[7,6],[18,13],[23,3],[7,4],[24,8],[9,12],[19,13],[17,10],[10,2],[7,5],[8,6],[6,5],[1,12]]
			lv.paths = [[[0,2],[4,2],[4,6],[10,6],[10,2],[16,2],[16,8],[25,8]],[[0,8],[4,8],[10,8],[16,8],[25,8]],[[0,14],[4,14],[4,10],[10,10],[10,14],[16,14],[16,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 1.0}, {"type": E.NOROVIRUS, "count": 12, "interval": 0.3}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.0}, {"type": E.HIV, "count": 4, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 1.0}, {"type": E.SMALLPOX, "count": 3, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 0.8}, {"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 5, "interval": 0.8}, {"type": E.C_DIFFICILE, "count": 6, "interval": 0.6}, {"type": E.PRION, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 0.8}, {"type": E.SMALLPOX, "count": 3, "interval": 0.8}, {"type": E.RABIES_VIRUS, "count": 6, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.6}, {"type": E.HIV, "count": 5, "interval": 0.6}, {"type": E.PLASMODIUM, "count": 6, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.6}, {"type": E.NECROTIZING_FASCIITIS, "count": 6, "interval": 0.5}, {"type": E.PRION, "count": 5, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 0.6}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.6}, {"type": E.SMALLPOX, "count": 3, "interval": 0.6}, {"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.5}, {"type": E.SUPERBUG, "count": 4, "interval": 0.5}, {"type": E.HIV, "count": 5, "interval": 0.5}, {"type": E.MRSA, "count": 12, "interval": 0.3}]},
			]
		57:
			lv.id = 57; lv.level_name = "Extinction Event"
			lv.starting_gold = 850; lv.starting_lives = 10
			lv.battery_capacity = 1120.0; lv.chapter = 5
			lv.blocked_cells = [[18,3],[9,1],[2,9],[10,12],[5,11],[16,2],[1,10],[10,8],[16,8],[11,3],[2,5],[3,7],[19,11],[22,1],[5,3],[19,5]]
			lv.paths = [[[0,2],[5,2],[5,8],[12,8],[12,2],[19,2],[19,14],[25,14]],[[0,14],[5,14],[5,8],[12,8],[12,14],[19,14],[19,2],[25,2]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.DUST_MITE, "count": 25, "interval": 0.2}, {"type": E.RHINOVIRUS, "count": 15, "interval": 0.3}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 1.0}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.SMALLPOX, "count": 3, "interval": 1.0}, {"type": E.SUPERBUG, "count": 3, "interval": 1.0}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 3, "interval": 0.8}, {"type": E.HIV, "count": 5, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.6}, {"type": E.PRION, "count": 5, "interval": 0.6}, {"type": E.ANTHRAX_SPORE, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.C_DIFFICILE, "count": 6, "interval": 0.5}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}, {"type": E.RABIES_VIRUS, "count": 6, "interval": 0.5}, {"type": E.HOOKWORM, "count": 6, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 0.6}, {"type": E.SMALLPOX, "count": 3, "interval": 0.6}, {"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.6}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.6}, {"type": E.NECROTIZING_FASCIITIS, "count": 6, "interval": 0.5}, {"type": E.HIV, "count": 5, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 4, "interval": 0.6}, {"type": E.SUPERBUG, "count": 4, "interval": 0.6}, {"type": E.PRION, "count": 5, "interval": 0.5}, {"type": E.PLASMODIUM, "count": 6, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.5}, {"type": E.SMALLPOX, "count": 4, "interval": 0.5}, {"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.5}, {"type": E.SUPERBUG, "count": 3, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.5}, {"type": E.BUBONIC_PLAGUE, "count": 4, "interval": 0.5}, {"type": E.SUPERBUG, "count": 4, "interval": 0.5}, {"type": E.HIV, "count": 6, "interval": 0.4}, {"type": E.MRSA, "count": 10, "interval": 0.3}]},
			]
		58:
			lv.id = 58; lv.level_name = "Ground Zero"
			lv.starting_gold = 900; lv.starting_lives = 9
			lv.battery_capacity = 1140.0; lv.chapter = 5
			lv.blocked_cells = [[3,4],[4,9],[14,10],[20,13],[20,4],[17,7],[15,15],[15,5],[19,7],[10,10],[20,1],[20,12],[4,13],[7,11],[7,5],[22,2],[6,4],[6,9],[3,3]]
			lv.paths = [[[0,2],[4,2],[4,6],[9,6],[9,2],[14,2],[14,10],[20,10],[20,2],[25,2]],[[0,8],[4,8],[9,8],[14,8],[14,10],[20,10],[25,10]],[[0,14],[4,14],[4,10],[9,10],[9,14],[14,14],[14,10],[20,10],[20,14],[25,14]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.NOROVIRUS, "count": 15, "interval": 0.3}]},
				{"delay": 3.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}, {"type": E.MRSA, "count": 8, "interval": 0.4}]},
				{"delay": 3.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 0.8}, {"type": E.SMALLPOX, "count": 3, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.6}, {"type": E.HIV, "count": 5, "interval": 0.6}]},
				{"delay": 4.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 6, "interval": 0.5}, {"type": E.PRION, "count": 5, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 5, "interval": 0.6}, {"type": E.C_DIFFICILE, "count": 6, "interval": 0.5}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.6}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.6}, {"type": E.RABIES_VIRUS, "count": 6, "interval": 0.5}]},
				{"delay": 5.0, "groups": [{"type": E.SUPERBUG, "count": 4, "interval": 0.6}, {"type": E.SMALLPOX, "count": 4, "interval": 0.6}, {"type": E.PLASMODIUM, "count": 6, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.5}, {"type": E.NECROTIZING_FASCIITIS, "count": 6, "interval": 0.4}, {"type": E.HIV, "count": 6, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.5}, {"type": E.BUBONIC_PLAGUE, "count": 4, "interval": 0.5}, {"type": E.PRION, "count": 5, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 4, "interval": 0.5}, {"type": E.SMALLPOX, "count": 4, "interval": 0.5}, {"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.5}, {"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 4, "interval": 0.4}, {"type": E.BUBONIC_PLAGUE, "count": 4, "interval": 0.4}, {"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.4}, {"type": E.HIV, "count": 6, "interval": 0.4}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 0.6}]},
			]
		59:
			lv.id = 59; lv.level_name = "Omega Strain"
			lv.starting_gold = 950; lv.starting_lives = 8
			lv.battery_capacity = 1160.0; lv.chapter = 5
			lv.blocked_cells = [[1,7],[15,12],[20,8],[10,1],[8,5],[23,5],[23,14],[15,2],[22,4],[9,13],[21,10],[22,13],[7,7],[4,9],[8,11],[5,15],[9,14],[5,2],[2,3],[10,10]]
			lv.paths = [[[0,3],[5,3],[5,8],[11,8],[11,3],[17,3],[17,13],[22,13],[22,8],[25,8]],[[0,13],[5,13],[5,8],[11,8],[11,13],[17,13],[17,3],[22,3],[22,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.PANDEMIC_OMEGA, "count": 1, "interval": 3.0}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 0.8}, {"type": E.SMALLPOX, "count": 3, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.6}, {"type": E.HIV, "count": 5, "interval": 0.6}]},
				{"delay": 4.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 5, "interval": 0.5}, {"type": E.PRION, "count": 5, "interval": 0.6}, {"type": E.ANTHRAX_SPORE, "count": 4, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.PANDEMIC_OMEGA, "count": 1, "interval": 3.0}, {"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.C_DIFFICILE, "count": 6, "interval": 0.5}, {"type": E.RABIES_VIRUS, "count": 6, "interval": 0.5}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 0.8}]},
				{"delay": 5.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 4, "interval": 0.6}, {"type": E.SUPERBUG, "count": 4, "interval": 0.6}, {"type": E.PLASMODIUM, "count": 6, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.SMALLPOX, "count": 4, "interval": 0.6}, {"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.5}, {"type": E.HIV, "count": 6, "interval": 0.4}]},
				{"delay": 6.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.5}, {"type": E.NECROTIZING_FASCIITIS, "count": 6, "interval": 0.4}, {"type": E.PRION, "count": 5, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.PANDEMIC_OMEGA, "count": 1, "interval": 3.0}, {"type": E.SUPERBUG, "count": 4, "interval": 0.5}, {"type": E.BUBONIC_PLAGUE, "count": 4, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.PANDEMIC_OMEGA, "count": 2, "interval": 2.5}, {"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.5}, {"type": E.MRSA, "count": 10, "interval": 0.3}, {"type": E.HIV, "count": 6, "interval": 0.4}]},
			]
		60:
			lv.id = 60; lv.level_name = "Pandemic Protocol"
			lv.starting_gold = 1000; lv.starting_lives = 8
			lv.battery_capacity = 1200.0; lv.chapter = 5
			lv.blocked_cells = [[24,14],[19,15],[10,8],[4,8],[23,5],[23,7],[9,9],[18,8],[15,2],[20,1],[14,12],[11,10],[9,1],[3,4],[22,14],[19,10],[1,13],[9,10],[2,13]]
			lv.paths = [[[0,2],[4,2],[4,6],[9,6],[9,2],[14,2],[14,8],[25,8]],[[0,8],[4,8],[9,8],[14,8],[25,8]],[[0,14],[4,14],[4,10],[9,10],[9,14],[14,14],[14,8],[25,8]]]
			lv.waves = [
				{"delay": 3.0, "groups": [{"type": E.RHINOVIRUS, "count": 20, "interval": 0.2}, {"type": E.DUST_MITE, "count": 20, "interval": 0.2}, {"type": E.E_COLI, "count": 15, "interval": 0.3}]},
				{"delay": 3.0, "groups": [{"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.8}, {"type": E.BUBONIC_PLAGUE, "count": 3, "interval": 0.8}, {"type": E.MRSA, "count": 8, "interval": 0.3}]},
				{"delay": 3.0, "groups": [{"type": E.SUPERBUG, "count": 3, "interval": 0.8}, {"type": E.SMALLPOX, "count": 3, "interval": 0.8}, {"type": E.BIOFILM_COLONY, "count": 3, "interval": 0.8}]},
				{"delay": 4.0, "groups": [{"type": E.HIV, "count": 5, "interval": 0.6}, {"type": E.NECROTIZING_FASCIITIS, "count": 6, "interval": 0.5}, {"type": E.PRION, "count": 5, "interval": 0.6}]},
				{"delay": 4.0, "groups": [{"type": E.ANTHRAX_SPORE, "count": 5, "interval": 0.6}, {"type": E.C_DIFFICILE, "count": 6, "interval": 0.5}, {"type": E.RABIES_VIRUS, "count": 6, "interval": 0.5}]},
				{"delay": 4.0, "groups": [{"type": E.PANDEMIC_OMEGA, "count": 1, "interval": 3.0}, {"type": E.EBOLA_VIRUS, "count": 3, "interval": 0.6}, {"type": E.TUBERCULOSIS, "count": 4, "interval": 0.6}]},
				{"delay": 5.0, "groups": [{"type": E.BUBONIC_PLAGUE, "count": 4, "interval": 0.5}, {"type": E.SUPERBUG, "count": 4, "interval": 0.5}, {"type": E.PLASMODIUM, "count": 6, "interval": 0.4}]},
				{"delay": 5.0, "groups": [{"type": E.SMALLPOX, "count": 4, "interval": 0.5}, {"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.5}, {"type": E.HOOKWORM, "count": 6, "interval": 0.4}]},
				{"delay": 5.0, "groups": [{"type": E.PANDEMIC_OMEGA, "count": 1, "interval": 3.0}, {"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.5}, {"type": E.HIV, "count": 6, "interval": 0.4}]},
				{"delay": 6.0, "groups": [{"type": E.NECROTIZING_FASCIITIS, "count": 6, "interval": 0.4}, {"type": E.PRION, "count": 6, "interval": 0.4}, {"type": E.ANTHRAX_SPORE, "count": 5, "interval": 0.5}]},
				{"delay": 6.0, "groups": [{"type": E.SUPERBUG, "count": 4, "interval": 0.4}, {"type": E.BUBONIC_PLAGUE, "count": 4, "interval": 0.4}, {"type": E.SMALLPOX, "count": 4, "interval": 0.4}, {"type": E.BIOFILM_COLONY, "count": 4, "interval": 0.4}]},
				{"delay": 6.0, "groups": [{"type": E.PANDEMIC_OMEGA, "count": 2, "interval": 2.0}, {"type": E.EBOLA_VIRUS, "count": 4, "interval": 0.4}, {"type": E.SUPERBUG, "count": 4, "interval": 0.4}, {"type": E.HIV, "count": 6, "interval": 0.3}, {"type": E.MRSA, "count": 12, "interval": 0.2}]},
			]
		_:
			if level_num >= 61 and level_num <= 100:
				var gen := preload("res://scripts/data/level_db_gen.gd")
				return gen.get_level(level_num)
			push_warning("Unknown level: %d" % level_num)
	return lv
