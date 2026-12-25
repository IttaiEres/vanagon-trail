extends Node2D

const Story = preload("res://story.gd")
const W = 1152
const H = 648
const INK = Color("#23382f")
const PAPER = Color("#f7edcf")
const GOLD = Color("#cda16a")
const CREAM = Color("#fff5df")
const MOSS = Color("#366452")
const RUST = Color("#a85341")
const ROAD_BG = preload("res://assets/OregonTrailBG.png")
const TREES_BG = preload("res://assets/felled_trees.png")
const FLOWERS = preload("res://assets/flowers.png")
const SPRITES = {
	"Hannah": ["Hannah_base.png",13,21,26],
	"Matt": ["Matt_base.png",13,20,26],
	"Rich": ["Rich_base.png",13,20,26],
	"Kim": ["Kim_base.png",13,20,26],
	"Ittai": ["Ittai.png",9,10,54],
	"MattAction": ["Matt_action.png",6,4,6],
	"RichAction": ["Rich_action.png",6,4,6]
}
const HOLIDAY_SPRITES = {
	"Hannah": preload("res://assets/HannahChristmas.png"),
	"Matt": preload("res://assets/MattChristmas.png"),
	"Rich": preload("res://assets/Rich_Christmas.png"),
	"Kim": preload("res://assets/KimChristmas.png")
}
const CHRISTMAS_TRACK_PATH = "res://assets/finale_christmas.mp3"
const STAR_TRACK = "chapter_star.mp3"
var base_textures: Dictionary = {}
var chapter := -1
var line_index := 0
var step := 0
var mode := "title"
var finish := "honey"
var palette := "rose"
var morale := 3
var delay_minutes := 0
var action_count := 0
var removed := 0
var built := 0
var stocked := 0
var flower_ready := false
var flowers_placed := false
var status_text := ""
var branch_line := ""
var speaker := ""
var travel_motion := 0.0
var elapsed := 0.0
var muted := false
var actor_nodes: Dictionary = {}
var ui: CanvasLayer
var page: Control
var tag_label: Label
var location_label: Label
var stats: Label
var route_progress: Label
var speaker_label: Label
var dialogue: Label
var prompt: Label
var action_button: Button
var second_button: Button
var mute_button: Button
var final_sound_button: Button
var title_overlay: Control
var completion_overlay: Control
var sfx: AudioStreamPlayer
var finale_music: AudioStreamPlayer
var finale_applause_pending := false
var text_reveal := 0.0
var active_action := ""
var bg_scene := "road"
var debug_checks := false
var charge := 0.0
var loaded := 0.0
var tow_phase := "crank"
var walk_pos := Vector2(900,390)
var walk_goal := Vector2(-1,-1)
var work_flash := 0.0
var work_facing_left := true
var worker_moving := false
var stock_carrying := false
var pending_finish := false
var current_tool := ""
var tool_sprite: Sprite2D
var tool_textures: Dictionary = {}
const WORK_EFFECTS = ["remove","build","stock","floral"]
const FLORAL_POINTS = [Vector2(960,390),Vector2(350,395)]
const FLORAL_KEYS = ["B","N"]
const FLORAL_NAMES = ["Trim bouquet","Place bouquet"]
const BUILD_TOOLS = ["pencil","saw","hammer","hammer","cloth"]
const BUILD_SOUNDS = ["work_pencil.wav","work_saw.wav","work_hammer.wav","work_hammer.wav","work_cloth.wav"]
const BUILD_TIMES = [0.43,0.9,0.67,0.67,0.85]
const STOCK_KEYS = ["J","L","K","F"]
const STOCK_ITEMS = ["Denim & corduroy","Vintage dresses","Accessories","Price tags & sign"]
const STOCK_PLACE = ["Hang denim","Hang dresses","Arrange accessories","Decorate van"]
const STOCK_TOOLS = ["denim","dress","bag","tags"]
const STOCK_PICK_POINTS = [Vector2(700,390),Vector2(805,390),Vector2(910,390),Vector2(1015,390)]
const STOCK_DROP_POINTS = [Vector2(250,395),Vector2(340,395),Vector2(205,395),Vector2(390,395)]
var reward_overlay: Control
var reward_photos: Array[Texture2D] = []
const REWARD_BEATS = [0,1,6]
const REWARD_TITLES = ["ON THE ROAD TO OREGON","THE GREAT UN-CAMPERING","THE CHRISTMAS MIRACLE"]
const REWARD_BUTTONS = ["ARRIVE IN OREGON","VISIT RICH & KIM","THE GRAND OPENING"]
const REMOVE_KEYS = ["U","I","O","P"]
const REMOVE_NAMES = ["Seat & bed","Sink & stove","Cabinet","Fridge"]
const REMOVE_POINTS = [Vector2(160,395),Vector2(245,395),Vector2(330,395),Vector2(415,395)]
const BUILD_KEYS = ["T","C","V","R","F"]
const BUILD_NAMES = ["Trace template","Cut panels","Fit drawers","Mount rail","Apply finish"]
const BUILD_POINTS = [Vector2(770,370),Vector2(965,370),Vector2(230,395),Vector2(360,395),Vector2(175,395)]

func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	make_actors()
	tool_sprite = Sprite2D.new()
	tool_sprite.z_index = 6
	tool_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	tool_sprite.scale = Vector2(0.75,0.75)
	tool_sprite.hide()
	for name in ["pencil","saw","hammer","cloth","denim","dress","bag","flowers","lavender","tags","wrench"]:
		tool_textures[name]=load("res://assets/tools/"+name+".svg")
	add_child(tool_sprite)
	make_ui()
	sfx = AudioStreamPlayer.new()
	sfx.volume_db = -18
	add_child(sfx)
	sfx.finished.connect(on_sfx_finished)
	finale_music = AudioStreamPlayer.new()
	if ResourceLoader.exists(CHRISTMAS_TRACK_PATH):
		finale_music.stream = load(CHRISTMAS_TRACK_PATH)
	finale_music.volume_db = -15
	add_child(finale_music)
	if "--self-test" in OS.get_cmdline_user_args():
		debug_checks = true
		call_deferred("self_test")
	else:
		show_title()

func make_actors() -> void:
	for name in SPRITES:
		var data: Array = SPRITES[name]
		var s := Sprite2D.new()
		s.texture = load("res://assets/"+str(data[0]))
		base_textures[name] = s.texture
		s.hframes = data[1]
		s.vframes = data[2]
		s.frame = data[3]
		s.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		s.scale = Vector2(2.4, 2.4) if name != "Ittai" else Vector2(2.2, 2.2)
		s.z_index = 3
		add_child(s)
		actor_nodes[name] = s

func make_panel(parent: Node, rect: Rect2, color: Color, edge: Color=GOLD, radius: int=10) -> Panel:
	var p := Panel.new()
	p.position = rect.position
	p.size = rect.size
	var box := StyleBoxFlat.new()
	box.bg_color = color
	box.border_color = edge
	box.set_border_width_all(2)
	box.set_corner_radius_all(radius)
	p.add_theme_stylebox_override("panel",box)
	parent.add_child(p)
	return p

func make_label(parent: Node, pos: Vector2, dims: Vector2, font: int, color: Color, content: String="", align: int=HORIZONTAL_ALIGNMENT_LEFT) -> Label:
	var l := Label.new()
	l.position = pos
	l.size = dims
	l.text = content
	l.add_theme_font_size_override("font_size",font)
	l.add_theme_color_override("font_color",color)
	l.horizontal_alignment = align
	l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(l)
	return l

func make_button(parent: Node, pos: Vector2, dims: Vector2, label: String, pressed_fn: Callable) -> Button:
	var b := Button.new()
	b.text = label
	b.position = pos
	b.size = dims
	b.focus_mode = Control.FOCUS_NONE
	b.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	b.add_theme_font_size_override("font_size",17)
	b.add_theme_color_override("font_color",CREAM)
	b.add_theme_color_override("font_hover_color",CREAM)
	for state in ["normal","hover","pressed","disabled"]:
		var box := StyleBoxFlat.new()
		box.bg_color = MOSS if state=="normal" else (Color("#467a64") if state=="hover" else Color("#273b33"))
		box.border_color = GOLD
		box.set_border_width_all(2)
		box.set_corner_radius_all(7)
		b.add_theme_stylebox_override(state,box)
	b.pressed.connect(pressed_fn)
	parent.add_child(b)
	return b

func make_ui() -> void:
	ui = CanvasLayer.new()
	add_child(ui)
	page = Control.new()
	page.size = Vector2(W,H)
	page.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(page)
	make_panel(page,Rect2(12,10,1128,75),INK)
	tag_label = make_label(page,Vector2(30,15),Vector2(500,25),16,GOLD)
	location_label = make_label(page,Vector2(30,39),Vector2(650,36),25,CREAM)
	stats = make_label(page,Vector2(680,17),Vector2(313,25),18,CREAM,"Morley Family Christmas 2026",HORIZONTAL_ALIGNMENT_CENTER)
	# Place little pixel-art stars immediately beside the centered holiday greeting.
	var banner_width := stats.get_theme_font("font").get_string_size(stats.text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x
	var banner_center := stats.position.x+stats.size.x/2.0
	var banner_star: Texture2D = load("res://assets/tools/christmas_star.svg")
	for side in [-1,1]:
		var star := TextureRect.new()
		star.texture = banner_star
		star.position = Vector2(banner_center+side*(banner_width/2.0+16.0)-9.0,20)
		star.size = Vector2(18,18)
		star.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		star.texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
		star.mouse_filter = Control.MOUSE_FILTER_IGNORE
		page.add_child(star)
	route_progress = make_label(page,Vector2(660,42),Vector2(355,28),17,GOLD,"",HORIZONTAL_ALIGNMENT_RIGHT)
	mute_button = make_button(page,Vector2(1028,25),Vector2(96,42),"Sound: on",toggle_sound)
	mute_button.add_theme_font_size_override("font_size",14)
	make_panel(page,Rect2(12,442,1128,194),INK)
	speaker_label = make_label(page,Vector2(35,449),Vector2(1060,30),21,GOLD)
	dialogue = make_label(page,Vector2(35,483),Vector2(1080,63),21,CREAM)
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue.vertical_alignment = VERTICAL_ALIGNMENT_TOP
	prompt = make_label(page,Vector2(35,548),Vector2(1060,26),16,GOLD)
	action_button = make_button(page,Vector2(35,582),Vector2(515,42),"Next",advance)
	second_button = make_button(page,Vector2(565,582),Vector2(540,42),"Second",func(): choose(1))
	var key_hint := make_label(page,Vector2(615,584),Vector2(490,38),15,PAPER,"Space to advance  •  Click or use the shown key",HORIZONTAL_ALIGNMENT_RIGHT)
	key_hint.name = "KeyHint"

	title_overlay = Control.new()
	title_overlay.size = Vector2(W,H)
	title_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(title_overlay)
	make_panel(title_overlay,Rect2(60,45,1032,205),Color("#203b33"))
	make_label(title_overlay,Vector2(90,57),Vector2(970,28),18,GOLD,"A MORLEY FAMILY ADVENTURE  •  1985 WESTFALIA",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(title_overlay,Vector2(90,87),Vector2(970,70),56,CREAM,"THE VANAGON TRAIL",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(title_overlay,Vector2(90,158),Vector2(970,35),24,CREAM,"An old van. A long drive. A very ambitious makeover.",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(title_overlay,Vector2(90,199),Vector2(970,35),19,GOLD,"Destination: Rogue Valley  •  LONELY HEARTS VINTAGE",HORIZONTAL_ALIGNMENT_CENTER)
	make_panel(title_overlay,Rect2(60,472,1032,145),INK)
	make_label(title_overlay,Vector2(85,480),Vector2(982,44),18,PAPER,"Space advances dialogue. Use WASD / arrow keys, action keys, or click.",HORIZONTAL_ALIGNMENT_CENTER)
	make_button(title_overlay,Vector2(362,538),Vector2(428,55),"HIT THE ROAD  [ ENTER ]",start_game)
	make_label(title_overlay,Vector2(72,596),Vector2(1008,18),14,GOLD,"A Christmas 2026 adventure • Made with love, questionable horsepower, and sawdust.",HORIZONTAL_ALIGNMENT_CENTER)
	completion_overlay = Control.new()
	completion_overlay.size = Vector2(W,H)
	completion_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(completion_overlay)
	completion_overlay.hide()
	reward_overlay = Control.new()
	reward_overlay.size = Vector2(W,H)
	reward_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ui.add_child(reward_overlay)
	reward_overlay.hide()
	for i in range(1,5):
		reward_photos.append(load("res://assets/reward_ch%d.jpg" % i))

func toggle_sound() -> void:
	muted = not muted
	mute_button.text = "Sound: off" if muted else "Sound: on"
	if is_instance_valid(final_sound_button): final_sound_button.text = mute_button.text
	if muted:
		sfx.stop()
		finale_applause_pending = false
		if finale_music.playing: finale_music.stream_paused = true
	elif bg_scene=="opening":
		if finale_music.playing: finale_music.stream_paused = false
		else: start_finale_music()

func start_finale_music() -> void:
	if finale_music.stream != null and not muted and not debug_checks and not finale_music.playing:
		finale_music.play()

func on_sfx_finished() -> void:
	if mode=="end" and finale_applause_pending:
		finale_applause_pending = false
		play_sfx("finale_applause.wav")


func play_sfx(file: String) -> void:
	if muted or debug_checks:
		return
	sfx.stop()
	if ResourceLoader.exists("res://assets/"+file):
		sfx.volume_db = -7 if file.begins_with("engine_") else (-8 if file==STAR_TRACK else (-10 if file.ends_with(".wav") else -18))
		sfx.stream = load("res://assets/"+file)
		sfx.play()

func show_title() -> void:
	if sfx != null: sfx.stop()
	if finale_music != null: finale_music.stop()
	finale_applause_pending = false
	chapter = -1
	mode = "title"
	bg_scene = "road"
	page.hide()
	completion_overlay.hide()
	reward_overlay.hide()
	title_overlay.show()
	place_actors()
	queue_redraw()

func start_game() -> void:
	finale_music.stop()
	finale_applause_pending = false
	chapter = 0
	line_index = 0
	step = 0
	mode = "talk"
	finish = "honey"
	palette = "rose"
	morale = 3
	delay_minutes = 0
	action_count = 0
	removed = 0
	built = 0
	stocked = 0
	flower_ready = false
	flowers_placed = false
	travel_motion = 0.0
	charge = 0
	loaded = 0
	tow_phase = "crank"
	reward_overlay.hide()
	title_overlay.hide()
	completion_overlay.hide()
	page.show()
	enter_chapter()

func enter_chapter() -> void:
	sfx.stop()
	pending_finish = false
	stock_carrying = false
	current_tool = ""
	mode = "talk"
	line_index = 0
	step = 0
	active_action = ""
	travel_motion = 0.0
	bg_scene = Story.CHAPTERS[chapter]["scene"]
	if bg_scene=="opening": start_finale_music()
	else: finale_music.stop()
	walk_pos = Vector2(895,390)
	walk_goal = Vector2(-1,-1)
	work_flash = 0.0
	speaker = ""
	place_actors()
	show_line()
	refresh_header()

func show_line() -> void:
	sfx.stop()
	var data: Dictionary = Story.CHAPTERS[chapter]
	var entry: Array = data["lines"][line_index]
	speaker = entry[0]
	speaker_label.text = speaker.to_upper()
	dialogue.text = entry[1]
	dialogue.visible_characters = 0 if not debug_checks else -1
	text_reveal = 0
	prompt.text = "%d / %d  ·  Story dialogue" % [line_index+1,data["lines"].size()]
	action_button.text = "Continue  [ SPACE ]"
	action_button.show()
	second_button.hide()
	page.get_node("KeyHint").show()
	place_actors()
	if speaker == "Horse with no name":
		play_sfx("zebra.mp3")
	queue_redraw()

func refresh_header() -> void:
	var data: Dictionary = Story.CHAPTERS[chapter]
	tag_label.text = data["tag"]
	location_label.text = data["location"]
	stats.text = "Morley Family Christmas 2026"
	var number := 1 if chapter == 0 else (2 if chapter == 1 else (4 if chapter == Story.CHAPTERS.size()-1 else 3))
	route_progress.text = "CHAPTER  %d / 4" % number
	queue_redraw()

func advance() -> void:
	match mode:
		"title": start_game()
		"talk":
			if dialogue.visible_characters != -1 and dialogue.visible_characters < dialogue.text.length():
				dialogue.visible_characters = -1
				return
			line_index += 1
			if line_index >= Story.CHAPTERS[chapter]["lines"].size(): setup_task()
			else: show_line()
		"action": do_action()
		"choice": choose(0)
		"branch", "task_done": next_chapter()
		"reward": leave_reward()
		"end": start_game()

func setup_task() -> void:
	sfx.stop()
	var data: Dictionary = Story.CHAPTERS[chapter]
	dialogue.visible_characters = -1
	step = 0
	action_button.show()
	if data.has("choices"):
		mode = "choice"
		speaker_label.text = "CHOOSE THE NEXT STEP"
		dialogue.text = "What should the crew do?"
		prompt.text = "Choose 1 or 2  ·  Both routes continue the story"
		action_button.text = "1  •  "+data["choices"][0][0]
		second_button.text = "2  •  "+data["choices"][1][0]
		second_button.show()
		page.get_node("KeyHint").hide()
	else:
		mode = "action"
		active_action = data["effect"]
		speaker_label.text = "YOUR TURN"
		dialogue.text = "Ready? "+data["verb"]+"."
		action_button.text = "%s  [ %s ]" % [data["verb"],data["key"]]
		if active_action == "tow":
			tow_phase = "crank"
			charge = 0
			loaded = 0
			dialogue.text = "Turn the key and see what happens!"
		elif active_action in WORK_EFFECTS:
			walk_pos = Vector2(535,390) if active_action=="stock" else (Vector2(1070,390) if active_action=="floral" else Vector2(850,390))
			walk_goal = Vector2(-1,-1)
			dialogue.text = "Walk to the highlighted item, pick it up, then carry it to the van." if active_action=="stock" else ("Walk Kim to the bouquet, trim the stems, then bring it to the van." if active_action=="floral" else "Walk to the highlighted station, then use its tool key.")
		update_task_prompt()
		second_button.hide()
		page.get_node("KeyHint").visible = not active_action in ["tow","remove","build","stock","floral"]
	place_actors()
	queue_redraw()

func flower_tool() -> String:
	return "flowers" if palette=="rose" else "lavender"

func work_point() -> Vector2:
	if active_action=="floral": return FLORAL_POINTS[mini(step,1)]
	if active_action=="stock":
		return STOCK_DROP_POINTS[mini(step,3)] if stock_carrying else STOCK_PICK_POINTS[mini(step,3)]
	return REMOVE_POINTS[mini(step,3)] if active_action=="remove" else BUILD_POINTS[mini(step,4)]

func work_keys() -> Array:
	if active_action=="floral": return FLORAL_KEYS
	return REMOVE_KEYS if active_action=="remove" else (BUILD_KEYS if active_action=="build" else STOCK_KEYS)

func work_names() -> Array:
	if active_action=="floral": return FLORAL_NAMES
	if active_action=="stock":
		if stock_carrying: return STOCK_PLACE
		return ["Collect denim","Collect dresses","Collect accessories","Collect tags & sign"]
	return REMOVE_NAMES if active_action=="remove" else BUILD_NAMES

func near_station() -> bool:
	return walk_pos.distance_to(work_point()) < 42.0

func update_task_prompt() -> void:
	var data: Dictionary = Story.CHAPTERS[chapter]
	if active_action == "tow":
		match tow_phase:
			"crank":
				prompt.text = "IGNITION  •  Press H or click Turn key"
				action_button.text = "Turn the key  [ H ]"
			"charge":
				prompt.text = "HORSE POWER  %d%%  •  Tap J repeatedly before the charge fades" % int(charge)
				action_button.text = "Jump-start with horse power!  [ J ]"
			"ignite":
				prompt.text = "BATTERY FULL  •  Turn the key again"
				action_button.text = "Start the van  [ H ]"
			"load":
				prompt.text = "TRAILER LOADED  %d%%  •  Hold G / Right or click to inch forward" % int(loaded)
				action_button.text = "Drive up the trailer  [ G ]"
	elif active_action in WORK_EFFECTS:
		if work_flash>0 or pending_finish:
			prompt.text = "Finishing the current action…"
			action_button.text = "Working…"
			return
		var keys: Array = work_keys()
		var names: Array = work_names()
		prompt.text = ("%s %d/%d  •  WASD / arrows or click to walk • Click target or use key when near" % [("PLACE" if stock_carrying else "COLLECT") if active_action=="stock" else "STATION",step+1,keys.size()])
		action_button.text = "%s  [ %s ]" % [names[step],keys[step]] if near_station() else "Walk to "+names[step]+"  [ CLICK ]"
	else:
		prompt.text = "TASK PROGRESS  %d / %d" % [step,data["items"].size()]

func finish_task() -> void:
	if active_action in WORK_EFFECTS or active_action=="tow": sfx.stop()
	pending_finish = false
	work_flash = 0
	current_tool = ""
	mode = "task_done"
	active_action = ""
	speaker_label.text = "CHECKPOINT COMPLETE"
	action_button.text = "Onward!  [ SPACE ]"
	page.get_node("KeyHint").show()
	morale = mini(morale+1,5)
	refresh_header()
	place_actors()

func do_tow() -> void:
	var items: Array = Story.CHAPTERS[chapter]["items"]
	match tow_phase:
		"crank":
			step += 1
			dialogue.text = items[step-1]
			play_sfx("engine_crank.wav" if step==1 else "engine_crank2.wav")
			if step == 2:
				tow_phase = "charge"
				dialogue.text += " Tap J repeatedly to fill the battery."
		"charge":
			charge = minf(100,charge+12)
			if charge >= 100:
				tow_phase = "ignite"
				dialogue.text = "Full charge! The horse has invented renewable automotive energy."
				play_sfx("zebra.mp3")
		"ignite":
			tow_phase = "load"
			step = 3
			dialogue.text = items[2]+" Ease the Westy up the ramp."
			play_sfx("engine_ignition.wav")
		"load":
			loaded = minf(100,loaded+12.5)
			if loaded >= 100:
				step = 4
				dialogue.text = items[3]
				finish_task()
				prompt.text = "CHAPTER 1 COMPLETE  •  Collect your postcard!"
				action_button.text = "Collect your reward  [ SPACE ]"
				return
	action_count += 1
	update_task_prompt()
	place_actors()
	queue_redraw()

func begin_work(file: String, tool: String, duration: float) -> void:
	work_flash = duration
	current_tool = tool
	worker_moving = false
	walk_goal = Vector2(-1,-1)
	play_sfx(file)

func complete_work() -> void:
	sfx.stop()
	work_flash = 0
	current_tool = ""
	if pending_finish:
		finish_task()
		prompt.text = "CHAPTER 2 COMPLETE  •  Camper parts resold for $0" if chapter == 1 else "TASK COMPLETE"
	else:
		update_task_prompt()
	place_actors()
	queue_redraw()

func do_action() -> void:
	if mode != "action": return
	if active_action == "tow":
		do_tow()
		return
	if work_flash>0 or pending_finish: return
	var data: Dictionary = Story.CHAPTERS[chapter]
	var items: Array = data["items"]
	if active_action in WORK_EFFECTS and not near_station():
		walk_goal = work_point()
		dialogue.text = "Walk to the highlighted station. Once close, click it or use the indicated key."
		return
	if active_action=="stock" and not stock_carrying:
		stock_carrying=true
		dialogue.text = "Picked up "+STOCK_ITEMS[step]+". Now carry it to the highlighted spot by the Westy."
		dialogue.visible_characters = -1
		action_count += 1
		begin_work("work_cloth.wav",STOCK_TOOLS[step],0.85)
		update_task_prompt()
		place_actors()
		queue_redraw()
		return
	dialogue.text = items[step]
	dialogue.visible_characters = -1
	step += 1
	action_count += 1
	match active_action:
		"remove":
			removed = step
			if step in [1,3]: begin_work("work_ratchet.wav","wrench",1.30)
			else: begin_work("work_hammer.wav","hammer",0.67)
		"build":
			built = step
			begin_work(BUILD_SOUNDS[step-1],BUILD_TOOLS[step-1],BUILD_TIMES[step-1])
		"floral":
			if step==1:
				flower_ready=true
				dialogue.text = ("Sunflowers" if palette=="rose" else "Lavender")+" trimmed and ready. Carry the bouquet to the Westy."
				begin_work("flower_snip.wav",flower_tool(),1.43)
			else:
				flowers_placed=true
				begin_work("work_cloth.wav",flower_tool(),0.85)
		"stock":
			stocked = step
			stock_carrying=false
			begin_work("stock_hanger.wav" if step<=2 else "work_cloth.wav",STOCK_TOOLS[step-1],0.85)
		"open":
			play_sfx("shop_bell.wav")
	if step == items.size():
		if active_action in WORK_EFFECTS:
			pending_finish=true
		else:
			finish_task()
			prompt.text = "TASK COMPLETE"
	if mode=="action": update_task_prompt()
	place_actors()
	queue_redraw()

func choose(option: int) -> void:
	sfx.stop()
	if mode != "choice": return
	var data: Dictionary = Story.CHAPTERS[chapter]
	var pick: Array = data["choices"][option]
	match pick[2]:
		"snacks":
			delay_minutes += 25
			morale = mini(morale+1,5)
		"careful":
			delay_minutes += 45
		"honey","walnut": finish = pick[2]
		"rose","teal": palette = pick[2]
	mode = "branch"
	speaker_label.text = "GOOD CALL"
	dialogue.text = pick[1]
	dialogue.visible_characters = -1
	prompt.text = pick[0]
	action_button.text = "Continue  [ SPACE ]"
	second_button.hide()
	page.get_node("KeyHint").show()
	refresh_header()

func make_photo(parent: Node, photo_index: int, rect: Rect2) -> void:
	var picture := TextureRect.new()
	picture.texture = reward_photos[photo_index]
	picture.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	picture.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	picture.position = rect.position
	picture.size = rect.size
	picture.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	picture.mouse_filter = Control.MOUSE_FILTER_IGNORE
	parent.add_child(picture)

func show_reward() -> void:
	sfx.stop()
	mode = "reward"
	page.hide()
	reward_overlay.show()
	for child in reward_overlay.get_children(): child.queue_free()
	var n: int = REWARD_BEATS.find(chapter)
	make_panel(reward_overlay,Rect2(65,25,1022,598),INK)
	make_label(reward_overlay,Vector2(90,39),Vector2(972,42),25,GOLD,"CHAPTER %d COMPLETE  •  %s" % [n+1,REWARD_TITLES[n]],HORIZONTAL_ALIGNMENT_CENTER)
	make_photo(reward_overlay,n,Rect2(90,90,972,448))
	make_button(reward_overlay,Vector2(335,551),Vector2(482,53),REWARD_BUTTONS[n]+"  [ SPACE ]",leave_reward)
	play_sfx(STAR_TRACK)
	queue_redraw()

func leave_reward() -> void:
	reward_overlay.hide()
	page.show()
	chapter += 1
	enter_chapter()

func next_chapter() -> void:
	if chapter in REWARD_BEATS:
		show_reward()
		return
	if chapter+1 == Story.CHAPTERS.size():
		show_end()
		return
	chapter += 1
	enter_chapter()

func show_end() -> void:
	sfx.stop()
	mode = "end"
	bg_scene = "opening"
	page.hide()
	completion_overlay.show()
	for child in completion_overlay.get_children(): child.queue_free()
	make_panel(completion_overlay,Rect2(35,23,1082,602),INK)
	make_label(completion_overlay,Vector2(65,32),Vector2(1022,32),18,GOLD,"CHAPTER 4 COMPLETE  /  THE DREAM",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(completion_overlay,Vector2(60,65),Vector2(1032,59),45,CREAM,"LONELY HEARTS VINTAGE",HORIZONTAL_ALIGNMENT_CENTER)
	make_photo(completion_overlay,3,Rect2(60,140,478,464))
	var thanks := make_label(completion_overlay,Vector2(554,146),Vector2(530,103),23,CREAM,"Thank you, Morleys, for the incredible gifts of your time, craftsmanship, and hospitality.",HORIZONTAL_ALIGNMENT_CENTER)
	thanks.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	make_label(completion_overlay,Vector2(560,257),Vector2(520,30),21,GOLD,"MERRY CHRISTMAS 2026!",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(completion_overlay,Vector2(555,300),Vector2(530,26),17,PAPER,"4 camper stations  •  5 carpentry steps  •  4 displays",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(completion_overlay,Vector2(555,329),Vector2(530,23),16,GOLD,"$0 proceeds  •  %s wood  •  %s palette" % [finish.capitalize(),palette.capitalize()],HORIZONTAL_ALIGNMENT_CENTER)
	make_label(completion_overlay,Vector2(555,371),Vector2(530,26),23,CREAM,"Ittai Eres",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(completion_overlay,Vector2(555,399),Vector2(530,22),17,PAPER,"Executive Editor & Producer",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(completion_overlay,Vector2(555,429),Vector2(530,26),23,CREAM,"Moss",HORIZONTAL_ALIGNMENT_CENTER)
	make_label(completion_overlay,Vector2(555,457),Vector2(530,22),17,PAPER,"AI Assistant · Game Development",HORIZONTAL_ALIGNMENT_CENTER)
	make_button(completion_overlay,Vector2(640,497),Vector2(360,40),"PLAY AGAIN  [ ENTER ]",start_game)
	final_sound_button = make_button(completion_overlay,Vector2(640,543),Vector2(360,34),"Sound: off" if muted else "Sound: on",toggle_sound)
	make_label(completion_overlay,Vector2(550,581),Vector2(540,20),11,GOLD,"Sounds: iainmccurdy, JoelAudio, kastwey (CC BY 4.0) • Full credits in Asset Credits",HORIZONTAL_ALIGNMENT_CENTER)
	place_actors()
	finale_applause_pending = not muted and not debug_checks
	play_sfx(STAR_TRACK)
	queue_redraw()

func handle_work_click(point: Vector2) -> void:
	if work_flash>0 or pending_finish: return
	if point.distance_to(work_point())<68 or Rect2(work_point()-Vector2(95,107),Vector2(190,30)).has_point(point):
		if near_station():
			do_action()
		else:
			walk_goal = work_point()
	else:
		walk_goal = Vector2(clampf(point.x,60,1080),clampf(point.y,350,407))

func _input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if mode=="action" and active_action in WORK_EFFECTS:
			var point := get_global_mouse_position()
			if point.y>85 and point.y<440:
				handle_work_click(point)
				get_viewport().set_input_as_handled()
		return
	if not event is InputEventKey or not event.pressed or event.echo: return
	var key: int = event.physical_keycode if event.physical_keycode != 0 else event.keycode
	if key == KEY_M:
		toggle_sound()
		return
	if mode in ["title","end"] and (key == KEY_ENTER or key == KEY_SPACE):
		start_game()
	elif mode == "choice":
		if key == KEY_1 or key == KEY_KP_1: choose(0)
		elif key == KEY_2 or key == KEY_KP_2: choose(1)
	elif mode == "action":
		if active_action == "tow":
			var required := KEY_J if tow_phase == "charge" else (KEY_G if tow_phase == "load" else KEY_H)
			if key == required: do_action()
		elif active_action in WORK_EFFECTS:
			if work_flash>0 or pending_finish: return
			var keys: Array = work_keys()
			if key == keys[step].unicode_at(0):
				if near_station(): do_action()
				else:
					dialogue.text = "Get closer to the yellow station before picking up or placing the item!" if active_action=="stock" else "Get closer to the yellow station before using your tool!"
		elif key == Story.CHAPTERS[chapter]["key"].unicode_at(0) or key == KEY_SPACE:
			do_action()
	elif key == KEY_SPACE or key == KEY_ENTER:
		advance()
	else: return
	get_viewport().set_input_as_handled()

func _process(delta: float) -> void:
	elapsed += delta
	if mode == "talk" and dialogue.visible_characters >= 0:
		text_reveal += delta*62.0
		dialogue.visible_characters = mini(int(text_reveal),dialogue.text.length())
		if dialogue.visible_characters >= dialogue.text.length(): dialogue.visible_characters = -1
	if mode=="action" and active_action=="tow":
		if tow_phase=="charge":
			charge=maxf(0,charge-delta*4.5)
			update_task_prompt()
		elif tow_phase=="load" and (Input.is_physical_key_pressed(KEY_G) or Input.is_physical_key_pressed(KEY_RIGHT)):
			loaded=minf(100,loaded+delta*31)
			if loaded>=100: do_tow()
			else:
				update_task_prompt()
				place_actors()
		queue_redraw()
	if mode=="action" and active_action in WORK_EFFECTS:
		if work_flash>0:
			work_flash=maxf(0,work_flash-delta)
			if work_flash<=0: complete_work()
			else:
				place_actors()
				queue_redraw()
			animate_actors()
			return
		var velocity := Vector2.ZERO
		if Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_LEFT): velocity.x-=1
		if Input.is_physical_key_pressed(KEY_D) or Input.is_physical_key_pressed(KEY_RIGHT): velocity.x+=1
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_UP): velocity.y-=1
		if Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_DOWN): velocity.y+=1
		var old := walk_pos
		if velocity!=Vector2.ZERO:
			walk_goal=Vector2(-1,-1)
			walk_pos+=velocity.normalized()*delta*295.0
		elif walk_goal.x>=0:
			walk_pos=walk_pos.move_toward(walk_goal,delta*295)
			if walk_pos.distance_to(walk_goal)<1.0: walk_goal=Vector2(-1,-1)
		walk_pos=Vector2(clampf(walk_pos.x,60,1080),clampf(walk_pos.y,350,407))
		worker_moving=walk_pos.distance_to(old)>0.1
		if absf(walk_pos.x-old.x)>0.1: work_facing_left=walk_pos.x<old.x
		place_actors()
		update_task_prompt()
		queue_redraw()
	animate_actors()

func place_actors() -> void:
	var xs := {"Hannah":650,"Matt":770,"Rich":895,"Kim":1020,"Ittai":525}
	var cast: Array = ["Hannah","Matt","Rich","Kim","Ittai"]
	if bg_scene=="tow" and mode!="title":
		cast = ["Hannah","Ittai"]
		xs["Hannah"] = 430
		xs["Ittai"] = 310
	elif bg_scene=="garage":
		cast = ["Hannah","Matt"]
		xs["Hannah"] = 1060
	elif bg_scene in ["build","style"]:
		cast = ["Hannah","Rich","Kim"]
		xs["Hannah"] = 585
		xs["Kim"] = 1070
		if active_action=="floral":
			xs["Rich"]=650
		if active_action=="stock":
			xs["Rich"]=650
			xs["Kim"]=1090
	for name in actor_nodes:
		var sprite: Sprite2D = actor_nodes[name]
		sprite.visible = name in cast
		var holiday: bool = bg_scene=="opening" and HOLIDAY_SPRITES.has(name)
		var wanted: Texture2D = HOLIDAY_SPRITES[name] if holiday else base_textures[name]
		if sprite.texture != wanted:
			sprite.texture = wanted
			sprite.hframes = 13 if holiday else SPRITES[name][1]
			sprite.vframes = 4 if holiday else SPRITES[name][2]
			sprite.frame = 13 if holiday else SPRITES[name][3]
		sprite.position = Vector2(xs.get(name,900),354)
		sprite.flip_h=false
		sprite.scale=Vector2(2.4,2.4) if name!="Ittai" else Vector2(2.2,2.2)
	if bg_scene=="tow" and mode=="action" and tow_phase=="load":
		var driver: Sprite2D=actor_nodes["Hannah"]
		driver.scale=Vector2(0.62,0.62)
		driver.position=Vector2(lerpf(63,624,loaded/100.0)+240,lerpf(259,173,clampf((loaded/100.0-0.05)*1.4,0,1))+58)
	if mode=="action" and active_action in WORK_EFFECTS:
		var worker := "Matt" if active_action=="remove" else ("Rich" if active_action=="build" else ("Kim" if active_action=="floral" else "Hannah"))
		var sprite: Sprite2D=actor_nodes[worker]
		sprite.position=walk_pos-Vector2(0,28)
		sprite.flip_h=false
		if active_action=="remove" and work_flash>0 and current_tool=="hammer":
			sprite.visible=false
			var action: Sprite2D=actor_nodes["MattAction"]
			action.visible=true
			action.position=walk_pos-Vector2(0,28)
			action.flip_h=not work_facing_left
		var display_tool := current_tool
		if active_action=="stock" and stock_carrying: display_tool=STOCK_TOOLS[mini(step,3)]
		if active_action=="floral" and flower_ready and not flowers_placed: display_tool=flower_tool()
		if display_tool!="" and (active_action!="remove" or display_tool=="wrench"):
			tool_sprite.texture=tool_textures[display_tool]
			tool_sprite.position=sprite.position+Vector2(-26 if work_facing_left else 26,9)
			tool_sprite.rotation=sin(elapsed*20.0)*0.18 if work_flash>0 else 0.0
			tool_sprite.flip_h=not work_facing_left
			tool_sprite.show()
		else: tool_sprite.hide()
	else:
		tool_sprite.hide()

func animate_actors() -> void:
	var frame := int(elapsed*3.0)%3
	for name in actor_nodes:
		var s: Sprite2D = actor_nodes[name]
		if not s.visible: continue
		if name=="Ittai":
			s.frame = [54,55,56][frame]
		elif bg_scene=="opening" and HOLIDAY_SPRITES.has(name):
			s.frame = [13,14,15][frame] if mode=="talk" and speaker==name else 13
		elif name.ends_with("Action"):
			s.frame = [6,7,8][int(elapsed*10)%3]
		elif mode=="action" and ((active_action=="remove" and name=="Matt") or (active_action=="build" and name=="Rich") or (active_action=="stock" and name=="Hannah") or (active_action=="floral" and name=="Kim")):
			s.frame = (65 if work_facing_left else 91)+(1+int(elapsed*12)%7) if worker_moving else (65 if work_facing_left else 91)
		elif (speaker==name or (name=="Ittai" and speaker=="Horse with no name")) and mode=="talk":
			s.frame = [26,27,28][frame]
		else:
			s.frame = 26

func _draw() -> void:
	draw_rect(Rect2(0,0,W,H),INK)
	if mode=="title":
		draw_texture_rect(ROAD_BG,Rect2(0,0,W,648),false)
		draw_rect(Rect2(0,250,W,215),Color("#ddd3a2"))
		draw_road(300, 135)
		draw_van(Vector2(53,275), 1.06, false)
	else:
		draw_scene()
		if bg_scene=="tow":
			draw_tow_truck()
			var t:=loaded/100.0
			var van_x:=lerpf(63,624,t)
			var van_y:=lerpf(259,173,clampf((t-0.05)*1.4,0,1))
			draw_van(Vector2(van_x,van_y),0.78,false)
			if mode=="action" and tow_phase in ["charge","ignite","load"]:
				draw_meter()
		else:
			draw_van(Vector2(74,240),1.05,bg_scene in ["garage","build","style","opening"])
			if mode=="action" and active_action in WORK_EFFECTS:
				if active_action=="stock": draw_stock_piles()
				if not pending_finish and work_flash<=0: draw_work_station()
	draw_rect(Rect2(0,0,W,10),INK)
	draw_rect(Rect2(0,H-10,W,10),INK)

func draw_scene() -> void:
	if bg_scene=="tow":
		draw_texture_rect(ROAD_BG,Rect2(0,78,W,363),false)
		draw_road(332,109)
		road_sign("I-5 NORTH",Vector2(870,110))
		return
	draw_texture_rect(ROAD_BG,Rect2(0,78,W,363),false)
	if bg_scene=="garage":
		draw_rect(Rect2(0,90,W,352),Color("#7d867f"))
		draw_rect(Rect2(15,103,1119,240),Color("#63736e"))
		for i in range(18):
			draw_line(Vector2(18+i*65,103),Vector2(18+i*65,342),Color("#52635e"),2)
		draw_rect(Rect2(25,143,410,198),INK)
		for i in range(7):
			draw_rect(Rect2(39,151+i*26,382,22),Color("#a8b4ab"))
		draw_rect(Rect2(0,345,W,96),Color("#a5a7a0"))
		draw_line(Vector2(0,407),Vector2(W,407),Color("#727970"),3)
		draw_rect(Rect2(755,198,289,77),Color("#b44e3b"))
		for i in range(4):
			draw_rect(Rect2(766,207+i*15,267,11),Color("#6d352e"))
			draw_rect(Rect2(876,210+i*15,54,3),CREAM)
		draw_rect(Rect2(728,282,345,18),INK)
		draw_rect(Rect2(745,300,15,43),INK)
		draw_rect(Rect2(1040,300,15,43),INK)
		road_sign("MATT'S WORKSHOP",Vector2(520,117))
		draw_parts()
	elif bg_scene in ["build","style"]:
		# Rich's warm, timber-frame shop looks unmistakably different from the mechanic's garage.
		draw_rect(Rect2(0,90,W,352),Color("#d5b988"))
		draw_rect(Rect2(0,97,W,244),Color("#e4cda4"))
		for i in range(11):
			draw_rect(Rect2(i*116,94,12,252),Color("#9c6f49"))
		draw_rect(Rect2(0,94,W,20),Color("#765133"))
		draw_rect(Rect2(44,130,248,95),Color("#604b34"))
		draw_rect(Rect2(52,138,232,79),Color("#8cb2b2"))
		draw_line(Vector2(168,138),Vector2(168,217),Color("#765133"),6)
		draw_rect(Rect2(0,345,W,96),Color("#bb9b69"))
		for i in range(8):
			draw_line(Vector2(i*155,345),Vector2(i*155+48,441),Color("#9e8055"),2)
		road_sign("RICH'S CUSTOM SHOP",Vector2(505,126))
		# Pattern and saw bench
		draw_rect(Rect2(708,232,135,77),Color("#a77b4a"))
		draw_rect(Rect2(720,239,110,60),CREAM)
		draw_polyline(PackedVector2Array([Vector2(728,289),Vector2(733,252),Vector2(767,246),Vector2(810,270),Vector2(817,291)]),RUST,3)
		draw_rect(Rect2(872,286,190,17),Color("#60472d"))
		draw_rect(Rect2(887,303,12,45),Color("#60472d"))
		draw_rect(Rect2(1036,303,12,45),Color("#60472d"))
		draw_rect(Rect2(908,273,118,14),Color("#e6bf80"))
		draw_circle(Vector2(968,268),19,Color("#7e8581"))
		for i in range(8):
			var a:=i*TAU/8.0
			draw_line(Vector2(968,268)+Vector2.from_angle(a)*14,Vector2(968,268)+Vector2.from_angle(a)*21,INK,2)
		draw_rect(Rect2(328,154,112,14),Color("#976942"))
		for i in range(4):
			draw_rect(Rect2(337+i*23,170,12,54),[GOLD,MOSS,RUST,INK][i])
		if active_action=="floral" and not flower_ready:
			draw_texture_rect(tool_textures[flower_tool()],Rect2(930,332,60,60),false)
	else:
		draw_rect(Rect2(0,345,W,96),Color("#9e8a6c"))
		for i in range(10):
			var x:=i*128
			draw_colored_polygon(PackedVector2Array([Vector2(x,109),Vector2(x+87,109),Vector2(x+44,158)]),[RUST,GOLD,MOSS][i%3])
		if flowers_placed:
			draw_texture_rect(tool_textures[flower_tool()],Rect2(925,336,66,66),false)
		road_sign("POP-UP OPEN",Vector2(840,190))
		draw_christmas_tree(Vector2(588,349))
		for idx in range(5):
			var g := Vector2(470+idx*15,351+float(idx%2)*7)
			draw_rect(Rect2(g,Vector2(15,15)),[RUST,GOLD,MOSS,Color("#b36e83"),CREAM][idx])
			draw_rect(Rect2(g+Vector2(6,0),Vector2(3,15)),CREAM)
			draw_rect(Rect2(g+Vector2(0,6),Vector2(15,3)),CREAM)

func draw_christmas_tree(base: Vector2) -> void:
	# Hand-drawn tree in the same chunky, low-resolution style as the Westy.
	draw_rect(Rect2(base+Vector2(-10,-12),Vector2(20,23)),Color("#87573c"))
	var shades := [Color("#275b45"),Color("#34765a"),Color("#42866a")]
	for i in range(3):
		var y := -i*54.0
		var radius := 91.0-i*20.0
		var tip := base+Vector2(0,y-114)
		var bottom := base+Vector2(0,y-12)
		draw_colored_polygon(PackedVector2Array([tip,bottom+Vector2(-radius,0),bottom+Vector2(-radius*0.5,-8),bottom,bottom+Vector2(radius*0.5,-8),bottom+Vector2(radius,0)]),shades[i])
		var strand := PackedVector2Array([bottom+Vector2(-radius*0.68,-21),bottom+Vector2(-radius*0.34,-12),bottom+Vector2(0,-8),bottom+Vector2(radius*0.34,-12),bottom+Vector2(radius*0.68,-21)])
		draw_polyline(strand,GOLD,3)
		for j in range(5):
			var light := strand[j]
			draw_circle(light,5.5,[Color("#cf594c"),Color("#ffdfa0"),Color("#77c3b3")][(j+i)%3])
			draw_circle(light+Vector2(-1.5,-1.5),1.7,CREAM)
	var top := base+Vector2(0,-231)
	var star := PackedVector2Array()
	for i in range(10):
		star.append(top+Vector2.from_angle(-PI/2.0+float(i)*PI/5.0)*(18.0 if i%2==0 else 7.5))
	draw_colored_polygon(star,Color("#ffdfa0"))

func draw_tow_truck() -> void:
	# Long low flatbed, angled loading ramp, dual axles and cab.
	draw_rect(Rect2(460,316,568,15),Color("#37443f"))
	draw_rect(Rect2(480,313,544,5),Color("#bcc2b9"))
	draw_colored_polygon(PackedVector2Array([Vector2(290,408),Vector2(462,316),Vector2(480,323),Vector2(303,415)]),Color("#51625c"))
	for i in range(9):
		var x:=310+i*17
		var y:=398-i*9
		draw_line(Vector2(x,y),Vector2(x+12,y+6),GOLD,2)
	draw_rect(Rect2(1002,258,130,72),Color("#48665b"))
	draw_rect(Rect2(1038,225,85,48),MOSS)
	draw_rect(Rect2(1045,234,66,34),Color("#b0c9c8"))
	draw_rect(Rect2(1118,284,18,16),GOLD)
	for x in [519,578,1008,1091]:
		draw_circle(Vector2(x,342),21,INK)
		draw_circle(Vector2(x,342),10,Color("#8c918b"))
	draw_rect(Rect2(701,366,210,30),INK)
	draw_string(ThemeDB.fallback_font,Vector2(706,387),"60-FOOT TRAILER",HORIZONTAL_ALIGNMENT_CENTER,200,16,CREAM)
	if mode=="action" and tow_phase=="charge":
		draw_line(Vector2(300,355),Vector2(265,335),Color("#c74d42"),4)
		draw_line(Vector2(300,366),Vector2(265,346),INK,4)
		if int(elapsed*8)%2==0:
			draw_colored_polygon(PackedVector2Array([Vector2(286,322),Vector2(299,304),Vector2(300,318),Vector2(311,315),Vector2(295,338),Vector2(294,325)]),GOLD)

func draw_meter() -> void:
	var n:=loaded if tow_phase=="load" else charge
	var caption: String = "TRAILER LOADING" if tow_phase=="load" else "HORSE POWER"
	draw_rect(Rect2(360,104,432,76),INK)
	draw_string(ThemeDB.fallback_font,Vector2(374,127),caption,HORIZONTAL_ALIGNMENT_CENTER,404,18,CREAM)
	draw_rect(Rect2(376,139,400,22),Color("#5a695f"))
	draw_rect(Rect2(378,141,396*n/100,18),GOLD)
	draw_string(ThemeDB.fallback_font,Vector2(376,157),"%d%%" % int(n),HORIZONTAL_ALIGNMENT_CENTER,400,16,INK if n>60 else CREAM)

func draw_stock_piles() -> void:
	for i in range(stocked,4):
		if i==step and stock_carrying: continue
		var p: Vector2=STOCK_PICK_POINTS[i]
		var icon: Texture2D=tool_textures[STOCK_TOOLS[i]]
		draw_rect(Rect2(p.x-29,p.y-20,58,34),Color("#81664a"))
		draw_texture_rect(icon,Rect2(p-Vector2(20,32),Vector2(40,40)),false)

func draw_work_station() -> void:
	var pt:=work_point()
	draw_circle(pt,30,Color(1,0.83,0.36,0.25))
	draw_arc(pt,30,0,TAU,44,Color("#f9d46b"),4)
	var keys: Array=work_keys()
	var names: Array=work_names()
	var label_text: String=keys[step]+" • "+names[step]
	var label_x:=clampf(pt.x-95,10,952)
	draw_rect(Rect2(label_x,pt.y-107,190,30),INK)
	draw_string(ThemeDB.fallback_font,Vector2(label_x+5,pt.y-85),label_text,HORIZONTAL_ALIGNMENT_CENTER,180,16,CREAM)
	if near_station():
		draw_arc(pt,23,0,TAU,32,CREAM,2)

func draw_road(y: float, height: float) -> void:
	draw_rect(Rect2(0,y,W,height),Color("#67645c"))
	draw_rect(Rect2(0,y+5,W,4),CREAM)
	draw_rect(Rect2(0,y+height-7,W,4),CREAM)
	for i in range(-1,10):
		var x := i*132.0-fmod(elapsed*60.0*travel_motion,132)
		draw_rect(Rect2(x,y+height*0.75,64,6),Color("#dfba68"))

func road_sign(message: String, at: Vector2) -> void:
	draw_rect(Rect2(at.x+95,at.y+40,12,103),Color("#725b40"))
	draw_rect(Rect2(at.x,at.y,205,45),INK)
	draw_rect(Rect2(at.x+4,at.y+4,197,37),CREAM)
	draw_string(ThemeDB.fallback_font,at+Vector2(6,30),message,HORIZONTAL_ALIGNMENT_CENTER,193,17,INK)

func draw_parts() -> void:
	for i in range(removed):
		var at := Vector2(573+i*54,381)
		draw_rect(Rect2(at,Vector2(45,36)),Color("#765f47"))
		draw_rect(Rect2(at+Vector2(3,3),Vector2(39,28)),Color("#c2a77a"))
		draw_rect(Rect2(at+Vector2(13,13),Vector2(19,4)),INK)

func draw_van(at: Vector2, sz: float, work: bool) -> void:
	var trans := Transform2D(0,Vector2(sz,sz),0,at)
	draw_set_transform_matrix(trans)
	var base := Color("#d9a778")
	var stripe := Color("#fff1ce")
	var wood := Color("#b98044") if finish=="honey" else Color("#69442f")
	var accent := Color("#c77b72") if palette=="rose" else Color("#4c9288")
	# Shadow, body, upstanding Westfalia roof, tinted windows, bumpers and hubs.
	draw_rect(Rect2(23,164,342,14),Color(0.10,0.12,0.10,0.38))
	draw_rect(Rect2(18,45,275,107),base)
	draw_colored_polygon(PackedVector2Array([Vector2(291,45),Vector2(329,45),Vector2(368,84),Vector2(368,152),Vector2(290,152)]),base)
	draw_polyline(PackedVector2Array([Vector2(18,152),Vector2(18,45),Vector2(329,45),Vector2(368,84),Vector2(368,152),Vector2(18,152)]),INK,4)
	draw_colored_polygon(PackedVector2Array([Vector2(24,46),Vector2(24,31),Vector2(60,24),Vector2(274,24),Vector2(295,45)]),Color("#efdfb9"))
	draw_polyline(PackedVector2Array([Vector2(24,46),Vector2(24,31),Vector2(60,24),Vector2(274,24),Vector2(295,45)]),INK,3)
	draw_rect(Rect2(30,54,79,44),INK)
	draw_rect(Rect2(35,59,69,34),Color("#6c9290"))
	draw_rect(Rect2(118,54,140,44),INK)
	draw_rect(Rect2(123,59,130,34),Color("#739897"))
	draw_rect(Rect2(267,54,57,44),INK)
	draw_colored_polygon(PackedVector2Array([Vector2(272,59),Vector2(321,59),Vector2(351,92),Vector2(272,93)]),Color("#7da3a1"))
	draw_line(Vector2(307,57),Vector2(307,97),INK,3)
	draw_rect(Rect2(26,104,335,7),stripe)
	draw_rect(Rect2(26,115,335,3),RUST)
	if built<5:
		for i in range(15):
			var rx:=27+fmod(i*47.0,325)
			var ry:=124+fmod(i*13.0,13.5)
			draw_rect(Rect2(rx,ry,3+(i%4),2+(i%3)),Color("#956141"))
	draw_rect(Rect2(20,141,349,10),Color("#4a534d"))
	draw_rect(Rect2(7,145,22,11),Color("#b4b2a4"))
	draw_rect(Rect2(359,145,20,11),Color("#b4b2a4"))
	draw_rect(Rect2(357,110,9,14),Color("#fff5aa"))
	draw_rect(Rect2(18,111,9,16),RUST)
	for x in [78,303]:
		draw_circle(Vector2(x,155),27,INK)
		draw_circle(Vector2(x,155),17,Color("#7e8880"))
		draw_circle(Vector2(x,155),8,Color("#c7c8b7"))
		draw_line(Vector2(x-10,155),Vector2(x+10,155),Color("#53635d"),2)
	draw_string(ThemeDB.fallback_font,Vector2(30,47),"WESTFALIA",HORIZONTAL_ALIGNMENT_LEFT,120,12,INK)
	if work:
		draw_rect(Rect2(111,52,148,87),INK)
		draw_rect(Rect2(116,57,138,77),Color("#dfd3b7"))
		if removed<4:
			draw_rect(Rect2(123,90,120,40),Color("#b6a278"))
			for i in range(removed):
				draw_rect(Rect2(123+30*i,90,27,40),Color("#dfd3b7"))
		if built>0:
			draw_rect(Rect2(121,117,129,13),wood)
			if built>1:
				draw_rect(Rect2(128,62,8,65),wood)
				draw_rect(Rect2(232,62,8,65),wood)
			if built>2:
				draw_rect(Rect2(130,80,107,7),wood)
			if built>3:
				draw_rect(Rect2(128,102,55,26),wood)
				draw_rect(Rect2(148,109,17,3),CREAM)
			if built>4:
				draw_rect(Rect2(139,66,91,4),Color("#b7aea0"))
		if stocked>0:
			for i in range(mini(stocked*2,7)):
				var x := 145+12*i
				var c: Color = [accent,RUST,Color("#597b83"),GOLD][i%4]
				draw_line(Vector2(x,69),Vector2(x,75),INK,1)
				draw_colored_polygon(PackedVector2Array([Vector2(x,74),Vector2(x-6,80),Vector2(x-5,104),Vector2(x+5,104),Vector2(x+6,80)]),c)
		if flowers_placed:
			draw_texture_rect(tool_textures[flower_tool()],Rect2(218,86,31,31),false)
		if stocked>=4 or bg_scene=="opening":
			draw_rect(Rect2(38,67,66,43),accent)
			draw_string(ThemeDB.fallback_font,Vector2(40,83),"LONELY",HORIZONTAL_ALIGNMENT_CENTER,62,11,CREAM)
			draw_string(ThemeDB.fallback_font,Vector2(40,96),"HEARTS",HORIZONTAL_ALIGNMENT_CENTER,62,11,CREAM)
			draw_string(ThemeDB.fallback_font,Vector2(40,107),"VINTAGE",HORIZONTAL_ALIGNMENT_CENTER,62,10,CREAM)
			draw_colored_polygon(PackedVector2Array([Vector2(107,51),Vector2(260,51),Vector2(270,38),Vector2(97,38)]),accent)
			for i in range(14):
				draw_rect(Rect2(102+i*12,39,6,11),CREAM)
	draw_set_transform_matrix(Transform2D.IDENTITY)

func self_test() -> void:
	for i in range(BUILD_SOUNDS.size()):
		var clip: AudioStream=load("res://assets/"+BUILD_SOUNDS[i])
		assert(clip != null and clip.get_length() <= BUILD_TIMES[i]+0.03)
	assert(stats.text=="Morley Family Christmas 2026")
	if finale_music.stream != null: assert(finale_music.stream.get_length()>0)
	assert(ResourceLoader.exists("res://assets/"+STAR_TRACK))
	for photo in reward_photos: assert(photo != null)
	for file in ["work_pencil.wav","work_saw.wav","work_hammer.wav","work_cloth.wav","stock_hanger.wav","shop_bell.wav","work_ratchet.wav","flower_snip.wav","finale_applause.wav"]:
		assert(ResourceLoader.exists("res://assets/"+file))
	for chosen in [0,1]:
		start_game()
		for i in range(Story.CHAPTERS.size()):
			assert(chapter==i and mode=="talk")
			var data: Dictionary=Story.CHAPTERS[i]
			for j in range(data["lines"].size()):
				dialogue.visible_characters=-1
				advance()
			if data.has("items"):
				assert(mode=="action")
				if active_action=="floral": assert(not flowers_placed and not flower_ready)
				if active_action=="tow":
					do_action()
					do_action()
					assert(tow_phase=="charge")
					for j in range(9): do_action()
					assert(tow_phase=="ignite")
					do_action()
					assert(tow_phase=="load")
					for j in range(8): do_action()
					assert(loaded==100)
				else:
					for j in range(data["items"].size()):
						if active_action in WORK_EFFECTS:
							var old:=step
							walk_pos=Vector2(1110,350)
							do_action()
							assert(step==old)
							walk_pos=work_point()
						if chosen==1 and active_action in WORK_EFFECTS: handle_work_click(work_point())
						else: do_action()
						if active_action=="stock" and stock_carrying:
							complete_work()
							assert(step==j and stocked==j)
							walk_pos=Vector2(1110,350)
							do_action()
							assert(step==j and stock_carrying)
							walk_pos=work_point()
							if chosen==1: handle_work_click(work_point())
							else: do_action()
						if work_flash>0:
							var saved_step:=step
							var saved_count:=action_count
							do_action()
							assert(step==saved_step and action_count==saved_count)
							_process(2.0)
							assert(work_flash==0 and not sfx.playing)
				assert(mode=="task_done")
			else:
				assert(mode=="choice")
				choose(chosen)
				assert(mode=="branch" and "\n" in dialogue.text)
			next_chapter()
			if i in REWARD_BEATS:
				assert(mode=="reward")
				leave_reward()
		assert(mode=="end" and removed==4 and built==5 and stocked==4 and flowers_placed)
		for actor in HOLIDAY_SPRITES:
			assert(actor_nodes[actor].texture == HOLIDAY_SPRITES[actor])
		assert(finish==("honey" if chosen==0 else "walnut"))
		assert(palette==("rose" if chosen==0 else "teal"))
	start_game()
	assert(mode=="talk" and chapter==0 and removed==0 and stocked==0 and built==0 and loaded==0 and not flower_ready and not flowers_placed)
	assert(not finale_music.playing)
	for actor in HOLIDAY_SPRITES:
		assert(actor_nodes[actor].texture == base_textures[actor])
	# Exercise playback and mute/replay state even in the dummy-audio headless runner.
	debug_checks = false
	chapter = 0
	show_reward()
	assert(sfx.playing and sfx.stream.get_length()>0)
	leave_reward()
	assert(not sfx.playing)
	chapter = Story.CHAPTERS.size()-1
	enter_chapter()
	assert(finale_music.playing == (finale_music.stream != null))
	if finale_music.stream != null: assert(not finale_music.stream_paused)
	toggle_sound()
	assert(muted)
	if finale_music.stream != null: assert(finale_music.stream_paused)
	toggle_sound()
	assert(not muted and finale_music.playing == (finale_music.stream != null))
	show_end()
	assert(sfx.playing and finale_music.playing == (finale_music.stream != null))
	start_game()
	assert(not finale_music.playing and not sfx.playing and mode=="talk")
	debug_checks = true
	print("VANAGON TRAIL FINAL: four chapter rewards, towing, work/audio timing, stocking pickup and delivery, choices, chapter victory audio, finale playback, mute and restart passed")
	sfx.stream = null
	finale_music.stream = null
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().quit(0)
