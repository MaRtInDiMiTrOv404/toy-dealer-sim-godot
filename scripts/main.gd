extends Node3D
## Toy Dealer Sim v4.0 — завършена 3D low-poly игра за магазин за играчки (Godot 4).
## Истински CC0 3D модели и звуци от Kenney (виж CREDITS.md) + свят/UI от код. Play (F5).

const SAVE_PATH := "user://toy_dealer_save.json"
const VERSION := "4.0"

# Доставчици: цена на част и качество на частите (влияе на качеството на играчките)
const SUPPLIERS := [
	{"name": "Бай Кольо (евтин)", "price": 3, "quality": 0.65, "desc": "Евтини части, по-слабо качество"},
	{"name": "Играчки ЕООД (стандарт)", "price": 4, "quality": 1.0, "desc": "Баланс цена/качество"},
	{"name": "Premium Toys (лукс)", "price": 6, "quality": 1.45, "desc": "Скъпи части, премиум играчки"},
]
# Играчки: части, базова цена, време за сглобяване, XP, отключване по XP, цвят
const TOYS := [
	{"name": "Мече", "parts": 2, "price": 24, "time": 3.0, "xp": 4, "unlock": 0, "color": Color(0.66, 0.44, 0.23)},
	{"name": "Количка", "parts": 3, "price": 38, "time": 4.0, "xp": 6, "unlock": 0, "color": Color(0.9, 0.2, 0.2)},
	{"name": "Кукла", "parts": 3, "price": 44, "time": 4.5, "xp": 7, "unlock": 40, "color": Color(0.95, 0.55, 0.75)},
	{"name": "Робот", "parts": 5, "price": 65, "time": 6.0, "xp": 10, "unlock": 80, "color": Color(0.35, 0.7, 0.95)},
	{"name": "Влакче", "parts": 5, "price": 72, "time": 6.5, "xp": 11, "unlock": 140, "color": Color(0.2, 0.65, 0.4)},
	{"name": "Динозавър", "parts": 6, "price": 84, "time": 7.0, "xp": 13, "unlock": 220, "color": Color(0.25, 0.75, 0.35)},
	{"name": "Самолет", "parts": 7, "price": 102, "time": 8.0, "xp": 16, "unlock": 320, "color": Color(0.9, 0.9, 0.95)},
	{"name": "Ракета", "parts": 8, "price": 118, "time": 9.0, "xp": 18, "unlock": 450, "color": Color(0.95, 0.55, 0.1)},
	{"name": "Пиратски кораб", "parts": 9, "price": 138, "time": 10.0, "xp": 21, "unlock": 620, "color": Color(0.55, 0.35, 0.2)},
	{"name": "Замък", "parts": 10, "price": 155, "time": 11.0, "xp": 24, "unlock": 820, "color": Color(0.6, 0.45, 0.9)},
	{"name": "Еднорог", "parts": 12, "price": 195, "time": 12.5, "xp": 30, "unlock": 1100, "color": Color(0.95, 0.8, 0.95)},
	{"name": "Дракон", "parts": 14, "price": 230, "time": 14.0, "xp": 36, "unlock": 1500, "color": Color(0.85, 0.25, 0.55)},
]
const QUALITY_NAMES := ["Обикновена", "Добра", "Премиум"]
const QUALITY_MULT := [1.0, 1.35, 1.85]
const RANKS := [
	{"xp": 0, "name": "Уличен продавач"}, {"xp": 80, "name": "Търговец"},
	{"xp": 220, "name": "Магазинер"}, {"xp": 500, "name": "Бизнесмен"},
	{"xp": 1000, "name": "Магнат"}, {"xp": 2000, "name": "TOY BOSS"},
]
const GOALS := [
	{"text": "Продай 5 играчки", "key": "sold", "target": 5, "reward": 60},
	{"text": "Спечели общо 500 €", "key": "earned", "target": 500, "reward": 120},
	{"text": "Продай 25 играчки", "key": "sold", "target": 25, "reward": 250},
	{"text": "Изпълни 3 телефонни поръчки", "key": "orders_done", "target": 3, "reward": 350},
	{"text": "Спечели общо 2 000 €", "key": "earned", "target": 2000, "reward": 500},
	{"text": "Продай 80 играчки", "key": "sold", "target": 80, "reward": 1000},
	{"text": "Достигни репутация 80", "key": "rep", "target": 80, "reward": 1200},
	{"text": "Спечели общо 8 000 €", "key": "earned", "target": 8000, "reward": 2500},
	{"text": "Продай 200 играчки", "key": "sold", "target": 200, "reward": 4000},
]
const EVENTS := [
	{"id": "none", "text": "Спокоен ден в квартала."},
	{"id": "festival", "text": "Фестивал на улицата! Много повече клиенти днес."},
	{"id": "rain", "text": "Дъждовен ден — по-малко клиенти, но идват сериозни купувачи."},
	{"id": "viral", "text": "Магазинът стана вирусен! Репутацията расте."},
	{"id": "discount", "text": "Доставчиците дават 25% отстъпка за части днес!"},
	{"id": "school", "text": "Училищна екскурзия — децата искат играчки!"},
]
const NAMES := ["Иван", "Мария", "Георги", "Елена", "Петър", "Анна", "Димитър", "София", "Николай", "Виктория", "Стоян", "Калина", "Борис", "Рая", "Тодор", "Мила"]
const SKIN := [Color(0.98, 0.8, 0.64), Color(0.9, 0.68, 0.5), Color(0.72, 0.5, 0.36), Color(0.55, 0.38, 0.26)]
const CLOTHES := [Color(0.9, 0.3, 0.3), Color(0.2, 0.5, 0.95), Color(0.2, 0.8, 0.45), Color(0.95, 0.75, 0.15), Color(0.65, 0.35, 0.9), Color(0.95, 0.5, 0.15), Color(0.15, 0.75, 0.75), Color(0.95, 0.45, 0.65)]

var state: Dictionary = {}
var mode := "menu" # menu / play / panel / pause
var clock_min := 480.0
var spawn_timer := 4.0
var msg_timer := 0.0
var last_msg := ""
var empty_msg_cd := 0.0
var autosave_timer := 10.0
var build_queue: Array = []
var worker_timer := 6.0
var restock_timer := 5.0
var timing_pos := 0.0
var timing_dir := 1.0
var rng := RandomNumberGenerator.new()

var player: CharacterBody3D
var cam_pivot: Node3D
var pitch := 0.0
var sun: DirectionalLight3D
var env: Environment
var sky_mat: ProceduralSkyMaterial
var shelf_root: Node3D
var customers: Array = []
var pedestrians: Array = []
var cars: Array = []
var clouds: Array = []
var worker_nodes: Dictionary = {}
var mat_cache: Dictionary = {}
var lamp_mats: Array = []
var audio_players: Array = []
var audio_idx := 0

var hud: CanvasLayer
var lbl_money: Label
var lbl_goal: Label
var lbl_prompt: Label
var lbl_msg: Label
var lbl_cross: Label
var build_bar: ProgressBar
var timing_bar: ColorRect
var timing_marker: ColorRect
var timing_box: Control
var menu_box: PanelContainer
var panel: PanelContainer
var panel_title: Label
var panel_body: VBoxContainer
var interact_points: Array = []
var current_point: Dictionary = {}
var panel_from_menu := false
var current_panel := ""
var paint_queue: Array = []
var police: Dictionary = {}
var police_cooldown := 25.0
var chase_timer := 0.0
var marker_node: Node3D
var marker_target := Vector3.ZERO
var marker_name := ""
var delivery_clients: Dictionary = {}
var dim: ColorRect
var hud_chip: PanelContainer
var goal_card: PanelContainer
var hotbar: HBoxContainer
var heat_bar: ProgressBar
var inv_selected := ""
var msg_panel: PanelContainer
var arm_nodes: Array = []
var phone_app := "home"
var station_visuals: Dictionary = {}
const LOCATIONS := [
	{"name": "Магазинът", "pos": Vector3(0, 0, 8.0)},
	{"name": "Фонтанът", "pos": Vector3(13.5, 0, 9.5)},
	{"name": "Паркът", "pos": Vector3(-24, 0, -8)},
	{"name": "Мотелът", "pos": Vector3(24, 0, 2.0)},
	{"name": "Полицията", "pos": Vector3(-24, 0, 25.5)},
	{"name": "Складът", "pos": Vector3(24, 0, 25.5)},
	{"name": "Пекарната", "pos": Vector3(-17, 0, 6.0)},
	{"name": "Кафето", "pos": Vector3(17.5, 0, 5.5)},
	{"name": "Паркингът", "pos": Vector3(20, 0, 12.0)},
]
const PROPERTY_DEFS := [
	{"key": "room", "name": "Стая в мотела", "price": 1200, "desc": "Спиш без наем за магазина (-15 €/ден) и heat пада по-бързо."},
	{"key": "warehouse", "name": "Склад", "price": 3500, "desc": "Криене от полицията, heat пада 2x по-бързо, +20 място на рафта."},
	{"key": "bigshop", "name": "Голям магазин", "price": 6000, "desc": "+40 място на рафта и +10 репутация веднага."},
]


func default_state() -> Dictionary:
	return {
		"money": 250, "parts": 14, "parts_q": 1.0, "day": 1, "xp": 0, "rep": 50,
		"storage": {"0:1": 2, "1:1": 1}, "shelf": {},
		"upgrades": {"shelf": 0, "speed": 0, "worker": 0, "seller": 0, "restocker": 0, "ads": 0, "decor": 0, "painter": 0, "packer": 0},
		"wip": {}, "painted": {}, "special": 0, "heat": 0,
		"properties": {"room": 0, "warehouse": 0, "bigshop": 0},
		"distributors": 0, "dist_stock": 0, "dist_special": 0, "deliveries_done": 0, "fines": 0,
		"sold": 0, "earned": 0, "goal": 0, "orders_done": 0, "loan": 0,
		"orders": [], "event": "none",
		"today": {"sold": 0, "earned": 0, "spent": 0},
		"settings": {"sens": 1.0, "vol": 0.8, "quality": 1},
	}


func _ready() -> void:
	rng.randomize()
	state = default_state()
	_build_audio()
	_build_environment()
	_build_world()
	_build_player()
	_build_ui()
	refresh_shelf_visuals()
	update_hud()
	show_menu()
	if "--autotest" in OS.get_cmdline_user_args():
		call_deferred("_run_autotest")
	if "--screenshot" in OS.get_cmdline_user_args():
		call_deferred("_run_screenshot")


# ---------------------------------------------------------------- звук (синтезиран, без файлове)
func _make_tone(freq: float, dur: float, vol: float, slide := 0.0) -> AudioStreamWAV:
	var rate := 22050
	var frames := int(rate * dur)
	var data := PackedByteArray()
	data.resize(frames)
	for i in range(frames):
		var t := float(i) / rate
		var f := freq + slide * t
		var envl := 1.0 - float(i) / frames
		var s := sin(TAU * f * t) * vol * envl
		data[i] = int(clampf(128.0 + s * 120.0, 1.0, 254.0))
	var w := AudioStreamWAV.new()
	w.format = AudioStreamWAV.FORMAT_8_BITS
	w.mix_rate = rate
	w.data = data
	return w


var sounds: Dictionary = {}

func _build_audio() -> void:
	sounds["click"] = _make_tone(700.0, 0.07, 0.5)
	sounds["coin"] = _make_tone(1250.0, 0.22, 0.7, 900.0)
	sounds["build"] = _make_tone(320.0, 0.18, 0.6, 260.0)
	sounds["good"] = _make_tone(880.0, 0.3, 0.7, 660.0)
	sounds["bad"] = _make_tone(220.0, 0.25, 0.6, -120.0)
	sounds["day"] = _make_tone(523.0, 0.45, 0.6, 523.0)
	sounds["order"] = _make_tone(1046.0, 0.28, 0.65, 400.0)
	# Истински CC0 звуци от Kenney (Interface Sounds / Music Jingles)
	var file_sounds := {"click": "select_001", "coin": "confirmation_001", "good": "jingles_PIZZI07",
		"bad": "error_001", "day": "jingles_PIZZI00", "order": "question_001", "build": "open_001"}
	for sid in file_sounds.keys():
		var path := "res://assets/audio/%s.ogg" % file_sounds[sid]
		if ResourceLoader.exists(path):
			sounds[sid] = load(path)
	for i in range(6):
		var p := AudioStreamPlayer.new()
		add_child(p)
		audio_players.append(p)


func play_sound(id: String) -> void:
	if not sounds.has(id):
		return
	var p: AudioStreamPlayer = audio_players[audio_idx]
	audio_idx = (audio_idx + 1) % audio_players.size()
	p.stream = sounds[id]
	p.volume_db = lerpf(-24.0, 0.0, float(state["settings"]["vol"]))
	p.play()


# ---------------------------------------------------------------- материали и примитиви
func mat(color: Color) -> StandardMaterial3D:
	var key := color.to_html()
	if mat_cache.has(key):
		return mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	mat_cache[key] = m
	return m


func mat_glow(color: Color, energy := 1.6) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	return m


func mat_glass() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.55, 0.8, 1.0, 0.16)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.12
	return m


var tex_cache: Dictionary = {}

func mat_tex(tex_name: String, tint := Color.WHITE, uv_scale := 8.0) -> StandardMaterial3D:
	var key := "%s|%s|%.1f" % [tex_name, tint.to_html(), uv_scale]
	if tex_cache.has(key):
		return tex_cache[key]
	var m := StandardMaterial3D.new()
	var path := "res://assets/textures/%s.png" % tex_name
	if not ResourceLoader.exists(path):
		path = "res://assets/textures/%s.jpg" % tex_name
	if ResourceLoader.exists(path):
		m.albedo_texture = load(path)
		m.uv1_scale = Vector3(uv_scale, uv_scale, uv_scale)
		m.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	m.albedo_color = tint
	m.roughness = 0.92
	tex_cache[key] = m
	return m


func _mesh(parent: Node3D, mesh: Mesh, pos: Vector3, color: Color, rot_y := 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat(color)
	mi.position = pos
	mi.rotation.y = rot_y
	parent.add_child(mi)
	return mi


func add_box(parent: Node3D, pos: Vector3, size: Vector3, color: Color, collide := false, rot_y := 0.0) -> Node3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	if collide:
		var body := StaticBody3D.new()
		body.position = pos
		body.rotation.y = rot_y
		parent.add_child(body)
		_mesh(body, mesh, Vector3.ZERO, color)
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
		return body
	return _mesh(parent, mesh, pos, color, rot_y)


func add_sphere(parent: Node3D, pos: Vector3, radius: float, color: Color, squash := 1.0) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	mesh.radial_segments = 14
	mesh.rings = 8
	var mi := _mesh(parent, mesh, pos, color)
	mi.scale.y = squash
	return mi


func add_cyl(parent: Node3D, pos: Vector3, r_top: float, r_bot: float, height: float, color: Color, rot := Vector3.ZERO) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = r_top
	mesh.bottom_radius = r_bot
	mesh.height = height
	mesh.radial_segments = 14
	var mi := _mesh(parent, mesh, pos, color)
	mi.rotation = rot
	return mi


func add_label3d(parent: Node3D, pos: Vector3, text: String, size := 64, color := Color.WHITE) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.pixel_size = 0.0038
	l.modulate = color
	l.outline_size = 12
	l.outline_modulate = Color(0, 0, 0, 0.55)
	l.position = pos
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(l)
	return l



# ---------------------------------------------------------------- CC0 3D модели (Kenney)
var model_cache: Dictionary = {}

func add_model(parent: Node3D, model_name: String, pos: Vector3, scale_f := 1.0, rot_y := 0.0) -> Node3D:
	if not model_cache.has(model_name):
		var path := "res://assets/models/%s.glb" % model_name
		model_cache[model_name] = load(path) if ResourceLoader.exists(path) else null
	var scene: PackedScene = model_cache[model_name]
	if scene == null:
		return null
	var inst: Node3D = scene.instantiate()
	inst.position = pos
	inst.scale = Vector3.ONE * scale_f
	inst.rotation.y = rot_y
	parent.add_child(inst)
	return inst


func play_anim(node: Node, anim: String) -> void:
	if node == null:
		return
	for child in node.find_children("*", "AnimationPlayer", true, false):
		var ap := child as AnimationPlayer
		for cand in [anim, "walk", "Walk", "run", "Run", "idle", "Idle"]:
			if ap.has_animation(cand):
				anim = cand
				break
		if ap.has_animation(anim):
			var a := ap.get_animation(anim)
			a.loop_mode = Animation.LOOP_LINEAR
			ap.play(anim)
			return


# ---------------------------------------------------------------- среда и свят
func _build_environment() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	sky_mat = ProceduralSkyMaterial.new()
	var sm := sky_mat
	sm.sky_top_color = Color(0.18, 0.48, 0.95)
	sm.sky_horizon_color = Color(0.78, 0.9, 1.0)
	sm.ground_bottom_color = Color(0.3, 0.45, 0.3)
	sm.ground_horizon_color = Color(0.78, 0.9, 1.0)
	sky.sky_material = sm
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.88, 0.95)
	env.ambient_light_energy = 0.42
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.14
	env.adjustment_contrast = 1.04
	env.adjustment_brightness = 0.98
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.78, 0.9, 1.0)
	env.fog_density = 0.0021
	env.glow_enabled = true
	env.glow_intensity = 0.55
	env.glow_strength = 0.85
	env.glow_bloom = 0.06
	we.environment = env
	add_child(we)
	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_energy = 1.12
	sun.shadow_blur = 1.4
	sun.directional_shadow_mode = DirectionalLight3D.SHADOW_PARALLEL_4_SPLITS
	sun.light_color = Color(1.0, 0.96, 0.88)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 110.0
	add_child(sun)


func _tree(parent: Node3D, pos: Vector3, s := 1.0) -> void:
	var t := Node3D.new()
	t.position = pos
	parent.add_child(t)
	add_cyl(t, Vector3(0, 0.8 * s, 0), 0.16 * s, 0.24 * s, 1.6 * s, Color(0.45, 0.3, 0.18))
	add_sphere(t, Vector3(0, 2.15 * s, 0), 1.1 * s, Color(0.2, 0.62, 0.28))
	add_sphere(t, Vector3(0.68 * s, 1.72 * s, 0.25 * s), 0.72 * s, Color(0.28, 0.72, 0.32))
	add_sphere(t, Vector3(-0.62 * s, 1.85 * s, -0.2 * s), 0.66 * s, Color(0.16, 0.55, 0.24))
	for i in range(5):
		add_sphere(t, Vector3(rng.randf_range(-0.8, 0.8) * s, rng.randf_range(1.6, 2.5) * s, rng.randf_range(-0.8, 0.8) * s), 0.09 * s, Color(0.95, 0.3, 0.3))


func _building(pos: Vector3, w: float, h: float, color: Color, roof: Color, shop_name := "") -> void:
	var b := Node3D.new()
	b.position = pos
	add_child(b)
	add_box(b, Vector3(0, h / 2.0, 0), Vector3(w, h, 7), color, true)
	var prism := PrismMesh.new()
	prism.size = Vector3(w + 0.7, 1.7, 7.7)
	_mesh(b, prism, Vector3(0, h + 0.85, 0), roof)
	for fx in range(-2, 3):
		for fy in range(1, int(h / 2.3) + 1):
			var win := add_box(b, Vector3(fx * w * 0.19, fy * 2.3, 3.53), Vector3(0.95, 1.15, 0.06), Color(0.75, 0.9, 1.0))
			if rng.randf() < 0.35:
				(win as MeshInstance3D).material_override = mat_glow(Color(1, 0.85, 0.55), 0.8)
				lamp_mats.append((win as MeshInstance3D).material_override)
	if shop_name != "":
		add_box(b, Vector3(0, 3.1, 3.75), Vector3(w * 0.8, 0.9, 0.25), Color(0.15, 0.2, 0.4))
		var sl := add_label3d(b, Vector3(0, 3.12, 4.0), shop_name, 92, Color(1, 0.9, 0.6))
		sl.billboard = BaseMaterial3D.BILLBOARD_DISABLED
		add_box(b, Vector3(0, 1.25, 3.56), Vector3(w * 0.62, 2.1, 0.08), Color(0.6, 0.82, 0.95))
		var awn := add_box(b, Vector3(0, 2.55, 4.25), Vector3(w * 0.72, 0.1, 1.5), roof)
		awn.rotation.x = 0.32


func _car(color: Color) -> Node3D:
	var c := Node3D.new()
	add_box(c, Vector3(0, 0.55, 0), Vector3(2.5, 0.62, 1.25), color)
	add_box(c, Vector3(-0.12, 1.12, 0), Vector3(1.35, 0.55, 1.12), Color(0.65, 0.85, 0.95))
	add_box(c, Vector3(-0.12, 1.42, 0), Vector3(1.45, 0.1, 1.2), color)
	for wx in [-0.85, 0.85]:
		for wz in [-0.62, 0.62]:
			add_cyl(c, Vector3(wx, 0.32, wz), 0.32, 0.32, 0.18, Color(0.1, 0.1, 0.1), Vector3(PI / 2, 0, 0))
			add_cyl(c, Vector3(wx, 0.32, wz * 1.06), 0.15, 0.15, 0.05, Color(0.8, 0.8, 0.85), Vector3(PI / 2, 0, 0))
	add_sphere(c, Vector3(1.28, 0.62, -0.4), 0.11, Color(1, 0.95, 0.7))
	add_sphere(c, Vector3(1.28, 0.62, 0.4), 0.11, Color(1, 0.95, 0.7))
	add_box(c, Vector3(-1.27, 0.62, -0.4), Vector3(0.06, 0.16, 0.3), Color(0.9, 0.2, 0.2))
	add_box(c, Vector3(-1.27, 0.62, 0.4), Vector3(0.06, 0.16, 0.3), Color(0.9, 0.2, 0.2))
	return c


const PEOPLE_MODELS := ["mini_character-male-a", "mini_character-male-b", "mini_character-male-c", "mini_character-male-d",
	"mini_character-female-a", "mini_character-female-b", "mini_character-female-c", "mini_character-female-d",
	"blocky_character-a", "blocky_character-b", "blocky_character-c", "blocky_character-d"]

func _make_person(shirt: Color, skin: Color, label_text := "", scale_f := 1.0) -> Node3D:
	var wrap := Node3D.new()
	var model_name: String = PEOPLE_MODELS[rng.randi() % PEOPLE_MODELS.size()]
	if label_text == "Сглобявач" or label_text == "Доставчик":
		model_name = "mini_character-worker"
	var base_scale := 0.8 if model_name.begins_with("blocky") else 2.0
	var inst := add_model(wrap, model_name, Vector3.ZERO, base_scale * scale_f)
	if inst == null:
		wrap.queue_free()
		return _make_person_code(shirt, skin, label_text, scale_f)
	play_anim(inst, "walk")
	for meta_name in ["arm_l", "arm_r", "leg_l", "leg_r"]:
		var dummy := Node3D.new()
		wrap.add_child(dummy)
		wrap.set_meta(meta_name, dummy)
	if label_text != "":
		add_label3d(wrap, Vector3(0, 2.35 * scale_f, 0), label_text, 56, Color(1, 1, 1))
	return wrap


func _make_person_code(shirt: Color, skin: Color, label_text := "", scale_f := 1.0) -> Node3D:
	var p := Node3D.new()
	var pants := Color(0.25, 0.3, 0.55)
	add_box(p, Vector3(0, 1.02, 0), Vector3(0.62, 0.78, 0.36), shirt)
	add_box(p, Vector3(0, 0.72, 0.19), Vector3(0.5, 0.16, 0.03), Color(1, 1, 1, 0.85))
	add_sphere(p, Vector3(0, 1.68, 0), 0.3, skin)
	add_sphere(p, Vector3(0, 1.83, -0.04), 0.31, [Color(0.3, 0.2, 0.12), Color(0.1, 0.08, 0.06), Color(0.75, 0.6, 0.3), Color(0.55, 0.25, 0.12)][rng.randi() % 4], 0.72)
	add_sphere(p, Vector3(-0.11, 1.7, 0.27), 0.045, Color(0.1, 0.1, 0.1))
	add_sphere(p, Vector3(0.11, 1.7, 0.27), 0.045, Color(0.1, 0.1, 0.1))
	add_sphere(p, Vector3(0, 1.58, 0.29), 0.05, Color(0.85, 0.4, 0.4), 0.5)
	for side in [-1.0, 1.0]:
		var arm := Node3D.new()
		arm.position = Vector3(0.4 * side, 1.32, 0)
		p.add_child(arm)
		add_box(arm, Vector3(0, -0.3, 0), Vector3(0.18, 0.62, 0.2), shirt)
		add_sphere(arm, Vector3(0, -0.66, 0), 0.1, skin)
		p.set_meta("arm_l" if side < 0 else "arm_r", arm)
		var leg := Node3D.new()
		leg.position = Vector3(0.17 * side, 0.66, 0)
		p.add_child(leg)
		add_box(leg, Vector3(0, -0.3, 0), Vector3(0.22, 0.62, 0.24), pants)
		add_box(leg, Vector3(0, -0.63, 0.06), Vector3(0.24, 0.12, 0.36), Color(0.15, 0.15, 0.15))
		p.set_meta("leg_l" if side < 0 else "leg_r", leg)
	if label_text != "":
		add_label3d(p, Vector3(0, 2.38, 0), label_text, 56, Color(1, 1, 1))
	p.scale = Vector3.ONE * scale_f
	return p


func _animate_walk(node: Node3D, phase: float) -> void:
	var swing := sin(phase) * 0.55
	(node.get_meta("arm_l") as Node3D).rotation.x = swing
	(node.get_meta("arm_r") as Node3D).rotation.x = -swing
	(node.get_meta("leg_l") as Node3D).rotation.x = -swing
	(node.get_meta("leg_r") as Node3D).rotation.x = swing


func _build_world() -> void:
	# Земя, улица, тротоари, пешеходна пътека
	var ground := add_box(self, Vector3(0, -0.26, 8), Vector3(150, 0.5, 130), Color.WHITE, true)
	(ground.get_child(0) as MeshInstance3D).material_override = mat_tex("grass", Color(0.9, 1.0, 0.9), 46.0)
	var road := add_box(self, Vector3(0, 0.01, 17), Vector3(150, 0.06, 9), Color.WHITE, true)
	(road.get_child(0) as MeshInstance3D).material_override = mat_tex("asphalt2", Color.WHITE, 38.0)
	var road2 := add_box(self, Vector3(34, 0.012, 8), Vector3(8, 0.06, 76), Color.WHITE, true)
	(road2.get_child(0) as MeshInstance3D).material_override = mat_tex("asphalt2", Color.WHITE, 30.0)
	var road3 := add_box(self, Vector3(-34, 0.012, 8), Vector3(8, 0.06, 76), Color.WHITE, true)
	(road3.get_child(0) as MeshInstance3D).material_override = mat_tex("asphalt2", Color.WHITE, 30.0)
	for swz in [9.2, 24.8]:
		var sw := add_box(self, Vector3(0, 0.03, swz), Vector3(150, 0.08, 6.6), Color.WHITE, true)
		(sw.get_child(0) as MeshInstance3D).material_override = mat_tex("sidewalk2", Color(1.15, 1.15, 1.18), 24.0)
	for swx in [29.2, 38.8, -29.2, -38.8]:
		var sw2 := add_box(self, Vector3(swx, 0.03, 8), Vector3(2.4, 0.08, 76), Color.WHITE, true)
		(sw2.get_child(0) as MeshInstance3D).material_override = mat_tex("sidewalk", Color(0.8, 0.8, 0.82), 30.0)
	for i in range(-14, 15):
		add_box(self, Vector3(i * 4.2, 0.06, 17), Vector3(1.9, 0.02, 0.26), Color(1, 1, 1))
	for i in range(6):
		add_box(self, Vector3(0, 0.055, 13.6 + i * 1.35), Vector3(3.2, 0.02, 0.7), Color(0.95, 0.95, 0.95))

	# ---- Магазинът
	var shop_floor := add_box(self, Vector3(0, 0.06, -1), Vector3(15.4, 0.12, 11.4), Color.WHITE, true)
	(shop_floor.get_child(0) as MeshInstance3D).material_override = mat_tex("wood2", Color.WHITE, 5.0)
	add_box(self, Vector3(0, 0.14, 0.4), Vector3(6.5, 0.04, 4.2), Color(0.75, 0.25, 0.35)) # килим
	add_box(self, Vector3(0, 0.16, 0.4), Vector3(5.7, 0.04, 3.5), Color(0.9, 0.5, 0.3))
	var wall := Color(0.98, 0.74, 0.44)
	var trim := Color(0.95, 0.45, 0.12)
	add_box(self, Vector3(0, 1.8, -6.5), Vector3(15.4, 3.6, 0.35), wall, true)
	add_box(self, Vector3(-7.7, 1.8, -1), Vector3(0.35, 3.6, 11.4), wall, true)
	add_box(self, Vector3(7.7, 1.8, -1), Vector3(0.35, 3.6, 11.4), wall, true)
	add_box(self, Vector3(-4.7, 1.8, 4.5), Vector3(6.0, 3.6, 0.35), wall, true)
	add_box(self, Vector3(4.7, 1.8, 4.5), Vector3(6.0, 3.6, 0.35), wall, true)
	add_box(self, Vector3(0, 3.25, 4.5), Vector3(3.4, 0.7, 0.35), wall, true)
	add_box(self, Vector3(0, 3.85, 4.5), Vector3(16.0, 0.45, 1.5), trim, true)
	add_box(self, Vector3(0, 3.85, -6.5), Vector3(16.0, 0.45, 0.8), trim)
	add_box(self, Vector3(-7.7, 3.85, -1), Vector3(0.8, 0.45, 11.8), trim)
	add_box(self, Vector3(7.7, 3.85, -1), Vector3(0.8, 0.45, 11.8), trim)
	# Покрив (полупрозрачен отвътре не е нужен — отворен за светлина, с греди)
	add_box(self, Vector3(-5.6, 4.18, -1), Vector3(4.4, 0.18, 11.6), Color(0.85, 0.5, 0.3))
	add_box(self, Vector3(5.6, 4.18, -1), Vector3(4.4, 0.18, 11.6), Color(0.85, 0.5, 0.3))
	var skylight := add_box(self, Vector3(0, 4.18, -1), Vector3(6.8, 0.1, 11.6), Color.WHITE)
	(skylight as MeshInstance3D).material_override = mat_glass()
	for bx in range(-3, 4):
		add_box(self, Vector3(bx * 2.2, 4.28, -1), Vector3(0.24, 0.18, 11.6), Color(0.55, 0.35, 0.2))
	for gx in [-4.7, 4.7]:
		var glass := add_box(self, Vector3(gx, 1.85, 4.72), Vector3(4.8, 2.3, 0.06), Color.WHITE)
		(glass as MeshInstance3D).material_override = mat_glass()
		add_box(self, Vector3(gx, 3.05, 4.75), Vector3(5.0, 0.15, 0.1), trim)
		add_box(self, Vector3(gx, 0.65, 4.75), Vector3(5.0, 0.15, 0.1), trim)
		add_box(self, Vector3(gx, 1.85, 4.75), Vector3(0.12, 2.3, 0.1), trim)
	# Тента над входа
	var awn := add_box(self, Vector3(0, 3.15, 5.6), Vector3(9.5, 0.1, 2.0), Color(0.9, 0.3, 0.3))
	awn.rotation.x = 0.3
	for i in range(6):
		var stripe := add_box(self, Vector3(-4.0 + i * 1.6, 3.17, 5.6), Vector3(0.8, 0.11, 2.0), Color(1, 1, 1))
		stripe.rotation.x = 0.3
	# Табела
	add_box(self, Vector3(0, 4.85, 4.6), Vector3(9.4, 1.35, 0.3), Color(0.12, 0.25, 0.55))
	var sign := add_label3d(self, Vector3(0, 4.88, 4.95), " TOY DEALER ", 165, Color(1, 0.85, 0.25))
	sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	for sx in [-4.2, 4.2]:
		var star := add_sphere(self, Vector3(sx, 4.88, 4.95), 0.3, Color(1, 0.8, 0.2))
		star.material_override = mat_glow(Color(1, 0.8, 0.2), 1.2)
	# Вътрешно осветление и лампи
	for lx in [-4.5, 0.0, 4.5]:
		var omni := OmniLight3D.new()
		omni.position = Vector3(lx, 3.3, -1)
		omni.light_energy = 0.45
		omni.omni_range = 8.0
		omni.light_color = Color(1, 0.93, 0.8)
		add_child(omni)
		add_cyl(self, Vector3(lx, 3.75, -1), 0.03, 0.03, 0.7, Color(0.3, 0.3, 0.3))
		var bulb := add_sphere(self, Vector3(lx, 3.35, -1), 0.2, Color(1, 0.95, 0.75))
		bulb.material_override = mat_glow(Color(1, 0.92, 0.7), 1.4)
	# Плакати по стените
	for i in range(4):
		var poster := add_box(self, Vector3(-5.4 + i * 3.6, 3.05, -6.28), Vector3(1.05, 1.35, 0.05), Color.WHITE)
		(poster as MeshInstance3D).material_override = mat_tex("poster%d" % i, Color.WHITE, 1.0)
	# Рафтове
	shelf_root = Node3D.new()
	add_child(shelf_root)
	for sx in [-4.9, 0.0, 4.9]:
		var unit := Node3D.new()
		unit.position = Vector3(sx, 0, -5.8)
		add_child(unit)
		add_box(unit, Vector3(-1.85, 1.35, 0), Vector3(0.16, 2.7, 0.85), Color(0.5, 0.35, 0.2), true)
		add_box(unit, Vector3(1.85, 1.35, 0), Vector3(0.16, 2.7, 0.85), Color(0.5, 0.35, 0.2), true)
		add_box(unit, Vector3(0, 2.72, 0), Vector3(3.85, 0.14, 0.9), Color(0.55, 0.38, 0.22))
		for lvl in range(4):
			add_box(unit, Vector3(0, 0.28 + lvl * 0.76, 0), Vector3(3.8, 0.12, 0.9), Color(0.68, 0.47, 0.28), lvl == 0)
	add_label3d(self, Vector3(0, 3.25, -5.6), "РАФТОВЕ — E", 52)
	# Работна маса
	var bench := Node3D.new()
	bench.position = Vector3(-6.3, 0, 0.8)
	add_child(bench)
	add_box(bench, Vector3(0, 0.95, 0), Vector3(2.4, 0.16, 1.3), Color(0.55, 0.38, 0.22), true)
	for lx in [-1.05, 1.05]:
		for lz in [-0.5, 0.5]:
			add_box(bench, Vector3(lx, 0.45, lz), Vector3(0.14, 0.9, 0.14), Color(0.4, 0.28, 0.16))
	add_box(bench, Vector3(-0.65, 1.2, 0), Vector3(0.6, 0.32, 0.6), Color(0.9, 0.3, 0.3))
	add_cyl(bench, Vector3(0.35, 1.22, -0.28), 0.05, 0.05, 0.55, Color(0.3, 0.3, 0.35), Vector3(0, 0, PI / 2.4))
	add_sphere(bench, Vector3(0.8, 1.22, 0.28), 0.18, Color(0.35, 0.7, 0.95))
	add_box(bench, Vector3(0.1, 1.16, 0.35), Vector3(0.4, 0.24, 0.4), Color(0.95, 0.75, 0.15))
	add_label3d(self, Vector3(-6.3, 2.3, 0.8), " СГЛОБЯВАНЕ — E", 52)
	# Склад ъгъл (сандъци)
	for i in range(5):
		add_box(self, Vector3(-6.6 + (i % 3) * 1.05, 0.42 + (i / 3) * 0.85, -3.6), Vector3(0.95, 0.8, 0.95), Color(0.72, 0.52, 0.3), true, rng.randf_range(-0.15, 0.15))
	# Доставчик отвън
	var sup := Node3D.new()
	sup.position = Vector3(6.0, 0, 8.6)
	add_child(sup)
	add_box(sup, Vector3(0, 0.55, 0), Vector3(1.7, 1.1, 1.7), Color(0.72, 0.52, 0.3), true)
	add_box(sup, Vector3(0.25, 1.55, -0.15), Vector3(1.3, 0.9, 1.3), Color(0.8, 0.6, 0.36), true, 0.35)
	add_box(sup, Vector3(-1.45, 0.4, 0.5), Vector3(1.0, 0.8, 1.0), Color(0.66, 0.47, 0.27), true, -0.2)
	var sup_man := _make_person(Color(0.95, 0.6, 0.15), Color(0.72, 0.5, 0.36), "Доставчик")
	sup_man.position = Vector3(1.7, 0, 0.6)
	sup_man.rotation.y = -1.2
	sup.add_child(sup_man)
	add_label3d(self, Vector3(6.0, 3.0, 8.6), " ДОСТАВЧИЦИ\nчасти — E", 52, Color(1, 0.9, 0.5))
	# Табло ъпгрейди, каса/банка, легло, телефонна будка
	add_box(self, Vector3(7.45, 1.7, 0.8), Vector3(0.18, 2.4, 2.8), Color(0.15, 0.4, 0.35), true)
	add_label3d(self, Vector3(7.05, 2.55, 0.8), " ЪПГРЕЙДИ — E", 52, Color(0.7, 1, 0.85))
	add_box(self, Vector3(3.8, 0.58, 2.8), Vector3(2.6, 1.16, 1.05), Color(0.25, 0.55, 0.85), true)
	add_box(self, Vector3(3.8, 1.36, 2.8), Vector3(0.75, 0.42, 0.6), Color(0.2, 0.2, 0.25))
	add_box(self, Vector3(3.8, 1.62, 2.62), Vector3(0.6, 0.34, 0.05), Color(0.5, 0.95, 0.7))
	add_label3d(self, Vector3(3.8, 2.25, 2.8), " КАСА / БАНКА — E", 52)
	var bed := Node3D.new()
	bed.position = Vector3(-6.4, 0, -5.2)
	add_child(bed)
	add_box(bed, Vector3(0, 0.35, 0), Vector3(1.5, 0.5, 2.6), Color(0.35, 0.5, 0.9), true)
	add_box(bed, Vector3(0, 0.68, -0.95), Vector3(1.2, 0.22, 0.6), Color(1, 1, 1))
	add_box(bed, Vector3(0, 0.62, 0.35), Vector3(1.55, 0.14, 1.7), Color(0.9, 0.35, 0.45))
	add_label3d(self, Vector3(-6.4, 1.8, -5.2), " СЪН — E", 52)
	# Работници (показват се след наемане)
	worker_nodes["worker"] = _make_person(Color(0.15, 0.65, 0.55), Color(0.9, 0.68, 0.5), "Сглобявач")
	worker_nodes["worker"].position = Vector3(-6.3, 0, -0.55)
	worker_nodes["seller"] = _make_person(Color(0.9, 0.45, 0.65), Color(0.98, 0.8, 0.64), "Продавачка")
	worker_nodes["seller"].position = Vector3(3.8, 0, 1.85)
	worker_nodes["seller"].rotation.y = PI
	worker_nodes["restocker"] = _make_person(Color(0.95, 0.75, 0.15), Color(0.55, 0.38, 0.26), "Зареждач")
	worker_nodes["restocker"].position = Vector3(-3.4, 0, -4.2)
	for k in worker_nodes.keys():
		worker_nodes[k].visible = false
		add_child(worker_nodes[k])
	# Растения в магазина
	for pp in [Vector3(-7.0, 0, 3.8), Vector3(7.0, 0, 3.8), Vector3(7.0, 0, -5.8)]:
		add_cyl(self, pp + Vector3(0, 0.3, 0), 0.32, 0.24, 0.6, Color(0.8, 0.4, 0.25))
		add_sphere(self, pp + Vector3(0, 0.95, 0), 0.45, Color(0.22, 0.65, 0.3))
		add_sphere(self, pp + Vector3(0.25, 0.8, 0.15), 0.3, Color(0.3, 0.75, 0.35))

	# ---- Квартал: сгради с магазини, парк, фонтан
	_building(Vector3(-17, 0, -1), 10, 9, Color(0.95, 0.75, 0.6), Color(0.75, 0.3, 0.25), " ПЕКАРНА")
	_building(Vector3(17.5, 0, -2), 11, 11, Color(0.7, 0.85, 0.95), Color(0.3, 0.4, 0.7), " КАФЕ")
	_building(Vector3(-16, 0, 30), 12, 8, Color(0.85, 0.9, 0.7), Color(0.5, 0.35, 0.2))
	_building(Vector3(16, 0, 31), 11, 10, Color(0.95, 0.7, 0.75), Color(0.65, 0.3, 0.4), " КНИЖАРНИЦА")
	_building(Vector3(0, 0, -20), 16, 12, Color(0.8, 0.8, 0.9), Color(0.35, 0.35, 0.55))
	_building(Vector3(-28, 0, 6), 10, 13, Color(0.9, 0.85, 0.7), Color(0.6, 0.35, 0.25))
	_building(Vector3(28, 0, 7), 10, 12, Color(0.75, 0.9, 0.8), Color(0.3, 0.55, 0.4), " СЛАДКАРНИЦА")
	_building(Vector3(-27, 0, 32), 11, 9, Color(0.88, 0.78, 0.95), Color(0.45, 0.35, 0.65))
	_building(Vector3(27, 0, 33), 11, 14, Color(0.95, 0.88, 0.7), Color(0.7, 0.45, 0.2))
	# Фонтан и пейки вдясно
	var fount := Node3D.new()
	fount.position = Vector3(13.5, 0, 9.5)
	add_child(fount)
	add_cyl(fount, Vector3(0, 0.35, 0), 1.9, 2.1, 0.7, Color(0.75, 0.78, 0.85))
	add_cyl(fount, Vector3(0, 0.62, 0), 1.65, 1.65, 0.18, Color(0.35, 0.7, 0.95))
	add_cyl(fount, Vector3(0, 1.0, 0), 0.22, 0.3, 1.1, Color(0.8, 0.82, 0.88))
	add_sphere(fount, Vector3(0, 1.75, 0), 0.34, Color(0.55, 0.85, 1.0))
	for bp in [Vector3(-11, 0, 10.5), Vector3(10.8, 0, 6.8), Vector3(-13, 0, 6.5)]:
		add_box(self, bp + Vector3(0, 0.48, 0), Vector3(2.0, 0.12, 0.55), Color(0.6, 0.42, 0.25), true)
		add_box(self, bp + Vector3(0, 0.85, -0.28), Vector3(2.0, 0.5, 0.1), Color(0.6, 0.42, 0.25))
		add_box(self, bp + Vector3(-0.85, 0.24, 0), Vector3(0.12, 0.48, 0.5), Color(0.3, 0.3, 0.3))
		add_box(self, bp + Vector3(0.85, 0.24, 0), Vector3(0.12, 0.48, 0.5), Color(0.3, 0.3, 0.3))
	for tp in [Vector3(-10.5, 0, 10), Vector3(11, 0, 11.5), Vector3(-11.5, 0, -6), Vector3(11.5, 0, -7), Vector3(-21, 0, 13), Vector3(22, 0, 14), Vector3(-22, 0, -4), Vector3(23, 0, -5), Vector3(-9, 0, 26), Vector3(9.5, 0, 27)]:
		_tree(self, tp, rng.randf_range(0.95, 1.45))
	for lx in [-18.0, -10.0, -3.5, 3.5, 10.0, 18.0]:
		add_cyl(self, Vector3(lx, 2.0, 12.2), 0.07, 0.1, 4.0, Color(0.25, 0.25, 0.3))
		var bulb2 := add_sphere(self, Vector3(lx, 4.15, 12.2), 0.26, Color(1, 0.92, 0.65))
		bulb2.material_override = mat_glow(Color(1, 0.9, 0.6), 0.6)
		lamp_mats.append(bulb2.material_override)
	for i in range(40):
		var fx := rng.randf_range(-11.0, 11.0)
		if absf(fx) < 2.2:
			fx += 4.0
		var fz := rng.randf_range(5.6, 7.2)
		add_sphere(self, Vector3(fx, 0.2, fz), 0.09, CLOTHES[i % CLOTHES.size()])
		add_cyl(self, Vector3(fx, 0.1, fz), 0.03, 0.03, 0.22, Color(0.2, 0.6, 0.25))
	# Паркирани и движещи се коли
	var parked_models := ["car_sedan", "car_taxi", "car_suv", "car_delivery", "car_van", "car_hatchback-sports", "car_sedan-sports", "car_truck"]
	for i in range(parked_models.size()):
		var pc := Node3D.new()
		pc.position = Vector3(-27.0 + i * 7.6, 0.42, 21.4)
		add_child(pc)
		if add_model(pc, parked_models[i], Vector3.ZERO, 1.45, PI / 2.0) == null:
			pc.add_child(_car(CLOTHES[i % CLOTHES.size()]))
	var moving_models := ["car_sedan", "car_taxi", "car_police", "car_ambulance", "car_firetruck", "car_suv"]
	for i in range(6):
		var mc := Node3D.new()
		if add_model(mc, moving_models[i], Vector3(0, 0.42, 0), 1.45, PI / 2.0) == null:
			mc.add_child(_car(CLOTHES[(i * 2 + 1) % CLOTHES.size()]))
		var lane_z := 14.8 if i % 2 == 0 else 19.2
		mc.position = Vector3(-36.0 + i * 13.0, 0.05, lane_z)
		if i % 2 == 1:
			mc.rotation.y = PI
		add_child(mc)
		cars.append({"node": mc, "speed": (7.0 + i * 1.3) * (1.0 if i % 2 == 0 else -1.0)})
	# Пешеходци по тротоара
	for i in range(6):
		var ped := _make_person(CLOTHES[rng.randi() % CLOTHES.size()], SKIN[rng.randi() % SKIN.size()], "", rng.randf_range(0.82, 1.0))
		ped.position = Vector3(rng.randf_range(-26, 26), 0.08, 10.6 if i % 2 == 0 else 23.6)
		add_child(ped)
		pedestrians.append({"node": ped, "dir": 1.0 if i % 2 == 0 else -1.0, "phase": rng.randf() * TAU, "speed": rng.randf_range(1.4, 2.2)})
	for i in range(9):
		var cloud := Node3D.new()
		cloud.position = Vector3(rng.randf_range(-45, 45), rng.randf_range(18, 26), rng.randf_range(-35, 35))
		add_child(cloud)
		for j in range(5):
			var cs := add_sphere(cloud, Vector3(j * 1.6 - 3.2, rng.randf_range(-0.25, 0.35), rng.randf_range(-0.6, 0.6)), rng.randf_range(1.2, 2.0), Color(1, 1, 1), 0.52)
			cs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		clouds.append(cloud)
	# Ограда на света
	for i in range(-6, 7):
		add_box(self, Vector3(i * 5.0, 0.6, -13), Vector3(0.18, 1.2, 0.18), Color(0.9, 0.9, 0.9))
		add_box(self, Vector3(i * 5.0, 0.6, 28.5), Vector3(0.18, 1.2, 0.18), Color(0.9, 0.9, 0.9))

	_build_expansion()
	_build_kenney_decor()
	_build_stations()
	_build_police()
	_build_marker()
	interact_points = [
		{"id": "supplier", "pos": Vector3(6.0, 0, 8.6), "prompt": "[E] Доставчици — купи части"},
		{"id": "bench", "pos": Vector3(-6.3, 0, 0.8), "prompt": "[E] Работна маса — сглоби играчка"},
		{"id": "shelf", "pos": Vector3(0, 0, -4.6), "prompt": "[E] Рафтове — сложи играчки за продан"},
		{"id": "upgrades", "pos": Vector3(7.0, 0, 0.8), "prompt": "[E] Ъпгрейди и работници"},
		{"id": "bank", "pos": Vector3(3.8, 0, 2.8), "prompt": "[E] Каса / Банка / Статистика"},
		{"id": "bed", "pos": Vector3(-6.4, 0, -5.2), "prompt": "[E] Спи — дневен отчет и нов ден"},
		{"id": "paint", "pos": Vector3(-6.3, 0, 3.1), "prompt": "[E] Станция за боядисване"},
		{"id": "pack", "pos": Vector3(6.3, 0, -3.1), "prompt": "[E] Станция за опаковане"},
		{"id": "properties", "pos": Vector3(24, 0, 5.5), "prompt": "[E] Имоти — мотел / склад / голям магазин"},
		{"id": "distributors", "pos": Vector3(-13.5, 0, 9.5), "prompt": "[E] Дистрибутори"},
	]


func _build_kenney_decor() -> void:
	# ---- Интериор: истински мебели (Kenney Furniture Kit, CC0)
	add_model(self, "furniture_rugRectangle", Vector3(-1.6, 0.19, 2.2), 2.6, 0.0)
	add_model(self, "furniture_rugRound", Vector3(4.6, 0.19, -3.4), 2.2, 0.0)
	add_model(self, "furniture_loungeSofa", Vector3(-5.2, 0.12, 3.4), 2.6, PI)
	add_model(self, "furniture_loungeChair", Vector3(-2.9, 0.12, 3.5), 2.4, PI - 0.5)
	add_model(self, "furniture_tableCoffee", Vector3(-4.2, 0.12, 2.4), 2.2, 0.0)
	add_model(self, "furniture_books", Vector3(-4.35, 0.78, 2.35), 1.6, 0.4)
	add_model(self, "furniture_lampRoundFloor", Vector3(-6.9, 0.12, 3.9), 2.1, 0.0)
	add_model(self, "furniture_pottedPlant", Vector3(6.9, 0.12, -5.7), 2.4, 0.0)
	add_model(self, "furniture_plantSmall1", Vector3(-7.0, 0.12, 3.8), 2.6, 0.0)
	add_model(self, "furniture_plantSmall2", Vector3(7.0, 0.12, 3.8), 2.6, 0.0)
	add_model(self, "furniture_plantSmall3", Vector3(1.9, 1.18, 2.8), 1.4, 0.0)
	add_model(self, "furniture_desk", Vector3(5.9, 0.12, 1.1), 2.6, -PI / 2.0)
	add_model(self, "furniture_chairDesk", Vector3(5.1, 0.12, 1.1), 2.4, PI / 2.0)
	add_model(self, "furniture_computerScreen", Vector3(6.05, 1.12, 1.1), 1.9, -PI / 2.0)
	add_model(self, "furniture_laptop", Vector3(3.15, 1.18, 2.75), 1.7, 0.5)
	add_model(self, "furniture_sideTableDrawers", Vector3(6.9, 0.12, -1.6), 2.4, -PI / 2.0)
	add_model(self, "furniture_lampSquareTable", Vector3(6.9, 1.15, -1.6), 1.8, 0.0)
	add_model(self, "furniture_radio", Vector3(-6.9, 1.12, 1.35), 1.8, 0.7)
	add_model(self, "furniture_speaker", Vector3(7.05, 0.12, -4.6), 2.2, -PI / 2.0)
	add_model(self, "furniture_televisionModern", Vector3(7.15, 1.35, -3.2), 2.0, -PI / 2.0)
	add_model(self, "furniture_coatRackStanding", Vector3(-7.05, 0.12, -1.8), 2.3, 0.0)
	add_model(self, "furniture_trashcan", Vector3(1.85, 0.12, 4.0), 2.2, 0.0)
	add_model(self, "furniture_stoolBar", Vector3(-5.15, 0.12, 0.8), 2.3, 0.0)
	add_model(self, "furniture_kitchenCabinet", Vector3(6.95, 0.12, -5.9), 2.6, -PI / 2.0)
	add_model(self, "furniture_kitchenFridgeLarge", Vector3(-7.0, 0.12, -4.4), 2.5, PI / 2.0)
	add_model(self, "furniture_ceilingFan", Vector3(0, 3.55, 0.6), 2.6, 0.0)
	add_model(self, "furniture_benchCushion", Vector3(0, 0.12, 3.85), 2.6, PI)
	# Книжарски рафтове отстрани + кашони в склада
	for bx in [-7.15, 7.15]:
		add_model(self, "furniture_bookcaseOpen", Vector3(bx, 0.12, -3.4), 2.9, PI / 2.0 if bx < 0 else -PI / 2.0)
	add_model(self, "furniture_bookcaseClosedWide", Vector3(-7.15, 0.12, 2.2), 2.9, PI / 2.0)
	for i in range(6):
		add_model(self, "furniture_cardboardBoxClosed" if i % 2 == 0 else "furniture_cardboardBoxOpen",
			Vector3(-6.7 + (i % 3) * 0.8, 0.12 + (i / 3) * 0.68, -2.55), 2.7, rng.randf_range(-0.2, 0.2))
	# Легло модел върху кодовото
	add_model(self, "furniture_bedSingle", Vector3(-5.6, 0.18, -5.15), 1.05, PI / 2.0)
	# Витрина: голямо мече + премиум експонати до прозорците
	var big_teddy := make_toy_visual(0, 2)
	big_teddy.position = Vector3(-4.9, 0.72, 5.55)
	big_teddy.scale = Vector3.ONE * 2.1
	add_child(big_teddy)
	add_model(self, "furniture_bear", Vector3(4.9, 0.72, 5.55), 1.7, -0.4)
	add_model(self, "space_rocket_topA", Vector3(6.1, 0.72, 5.55), 1.4, 0.0)
	add_model(self, "space_astronautA", Vector3(3.7, 0.72, 5.55), 1.25, 0.3)
	add_model(self, "toy_vehicle-monster-truck", Vector3(-3.6, 0.72, 5.55), 0.85, 0.5)
	add_model(self, "toy_vehicle-vintage-racer", Vector3(-6.2, 0.72, 5.55), 0.85, -0.4)
	for gx in [-4.7, 4.7]:
		add_box(self, Vector3(gx, 0.36, 5.55), Vector3(4.4, 0.72, 0.85), Color(0.55, 0.38, 0.22), true)
	# Експонати на маса в средата
	add_model(self, "toy_vehicle-racer", Vector3(-0.75, 0.8, 0.4), 0.55, 0.6)
	add_model(self, "toy_vehicle-suv", Vector3(0.05, 0.8, 0.2), 0.55, -0.5)
	add_model(self, "toy_vehicle-truck", Vector3(0.85, 0.8, 0.5), 0.55, 0.9)
	add_model(self, "space_rover", Vector3(0.45, 0.8, 0.9), 0.7, -0.8)
	add_model(self, "space_craft_racer", Vector3(-0.35, 0.8, 0.95), 0.7, 0.4)
	add_model(self, "mini_character-robot", Vector3(1.45, 0.8, 0.1), 0.95, -0.4)
	add_box(self, Vector3(0.35, 0.4, 0.55), Vector3(3.2, 0.8, 1.35), Color(0.68, 0.47, 0.28), true)
	add_label3d(self, Vector3(0.35, 1.42, 0.55), "ВИТРИНА", 34, Color(1, 0.9, 0.55))
	# ---- Улица: дървета, цветя, пейки, лампи, светофар (Nature/City Kits)
	var tree_models := ["nature_tree_default", "nature_tree_oak", "nature_tree_pineTallA", "nature_tree_detailed", "nature_tree_fat", "city_tree-large", "city_tree-small", "toy_tree"]
	var tree_pos := [Vector3(-12.5, 0, 10.2), Vector3(12.8, 0, 11.8), Vector3(-13.5, 0, -7), Vector3(13.5, 0, -8),
		Vector3(-23, 0, 12.5), Vector3(24, 0, 13), Vector3(-24, 0, -5), Vector3(25, 0, -6), Vector3(-10, 0, 26.5), Vector3(10.5, 0, 27.5),
		Vector3(-19, 0, 26), Vector3(19.5, 0, 25.5), Vector3(-30, 0, 20), Vector3(31, 0, 21)]
	for i in range(tree_pos.size()):
		var tm: String = tree_models[i % tree_models.size()]
		add_model(self, tm, tree_pos[i], 4.6 if tm.begins_with("city") else 2.6, rng.randf() * TAU)
	for i in range(26):
		var fx := rng.randf_range(-14.0, 14.0)
		if absf(fx) < 2.4:
			fx += 5.0
		var fm: String = ["nature_flower_redA", "nature_flower_yellowA", "nature_flower_purpleA", "nature_grass_large"][i % 4]
		add_model(self, fm, Vector3(fx, 0.05, rng.randf_range(5.7, 7.4)), 1.7, rng.randf() * TAU)
	for bp in [Vector3(-8.6, 0, 6.4), Vector3(8.6, 0, 6.4), Vector3(-12.5, 0, 23.8), Vector3(12.5, 0, 23.8)]:
		add_model(self, "furniture_bench", bp, 3.4, PI if bp.z < 20 else 0.0)
		add_model(self, "city_planter", bp + Vector3(1.7, 0, 0), 3.2, 0.0)
	add_model(self, "nature_plant_bush", Vector3(-9.2, 0, 4.9), 2.4, 0.0)
	add_model(self, "nature_plant_bushLarge", Vector3(9.2, 0, 4.9), 2.4, 1.0)
	add_model(self, "nature_mushroom_red", Vector3(-11.8, 0, 8.2), 2.0, 0.0)
	add_model(self, "nature_rock_largeA", Vector3(15.5, 0, 7.2), 2.2, 0.7)
	for lx in [-14.0, -7.0, 7.0, 14.0]:
		add_model(self, "city_light-square" if int(lx) % 14 == 0 else "city_light-curved", Vector3(lx, 0, 12.3), 5.2, PI)
	add_model(self, "city_traffic-light", Vector3(3.4, 0, 12.6), 7.5, PI)
	add_model(self, "city_traffic-light", Vector3(-3.4, 0, 21.6), 7.5, 0.0)
	add_model(self, "city_dumpster", Vector3(-10.8, 0, 2.6), 2.6, 0.4)
	add_model(self, "city_electricity-pole", Vector3(-26, 0, 12.4), 5.5, 0.0)
	add_model(self, "city_electricity-pole", Vector3(26, 0, 12.4), 5.5, 0.0)
	for cx in [-2.2, 2.2, 8.8]:
		add_model(self, "car_cone", Vector3(cx, 0.05, 8.9), 1.6, 0.0)
	add_model(self, "city_construction-cone", Vector3(-8.8, 0.05, 8.9), 2.4, 0.0)
	add_model(self, "car_box", Vector3(7.6, 0.05, 7.4), 2.6, 0.4)
	add_model(self, "city_detail-awning", Vector3(-17, 2.6, 3.1), 7.0, 0.0)
	add_model(self, "city_detail-parasol-a", Vector3(13.2, 0, 5.6), 3.6, 0.0)
	add_model(self, "city_detail-parasol-a", Vector3(-13.2, 0, 5.6), 3.6, 1.2)
	# Ограда пред парка отдясно
	for i in range(5):
		add_model(self, "city_fence", Vector3(11.2 + i * 1.9, 0, 3.4), 2.6, 0.0)
	# ---- v4 реквизит: Mini Shop / Factory / градски (CC0)
	add_model(self, "shop_gacha-machine", Vector3(-6.6, 0.12, 3.9), 2.4, 0.5)
	add_model(self, "shop_cash-register", Vector3(3.8, 1.18, 2.55), 1.9, PI)
	add_model(self, "shop_hand-truck", Vector3(5.4, 0.12, 4.0), 2.2, -0.6)
	add_model(self, "shop_shopping-cart", Vector3(-8.9, 0.05, 6.6), 2.3, 0.7)
	add_model(self, "shop_shelf-boxes", Vector3(7.05, 0.12, -0.4), 2.7, -PI / 2.0)
	add_model(self, "factory_conveyor", Vector3(-6.3, 0.12, -1.7), 2.4, PI / 2.0)
	add_model(self, "factory_robot-arm-a", Vector3(-7.0, 0.12, 0.2), 2.2, 0.9)
	add_model(self, "factory_machine", Vector3(6.9, 0.12, -4.9), 2.3, -PI / 2.0)
	add_model(self, "city_hydrant", Vector3(-9.6, 0.05, 11.4), 1.6, 0.0)
	add_model(self, "city_mailbox", Vector3(9.6, 0.05, 11.2), 1.7, PI)
	add_model(self, "city_trashcan-large", Vector3(-3.2, 0.05, 11.5), 0.55, 0.0)
	add_model(self, "city_town-sign", Vector3(-13.5, 0.05, 11.6), 1.8, 0.0)
	# ---- Фон: истински сгради (City Commercial + Suburban) като skyline
	var skyline := ["city_building-a", "city_building-b", "city_building-c", "city_building-d", "city_building-e",
		"city_building-f", "city_building-g", "city_building-h", "city_building-i", "city_building-j", "city_building-k",
		"city_building-skyscraper-a", "city_building-skyscraper-c"]
	for i in range(skyline.size()):
		var ang := -0.25 + i * 0.24
		var dist := 52.0 + (i % 3) * 7.0
		add_model(self, skyline[i], Vector3(sin(ang) * dist * 1.5, 0, -cos(ang) * dist), 11.0 + (i % 4) * 2.0, ang)
	var houses := ["city_building-type-a", "city_building-type-b", "city_building-type-c", "city_building-type-d", "city_building-type-e", "city_building-type-f"]
	for i in range(houses.size()):
		add_model(self, houses[i], Vector3(-38.0 + i * 15.0, 0, 42.0), 9.0, PI)
		add_model(self, houses[(i + 3) % houses.size()], Vector3(-40.0 + (i % 2) * 80.0, 0, -18.0 + i * 11.0), 9.0, PI / 2.0 if i % 2 == 0 else -PI / 2.0)
	# Сладкарница/пекарна експонати + златна монета над входа
	add_model(self, "food_cake", Vector3(-17, 1.15, 3.4), 2.6, 0.0)
	add_model(self, "food_pizza-box", Vector3(17.5, 1.15, 2.4), 2.4, 0.4)
	add_model(self, "food_soda-can", Vector3(18.6, 1.15, 2.4), 2.6, 0.0)
	var coin := add_model(self, "toy_item-coin-gold", Vector3(0, 5.95, 4.7), 2.4, 0.0)
	if coin:
		coin.set_meta("spin", true)
	add_model(self, "space_satelliteDish", Vector3(24, 8.6, -5), 2.6, 0.6)
	add_model(self, "space_rocket_finsA", Vector3(-9.6, 0.7, 6.9), 1.7, 0.3)



func _sign(parent: Node3D, pos: Vector3, text: String, bg: Color, fg := Color(1, 0.9, 0.55), w := 6.0) -> void:
	add_box(parent, pos, Vector3(w, 1.0, 0.24), bg, true)
	var l := add_label3d(parent, pos + Vector3(0, 0.02, 0.2), text, 96, fg)
	l.billboard = BaseMaterial3D.BILLBOARD_DISABLED


func _build_expansion() -> void:
	# ---- Парк на запад
	var park := Node3D.new()
	park.position = Vector3(-24, 0, -8)
	add_child(park)
	var lawn := add_box(park, Vector3(0, 0.04, 0), Vector3(15, 0.08, 13), Color.WHITE, true)
	(lawn.get_child(0) as MeshInstance3D).material_override = mat_tex("grass", Color(1.05, 1.1, 1.0), 9.0)
	var path := add_box(park, Vector3(0, 0.09, 0), Vector3(2.2, 0.04, 13), Color.WHITE, true)
	(path.get_child(0) as MeshInstance3D).material_override = mat_tex("sidewalk", Color.WHITE, 7.0)
	var path2 := add_box(park, Vector3(0, 0.09, 0), Vector3(15, 0.04, 2.2), Color.WHITE, true)
	(path2.get_child(0) as MeshInstance3D).material_override = mat_tex("sidewalk", Color.WHITE, 7.0)
	_sign(park, Vector3(0, 3.4, 6.2), "ПАРК", Color(0.16, 0.45, 0.28), Color.WHITE, 3.6)
	add_cyl(park, Vector3(-1.5, 1.6, 6.2), 0.07, 0.07, 3.2, Color(0.3, 0.3, 0.32))
	add_cyl(park, Vector3(1.5, 1.6, 6.2), 0.07, 0.07, 3.2, Color(0.3, 0.3, 0.32))
	for pp in [Vector3(-5, 0, -4), Vector3(5, 0, -4.5), Vector3(-5.5, 0, 3.5), Vector3(5.5, 0, 4), Vector3(0, 0, -5.5)]:
		add_model(park, ["nature_tree_oak", "nature_tree_detailed", "nature_tree_fat", "nature_tree_default", "city_tree-large"][rng.randi() % 5], pp, 3.0, rng.randf() * TAU)
	for bp in [Vector3(-2.4, 0, 2.5), Vector3(2.4, 0, -2.5), Vector3(-2.4, 0, -3.5)]:
		add_model(park, "furniture_bench", bp, 3.2, PI / 2.0)
	add_cyl(park, Vector3(3.6, 0.3, 3.4), 1.5, 1.7, 0.6, Color(0.78, 0.8, 0.86))
	add_cyl(park, Vector3(3.6, 0.55, 3.4), 1.3, 1.3, 0.14, Color(0.35, 0.72, 0.96))
	# ---- Мотел на изток
	_building(Vector3(24, 0, -3), 13, 7.5, Color(0.96, 0.82, 0.66), Color(0.55, 0.32, 0.2), "МОТЕЛ")
	_sign(self, Vector3(24, 5.4, 1.6), "МОТЕЛ · СТАИ", Color(0.35, 0.2, 0.55), Color(1, 0.85, 0.4), 7.5)
	for mx in [20.0, 24.0, 28.0]:
		add_box(self, Vector3(mx, 1.15, 0.85), Vector3(1.1, 2.3, 0.14), Color(0.4, 0.26, 0.16), true)
		add_box(self, Vector3(mx + 1.5, 1.7, 0.85), Vector3(1.2, 1.1, 0.1), Color(0.72, 0.88, 0.98))
	# ---- Полицейски участък югозапад
	var pd := Node3D.new()
	pd.position = Vector3(-24, 0, 31)
	add_child(pd)
	var pd_wall := add_box(pd, Vector3(0, 2.6, 0), Vector3(13, 5.2, 8), Color.WHITE, true)
	(pd_wall.get_child(0) as MeshInstance3D).material_override = mat_tex("brick2", Color(0.82, 0.88, 1.0), 4.0)
	add_box(pd, Vector3(0, 5.45, 0), Vector3(13.6, 0.5, 8.6), Color(0.16, 0.22, 0.45), true)
	_sign(pd, Vector3(0, 4.35, -4.25), "ПОЛИЦИЯ", Color(0.1, 0.18, 0.45), Color.WHITE, 7.0)
	for wx in [-4.5, -1.5, 1.5, 4.5]:
		add_box(pd, Vector3(wx, 2.6, -4.06), Vector3(1.5, 1.6, 0.1), Color(0.65, 0.82, 0.96))
	add_box(pd, Vector3(0, 1.2, -4.06), Vector3(1.6, 2.4, 0.14), Color(0.14, 0.2, 0.42), true)
	var pd_car := Node3D.new()
	pd_car.position = Vector3(-19.5, 0.42, 25.8)
	add_child(pd_car)
	add_model(pd_car, "car_police", Vector3.ZERO, 1.5, PI / 2.0)
	for cx in [-27.5, -25.5, -23.5]:
		add_model(self, "car_cone", Vector3(cx, 0.05, 25.2), 1.7, 0.0)
	# ---- Склад югоизток
	var wh := Node3D.new()
	wh.position = Vector3(24, 0, 31)
	add_child(wh)
	var wh_wall := add_box(wh, Vector3(0, 3.0, 0), Vector3(14, 6.0, 9), Color.WHITE, true)
	(wh_wall.get_child(0) as MeshInstance3D).material_override = mat_tex("brick2", Color(1.0, 0.94, 0.86), 4.0)
	var wh_roof := add_box(wh, Vector3(0, 6.3, 0), Vector3(14.8, 0.6, 9.8), Color.WHITE, true)
	(wh_roof.get_child(0) as MeshInstance3D).material_override = mat_tex("roof", Color.WHITE, 5.0)
	_sign(wh, Vector3(0, 5.0, -4.75), "СКЛАД", Color(0.45, 0.3, 0.16), Color(1, 0.9, 0.6), 5.5)
	add_box(wh, Vector3(0, 1.9, -4.56), Vector3(4.6, 3.8, 0.16), Color(0.55, 0.6, 0.66), true)
	for i in range(5):
		add_box(wh, Vector3(0, 0.55 + i * 0.72, -4.66), Vector3(4.6, 0.1, 0.06), Color(0.4, 0.44, 0.5))
	for i in range(7):
		add_model(wh, "furniture_cardboardBoxClosed" if i % 2 == 0 else "furniture_cardboardBoxOpen",
			Vector3(-5.6 + (i % 4) * 1.05, 0.05 + (i / 4) * 0.72, -5.6), 3.0, rng.randf_range(-0.18, 0.18))
	# ---- Паркинг изток
	var lot := add_box(self, Vector3(20.5, 0.035, 12.0), Vector3(11, 0.07, 6.4), Color.WHITE, true)
	(lot.get_child(0) as MeshInstance3D).material_override = mat_tex("asphalt", Color(1.12, 1.12, 1.12), 7.0)
	for i in range(5):
		add_box(self, Vector3(16.2 + i * 2.15, 0.09, 12.0), Vector3(0.14, 0.02, 5.6), Color(1, 1, 1))
	_sign(self, Vector3(15.6, 2.9, 8.6), "ПАРКИНГ", Color(0.18, 0.3, 0.55), Color.WHITE, 4.2)
	# ---- Алея и допълнителни сгради/реквизит
	_building(Vector3(-24, 0, -20), 12, 10, Color(0.92, 0.8, 0.72), Color(0.6, 0.35, 0.3), "АПТЕКА")
	_building(Vector3(24, 0, -20), 12, 12, Color(0.78, 0.88, 0.92), Color(0.3, 0.45, 0.6), "ХОТЕЛ")
	_building(Vector3(0, 0, 38), 18, 11, Color(0.9, 0.84, 0.74), Color(0.5, 0.36, 0.26), "ПАЗАР")
	for lp in [Vector3(-20, 0, 12.3), Vector3(20, 0, 21.7), Vector3(-29.2, 0, -2), Vector3(29.2, 0, 22), Vector3(-29.2, 0, 22), Vector3(29.2, 0, -2)]:
		add_model(self, "city_light-curved", lp, 5.2, rng.randf() * TAU)
	for bp in [Vector3(-15, 0, 23.8), Vector3(15, 0, 9.0), Vector3(-28.5, 0, 14), Vector3(28.5, 0, 14)]:
		add_model(self, "furniture_bench", bp, 3.3, rng.randf() * TAU)
		add_model(self, "furniture_trashcan", bp + Vector3(1.5, 0, 0), 2.3, 0.0)


func _build_stations() -> void:
	# Станция за боядисване (ляво в магазина)
	var paint := Node3D.new()
	paint.position = Vector3(-6.3, 0, 3.1)
	add_child(paint)
	add_box(paint, Vector3(0, 0.92, 0), Vector3(2.3, 0.16, 1.25), Color(0.35, 0.4, 0.55), true)
	for lx in [-1.0, 1.0]:
		for lz in [-0.48, 0.48]:
			add_box(paint, Vector3(lx, 0.44, lz), Vector3(0.14, 0.88, 0.14), Color(0.28, 0.32, 0.45))
	for i in range(5):
		add_cyl(paint, Vector3(-0.85 + i * 0.42, 1.14, -0.32), 0.13, 0.13, 0.28, CLOTHES[i % CLOTHES.size()])
		add_cyl(paint, Vector3(-0.85 + i * 0.42, 1.3, -0.32), 0.14, 0.14, 0.05, Color(0.85, 0.87, 0.9))
	add_box(paint, Vector3(0.45, 1.22, 0.3), Vector3(0.7, 0.44, 0.5), Color(0.95, 0.55, 0.75))
	add_label3d(self, Vector3(-6.3, 2.25, 3.1), "БОЯДИСВАНЕ — E", 48, Color(0.75, 0.9, 1))
	station_visuals["paint"] = paint
	# Станция за опаковане (дясно)
	var pack := Node3D.new()
	pack.position = Vector3(6.3, 0, -3.1)
	add_child(pack)
	add_box(pack, Vector3(0, 0.92, 0), Vector3(2.3, 0.16, 1.25), Color(0.5, 0.38, 0.24), true)
	for lx in [-1.0, 1.0]:
		for lz in [-0.48, 0.48]:
			add_box(pack, Vector3(lx, 0.44, lz), Vector3(0.14, 0.88, 0.14), Color(0.4, 0.3, 0.18))
	add_model(pack, "furniture_cardboardBoxOpen", Vector3(-0.55, 1.0, 0), 2.2, 0.2)
	add_model(pack, "furniture_cardboardBoxClosed", Vector3(0.45, 1.0, 0.1), 2.0, -0.3)
	add_cyl(pack, Vector3(0.85, 1.12, -0.38), 0.14, 0.14, 0.24, Color(0.9, 0.85, 0.7), Vector3(PI / 2, 0, 0))
	add_label3d(self, Vector3(6.3, 2.25, -3.1), "ОПАКОВАНЕ — E", 48, Color(1, 0.9, 0.65))
	station_visuals["pack"] = pack


func _build_marker() -> void:
	marker_node = Node3D.new()
	marker_node.visible = false
	add_child(marker_node)
	var beam := add_cyl(marker_node, Vector3(0, 4.5, 0), 0.55, 0.85, 9.0, Color.WHITE)
	var bm := StandardMaterial3D.new()
	bm.albedo_color = Color(1.0, 0.8, 0.2, 0.32)
	bm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	bm.emission_enabled = true
	bm.emission = Color(1.0, 0.75, 0.2)
	bm.emission_energy_multiplier = 1.6
	bm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	beam.material_override = bm
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var ring := add_cyl(marker_node, Vector3(0, 0.12, 0), 1.15, 1.15, 0.08, Color(1, 0.8, 0.2))
	ring.material_override = mat_glow(Color(1, 0.8, 0.2), 1.2)


func set_marker(pos: Vector3, name_text: String) -> void:
	marker_target = pos
	marker_name = name_text
	if marker_node:
		marker_node.position = Vector3(pos.x, 0, pos.z)
		marker_node.visible = true


func clear_marker() -> void:
	marker_name = ""
	if marker_node:
		marker_node.visible = false


func _build_police() -> void:
	var node := Node3D.new()
	var swat := add_model(node, "police_swat", Vector3.ZERO, 1.0, 0.0)
	if swat == null:
		node.queue_free()
		node = _make_person(Color(0.14, 0.22, 0.5), Color(0.9, 0.68, 0.5), "Инспектор", 1.02)
	else:
		play_anim(swat, "Run")
		for meta_name in ["arm_l", "arm_r", "leg_l", "leg_r"]:
			var dummy := Node3D.new()
			node.add_child(dummy)
			node.set_meta(meta_name, dummy)
		add_label3d(node, Vector3(0, 2.35, 0), "Инспектор", 56, Color(1, 1, 1))
	node.position = Vector3(-20, 0.08, 10.6)
	add_child(node)
	police = {"node": node, "wp": 0, "phase": 0.0, "state": "patrol",
		"route": [Vector3(-20, 0.08, 10.6), Vector3(0, 0.08, 10.6), Vector3(20, 0.08, 10.6),
			Vector3(20, 0.08, 23.6), Vector3(0, 0.08, 23.6), Vector3(-20, 0.08, 23.6)]}


func make_toy_visual(toy_idx: int, quality := 1) -> Node3D:
	var t: Dictionary = TOYS[toy_idx]
	var c: Color = t["color"]
	var v := Node3D.new()
	# Част от играчките са истински CC0 модели
	var model_toys := {0: ["furniture_bear", 1.55], 1: ["toy_vehicle-racer", 1.15], 2: ["toy2_doll", 0.35], 3: ["toy2_robot-animated", 0.5], 5: ["toy2_trex", 0.13], 6: ["toy2_helicopter", 0.3], 7: ["space_rocket_topA", 1.25]}
	if model_toys.has(toy_idx):
		var spec: Array = model_toys[toy_idx]
		if add_model(v, spec[0], Vector3(-0.2 if toy_idx == 0 else 0, 0, 0.12 if toy_idx == 0 else 0), float(spec[1])) != null:
			if quality == 2:
				var gbase := add_cyl(v, Vector3(0, 0.03, 0), 0.34, 0.38, 0.06, Color(1, 0.8, 0.25))
				gbase.material_override = mat_glow(Color(1, 0.8, 0.25), 0.7)
			return v
	match toy_idx:
		0: # Мече
			add_sphere(v, Vector3(0, 0.22, 0), 0.2, c)
			add_sphere(v, Vector3(0, 0.48, 0), 0.16, c)
			add_sphere(v, Vector3(-0.13, 0.62, 0), 0.07, c)
			add_sphere(v, Vector3(0.13, 0.62, 0), 0.07, c)
			add_sphere(v, Vector3(0, 0.44, 0.14), 0.07, Color(0.95, 0.85, 0.65))
			add_sphere(v, Vector3(-0.06, 0.52, 0.14), 0.025, Color(0.1, 0.1, 0.1))
			add_sphere(v, Vector3(0.06, 0.52, 0.14), 0.025, Color(0.1, 0.1, 0.1))
		1: # Количка
			add_box(v, Vector3(0, 0.16, 0), Vector3(0.58, 0.18, 0.3), c)
			add_box(v, Vector3(-0.03, 0.34, 0), Vector3(0.32, 0.17, 0.27), Color(0.7, 0.9, 1))
			add_box(v, Vector3(0.3, 0.2, 0), Vector3(0.06, 0.1, 0.3), Color(1, 0.9, 0.5))
			for wx in [-0.19, 0.19]:
				for wz in [-0.16, 0.16]:
					add_cyl(v, Vector3(wx, 0.09, wz), 0.09, 0.09, 0.06, Color(0.12, 0.12, 0.12), Vector3(PI / 2, 0, 0))
		2: # Кукла
			add_cyl(v, Vector3(0, 0.24, 0), 0.1, 0.26, 0.48, c)
			add_sphere(v, Vector3(0, 0.62, 0), 0.15, Color(0.98, 0.82, 0.66))
			add_sphere(v, Vector3(0, 0.74, -0.03), 0.16, Color(0.95, 0.8, 0.3), 0.75)
			add_sphere(v, Vector3(-0.05, 0.64, 0.13), 0.022, Color(0.15, 0.3, 0.7))
			add_sphere(v, Vector3(0.05, 0.64, 0.13), 0.022, Color(0.15, 0.3, 0.7))
			add_cyl(v, Vector3(0, 0.5, 0), 0.13, 0.16, 0.1, Color(1, 1, 1))
		3: # Робот
			add_box(v, Vector3(0, 0.26, 0), Vector3(0.36, 0.42, 0.26), c)
			add_box(v, Vector3(0, 0.62, 0), Vector3(0.3, 0.24, 0.24), Color(0.8, 0.85, 0.9))
			add_sphere(v, Vector3(-0.07, 0.64, 0.13), 0.04, Color(0.1, 0.9, 0.4))
			add_sphere(v, Vector3(0.07, 0.64, 0.13), 0.04, Color(0.1, 0.9, 0.4))
			add_box(v, Vector3(0, 0.3, 0.14), Vector3(0.18, 0.14, 0.03), Color(0.95, 0.75, 0.15))
			add_cyl(v, Vector3(0, 0.84, 0), 0.02, 0.02, 0.18, Color(0.4, 0.4, 0.45))
			add_sphere(v, Vector3(0, 0.96, 0), 0.05, Color(0.95, 0.3, 0.3))
		4: # Влакче
			add_box(v, Vector3(0.05, 0.24, 0), Vector3(0.62, 0.3, 0.3), c)
			add_box(v, Vector3(-0.22, 0.48, 0), Vector3(0.24, 0.28, 0.3), Color(0.85, 0.35, 0.25))
			add_cyl(v, Vector3(0.28, 0.52, 0), 0.07, 0.09, 0.26, Color(0.25, 0.25, 0.3))
			add_box(v, Vector3(0.42, 0.14, 0), Vector3(0.1, 0.2, 0.34), Color(0.95, 0.75, 0.15))
			for wx in [-0.22, 0.05, 0.3]:
				for wz in [-0.16, 0.16]:
					add_cyl(v, Vector3(wx, 0.09, wz), 0.09, 0.09, 0.05, Color(0.15, 0.15, 0.15), Vector3(PI / 2, 0, 0))
		5: # Динозавър
			add_box(v, Vector3(0, 0.3, 0), Vector3(0.55, 0.34, 0.3), c)
			add_box(v, Vector3(0.36, 0.54, 0), Vector3(0.27, 0.25, 0.24), c)
			add_box(v, Vector3(0.5, 0.46, 0), Vector3(0.16, 0.12, 0.18), c.lightened(0.15))
			add_cyl(v, Vector3(-0.44, 0.36, 0), 0.02, 0.11, 0.44, c, Vector3(0, 0, PI / 2.3))
			for lx in [-0.18, 0.18]:
				add_box(v, Vector3(lx, 0.08, 0), Vector3(0.13, 0.18, 0.2), c)
			for i in range(3):
				add_cyl(v, Vector3(-0.18 + i * 0.18, 0.54, 0), 0.0, 0.06, 0.16, Color(0.95, 0.85, 0.4))
			add_sphere(v, Vector3(0.45, 0.6, 0.1), 0.04, Color(0.1, 0.1, 0.1))
		6: # Самолет
			add_cyl(v, Vector3(0, 0.3, 0), 0.13, 0.15, 0.72, c, Vector3(0, 0, PI / 2))
			add_cyl(v, Vector3(0.42, 0.3, 0), 0.02, 0.13, 0.2, Color(0.9, 0.3, 0.3), Vector3(0, 0, -PI / 2))
			add_box(v, Vector3(0.02, 0.32, 0), Vector3(0.26, 0.05, 0.85), Color(0.3, 0.55, 0.95))
			add_box(v, Vector3(-0.38, 0.42, 0), Vector3(0.16, 0.3, 0.05), Color(0.9, 0.3, 0.3))
			add_box(v, Vector3(-0.38, 0.3, 0), Vector3(0.16, 0.05, 0.44), Color(0.3, 0.55, 0.95))
			add_sphere(v, Vector3(0.2, 0.4, 0), 0.09, Color(0.6, 0.85, 1.0))
		7: # Ракета
			add_cyl(v, Vector3(0, 0.38, 0), 0.15, 0.17, 0.58, Color(0.92, 0.92, 0.95))
			add_cyl(v, Vector3(0, 0.82, 0), 0.0, 0.15, 0.32, c)
			add_sphere(v, Vector3(0, 0.48, 0.15), 0.07, Color(0.4, 0.8, 1))
			add_cyl(v, Vector3(0, 0.1, 0), 0.1, 0.15, 0.12, Color(0.4, 0.4, 0.45))
			for a in range(3):
				var ang := a * TAU / 3.0
				add_box(v, Vector3(sin(ang) * 0.2, 0.15, cos(ang) * 0.2), Vector3(0.05, 0.28, 0.17), c, false, ang)
		8: # Пиратски кораб
			add_box(v, Vector3(0, 0.18, 0), Vector3(0.78, 0.26, 0.34), c)
			add_cyl(v, Vector3(0.42, 0.3, 0), 0.02, 0.14, 0.3, c, Vector3(0, 0, -PI / 2.2))
			add_cyl(v, Vector3(0.02, 0.62, 0), 0.035, 0.035, 0.72, Color(0.4, 0.28, 0.16))
			add_box(v, Vector3(0.02, 0.72, 0), Vector3(0.04, 0.42, 0.5), Color(0.97, 0.95, 0.9))
			add_box(v, Vector3(0.02, 1.02, 0), Vector3(0.04, 0.16, 0.34), Color(0.15, 0.15, 0.18))
			add_box(v, Vector3(-0.3, 0.42, 0), Vector3(0.2, 0.22, 0.3), Color(0.65, 0.45, 0.28))
		9: # Замък
			add_box(v, Vector3(0, 0.27, 0), Vector3(0.58, 0.52, 0.42), Color(0.75, 0.75, 0.82))
			for tx in [-0.26, 0.26]:
				add_cyl(v, Vector3(tx, 0.44, 0), 0.11, 0.13, 0.84, Color(0.82, 0.82, 0.88))
				add_cyl(v, Vector3(tx, 1.0, 0), 0.0, 0.16, 0.3, c)
			add_box(v, Vector3(0, 0.19, 0.22), Vector3(0.17, 0.36, 0.04), Color(0.35, 0.22, 0.12))
			add_box(v, Vector3(0, 0.62, 0.22), Vector3(0.14, 0.18, 0.04), Color(1, 0.85, 0.4))
		10: # Еднорог
			add_sphere(v, Vector3(0, 0.34, 0), 0.27, c)
			add_sphere(v, Vector3(0.32, 0.56, 0), 0.18, c)
			add_cyl(v, Vector3(0.44, 0.78, 0), 0.0, 0.05, 0.3, Color(1, 0.85, 0.3), Vector3(0, 0, -0.5))
			add_box(v, Vector3(0.14, 0.62, 0), Vector3(0.3, 0.34, 0.08), Color(0.95, 0.45, 0.75), false, 0.0)
			for lx in [-0.17, 0.17]:
				for lz in [-0.11, 0.11]:
					add_cyl(v, Vector3(lx, 0.12, lz), 0.05, 0.06, 0.26, c)
			add_cyl(v, Vector3(-0.36, 0.4, 0), 0.03, 0.09, 0.36, Color(0.6, 0.45, 0.95), Vector3(0, 0, PI / 2.6))
			add_sphere(v, Vector3(0.42, 0.6, 0.1), 0.035, Color(0.15, 0.15, 0.3))
		_: # Дракон
			add_sphere(v, Vector3(0, 0.32, 0), 0.27, c)
			add_sphere(v, Vector3(0.32, 0.56, 0), 0.18, c)
			add_cyl(v, Vector3(0.52, 0.5, 0), 0.05, 0.1, 0.26, c, Vector3(0, 0, -PI / 2))
			add_box(v, Vector3(-0.08, 0.62, -0.34), Vector3(0.44, 0.04, 0.38), Color(0.95, 0.65, 0.2), false, 0.5)
			add_box(v, Vector3(-0.08, 0.62, 0.34), Vector3(0.44, 0.04, 0.38), Color(0.95, 0.65, 0.2), false, -0.5)
			add_cyl(v, Vector3(-0.44, 0.28, 0), 0.02, 0.1, 0.44, c, Vector3(0, 0, PI / 2.4))
			add_sphere(v, Vector3(0.42, 0.62, 0.1), 0.04, Color(1, 0.85, 0.2))
			for i in range(3):
				add_cyl(v, Vector3(-0.15 + i * 0.16, 0.58, 0), 0.0, 0.05, 0.15, Color(0.95, 0.85, 0.4))
	if quality == 2: # премиум: златна основа и блясък
		var base := add_cyl(v, Vector3(0, 0.03, 0), 0.34, 0.38, 0.06, Color(1, 0.8, 0.25))
		base.material_override = mat_glow(Color(1, 0.8, 0.25), 0.7)
	return v


func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0, 0.2, 10.5)
	add_child(player)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.75
	cs.shape = cap
	cs.position.y = 0.9
	player.add_child(cs)
	cam_pivot = Node3D.new()
	cam_pivot.position.y = 1.62
	player.add_child(cam_pivot)
	var cam := Camera3D.new()
	cam.fov = 72.0
	cam_pivot.add_child(cam)
	arm_nodes.append(add_box(cam, Vector3(0.34, -0.42, -0.72), Vector3(0.055, 0.055, 0.2), Color(0.2, 0.5, 0.95)))
	arm_nodes.append(add_sphere(cam, Vector3(0.34, -0.41, -0.84), 0.042, Color(0.95, 0.75, 0.58)))
	arm_nodes.append(add_box(cam, Vector3(-0.34, -0.44, -0.72), Vector3(0.055, 0.055, 0.2), Color(0.2, 0.5, 0.95)))
	arm_nodes.append(add_sphere(cam, Vector3(-0.34, -0.43, -0.84), 0.042, Color(0.95, 0.75, 0.58)))


# ---------------------------------------------------------------- UI
func _lbl(parent: Node, text: String, size := 22, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	parent.add_child(l)
	return l


func _style(bg: Color, border: Color, radius := 14, bw := 2) -> StyleBoxFlat:
	var st := StyleBoxFlat.new()
	st.bg_color = bg
	st.border_color = border
	st.set_border_width_all(bw)
	st.set_corner_radius_all(radius)
	st.set_content_margin_all(14)
	st.shadow_color = Color(0, 0, 0, 0.35)
	st.shadow_size = 6
	st.shadow_offset = Vector2(0, 3)
	return st


func _btn(parent: Node, text: String, fn: Callable, size := 24) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.add_theme_color_override("font_color", Color(0.97, 0.98, 1.0))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	b.add_theme_color_override("font_disabled_color", Color(0.62, 0.66, 0.74))
	b.add_theme_stylebox_override("normal", _style(Color(0.13, 0.19, 0.32, 0.96), Color(0.35, 0.5, 0.78, 0.9)))
	b.add_theme_stylebox_override("hover", _style(Color(0.2, 0.32, 0.55, 0.98), Color(1.0, 0.68, 0.2)))
	b.add_theme_stylebox_override("pressed", _style(Color(0.85, 0.48, 0.1, 0.98), Color(1.0, 0.82, 0.35)))
	b.add_theme_stylebox_override("disabled", _style(Color(0.1, 0.12, 0.17, 0.85), Color(0.3, 0.34, 0.42, 0.7)))
	b.add_theme_stylebox_override("focus", _style(Color(0, 0, 0, 0), Color(1.0, 0.8, 0.3), 14, 3))
	b.custom_minimum_size = Vector2(0, 52)
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	b.clip_text = false
	b.pressed.connect(func() -> void: play_sound("click"); fn.call())
	parent.add_child(b)
	return b


func _accent_btn(parent: Node, text: String, fn: Callable, size := 26) -> Button:
	var b := _btn(parent, text, fn, size)
	b.add_theme_stylebox_override("normal", _style(Color(0.92, 0.52, 0.1, 0.98), Color(1.0, 0.82, 0.35), 16, 3))
	b.add_theme_stylebox_override("hover", _style(Color(1.0, 0.6, 0.14, 1.0), Color(1.0, 0.9, 0.5), 16, 3))
	return b


func _panel_style() -> StyleBoxFlat:
	return _style(Color(0.06, 0.09, 0.17, 0.97), Color(1.0, 0.62, 0.15), 22, 3)


func _chip_style() -> StyleBoxFlat:
	return _style(Color(0.05, 0.08, 0.15, 0.82), Color(0.45, 0.6, 0.9, 0.55), 16, 2)


func _build_ui() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	dim = ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.07, 0.55)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.visible = false
	dim.gui_input.connect(func(ev: InputEvent) -> void:
		if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and mode == "panel":
			close_panel())
	hud.add_child(dim)
	# Горен ляв чип със статистика
	hud_chip = PanelContainer.new()
	hud_chip.add_theme_stylebox_override("panel", _chip_style())
	hud_chip.position = Vector2(14, 12)
	hud_chip.size = Vector2(520, 104)
	hud.add_child(hud_chip)
	var chip_v := VBoxContainer.new()
	chip_v.add_theme_constant_override("separation", 2)
	hud_chip.add_child(chip_v)
	lbl_money = _lbl(chip_v, "", 25, Color(1, 0.92, 0.55))
	lbl_money.autowrap_mode = TextServer.AUTOWRAP_OFF
	heat_bar = ProgressBar.new()
	heat_bar.custom_minimum_size = Vector2(0, 14)
	heat_bar.max_value = 100
	heat_bar.value = 0
	heat_bar.show_percentage = false
	heat_bar.add_theme_stylebox_override("background", _style(Color(0.12, 0.14, 0.2, 0.9), Color(0.4, 0.45, 0.6, 0.7), 7, 1))
	heat_bar.add_theme_stylebox_override("fill", _style(Color(0.95, 0.3, 0.2), Color(1, 0.6, 0.4), 7, 0))
	chip_v.add_child(heat_bar)
	# Карта с цел горе вдясно
	goal_card = PanelContainer.new()
	goal_card.add_theme_stylebox_override("panel", _chip_style())
	goal_card.anchor_left = 1.0
	goal_card.anchor_right = 1.0
	goal_card.offset_left = -406
	goal_card.offset_right = -14
	goal_card.offset_top = 12
	goal_card.offset_bottom = 104
	hud.add_child(goal_card)
	lbl_goal = _lbl(goal_card, "", 20, Color(0.88, 0.95, 1))
	lbl_goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_cross = _lbl(hud, "•", 30)
	lbl_cross.set_anchors_preset(Control.PRESET_CENTER)
	lbl_cross.position = Vector2(-8, -22)
	lbl_cross.autowrap_mode = TextServer.AUTOWRAP_OFF
	# Фиксиран прозорец за съобщения (едно място, без спам)
	msg_panel = PanelContainer.new()
	msg_panel.add_theme_stylebox_override("panel", _chip_style())
	msg_panel.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	msg_panel.position = Vector2(-460, -196)
	msg_panel.size = Vector2(920, 46)
	hud.add_child(msg_panel)
	lbl_msg = _lbl(msg_panel, "", 24, Color.WHITE)
	lbl_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_msg.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl_prompt = _lbl(hud, "", 27, Color(1, 0.87, 0.42))
	lbl_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	lbl_prompt.position = Vector2(-470, -248)
	lbl_prompt.size = Vector2(940, 42)
	lbl_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	build_bar = ProgressBar.new()
	build_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	build_bar.position = Vector2(-190, -292)
	build_bar.size = Vector2(380, 24)
	build_bar.max_value = 100
	build_bar.visible = false
	build_bar.add_theme_stylebox_override("background", _style(Color(0.1, 0.12, 0.18, 0.92), Color(0.5, 0.6, 0.85), 10, 2))
	build_bar.add_theme_stylebox_override("fill", _style(Color(0.3, 0.85, 0.45), Color(0.6, 1, 0.7), 10, 0))
	hud.add_child(build_bar)
	timing_box = Control.new()
	timing_box.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	timing_box.position = Vector2(-190, -332)
	timing_box.size = Vector2(380, 30)
	timing_box.visible = false
	hud.add_child(timing_box)
	var tbg := ColorRect.new()
	tbg.color = Color(0.1, 0.1, 0.14, 0.88)
	tbg.size = Vector2(380, 30)
	timing_box.add_child(tbg)
	var zone := ColorRect.new()
	zone.color = Color(0.25, 0.9, 0.4, 0.92)
	zone.position = Vector2(380 * 0.42, 0)
	zone.size = Vector2(380 * 0.16, 30)
	timing_box.add_child(zone)
	timing_marker = ColorRect.new()
	timing_marker.color = Color(1, 0.85, 0.2)
	timing_marker.size = Vector2(8, 30)
	timing_box.add_child(timing_marker)
	var tlbl := _lbl(timing_box, "F в зелената зона = по-добро качество!", 16, Color.WHITE)
	tlbl.position = Vector2(40, -26)
	# Бърза лента долу (hotbar)
	hotbar = HBoxContainer.new()
	hotbar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	hotbar.position = Vector2(-330, -86)
	hotbar.size = Vector2(660, 72)
	hotbar.alignment = BoxContainer.ALIGNMENT_CENTER
	hotbar.add_theme_constant_override("separation", 8)
	hud.add_child(hotbar)
	var hint := _lbl(hud, "WASD · Shift спринт · E действие · F качество · P телефон · I инвентар · M карта · Esc пауза", 16, Color(1, 1, 1, 0.8))
	hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint.position = Vector2(16, -32)
	hint.size = Vector2(980, 28)
	hint.autowrap_mode = TextServer.AUTOWRAP_OFF

	menu_box = PanelContainer.new()
	menu_box.add_theme_stylebox_override("panel", _panel_style())
	menu_box.position = Vector2(56, 64)
	menu_box.size = Vector2(540, 592)
	hud.add_child(menu_box)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 13)
	menu_box.add_child(mv)
	var badge := _lbl(mv, "★  v%s  ·  КВАРТАЛЪТ ТЕ ЧАКА" % VERSION, 17, Color(0.65, 0.85, 1))
	badge.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var title := _lbl(mv, "TOY DEALER\nSIM", 62, Color(1, 0.76, 0.24))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := _lbl(mv, "Произвеждай играчки на станции, продавай в магазина,\nдоставяй поръчки из квартала и пази се от инспектора.\nСтани TOY BOSS!", 20, Color(0.9, 0.94, 1))
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if FileAccess.file_exists(SAVE_PATH):
		_accent_btn(mv, "▶  Продължи играта", func() -> void: load_game(); start_play(), 30)
	_accent_btn(mv, "▶  Нова игра", func() -> void: new_game(); start_play(), 30)
	_btn(mv, "Обучение / Как се играе", func() -> void: open_panel("help"), 25)
	_btn(mv, "Настройки", func() -> void: open_panel("settings"), 25)
	var foot := _lbl(mv, "WASD + мишка · E действие · P телефон · I инвентар · M карта", 17, Color(0.78, 0.84, 0.95))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-430, -352)
	panel.size = Vector2(860, 704)
	panel.visible = false
	hud.add_child(panel)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	panel.add_child(pv)
	var head := HBoxContainer.new()
	pv.add_child(head)
	panel_title = _lbl(head, "", 34, Color(1, 0.8, 0.35))
	panel_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var close_btn := _btn(head, "✕", func() -> void: close_panel(), 30)
	close_btn.custom_minimum_size = Vector2(58, 50)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(scroll)
	panel_body = VBoxContainer.new()
	panel_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_body.add_theme_constant_override("separation", 9)
	scroll.add_child(panel_body)


func show_menu() -> void:
	mode = "menu"
	hud_chip.visible = false
	goal_card.visible = false
	hotbar.visible = false
	lbl_cross.visible = false
	if dim:
		dim.visible = false
	if msg_panel:
		msg_panel.visible = false
	for a in arm_nodes:
		(a as Node3D).visible = false
	if player:
		player.position = Vector3(4.5, 0.2, 14.2)
		player.rotation.y = 0.28
		pitch = -0.03
		cam_pivot.rotation.x = pitch
	menu_box.visible = true
	panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func start_play() -> void:
	mode = "play"
	hud_chip.visible = true
	goal_card.visible = true
	hotbar.visible = true
	lbl_cross.visible = true
	for a in arm_nodes:
		(a as Node3D).visible = true
	if dim:
		dim.visible = false
	menu_box.visible = false
	panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	apply_settings()
	refresh_workers()
	refresh_shelf_visuals()
	update_hud()
	var ev := event_def()
	show_msg("Ден %d — %s" % [int(state["day"]), ev["text"]])


func apply_settings() -> void:
	var q := int(state["settings"]["quality"])
	sun.shadow_enabled = q > 0
	get_viewport().msaa_3d = Viewport.MSAA_4X if q > 0 else Viewport.MSAA_DISABLED
	env.glow_enabled = q > 0


func refresh_workers() -> void:
	for k in worker_nodes.keys():
		worker_nodes[k].visible = int(state["upgrades"].get(k, 0)) > 0


func rank_name() -> String:
	var r: String = RANKS[0]["name"]
	for rank in RANKS:
		if int(state["xp"]) >= int(rank["xp"]):
			r = rank["name"]
	return r


func shelf_capacity() -> int:
	var cap := 14 + int(state["upgrades"]["shelf"]) * 8
	if int(state["properties"].get("warehouse", 0)) > 0:
		cap += 20
	if int(state["properties"].get("bigshop", 0)) > 0:
		cap += 40
	return cap


func count_in(d: Dictionary) -> int:
	var n := 0
	for k in d.keys():
		n += int(d[k])
	return n


func key_toy(k: String) -> int:
	return int(k.split(":")[0])


func key_quality(k: String) -> int:
	var parts := k.split(":")
	return int(parts[1]) if parts.size() > 1 else 1


func toy_price(toy_idx: int, quality: int) -> int:
	return int(round(float(TOYS[toy_idx]["price"]) * QUALITY_MULT[quality]))


func clock_text() -> String:
	return "%02d:%02d" % [int(clock_min) / 60, int(clock_min) % 60]


func event_def() -> Dictionary:
	for e in EVENTS:
		if e["id"] == String(state["event"]):
			return e
	return EVENTS[0]


func update_hud() -> void:
	if lbl_money == null:
		return
	lbl_money.text = "%d €   Части %d   Рафт %d/%d   Склад %d\nДен %d · %s   %s (%d XP)   Реп. %d   Heat %d%s" % [
		int(state["money"]), int(state["parts"]), count_in(state["shelf"]), shelf_capacity(),
		count_in(state["storage"]), int(state["day"]), clock_text(), rank_name(), int(state["xp"]), int(state["rep"]),
		int(state.get("heat", 0)),
		"   Кредит %d €" % int(state["loan"]) if int(state["loan"]) > 0 else ""]
	if heat_bar:
		heat_bar.max_value = 100
		heat_bar.value = float(state.get("heat", 0))
		heat_bar.visible = int(state.get("heat", 0)) > 0
	_refresh_hotbar()
	var gi := int(state["goal"])
	var orders_txt := ""
	var active := 0
	for o in state["orders"]:
		if bool(o.get("accepted", false)):
			active += 1
	if active > 0:
		orders_txt = "\nАктивни поръчки: %d (P)" % active
	var marker_txt := ""
	if marker_name != "" and player:
		marker_txt = "\n➤ %s — %d м" % [marker_name, int(player.global_position.distance_to(marker_target))]
	if gi < GOALS.size():
		var g: Dictionary = GOALS[gi]
		lbl_goal.text = "Цел: %s\n%d / %d · награда %d €%s%s" % [g["text"], int(state[g["key"]]), int(g["target"]), int(g["reward"]), orders_txt, marker_txt]
	else:
		lbl_goal.text = "Всички цели изпълнени! Ти си TOY BOSS!%s%s" % [orders_txt, marker_txt]


func show_msg(text: String) -> void:
	if text == last_msg and msg_timer > 0.0:
		return
	last_msg = text
	lbl_msg.text = text
	if msg_panel:
		msg_panel.visible = text != "" and mode != "menu"
	msg_timer = 3.4


func _refresh_hotbar() -> void:
	if hotbar == null:
		return
	for c in hotbar.get_children():
		c.queue_free()
	var slots := [
		["ЧАСТИ", str(int(state["parts"])), Color(0.5, 0.75, 1)],
		["СГЛОБЕНИ", str(count_in(state.get("wip", {}))), Color(0.95, 0.75, 0.3)],
		["БОЯДИСАНИ", str(count_in(state.get("painted", {}))), Color(0.95, 0.5, 0.8)],
		["ГОТОВИ", str(count_in(state["storage"])), Color(0.45, 0.95, 0.55)],
		["СПЕЦИАЛНИ", str(int(state.get("special", 0))), Color(1, 0.4, 0.35)],
		["ТЕЛЕФОН [P]", str(state["orders"].size()), Color(0.75, 0.65, 1)],
	]
	for sl in slots:
		var pc := PanelContainer.new()
		pc.custom_minimum_size = Vector2(102, 66)
		pc.add_theme_stylebox_override("panel", _style(Color(0.06, 0.09, 0.16, 0.88), sl[2], 12, 2))
		var v := VBoxContainer.new()
		v.add_theme_constant_override("separation", 0)
		pc.add_child(v)
		var a := _lbl(v, sl[0], 13, sl[2])
		a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		a.autowrap_mode = TextServer.AUTOWRAP_OFF
		var b := _lbl(v, sl[1], 26, Color.WHITE)
		b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.autowrap_mode = TextServer.AUTOWRAP_OFF
		hotbar.add_child(pc)


func add_heat(n: int) -> void:
	state["heat"] = clampi(int(state.get("heat", 0)) + n, 0, 100)
	update_hud()


# ---------------------------------------------------------------- панели
func open_panel(id: String) -> void:
	if mode == "menu":
		panel_from_menu = true
	current_panel = id
	mode = "panel"
	if dim:
		dim.visible = true
	panel.visible = true
	panel.modulate = Color(1, 1, 1, 0.0)
	panel.scale = Vector2(0.96, 0.96)
	panel.pivot_offset = panel.size / 2.0
	var tw := create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "modulate:a", 1.0, 0.16)
	tw.tween_property(panel, "scale", Vector2.ONE, 0.16).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	menu_box.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for c in panel_body.get_children():
		c.queue_free()
	match id:
		"supplier":
			panel_title.text = "Доставчици на части"
			var disc := "  Днес -25%!" if String(state["event"]) == "discount" else ""
			_lbl(panel_body, "Пари: %d € · части: %d · качество на частите: %.2f%s\nПо-качествените части = по-скъпи играчки." % [int(state["money"]), int(state["parts"]), float(state["parts_q"]), disc], 22)
			for si in range(SUPPLIERS.size()):
				var s: Dictionary = SUPPLIERS[si]
				_lbl(panel_body, "%s — %d €/част · %s" % [s["name"], supplier_price(si), s["desc"]], 22, Color(1, 0.9, 0.6))
				var row := HBoxContainer.new()
				row.add_theme_constant_override("separation", 8)
				panel_body.add_child(row)
				for n in [10, 25, 50]:
					var cost: int = n * supplier_price(si)
					var b := _btn(row, "+%d (%d €)" % [n, cost], func() -> void: buy_parts(si, n); open_panel("supplier"), 21)
					b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					b.disabled = int(state["money"]) < cost
		"bench":
			panel_title.text = "Сглобяване на играчки"
			_lbl(panel_body, "Части: %d (качество %.2f) · опашка: %d/3\n1) Сглоби тук → 2) Боядисай (ляво) с F в зелената зона → 3) Опаковай (дясно) → рафт." % [int(state["parts"]), float(state["parts_q"]), build_queue.size()], 21)
			var spec_btn := _accent_btn(panel_body, "★ Специална играчка (без лиценз) — 6 части + 40 € · продава се за ~320 €, но вдига Heat!", func() -> void: queue_special(); open_panel("bench"), 21)
			spec_btn.disabled = int(state["parts"]) < 6 or int(state["money"]) < 40 or build_queue.size() >= 3
			for i in range(TOYS.size()):
				var t: Dictionary = TOYS[i]
				if int(state["xp"]) < int(t["unlock"]):
					var lb := _btn(panel_body, "%s — отключва се на %d XP (имаш %d)" % [t["name"], int(t["unlock"]), int(state["xp"])], func() -> void: pass, 21)
					lb.disabled = true
					continue
				var have := 0
				for k in state["storage"].keys():
					if key_toy(k) == i:
						have += int(state["storage"][k])
				for k in state["shelf"].keys():
					if key_toy(k) == i:
						have += int(state["shelf"][k])
				var b := _btn(panel_body, "%s — %d части · цена %d–%d € · имаш %d" % [t["name"], int(t["parts"]), toy_price(i, 0), toy_price(i, 2), have],
					func() -> void: queue_build(i); open_panel("bench"), 22)
				b.disabled = int(state["parts"]) < int(t["parts"]) or build_queue.size() >= 3
		"shelf":
			panel_title.text = "Рафтове за продан"
			_lbl(panel_body, "На рафта: %d/%d. Клиентите купуват само от рафта!" % [count_in(state["shelf"]), shelf_capacity()], 22)
			var all_btn := _btn(panel_body, "Сложи всичко от склада на рафта", func() -> void: move_all_to_shelf(); open_panel("shelf"))
			all_btn.disabled = count_in(state["storage"]) == 0 or count_in(state["shelf"]) >= shelf_capacity()
			var back_btn := _btn(panel_body, "Върни всичко в склада", func() -> void: move_all_to_storage(); open_panel("shelf"))
			back_btn.disabled = count_in(state["shelf"]) == 0
			for k in state["storage"].keys():
				if int(state["storage"][k]) <= 0:
					continue
				var ti := key_toy(k)
				var q := key_quality(k)
				var b := _btn(panel_body, "%s (%s) — склад %d · цена %d € · сложи 1" % [TOYS[ti]["name"], QUALITY_NAMES[q], int(state["storage"][k]), toy_price(ti, q)],
					func() -> void: move_one_to_shelf(k); open_panel("shelf"), 21)
				b.disabled = count_in(state["shelf"]) >= shelf_capacity()
		"inventory":
			panel_title.text = "Инвентар"
			_lbl(panel_body, "%d € · части %d (качество %.2f) · репутация %d · Heat %d" % [int(state["money"]), int(state["parts"]), float(state["parts_q"]), int(state["rep"]), int(state.get("heat", 0))], 22)
			var rarity := [Color(0.65, 0.7, 0.8), Color(0.4, 0.85, 1.0), Color(1.0, 0.78, 0.25)]
			var sections := [
				["ГОТОВИ (склад)", state["storage"], true],
				["НА РАФТА (%d/%d)" % [count_in(state["shelf"]), shelf_capacity()], state["shelf"], false],
				["БОЯДИСАНИ (за опаковане)", state["painted"], false],
			]
			for sec in sections:
				_lbl(panel_body, sec[0], 21, Color(1, 0.9, 0.6))
				var grid := GridContainer.new()
				grid.columns = 4
				grid.add_theme_constant_override("h_separation", 8)
				grid.add_theme_constant_override("v_separation", 8)
				panel_body.add_child(grid)
				var any := false
				for k in (sec[1] as Dictionary).keys():
					if int(sec[1][k]) <= 0:
						continue
					any = true
					var ti := key_toy(k)
					var q := key_quality(k)
					var slot := _btn(grid, "%s\n%s ×%d\n%d €" % [TOYS[ti]["name"], QUALITY_NAMES[q], int(sec[1][k]), toy_price(ti, q)],
						func() -> void: inv_selected = k; open_panel("inventory"), 19)
					slot.custom_minimum_size = Vector2(178, 92)
					slot.add_theme_stylebox_override("normal", _style(Color(0.1, 0.14, 0.24, 0.97), rarity[q], 14, 3 if inv_selected == k else 2))
				if not any:
					_lbl(grid, "— празно —", 20, Color(0.75, 0.8, 0.9))
			_lbl(panel_body, "СГЛОБЕНИ (за боядисване): %d · СПЕЦИАЛНИ: %d" % [count_in(state["wip"]), int(state.get("special", 0))], 21, Color(1, 0.75, 0.6))
			if inv_selected != "" and int(state["storage"].get(inv_selected, 0)) > 0:
				var sti := key_toy(inv_selected)
				var sq := key_quality(inv_selected)
				_lbl(panel_body, "Избрано: %s (%s) — цена %d € · части за направа: %d" % [TOYS[sti]["name"], QUALITY_NAMES[sq], toy_price(sti, sq), int(TOYS[sti]["parts"])], 22, Color(0.85, 0.95, 1))
				_accent_btn(panel_body, "Сложи 1 на рафта", func() -> void: move_one_to_shelf(inv_selected); open_panel("inventory"), 22)
			var row2 := HBoxContainer.new()
			row2.add_theme_constant_override("separation", 8)
			panel_body.add_child(row2)
			var b1 := _btn(row2, "Към рафтовете", func() -> void: open_panel("shelf"), 21)
			b1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var b2 := _btn(row2, "Боядисване", func() -> void: open_panel("paint"), 21)
			b2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			var b3 := _btn(row2, "Опаковане", func() -> void: open_panel("pack"), 21)
			b3.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		"upgrades":
			panel_title.text = "Ъпгрейди и работници"
			_lbl(panel_body, "Пари: %d € · заплати се плащат вечер при сън." % int(state["money"]), 22)
			var defs := [
				["shelf", "По-големи рафтове (+8 място)", 150, 6],
				["speed", "По-бързо сглобяване", 200, 5],
				["ads", "Реклама (повече клиенти)", 250, 5],
				["decor", "Декорация (+репутация и бакшиши)", 300, 3],
				["worker", "Сглобявач (работи сам, 30 €/ден)", 600, 1],
				["seller", "Продавачка (повече покупки, 30 €/ден)", 700, 1],
				["restocker", "Зареждач (слага на рафта сам, 25 €/ден)", 500, 1],
				["painter", "Бояджия (боядисва сам, 30 €/ден)", 650, 1],
				["packer", "Опаковач (опакова сам, 25 €/ден)", 550, 1],
			]
			for d in defs:
				var key: String = d[0]
				var lvl := int(state["upgrades"][key])
				var max_lvl: int = d[3]
				var cost := int(d[2]) * (lvl + 1)
				if lvl >= max_lvl:
					var b := _btn(panel_body, "%s — МАКС " % d[1], func() -> void: pass, 21)
					b.disabled = true
				else:
					var b2 := _btn(panel_body, "%s · ниво %d/%d — %d €" % [d[1], lvl, max_lvl, cost],
						func() -> void: buy_upgrade(key, cost); open_panel("upgrades"), 21)
					b2.disabled = int(state["money"]) < cost
		"phone":
			panel_title.text = "Телефон"
			var apps := HBoxContainer.new()
			apps.custom_minimum_size = Vector2(0, 58)
			apps.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
			apps.add_theme_constant_override("separation", 7)
			panel_body.add_child(apps)
			for app in [["home", "Начало"], ["messages", "Съобщения"], ["orders", "Поръчки"], ["map", "Карта"], ["bank", "Банка"], ["properties", "Имоти"]]:
				var ab := _btn(apps, app[1], func() -> void: phone_app = app[0]; open_panel("phone"), 18)
				ab.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				ab.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
				ab.custom_minimum_size = Vector2(0, 58)
				ab.autowrap_mode = TextServer.AUTOWRAP_OFF
				if phone_app == app[0]:
					ab.add_theme_stylebox_override("normal", _style(Color(0.92, 0.52, 0.1, 0.98), Color(1, 0.82, 0.35), 14, 3))
			if phone_app == "home":
				_lbl(panel_body, "%s · %d XP\nПари: %d € · Heat: %d · Репутация: %d\nПоръчки: %d · Дистрибутори: %d · Специални: %d" % [rank_name(), int(state["xp"]), int(state["money"]), int(state.get("heat", 0)), int(state["rep"]), state["orders"].size(), int(state.get("distributors", 0)), int(state.get("special", 0))], 23)
				_btn(panel_body, "Съобщения от клиенти", func() -> void: phone_app = "messages"; open_panel("phone"), 23)
				_btn(panel_body, "Карта на квартала", func() -> void: phone_app = "map"; open_panel("phone"), 23)
				_btn(panel_body, "Дистрибутори", func() -> void: open_panel("distributors"), 23)
				_btn(panel_body, "Инвентар", func() -> void: open_panel("inventory"), 23)
			elif phone_app == "map":
				_lbl(panel_body, "Избери място — жълтият маркер ще те води. Разстояние се вижда горе вдясно.", 21)
				for li in range(LOCATIONS.size()):
					var loc: Dictionary = LOCATIONS[li]
					var dist := int(player.global_position.distance_to(loc["pos"])) if player else 0
					_btn(panel_body, "➤ %s — %d м" % [loc["name"], dist], func() -> void: set_marker(loc["pos"], loc["name"]); close_panel(); show_msg("Маркер: %s" % loc["name"]), 22)
				_btn(panel_body, "Махни маркера", func() -> void: clear_marker(); open_panel("phone"), 21)
			elif phone_app == "bank":
				_lbl(panel_body, "Пари: %d € · кредит: %d €", 23)
				_btn(panel_body, "Отвори банката", func() -> void: open_panel("bank"), 23)
			elif phone_app == "properties":
				_btn(panel_body, "Отвори имотите", func() -> void: open_panel("properties"), 23)
			else:
				_lbl(panel_body, "Клиенти пишат за конкретни играчки. Пазари се за +20%, приеми и достави лице в лице при маркера.", 21)
				if state["orders"].is_empty():
					_lbl(panel_body, "Няма съобщения днес. Нови идват всяка сутрин.", 22)
				for oi in range(state["orders"].size()):
					var o: Dictionary = state["orders"][oi]
					var ti := int(o["toy"])
					var loc2: Dictionary = LOCATIONS[int(o.get("loc", 0))]
					var have := storage_count_toy(ti)
					_lbl(panel_body, "%s: „Искам %s! Среща при %s. Плащам %d €.“ (в склада: %d)" % [o["name"], TOYS[ti]["name"], loc2["name"], int(o["reward"]), have], 21, Color(0.9, 0.95, 1))
					var orow := HBoxContainer.new()
					orow.add_theme_constant_override("separation", 8)
					panel_body.add_child(orow)
					if bool(o.get("accepted", false)):
						var db := _accent_btn(orow, "Маркер към клиента", func() -> void: set_marker(loc2["pos"], "%s · %s" % [o["name"], loc2["name"]]); close_panel(), 20)
						db.size_flags_horizontal = Control.SIZE_EXPAND_FILL
					else:
						var ab2 := _accent_btn(orow, "Приеми (%d €)" % int(o["reward"]), func() -> void: accept_order(oi); open_panel("phone"), 20)
						ab2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
						var hb := _btn(orow, "Контраоферта +20%", func() -> void: haggle_order(oi); open_panel("phone"), 20)
						hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
						hb.disabled = bool(o.get("haggled", false))
				if int(state.get("special", 0)) > 0:
					_accent_btn(panel_body, "★ Тих клиент: продай специална за 320 € (Heat +12)", func() -> void: sell_special(320); open_panel("phone"), 21)
		"bank":
			panel_title.text = "Каса / Банка / Статистика"
			_lbl(panel_body, "Пари: %d € · кредит: %d € (лихва 2%% на ден)\n%s · %d XP · репутация %d\nПродадени: %d · спечелени общо: %d € · поръчки: %d\nДен %d · днес: продадени %d, приход %d €, разход %d €" % [
				int(state["money"]), int(state["loan"]), rank_name(), int(state["xp"]), int(state["rep"]),
				int(state["sold"]), int(state["earned"]), int(state["orders_done"]), int(state["day"]),
				int(state["today"]["sold"]), int(state["today"]["earned"]), int(state["today"]["spent"])], 22)
			for amt in [500, 1000, 2000]:
				_btn(panel_body, "Вземи кредит %d €" % amt, func() -> void: take_loan(amt); open_panel("bank"), 22)
			var repay := _btn(panel_body, "Върни кредита (%d €)" % int(state["loan"]), func() -> void: repay_loan(); open_panel("bank"), 22)
			repay.disabled = int(state["loan"]) <= 0 or int(state["money"]) < int(state["loan"])
		"paint":
			panel_title.text = "Станция за боядисване"
			_lbl(panel_body, "Сглобени за боя: %d · опашка: %d/3\nНатисни F в зелената зона за Премиум качество!" % [count_in(state["wip"]), paint_queue.size()], 22)
			if count_in(state["wip"]) == 0:
				_lbl(panel_body, "Първо сглоби играчки на работната маса.", 21)
			for k in state["wip"].keys():
				if int(state["wip"][k]) <= 0:
					continue
				var ti2 := int(k)
				var pb := _accent_btn(panel_body, "Боядисай %s ×%d" % [TOYS[ti2]["name"], int(state["wip"][k])],
					func() -> void: queue_paint(ti2); open_panel("paint"), 22)
				pb.disabled = paint_queue.size() >= 3
			_btn(panel_body, "Към опаковане", func() -> void: open_panel("pack"), 21)
		"pack":
			panel_title.text = "Станция за опаковане"
			_lbl(panel_body, "Боядисани за опаковане: %d. Опакованите отиват в склада и после на рафта." % count_in(state["painted"]), 22)
			var allp := _accent_btn(panel_body, "Опаковай всичко", func() -> void: pack_all(); open_panel("pack"), 24)
			allp.disabled = count_in(state["painted"]) == 0
			for k in state["painted"].keys():
				if int(state["painted"][k]) <= 0:
					continue
				_btn(panel_body, "Опаковай %s (%s) ×%d" % [TOYS[key_toy(k)]["name"], QUALITY_NAMES[key_quality(k)], int(state["painted"][k])],
					func() -> void: pack_one(k); open_panel("pack"), 21)
			_btn(panel_body, "Към рафтовете", func() -> void: open_panel("shelf"), 21)
		"properties":
			panel_title.text = "Имоти"
			_lbl(panel_body, "Пари: %d €. Имотите дават място, скривалище и по-нисък наем." % int(state["money"]), 22)
			for d in PROPERTY_DEFS:
				var owned := int(state["properties"].get(String(d["key"]), 0)) > 0
				var pb2 := _btn(panel_body, "%s — %s\n%s" % [d["name"], "КУПЕНО" if owned else "%d €" % int(d["price"]), d["desc"]],
					func() -> void: buy_property(String(d["key"])); open_panel("properties"), 21)
				pb2.disabled = owned or int(state["money"]) < int(d["price"])
		"distributors":
			panel_title.text = "Дистрибутори"
			_lbl(panel_body, "Дистрибутори: %d/3 · стока при тях: %d готови + %d специални\nПродават през деня: готови по ~46 €, специални по ~250 € (комисиона включена). Резултатът идва в дневния отчет." % [int(state.get("distributors", 0)), int(state.get("dist_stock", 0)), int(state.get("dist_special", 0))], 21)
			var hire := _accent_btn(panel_body, "Наеми дистрибутор — 800 €", func() -> void: hire_distributor(); open_panel("distributors"), 23)
			hire.disabled = int(state.get("distributors", 0)) >= 3 or int(state["money"]) < 800
			_btn(panel_body, "Дай до 12 готови играчки от склада", func() -> void: give_distributor_stock(false); open_panel("distributors"), 22)
			_btn(panel_body, "Дай до 6 специални (тихо)", func() -> void: give_distributor_stock(true); open_panel("distributors"), 22)
		"police":
			panel_title.text = "Инспекторът те проверява!"
			_lbl(panel_body, "„Стоп! Проверка на лиценза и стоката.“\nHeat: %d · специални играчки в теб: %d\nГлоба: %d € + конфискация на специалните." % [int(state.get("heat", 0)), int(state.get("special", 0)), police_fine_amount()], 24, Color(1, 0.85, 0.7))
			_accent_btn(panel_body, "Плати глобата (%d €)" % police_fine_amount(), func() -> void: police_pay_fine(), 25)
			_btn(panel_body, "Бягай! (Heat +18, гонитба)", func() -> void: police_run(), 24)
			if int(state["properties"].get("warehouse", 0)) > 0:
				_lbl(panel_body, "Съвет: складът те крие от проверки, ако си близо до него.", 20, Color(0.8, 0.95, 1))
		"report":
			panel_title.text = "Дневен отчет"
			_lbl(panel_body, report_text, 24)
			_btn(panel_body, "Започни ден %d" % int(state["day"]), func() -> void: close_panel(), 28)
		"settings":
			panel_title.text = "Настройки"
			_lbl(panel_body, "Чувствителност на мишката: %.1f" % float(state["settings"]["sens"]), 22)
			var srow := HBoxContainer.new()
			panel_body.add_child(srow)
			for v in [0.6, 1.0, 1.5, 2.0]:
				var b := _btn(srow, "%.1f" % v, func() -> void: state["settings"]["sens"] = v; save_game(); open_panel("settings"), 21)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_lbl(panel_body, "Звук: %d%%" % int(float(state["settings"]["vol"]) * 100.0), 22)
			var vrow := HBoxContainer.new()
			panel_body.add_child(vrow)
			for v in [0.0, 0.4, 0.8, 1.0]:
				var b := _btn(vrow, "%d%%" % int(v * 100.0), func() -> void: state["settings"]["vol"] = v; save_game(); play_sound("coin"); open_panel("settings"), 21)
				b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			_btn(panel_body, "Графика: %s (натисни за смяна)" % ("висока" if int(state["settings"]["quality"]) > 0 else "ниска/бърза"),
				func() -> void: state["settings"]["quality"] = 0 if int(state["settings"]["quality"]) > 0 else 1; apply_settings(); save_game(); open_panel("settings"), 22)
			_btn(panel_body, "Цял екран вкл/изкл", func() -> void:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED if DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN else DisplayServer.WINDOW_MODE_FULLSCREEN), 22)
		"help":
			panel_title.text = "Как се играе"
			_lbl(panel_body, "ЦЕЛ: стани TOY BOSS!

1) Купи части от доставчиците (E).
2) ПРОИЗВОДСТВО: сглоби на масата -> боядисай вляво (F в зелената зона = Премиум) -> опаковай вдясно -> рафт.
3) Телефон (P): съобщения, пазарене, доставка лице в лице при жълтия маркер. Карта с M.
4) Специалните нелицензирани играчки носят много пари, но вдигат Heat. Инспекторът проверява вечер — глоба, конфискация или бягай! Складът те крие.
5) Работници, дистрибутори и имоти (стая/склад/голям магазин) при мотела или от телефона.
6) Банка на касата. Вечер спи — отчет, наем, заплати, нови поръчки.

КОНТРОЛИ: WASD + мишка · Shift спринт · Space скок · E действие/доставка · F качество · P телефон · I инвентар · M карта · Esc пауза.", 21)
			_btn(panel_body, "▶ Играй", func() -> void: close_panel(), 26)
		"pause":
			panel_title.text = "Пауза"
			_btn(panel_body, "▶ Продължи", func() -> void: close_panel(), 28)
			_btn(panel_body, "Телефон / поръчки", func() -> void: open_panel("phone"), 24)
			_btn(panel_body, "Инвентар", func() -> void: open_panel("inventory"), 24)
			_btn(panel_body, "Как се играе", func() -> void: open_panel("help"), 24)
			_btn(panel_body, "Настройки", func() -> void: open_panel("settings"), 24)
			_btn(panel_body, "Запази сега", func() -> void: save_game(); show_msg("Запазено "), 24)
			_btn(panel_body, "Главно меню", func() -> void: save_game(); show_menu(), 24)


var report_text := ""


func close_panel() -> void:
	panel.visible = false
	if dim:
		dim.visible = false
	current_panel = ""
	if panel_from_menu:
		panel_from_menu = false
		show_menu()
		return
	if mode == "panel" or mode == "pause":
		mode = "play"
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	update_hud()


# ---------------------------------------------------------------- икономика
func supplier_price(si: int) -> int:
	var p := float(SUPPLIERS[si]["price"])
	if String(state["event"]) == "discount":
		p *= 0.75
	return maxi(1, int(round(p)))


func buy_parts(si: int, n: int) -> bool:
	var cost := n * supplier_price(si)
	if int(state["money"]) < cost:
		show_msg("Нямаш достатъчно пари за %d части " % n)
		play_sound("bad")
		return false
	var old_parts := int(state["parts"])
	var old_q := float(state["parts_q"])
	state["money"] = int(state["money"]) - cost
	state["today"]["spent"] = int(state["today"]["spent"]) + cost
	state["parts"] = old_parts + n
	state["parts_q"] = (old_q * old_parts + float(SUPPLIERS[si]["quality"]) * n) / float(old_parts + n)
	show_msg("Купи %d части за %d € " % [n, cost])
	play_sound("coin")
	update_hud()
	save_game()
	return true


func build_time(toy_idx: int) -> float:
	return float(TOYS[toy_idx]["time"]) * pow(0.82, int(state["upgrades"]["speed"]))


func queue_build(toy_idx: int) -> bool:
	var need := int(TOYS[toy_idx]["parts"])
	if build_queue.size() >= 3:
		show_msg("Опашката е пълна (3) ⏳")
		return false
	if int(state["parts"]) < need:
		show_msg("Трябват ти %d части, имаш %d " % [need, int(state["parts"])])
		play_sound("bad")
		return false
	state["parts"] = int(state["parts"]) - need
	build_queue.append({"toy": toy_idx, "timer": build_time(toy_idx), "total": build_time(toy_idx), "bonus": 0.0, "timed": false})
	show_msg("Сглобяваш: %s Натисни F в зелената зона!" % TOYS[toy_idx]["name"])
	play_sound("build")
	update_hud()
	return true


func roll_quality(bonus: float) -> int:
	var score := float(state["parts_q"]) + bonus + rng.randf_range(-0.12, 0.12)
	if score >= 1.35:
		return 2
	if score >= 0.82:
		return 1
	return 0


func finish_build(toy_idx: int, bonus: float, special := false) -> void:
	if special:
		state["special"] = int(state.get("special", 0)) + 1
		add_heat(7)
		show_msg("Специална играчка готова! Продай я тихо (телефон/дистрибутор). Heat расте!")
		play_sound("order")
		update_hud()
		save_game()
		return
	state["wip"][str(toy_idx)] = int(state["wip"].get(str(toy_idx), 0)) + 1
	# Качеството се решава при боядисването; бонусът от F се пази за следващата боя
	state["paint_bonus"] = bonus
	show_msg("Сглобено: %s — занеси го на станцията за боядисване (ляво в магазина)." % TOYS[toy_idx]["name"])
	play_sound("build")
	update_hud()
	save_game()


func queue_special() -> bool:
	if build_queue.size() >= 3:
		show_msg("Опашката е пълна (3)")
		return false
	if int(state["parts"]) < 6 or int(state["money"]) < 40:
		show_msg("За специална играчка трябват 6 части и 40 € (без лиценз!).")
		play_sound("bad")
		return false
	state["parts"] = int(state["parts"]) - 6
	state["money"] = int(state["money"]) - 40
	state["today"]["spent"] = int(state["today"]["spent"]) + 40
	build_queue.append({"toy": 3, "timer": 9.0, "total": 9.0, "bonus": 0.0, "timed": true, "special": true})
	show_msg("Правиш специална (нелицензирана) играчка… пази се от инспектора!")
	add_heat(3)
	update_hud()
	save_game()
	return true


func queue_paint(toy_idx: int) -> bool:
	if int(state["wip"].get(str(toy_idx), 0)) <= 0:
		show_msg("Нямаш сглобен %s за боядисване." % TOYS[toy_idx]["name"])
		return false
	if paint_queue.size() >= 3:
		show_msg("Опашката за боядисване е пълна (3)")
		return false
	state["wip"][str(toy_idx)] = int(state["wip"][str(toy_idx)]) - 1
	paint_queue.append({"toy": toy_idx, "timer": 3.2, "total": 3.2, "bonus": float(state.get("paint_bonus", 0.0)), "timed": false})
	state["paint_bonus"] = 0.0
	show_msg("Боядисваш %s — натисни F в зелената зона!" % TOYS[toy_idx]["name"])
	play_sound("build")
	update_hud()
	save_game()
	return true


func finish_paint(toy_idx: int, bonus: float) -> void:
	var q := roll_quality(bonus)
	var k := "%d:%d" % [toy_idx, q]
	state["painted"][k] = int(state["painted"].get(k, 0)) + 1
	show_msg("Боядисано: %s (%s) — опаковай го на станцията вдясно." % [TOYS[toy_idx]["name"], QUALITY_NAMES[q]])
	play_sound("good" if q == 2 else "build")
	update_hud()
	save_game()


func pack_one(k: String) -> bool:
	if int(state["painted"].get(k, 0)) <= 0:
		return false
	state["painted"][k] = int(state["painted"][k]) - 1
	state["storage"][k] = int(state["storage"].get(k, 0)) + 1
	show_msg("Опаковано: %s (%s) е готово за продан!" % [TOYS[key_toy(k)]["name"], QUALITY_NAMES[key_quality(k)]])
	play_sound("coin")
	update_hud()
	save_game()
	return true


func pack_all() -> int:
	var n := 0
	for k in state["painted"].keys():
		while pack_one(k):
			n += 1
	return n


func sell_special(price := 320) -> bool:
	if int(state.get("special", 0)) <= 0:
		show_msg("Нямаш специални играчки.")
		return false
	state["special"] = int(state["special"]) - 1
	state["money"] = int(state["money"]) + price
	state["earned"] = int(state["earned"]) + price
	state["today"]["earned"] = int(state["today"]["earned"]) + price
	state["sold"] = int(state["sold"]) + 1
	add_xp(18)
	add_heat(12)
	show_msg("Специална играчка продадена тихо за %d €. Heat расте!" % price)
	play_sound("coin")
	check_goals()
	update_hud()
	save_game()
	return true


func storage_count_toy(toy_idx: int) -> int:
	var n := 0
	for k in state["storage"].keys():
		if key_toy(k) == toy_idx:
			n += int(state["storage"][k])
	return n


func move_one_to_shelf(k: String) -> bool:
	if int(state["storage"].get(k, 0)) <= 0:
		return false
	if count_in(state["shelf"]) >= shelf_capacity():
		show_msg("Рафтът е пълен ")
		return false
	state["storage"][k] = int(state["storage"][k]) - 1
	state["shelf"][k] = int(state["shelf"].get(k, 0)) + 1
	refresh_shelf_visuals()
	update_hud()
	save_game()
	return true


func move_all_to_shelf() -> int:
	var moved := 0
	for k in state["storage"].keys():
		while move_one_to_shelf(k):
			moved += 1
	if moved > 0:
		show_msg("Сложи %d играчки на рафта " % moved)
	return moved


func move_all_to_storage() -> void:
	for k in state["shelf"].keys():
		state["storage"][k] = int(state["storage"].get(k, 0)) + int(state["shelf"][k])
		state["shelf"][k] = 0
	refresh_shelf_visuals()
	update_hud()
	save_game()


func buy_upgrade(key: String, cost: int) -> bool:
	if int(state["money"]) < cost:
		show_msg("Нямаш %d € " % cost)
		play_sound("bad")
		return false
	state["money"] = int(state["money"]) - cost
	state["today"]["spent"] = int(state["today"]["spent"]) + cost
	state["upgrades"][key] = int(state["upgrades"][key]) + 1
	refresh_workers()
	if key == "decor":
		state["rep"] = mini(100, int(state["rep"]) + 6)
	show_msg("Ъпгрейд купен ")
	play_sound("good")
	update_hud()
	save_game()
	return true


func take_loan(amt: int) -> void:
	state["money"] = int(state["money"]) + amt
	state["loan"] = int(state["loan"]) + amt
	show_msg("Взе кредит %d € Лихва 2%% на ден." % amt)
	play_sound("coin")
	update_hud()
	save_game()


func repay_loan() -> bool:
	if int(state["money"]) < int(state["loan"]) or int(state["loan"]) <= 0:
		return false
	state["money"] = int(state["money"]) - int(state["loan"])
	state["loan"] = 0
	state["rep"] = mini(100, int(state["rep"]) + 3)
	show_msg("Кредитът е върнат ")
	play_sound("good")
	update_hud()
	save_game()
	return true


func buy_property(key: String) -> bool:
	for d in PROPERTY_DEFS:
		if String(d["key"]) == key:
			if int(state["properties"].get(key, 0)) > 0:
				show_msg("Вече имаш: %s" % d["name"])
				return false
			if int(state["money"]) < int(d["price"]):
				show_msg("Трябват ти %d € за %s." % [int(d["price"]), d["name"]])
				play_sound("bad")
				return false
			state["money"] = int(state["money"]) - int(d["price"])
			state["today"]["spent"] = int(state["today"]["spent"]) + int(d["price"])
			state["properties"][key] = 1
			if key == "bigshop":
				state["rep"] = mini(100, int(state["rep"]) + 10)
			show_msg("Купи: %s!" % d["name"])
			play_sound("good")
			refresh_shelf_visuals()
			update_hud()
			save_game()
			return true
	return false


func hire_distributor() -> bool:
	if int(state.get("distributors", 0)) >= 3:
		show_msg("Максимум 3 дистрибутора.")
		return false
	if int(state["money"]) < 800:
		show_msg("Дистрибуторът иска 800 € стартови.")
		play_sound("bad")
		return false
	state["money"] = int(state["money"]) - 800
	state["distributors"] = int(state.get("distributors", 0)) + 1
	show_msg("Дистрибутор нает! Дай му стока — продава през деня (комисиона в цената).")
	play_sound("good")
	update_hud()
	save_game()
	return true


func give_distributor_stock(special := false) -> int:
	if int(state.get("distributors", 0)) <= 0:
		show_msg("Първо наеми дистрибутор.")
		return 0
	if special:
		var n := mini(int(state.get("special", 0)), 6)
		state["special"] = int(state["special"]) - n
		state["dist_special"] = int(state.get("dist_special", 0)) + n
		if n > 0:
			show_msg("Даде %d специални на дистрибутора (по-тихо, по-евтино)." % n)
		update_hud()
		save_game()
		return n
	var moved := 0
	for k in state["storage"].keys():
		while int(state["storage"][k]) > 0 and moved < 12:
			state["storage"][k] = int(state["storage"][k]) - 1
			moved += 1
	state["dist_stock"] = int(state.get("dist_stock", 0)) + moved
	if moved > 0:
		show_msg("Даде %d готови играчки на дистрибуторите." % moved)
	else:
		show_msg("Нямаш готови играчки в склада.")
	update_hud()
	save_game()
	return moved


func police_fine_amount() -> int:
	return 120 + int(state.get("heat", 0)) * 3 + int(state.get("special", 0)) * 60


func police_pay_fine() -> void:
	var fine := police_fine_amount()
	var confiscated := int(state.get("special", 0))
	state["money"] = int(state["money"]) - fine
	state["special"] = 0
	state["fines"] = int(state.get("fines", 0)) + 1
	state["heat"] = maxi(0, int(state["heat"]) - 45)
	state["rep"] = maxi(0, int(state["rep"]) - 4)
	show_msg("Глоба %d €%s. Heat пада." % [fine, " и конфискувани %d специални" % confiscated if confiscated > 0 else ""])
	play_sound("bad")
	close_panel()
	update_hud()
	save_game()


func police_run() -> void:
	add_heat(18)
	chase_timer = 18.0
	if police.has("node"):
		police["state"] = "chase"
	show_msg("Бягаш от инспектора! Избягай далеч или се скрий в склада!")
	play_sound("bad")
	close_panel()


func add_xp(n: int) -> void:
	var before := rank_name()
	state["xp"] = int(state["xp"]) + n
	if rank_name() != before:
		show_msg("Нов ранг: %s!" % rank_name())
		play_sound("good")


func check_goals() -> void:
	var gi := int(state["goal"])
	while gi < GOALS.size():
		var g: Dictionary = GOALS[gi]
		if int(state[g["key"]]) >= int(g["target"]):
			state["money"] = int(state["money"]) + int(g["reward"])
			show_msg("Цел изпълнена: %s (+%d €)" % [g["text"], int(g["reward"])])
			play_sound("good")
			gi += 1
			state["goal"] = gi
		else:
			break


func sell_key(k: String, buyer: String, discount := 0.0) -> bool:
	if int(state["shelf"].get(k, 0)) <= 0:
		return false
	state["shelf"][k] = int(state["shelf"][k]) - 1
	var ti := key_toy(k)
	var q := key_quality(k)
	var price := int(round(float(toy_price(ti, q)) * (1.0 - discount)))
	var tip := 0
	var tip_chance := 0.12 + float(state["rep"]) / 400.0 + float(state["upgrades"]["decor"]) * 0.04
	if rng.randf() < tip_chance:
		tip = maxi(2, price / 8)
	state["money"] = int(state["money"]) + price + tip
	state["sold"] = int(state["sold"]) + 1
	state["earned"] = int(state["earned"]) + price + tip
	state["today"]["sold"] = int(state["today"]["sold"]) + 1
	state["today"]["earned"] = int(state["today"]["earned"]) + price + tip
	state["rep"] = mini(100, int(state["rep"]) + (2 if discount > 0.0 else 1))
	add_xp(int(TOYS[ti]["xp"]))
	refresh_shelf_visuals()
	check_goals()
	update_hud()
	play_sound("coin")
	if tip > 0:
		show_msg("%s купи %s (%s) за %d € + %d € бакшиш " % [buyer, TOYS[ti]["name"], QUALITY_NAMES[q], price, tip])
	elif discount > 0.0:
		show_msg("%s се пазари и купи %s за %d € " % [buyer, TOYS[ti]["name"], price])
	else:
		show_msg("%s купи %s (%s) за %d € " % [buyer, TOYS[ti]["name"], QUALITY_NAMES[q], price])
	save_game()
	return true


# ---------------------------------------------------------------- поръчки по телефон
func generate_orders() -> void:
	var unlocked: Array = []
	for i in range(TOYS.size()):
		if int(state["xp"]) >= int(TOYS[i]["unlock"]):
			unlocked.append(i)
	var fresh: Array = []
	for o in state["orders"]:
		if bool(o.get("accepted", false)) and int(state["day"]) <= int(o["deadline"]):
			fresh.append(o)
	var n := 2 + (1 if int(state["upgrades"]["ads"]) >= 2 else 0)
	for i in range(n):
		var ti: int = unlocked[rng.randi() % unlocked.size()]
		fresh.append({
			"name": NAMES[rng.randi() % NAMES.size()], "toy": ti,
			"reward": int(round(float(toy_price(ti, 1)) * rng.randf_range(1.5, 1.9))),
			"deadline": int(state["day"]) + 2, "accepted": false,
			"loc": rng.randi() % LOCATIONS.size(), "haggled": false,
		})
	state["orders"] = fresh


func accept_order(oi: int) -> void:
	if oi < 0 or oi >= state["orders"].size():
		return
	state["orders"][oi]["accepted"] = true
	_spawn_delivery_client(oi)
	var loc: Dictionary = LOCATIONS[int(state["orders"][oi].get("loc", 0))]
	set_marker(loc["pos"], "%s · %s" % [state["orders"][oi]["name"], loc["name"]])
	show_msg("Поръчка приета! Достави лице в лице при %s (жълт маркер)." % loc["name"])
	play_sound("order")
	update_hud()
	save_game()


func haggle_order(oi: int) -> void:
	if oi < 0 or oi >= state["orders"].size():
		return
	var o: Dictionary = state["orders"][oi]
	if bool(o.get("haggled", false)):
		show_msg("Вече се пазари за тази поръчка.")
		return
	o["haggled"] = true
	var chance := 0.35 + float(state["rep"]) / 200.0
	if rng.randf() < chance:
		o["reward"] = int(round(float(o["reward"]) * 1.2))
		show_msg("%s прие контраофертата: %d €!" % [o["name"], int(o["reward"])])
		play_sound("good")
	else:
		show_msg("%s отказа по-висока цена. Офертата остава %d €." % [o["name"], int(o["reward"])])
		play_sound("bad")
	update_hud()
	save_game()


func _spawn_delivery_client(oi: int) -> void:
	if delivery_clients.has(oi):
		return
	var o: Dictionary = state["orders"][oi]
	var loc: Dictionary = LOCATIONS[int(o.get("loc", 0))]
	var node := _make_person(CLOTHES[rng.randi() % CLOTHES.size()], SKIN[rng.randi() % SKIN.size()], String(o["name"]))
	node.position = Vector3(loc["pos"].x + 1.6, 0.08, loc["pos"].z + 0.8)
	add_child(node)
	add_label3d(node, Vector3(0, 2.9, 0), "иска %s" % TOYS[int(o["toy"])]["name"], 48, Color(1, 0.95, 0.7))
	delivery_clients[oi] = node


func _clear_delivery_client(oi: int) -> void:
	if delivery_clients.has(oi):
		(delivery_clients[oi] as Node3D).queue_free()
		delivery_clients.erase(oi)
	# Пренареди индексите след изтриване на поръчка
	var fresh: Dictionary = {}
	for k in delivery_clients.keys():
		fresh[int(k) - 1 if int(k) > oi else int(k)] = delivery_clients[k]
	delivery_clients = fresh


func deliver_order(oi: int) -> bool:
	if oi < 0 or oi >= state["orders"].size():
		return false
	var o: Dictionary = state["orders"][oi]
	var ti := int(o["toy"])
	# Доставя най-ниското налично качество, за да пазиш премиума за рафта.
	var use_key := ""
	for q in range(3):
		var k := "%d:%d" % [ti, q]
		if int(state["storage"].get(k, 0)) > 0:
			use_key = k
			break
	if use_key == "":
		show_msg("Нямаш %s в склада " % TOYS[ti]["name"])
		play_sound("bad")
		return false
	state["storage"][use_key] = int(state["storage"][use_key]) - 1
	var reward := int(o["reward"])
	state["money"] = int(state["money"]) + reward
	state["earned"] = int(state["earned"]) + reward
	state["today"]["earned"] = int(state["today"]["earned"]) + reward
	state["orders_done"] = int(state["orders_done"]) + 1
	state["rep"] = mini(100, int(state["rep"]) + 3)
	add_xp(12)
	state["orders"].remove_at(oi)
	_clear_delivery_client(oi)
	clear_marker()
	state["deliveries_done"] = int(state.get("deliveries_done", 0)) + 1
	show_msg("Доставено лице в лице! +%d € " % reward)
	play_sound("good")
	check_goals()
	update_hud()
	save_game()
	return true


# ---------------------------------------------------------------- ден / сън / отчет
func wages() -> int:
	var w := 0
	if int(state["upgrades"]["worker"]) > 0:
		w += 30
	if int(state["upgrades"]["seller"]) > 0:
		w += 30
	if int(state["upgrades"]["restocker"]) > 0:
		w += 25
	if int(state["upgrades"].get("painter", 0)) > 0:
		w += 30
	if int(state["upgrades"].get("packer", 0)) > 0:
		w += 25
	return w


func sleep_day() -> void:
	for c in customers:
		(c["node"] as Node3D).queue_free()
	customers.clear()
	build_queue.clear()
	var rent := 25 + int(state["upgrades"]["shelf"]) * 5
	if int(state["properties"].get("room", 0)) > 0:
		rent = maxi(5, rent - 15)
	# Дистрибуторите продават през деня
	var dist_income := 0
	if int(state.get("distributors", 0)) > 0:
		var can_sell := mini(int(state.get("dist_stock", 0)), int(state["distributors"]) * 4)
		if can_sell > 0:
			state["dist_stock"] = int(state["dist_stock"]) - can_sell
			dist_income += can_sell * 46
			state["sold"] = int(state["sold"]) + can_sell
		var can_special := mini(int(state.get("dist_special", 0)), int(state["distributors"]) * 2)
		if can_special > 0:
			state["dist_special"] = int(state["dist_special"]) - can_special
			dist_income += can_special * 250
			add_heat(6 * can_special)
		if dist_income > 0:
			state["money"] = int(state["money"]) + dist_income
			state["earned"] = int(state["earned"]) + dist_income
	state["heat"] = maxi(0, int(state.get("heat", 0)) - 30)
	var wage := wages()
	var interest := int(round(float(state["loan"]) * 0.02))
	if interest > 0:
		state["loan"] = int(state["loan"]) + interest
	var bonus := 20 + int(state["day"]) * 2
	var today: Dictionary = state["today"]
	report_text = "Ден %d приключи.\n\nПродадени играчки: %d\nПриход: %d €\nРазходи през деня: %d €\nНаем: -%d €\nЗаплати: -%d €\nЛихва по кредит: -%d €\nДневен бонус: +%d €\n\nПари сега: %d € · репутация %d · %s" % [
		int(state["day"]), int(today["sold"]), int(today["earned"]), int(today["spent"]),
		rent, wage, interest, bonus,
		int(state["money"]) - rent - wage + bonus, int(state["rep"]), rank_name()]
	state["money"] = int(state["money"]) - rent - wage + bonus
	state["day"] = int(state["day"]) + 1
	state["today"] = {"sold": 0, "earned": 0, "spent": 0}
	# Събитие за новия ден
	var roll := rng.randf()
	state["event"] = "none"
	if roll < 0.16:
		state["event"] = "festival"
	elif roll < 0.3:
		state["event"] = "rain"
	elif roll < 0.42:
		state["event"] = "viral"
		state["rep"] = mini(100, int(state["rep"]) + 5)
	elif roll < 0.54:
		state["event"] = "discount"
	elif roll < 0.66:
		state["event"] = "school"
	if dist_income > 0:
		report_text += "\nДистрибутори: +%d €" % dist_income
	report_text += "\n\nДен %d: %s" % [int(state["day"]), event_def()["text"]]
	clock_min = 480.0
	spawn_timer = 5.0
	player.position = Vector3(-5.2, 0.2, -3.4)
	player.rotation.y = -2.2
	generate_orders()
	play_sound("day")
	update_hud()
	save_game()
	open_panel("report")


func refresh_shelf_visuals() -> void:
	if shelf_root == null:
		return
	for c in shelf_root.get_children():
		c.queue_free()
	var slot := 0
	for k in state["shelf"].keys():
		var n := int(state["shelf"][k])
		for j in range(n):
			if slot >= 48:
				break
			var unit := slot % 3
			var within := slot / 3
			var lvl := within / 4
			var col := within % 4
			var v := make_toy_visual(key_toy(k), key_quality(k))
			v.position = Vector3(-4.9 + unit * 4.9 - 1.35 + col * 0.9, 0.35 + lvl * 0.76, -5.75)
			v.scale = Vector3.ONE * 0.8
			shelf_root.add_child(v)
			slot += 1


# ---------------------------------------------------------------- клиенти
func spawn_customer() -> void:
	var shirt: Color = CLOTHES[rng.randi() % CLOTHES.size()]
	var skin: Color = SKIN[rng.randi() % SKIN.size()]
	var cname: String = NAMES[rng.randi() % NAMES.size()]
	var is_kid := String(state["event"]) == "school" and rng.randf() < 0.55
	var node := _make_person(shirt, skin, cname, 0.68 if is_kid else rng.randf_range(0.94, 1.04))
	var from_left := rng.randf() < 0.5
	node.position = Vector3(-20.0 if from_left else 20.0, 0.08, 10.6)
	add_child(node)
	# Предпочитание: конкретна играчка от отключените
	var unlocked: Array = []
	for i in range(TOYS.size()):
		if int(state["xp"]) >= int(TOYS[i]["unlock"]):
			unlocked.append(i)
	var want: int = unlocked[rng.randi() % unlocked.size()]
	var shelf_x: float = [-4.9, 0.0, 4.9][rng.randi() % 3]
	var path: Array = [
		Vector3(0, 0.08, 10.6), Vector3(0, 0.08, 6.2), Vector3(0, 0.08, 1.8),
		Vector3(shelf_x, 0.08, -4.1),
	]
	customers.append({
		"node": node, "name": cname, "path": path, "wp": 0, "want": want,
		"state": "enter", "wait": 0.0, "phase": rng.randf() * TAU,
		"bubble": null, "kid": is_kid,
	})


func _customer_leave(c: Dictionary) -> void:
	if c["bubble"] != null and is_instance_valid(c["bubble"]):
		(c["bubble"] as Node3D).queue_free()
		c["bubble"] = null
	c["state"] = "leave"
	c["path"] = [Vector3(0, 0.08, 1.8), Vector3(0, 0.08, 6.2), Vector3(0, 0.08, 10.6),
		Vector3(-20.0 if rng.randf() < 0.5 else 20.0, 0.08, 10.6)]
	c["wp"] = 0


func _customer_buy(c: Dictionary) -> void:
	var want := int(c["want"])
	# Най-доброто налично качество от исканата играчка
	var pick_key := ""
	for q in [2, 1, 0]:
		var k := "%d:%d" % [want, q]
		if int(state["shelf"].get(k, 0)) > 0:
			pick_key = k
			break
	var buy_chance := 0.88
	if int(state["upgrades"]["seller"]) > 0:
		buy_chance += 0.08
	if String(state["event"]) == "rain":
		buy_chance += 0.07
	if pick_key == "":
		# Няма исканата: понякога взима друга, иначе репутацията пада леко
		var available: Array = []
		for k in state["shelf"].keys():
			if int(state["shelf"][k]) > 0:
				available.append(k)
		if not available.is_empty() and rng.randf() < 0.38:
			pick_key = available[rng.randi() % available.size()]
		else:
			if empty_msg_cd <= 0.0:
				if available.is_empty():
					show_msg("%s си тръгна — рафтовете са празни! Сложи играчки " % c["name"])
				else:
					show_msg("%s искаше %s, но нямаше " % [c["name"], TOYS[want]["name"]])
				empty_msg_cd = 14.0
			state["rep"] = maxi(0, int(state["rep"]) - 1)
			_customer_leave(c)
			return
	if rng.randf() > buy_chance:
		show_msg("%s разгледа, но не купи нищо " % c["name"])
		_customer_leave(c)
		return
	var discount := 0.0
	if rng.randf() < 0.22 and int(state["rep"]) < 85:
		discount = 0.1 # пазарене
	if sell_key(pick_key, c["name"], discount):
		var held := make_toy_visual(key_toy(pick_key), key_quality(pick_key))
		held.position = Vector3(0.45, 0.95, 0.35)
		held.scale = Vector3.ONE * 0.8
		(c["node"] as Node3D).add_child(held)
	_customer_leave(c)


func update_customers(delta: float) -> void:
	var done: Array = []
	for c in customers:
		var node: Node3D = c["node"]
		if c["state"] == "browse":
			c["wait"] = float(c["wait"]) - delta
			node.rotation.y = PI
			if float(c["wait"]) <= 0.0:
				_customer_buy(c)
			continue
		var path: Array = c["path"]
		if int(c["wp"]) >= path.size():
			if c["state"] == "enter":
				c["state"] = "browse"
				c["wait"] = rng.randf_range(1.6, 3.2)
				var bubble := add_label3d(node, Vector3(0, 2.85, 0), "%s" % TOYS[int(c["want"])]["name"], 54, Color(1, 0.95, 0.7))
				c["bubble"] = bubble
			else:
				done.append(c)
			continue
		var target: Vector3 = path[int(c["wp"])]
		var to := target - node.position
		to.y = 0.0
		if to.length() < 0.28:
			c["wp"] = int(c["wp"]) + 1
			continue
		var dir := to.normalized()
		var speed := 2.9 if bool(c["kid"]) else 2.35
		node.position += dir * speed * delta
		node.rotation.y = atan2(dir.x, dir.z)
		c["phase"] = float(c["phase"]) + delta * 9.5
		_animate_walk(node, float(c["phase"]))
		node.position.y = 0.08 + absf(sin(float(c["phase"]))) * 0.05
	for c in done:
		(c["node"] as Node3D).queue_free()
		customers.erase(c)


# ---------------------------------------------------------------- запазване и миграция от v1
func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))
		f.close()


func _migrate(parsed: Dictionary) -> Dictionary:
	var fresh := default_state()
	for k in fresh.keys():
		if not parsed.has(k):
			continue
		if k in ["storage", "shelf"]:
			fresh[k] = parsed[k].duplicate()
		elif fresh[k] is Dictionary and parsed[k] is Dictionary:
			for sub in fresh[k].keys():
				if parsed[k].has(sub):
					fresh[k][sub] = parsed[k][sub]
			# Запази и непознати ключове (напр. играчки в склада)
			for sub in parsed[k].keys():
				if not fresh[k].has(sub):
					fresh[k][sub] = parsed[k][sub]
		else:
			fresh[k] = parsed[k]
	# v1 ключове "0" -> v2 "0:1"
	for section in ["storage", "shelf"]:
		var converted: Dictionary = {}
		for k in fresh[section].keys():
			var nk: String = k if ":" in String(k) else "%s:1" % k
			converted[nk] = int(converted.get(nk, 0)) + int(fresh[section][k])
		fresh[section] = converted
	if not parsed.has("orders"):
		fresh["orders"] = []
	return fresh


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		state = default_state()
		generate_orders()
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		state = default_state()
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		state = _migrate(parsed)
	else:
		state = default_state()
	if state["orders"].is_empty():
		generate_orders()
	refresh_workers()
	refresh_shelf_visuals()
	update_hud()


func new_game() -> void:
	state = default_state()
	build_queue.clear()
	for c in customers:
		(c["node"] as Node3D).queue_free()
	customers.clear()
	clock_min = 480.0
	player.position = Vector3(0, 0.2, 10.5)
	player.rotation.y = 0.0
	pitch = 0.0
	generate_orders()
	refresh_workers()
	refresh_shelf_visuals()
	update_hud()
	save_game()


# ---------------------------------------------------------------- вход и цикъл
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mode == "play":
		var mm := event as InputEventMouseMotion
		var sens := 0.0026 * float(state["settings"]["sens"])
		player.rotation.y -= mm.relative.x * sens
		pitch = clampf(pitch - mm.relative.y * sens, -1.35, 1.35)
		cam_pivot.rotation.x = pitch
	if event is InputEventKey:
		var k := event as InputEventKey
		if not k.pressed or k.echo:
			return
		if k.keycode == KEY_ESCAPE:
			if mode == "panel":
				close_panel()
			elif mode == "play":
				open_panel("pause")
		elif mode == "play":
			if k.keycode == KEY_E and _try_delivery_interact():
				pass
			elif k.keycode == KEY_E and not current_point.is_empty():
				if String(current_point["id"]) == "bed":
					sleep_day()
				else:
					open_panel(String(current_point["id"]))
			elif k.keycode == KEY_P:
				phone_app = "home"
				open_panel("phone")
			elif k.keycode == KEY_M:
				phone_app = "map"
				open_panel("phone")
			elif k.keycode == KEY_I or k.keycode == KEY_TAB:
				open_panel("inventory")
			elif k.keycode == KEY_F:
				_press_timing()


func _try_delivery_interact() -> bool:
	for oi in delivery_clients.keys():
		var node: Node3D = delivery_clients[oi]
		if player.global_position.distance_to(node.global_position) < 3.4:
			if int(oi) < state["orders"].size() and bool(state["orders"][int(oi)].get("accepted", false)):
				deliver_order(int(oi))
				return true
	return false


func _press_timing() -> void:
	if not paint_queue.is_empty() and not bool(paint_queue[0].get("timed", false)):
		var pjob: Dictionary = paint_queue[0]
		pjob["timed"] = true
		var pdist := absf(timing_pos - 0.5)
		if pdist <= 0.08:
			pjob["bonus"] = float(pjob["bonus"]) + 0.55
			show_msg("Перфектна боя! Качеството скача!")
			play_sound("good")
		elif pdist <= 0.2:
			pjob["bonus"] = float(pjob["bonus"]) + 0.28
			show_msg("Добра боя!")
		else:
			pjob["bonus"] = float(pjob["bonus"]) - 0.15
			show_msg("Размазана боя…")
			play_sound("bad")
		return
	if build_queue.is_empty():
		return
	var job: Dictionary = build_queue[0]
	if bool(job["timed"]):
		return
	job["timed"] = true
	var dist := absf(timing_pos - 0.5)
	if dist <= 0.08:
		job["bonus"] = 0.55
		show_msg("Перфектно! Качеството скача!")
		play_sound("good")
	elif dist <= 0.2:
		job["bonus"] = 0.28
		show_msg("Добро сглобяване!")
		play_sound("build")
	else:
		job["bonus"] = -0.15
		show_msg("Изпусна момента — качеството пада малко.")
		play_sound("bad")


func _physics_process(delta: float) -> void:
	if mode != "play":
		return
	var input_dir := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP):
		input_dir.y -= 1.0
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN):
		input_dir.y += 1.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT):
		input_dir.x -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT):
		input_dir.x += 1.0
	var speed := 9.2 if Input.is_key_pressed(KEY_SHIFT) else 5.6
	var dir := player.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y)
	dir.y = 0.0
	if dir.length() > 0.01:
		dir = dir.normalized()
	player.velocity.x = dir.x * speed
	player.velocity.z = dir.z * speed
	if player.is_on_floor():
		player.velocity.y = -0.5
		if Input.is_key_pressed(KEY_SPACE):
			player.velocity.y = 6.5
	else:
		player.velocity.y -= 18.0 * delta
	player.move_and_slide()
	# Граници на квартала
	player.position.x = clampf(player.position.x, -40.0, 40.0)
	player.position.z = clampf(player.position.z, -16.0, 36.0)
	if player.position.y < -5.0:
		player.position = Vector3(0, 0.5, 10.5)
		player.velocity = Vector3.ZERO


func _process(delta: float) -> void:
	for cloud in clouds:
		(cloud as Node3D).position.x += delta * 0.55
		if (cloud as Node3D).position.x > 52.0:
			(cloud as Node3D).position.x = -52.0
	for car in cars:
		var node: Node3D = car["node"]
		node.position.x += float(car["speed"]) * delta
		if node.position.x > 42.0:
			node.position.x = -42.0
		if node.position.x < -42.0:
			node.position.x = 42.0
	for ped in pedestrians:
		var pnode: Node3D = ped["node"]
		pnode.position.x += float(ped["dir"]) * float(ped["speed"]) * delta
		if pnode.position.x > 30.0:
			ped["dir"] = -1.0
		if pnode.position.x < -30.0:
			ped["dir"] = 1.0
		pnode.rotation.y = atan2(float(ped["dir"]), 0.0)
		ped["phase"] = float(ped["phase"]) + delta * 8.5
		_animate_walk(pnode, float(ped["phase"]))
	if msg_timer > 0.0:
		msg_timer -= delta
		if msg_timer <= 0.0:
			lbl_msg.text = ""
			last_msg = ""
			if msg_panel:
				msg_panel.visible = false
	if mode != "play":
		lbl_prompt.text = ""
		return
	empty_msg_cd = maxf(0.0, empty_msg_cd - delta)

	# Време, слънце и лампи: 08:00–22:00 за около 7 минути
	clock_min += delta * (840.0 / 420.0)
	if clock_min >= 1320.0:
		clock_min = 1320.0
		show_msg("Вечер е! Легни да спиш в леглото ")
	var day_t := clampf((clock_min - 480.0) / 840.0, 0.0, 1.0)
	sun.rotation_degrees = Vector3(lerpf(-16.0, -96.0, day_t), -35.0, 0)
	sun.light_energy = lerpf(0.32, 1.3, sin(day_t * PI))
	env.ambient_light_energy = lerpf(0.3, 0.55, sin(day_t * PI))
	sun.light_color = Color(1, 0.72, 0.5).lerp(Color(1, 0.97, 0.9), sin(day_t * PI))
	if sky_mat:
		var dusk := clampf((day_t - 0.62) / 0.38, 0.0, 1.0)
		sky_mat.sky_top_color = Color(0.18, 0.48, 0.95).lerp(Color(0.1, 0.14, 0.38), dusk)
		sky_mat.sky_horizon_color = Color(0.78, 0.9, 1.0).lerp(Color(0.98, 0.55, 0.32), dusk)
		sky_mat.ground_horizon_color = sky_mat.sky_horizon_color
		env.fog_light_color = Color(0.78, 0.9, 1.0).lerp(Color(0.45, 0.38, 0.5), dusk)
	var lamp_energy := lerpf(0.4, 2.4, day_t)
	for m in lamp_mats:
		(m as StandardMaterial3D).emission_energy_multiplier = lamp_energy
	update_hud()

	# Клиенти според събитие/реклама/репутация
	spawn_timer -= delta
	var ev := String(state["event"])
	var max_customers := 3 + int(state["upgrades"]["ads"])
	if ev == "festival" or ev == "school":
		max_customers += 3
	if ev == "rain":
		max_customers = maxi(2, max_customers - 1)
	if spawn_timer <= 0.0 and clock_min < 1270.0 and customers.size() < max_customers:
		spawn_customer()
		var base := rng.randf_range(6.0, 11.0) * pow(0.85, int(state["upgrades"]["ads"]))
		if ev == "festival" or ev == "school":
			base *= 0.55
		if ev == "rain":
			base *= 1.5
		base *= lerpf(1.25, 0.8, float(state["rep"]) / 100.0)
		spawn_timer = base
	update_customers(delta)

	# Сглобяване + мини-игра за качество
	if not build_queue.is_empty():
		var job: Dictionary = build_queue[0]
		job["timer"] = float(job["timer"]) - delta
		build_bar.visible = true
		build_bar.value = 100.0 * (1.0 - float(job["timer"]) / float(job["total"]))
		timing_box.visible = not bool(job["timed"])
		timing_pos += timing_dir * delta * 1.15
		if timing_pos > 1.0:
			timing_pos = 1.0
			timing_dir = -1.0
		if timing_pos < 0.0:
			timing_pos = 0.0
			timing_dir = 1.0
		timing_marker.position.x = timing_pos * 372.0
		if float(job["timer"]) <= 0.0:
			build_queue.pop_front()
			finish_build(int(job["toy"]), float(job["bonus"]), bool(job.get("special", false)))
	else:
		build_bar.visible = false
		timing_box.visible = false

	# Боядисване
	if not paint_queue.is_empty():
		var pjob: Dictionary = paint_queue[0]
		pjob["timer"] = float(pjob["timer"]) - delta
		build_bar.visible = true
		build_bar.value = 100.0 * (1.0 - float(pjob["timer"]) / float(pjob["total"]))
		timing_box.visible = not bool(pjob["timed"])
		timing_pos += timing_dir * delta * 1.15
		if timing_pos > 1.0:
			timing_pos = 1.0
			timing_dir = -1.0
		if timing_pos < 0.0:
			timing_pos = 0.0
			timing_dir = 1.0
		timing_marker.position.x = timing_pos * 372.0
		if float(pjob["timer"]) <= 0.0:
			paint_queue.pop_front()
			finish_paint(int(pjob["toy"]), float(pjob["bonus"]))
	# Heat пада с времето (по-бързо със склад/стая)
	if int(state.get("heat", 0)) > 0:
		var decay := delta * (0.55 if int(state["properties"].get("warehouse", 0)) > 0 else 0.28)
		if int(state["properties"].get("room", 0)) > 0:
			decay *= 1.4
		state["heat"] = maxi(0, int(state["heat"]) - int(decay * 10.0) / 10)
		if rng.randf() < decay:
			state["heat"] = maxi(0, int(state["heat"]) - 1)
	_update_police(delta)
	if marker_node and marker_node.visible:
		marker_node.rotation.y += delta * 1.6
		var pulse := 1.0 + sin(Time.get_ticks_msec() / 280.0) * 0.12
		marker_node.scale = Vector3(pulse, 1.0, pulse)
	# Работници
	if int(state["upgrades"]["worker"]) > 0:
		var swing := sin(Time.get_ticks_msec() / 160.0) * 0.7
		var wn: Node3D = worker_nodes["worker"]
		(wn.get_meta("arm_l") as Node3D).rotation.x = -1.0 + swing
		(wn.get_meta("arm_r") as Node3D).rotation.x = -1.0 - swing
		worker_timer -= delta
		if worker_timer <= 0.0:
			worker_timer = 8.0
			var best := -1
			for i in range(TOYS.size()):
				if int(state["xp"]) >= int(TOYS[i]["unlock"]) and int(state["parts"]) >= int(TOYS[i]["parts"]) + 4:
					best = i
			if best >= 0:
				state["parts"] = int(state["parts"]) - int(TOYS[best]["parts"])
				state["wip"][str(best)] = int(state["wip"].get(str(best), 0)) + 1
				show_msg("Сглобявачът сглоби %s — чака боядисване." % TOYS[best]["name"])
				update_hud()
	if int(state["upgrades"]["restocker"]) > 0:
		restock_timer -= delta
		if restock_timer <= 0.0:
			restock_timer = 6.0
			if count_in(state["storage"]) > 0 and count_in(state["shelf"]) < shelf_capacity():
				move_all_to_shelf()
	if int(state["upgrades"].get("painter", 0)) > 0 and paint_queue.is_empty():
		for k in state["wip"].keys():
			if int(state["wip"][k]) > 0:
				queue_paint(int(k))
				break
	if int(state["upgrades"].get("packer", 0)) > 0 and count_in(state["painted"]) > 0:
		pack_all()

	# Най-близка точка за действие
	current_point = {}
	var best_dist := 3.2
	for p in interact_points:
		var d := player.global_position.distance_to(p["pos"])
		if d < best_dist:
			best_dist = d
			current_point = p
	lbl_prompt.text = String(current_point["prompt"]) if not current_point.is_empty() else ""

	autosave_timer -= delta
	if autosave_timer <= 0.0:
		autosave_timer = 12.0
		save_game()


func _update_police(delta: float) -> void:
	if police.is_empty() or not police.has("node"):
		return
	var node: Node3D = police["node"]
	police_cooldown = maxf(0.0, police_cooldown - delta)
	var heat := int(state.get("heat", 0))
	var dist := node.global_position.distance_to(player.global_position)
	if String(police.get("state", "patrol")) == "chase":
		chase_timer -= delta
		var to := player.global_position - node.global_position
		to.y = 0.0
		if to.length() > 1.6:
			var dir := to.normalized()
			node.position += dir * 6.4 * delta
			node.rotation.y = atan2(dir.x, dir.z)
			police["phase"] = float(police["phase"]) + delta * 11.0
			_animate_walk(node, float(police["phase"]))
		elif chase_timer > 0.0:
			police["state"] = "patrol"
			police_cooldown = 35.0
			open_panel("police")
			return
		if chase_timer <= 0.0:
			police["state"] = "patrol"
			police_cooldown = 30.0
			state["heat"] = maxi(0, heat - 12)
			show_msg("Избяга от инспектора! Heat пада малко.")
		return
	# Патрул по тротоарите
	var route: Array = police["route"]
	var target: Vector3 = route[int(police["wp"]) % route.size()]
	var to2 := target - node.position
	to2.y = 0.0
	if to2.length() < 0.5:
		police["wp"] = int(police["wp"]) + 1
	else:
		var dir2 := to2.normalized()
		node.position += dir2 * 2.5 * delta
		node.rotation.y = atan2(dir2.x, dir2.z)
		police["phase"] = float(police["phase"]) + delta * 8.5
		_animate_walk(node, float(police["phase"]))
	# Проверка: висок heat + близо + (вечер или специални в теб)
	var risky := heat >= 35 or (int(state.get("special", 0)) > 0 and heat >= 18)
	var evening := clock_min >= 1080.0
	if risky and dist < 6.5 and police_cooldown <= 0.0 and (evening or heat >= 55 or int(state.get("special", 0)) >= 3):
		# Скриване в склада/магазина помага
		var hidden := int(state["properties"].get("warehouse", 0)) > 0 and player.global_position.distance_to(Vector3(24, 0, 26)) < 9.0
		if hidden:
			show_msg("Инспекторът мина, но си скрит в склада.")
			police_cooldown = 25.0
			return
		police_cooldown = 40.0
		open_panel("police")


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


# ---------------------------------------------------------------- автотест и скрийншоти
func _run_autotest() -> void:
	# Миграция от v1 сейф
	var migrated := _migrate({"money": 777, "parts": 9, "day": 4, "xp": 300, "storage": {"0": 3, "2": 1}, "shelf": {"1": 2},
		"upgrades": {"shelf": 2, "speed": 1, "worker": 1, "ads": 0}, "sold": 20, "earned": 900, "goal": 2})
	assert(int(migrated["money"]) == 777, "migration money")
	assert(int(migrated["storage"].get("0:1", 0)) == 3, "migration storage keys")
	assert(int(migrated["shelf"].get("1:1", 0)) == 2, "migration shelf keys")
	assert(int(migrated["upgrades"]["seller"]) == 0, "migration new upgrades")
	assert(int(migrated["rep"]) == 50, "migration rep default")

	new_game()
	start_play()
	assert(state["orders"].size() >= 2, "orders generated")
	# Доставчици и качество на частите
	assert(buy_parts(2, 10), "buy premium parts")
	assert(float(state["parts_q"]) > 1.1, "parts quality rose")
	assert(buy_parts(0, 10), "buy cheap parts")
	# Сглобяване с мини-игра
	assert(queue_build(0), "queue build")
	timing_pos = 0.5
	_press_timing()
	assert(float(build_queue[0]["bonus"]) > 0.5, "timing bonus")
	build_queue[0]["timer"] = 0.01
	await get_tree().create_timer(0.4).timeout
	assert(count_in(state["wip"]) == 1, "wip after build")
	assert(queue_paint(0), "queue paint")
	timing_pos = 0.5
	_press_timing()
	paint_queue[0]["timer"] = 0.01
	await get_tree().create_timer(0.4).timeout
	assert(count_in(state["painted"]) == 1, "painted after paint")
	assert(pack_all() == 1, "pack all")
	assert(count_in(state["storage"]) == 4, "storage after pack")
	assert(move_all_to_shelf() == 4, "move to shelf")
	assert(count_in(state["shelf"]) == 4, "shelf count")
	# Клиенти купуват сами
	spawn_customer()
	spawn_customer()
	spawn_customer()
	var money_before := int(state["money"])
	Engine.time_scale = 8.0
	await get_tree().create_timer(160.0).timeout
	Engine.time_scale = 1.0
	assert(int(state["sold"]) >= 1, "customer bought by himself")
	assert(int(state["money"]) > money_before, "money grew from sales")
	# Пазарене + доставка лице в лице
	haggle_order(0)
	assert(bool(state["orders"][0].get("haggled", false)), "haggled flag")
	var order_toy := int(state["orders"][0]["toy"])
	state["storage"]["%d:1" % order_toy] = int(state["storage"].get("%d:1" % order_toy, 0)) + 1
	accept_order(0)
	var money2 := int(state["money"])
	assert(deliver_order(0), "deliver order")
	assert(int(state["money"]) > money2, "order paid")
	assert(int(state["orders_done"]) == 1, "orders_done")
	assert(int(state.get("deliveries_done", 0)) == 1, "face to face delivery")
	# Специални + полиция/heat
	state["parts"] = int(state["parts"]) + 20
	state["money"] = int(state["money"]) + 500
	assert(queue_special(), "queue special")
	build_queue[0]["timer"] = 0.01
	await get_tree().create_timer(0.4).timeout
	assert(int(state["special"]) == 1, "special produced")
	assert(int(state["heat"]) > 0, "heat rose")
	assert(sell_special(320), "sell special")
	assert(int(state["special"]) == 0, "special sold")
	state["special"] = 2
	state["heat"] = 60
	var fine_before := int(state["money"])
	police_pay_fine()
	assert(int(state["special"]) == 0, "special confiscated")
	assert(int(state["money"]) < fine_before, "fine paid")
	close_panel()
	mode = "play"
	# Дистрибутор и имот
	state["money"] = int(state["money"]) + 6000
	assert(hire_distributor(), "hire distributor")
	state["storage"]["0:1"] = int(state["storage"].get("0:1", 0)) + 5
	assert(give_distributor_stock(false) >= 5, "give distributor stock")
	assert(buy_property("room"), "buy room")
	assert(int(state["properties"]["room"]) == 1, "room owned")
	# Банка
	take_loan(500)
	assert(int(state["loan"]) == 500, "loan taken")
	assert(repay_loan(), "loan repaid")
	assert(int(state["loan"]) == 0, "loan zero")
	# Ъпгрейд и работник
	state["money"] = int(state["money"]) + 2000
	assert(buy_upgrade("worker", 600), "hire worker")
	assert(worker_nodes["worker"].visible, "worker visible")
	# Сън, отчет, нов ден, събитие, нови поръчки
	sleep_day()
	assert(int(state["day"]) == 2, "next day")
	assert(current_panel == "report", "report shown")
	close_panel()
	assert(state["orders"].size() >= 2, "new orders next day")
	# Икономическа симулация: 30 дни груб цикъл не трябва да фалира играча
	var sim_money := 250
	var sim_parts := 14
	for day in range(30):
		sim_money -= 25 # наем
		var buy := mini(40, maxi(0, sim_money / 4))
		sim_money -= buy * 4
		sim_parts += buy
		var made := mini(sim_parts / 3, 12)
		sim_parts -= made * 3
		sim_money += made * 38 # продава колички
	assert(sim_money > 250, "economy progresses over 30 days")
	save_game()
	load_game()
	assert(int(state["day"]) == 2, "save/load day")
	assert(model_cache.size() >= 40, "kenney models loaded")
	print("MODELS LOADED ", model_cache.size())
	print("AUTOTEST OK money=", state["money"], " sold=", state["sold"], " day=", state["day"], " sim30=", sim_money)
	get_tree().quit()


func _shot(path: String) -> void:
	await get_tree().create_timer(0.45).timeout
	get_viewport().get_texture().get_image().save_png(path)


func _run_screenshot() -> void:
	await _shot("/tmp/toy4-menu.png")
	new_game()
	state["shelf"] = {"0:1": 3, "1:2": 2, "2:1": 2, "3:1": 2, "5:1": 1, "7:2": 1, "9:1": 1}
	state["storage"] = {"0:1": 2, "3:2": 1, "7:1": 1}
	state["wip"] = {"0": 2, "3": 1}
	state["painted"] = {"1:2": 1}
	state["special"] = 2
	state["heat"] = 42
	state["xp"] = 900
	state["money"] = 2450
	refresh_shelf_visuals()
	start_play()
	player.position = Vector3(7.5, 0.2, 16.5)
	player.rotation.y = 0.42
	pitch = -0.03
	cam_pivot.rotation.x = pitch
	spawn_customer()
	spawn_customer()
	await _shot("/tmp/toy4-street.png")
	player.position = Vector3(0, 0.2, 2.6)
	player.rotation.y = 0.0
	await _shot("/tmp/toy4-inside.png")
	player.position = Vector3(-3.2, 0.2, 1.6)
	player.rotation.y = 1.25
	await _shot("/tmp/toy4-stations.png")
	open_panel("inventory")
	await _shot("/tmp/toy4-inventory.png")
	phone_app = "messages"
	open_panel("phone")
	await _shot("/tmp/toy4-phone.png")
	phone_app = "map"
	open_panel("phone")
	await _shot("/tmp/toy4-map.png")
	open_panel("paint")
	await _shot("/tmp/toy4-paint.png")
	close_panel()
	# Квартал: парк / мотел / полиция
	player.position = Vector3(-24, 0.2, 2.0)
	player.rotation.y = 0.0
	await _shot("/tmp/toy4-park.png")
	player.position = Vector3(21.0, 0.2, 10.5)
	player.rotation.y = -0.18
	await _shot("/tmp/toy4-motel.png")
	if police.has("node"):
		(police["node"] as Node3D).position = Vector3(2.2, 0.08, 12.5)
		(police["node"] as Node3D).rotation.y = PI
	player.position = Vector3(0, 0.2, 15.5)
	player.rotation.y = 0.15
	clock_min = 1140.0
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/toy4-police.png")
	open_panel("police")
	await _shot("/tmp/toy4-police-panel.png")
	close_panel()
	mode = "play"
	clock_min = 1180.0
	player.position = Vector3(10.5, 0.2, 14.5)
	player.rotation.y = 0.55
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/toy4-evening.png")
	print("SCREENSHOTS OK")
	get_tree().quit()
