extends Node3D
## Toy Dealer Sim — 3D low-poly магазин за играчки (Godot 4).
## Целият свят и UI се строят от код, за да тръгва само с Play (F5).

const PART_PRICE := 4
const SAVE_PATH := "user://toy_dealer_save.json"

const TOYS := [
	{"name": "Мече", "parts": 2, "price": 24, "time": 3.0, "xp": 4, "color": Color(0.66, 0.44, 0.23)},
	{"name": "Количка", "parts": 3, "price": 38, "time": 4.0, "xp": 6, "color": Color(0.9, 0.2, 0.2)},
	{"name": "Робот", "parts": 5, "price": 65, "time": 6.0, "xp": 10, "color": Color(0.35, 0.7, 0.95)},
	{"name": "Динозавър", "parts": 6, "price": 84, "time": 7.0, "xp": 13, "color": Color(0.25, 0.75, 0.35)},
	{"name": "Ракета", "parts": 8, "price": 118, "time": 9.0, "xp": 18, "color": Color(0.95, 0.55, 0.1)},
	{"name": "Замък", "parts": 10, "price": 155, "time": 11.0, "xp": 24, "color": Color(0.6, 0.45, 0.9)},
	{"name": "Дракон", "parts": 14, "price": 230, "time": 14.0, "xp": 36, "color": Color(0.85, 0.25, 0.55)},
]
const RANKS := [
	{"xp": 0, "name": "Уличен продавач"},
	{"xp": 80, "name": "Търговец"},
	{"xp": 220, "name": "Магазинер"},
	{"xp": 500, "name": "Бизнесмен"},
	{"xp": 1000, "name": "Магнат"},
	{"xp": 2000, "name": "TOY BOSS"},
]
const GOALS := [
	{"text": "Продай 5 играчки", "key": "sold", "target": 5, "reward": 60},
	{"text": "Спечели общо 500 €", "key": "earned", "target": 500, "reward": 120},
	{"text": "Продай 25 играчки", "key": "sold", "target": 25, "reward": 250},
	{"text": "Спечели общо 2 000 €", "key": "earned", "target": 2000, "reward": 500},
	{"text": "Продай 80 играчки", "key": "sold", "target": 80, "reward": 1000},
	{"text": "Спечели общо 8 000 €", "key": "earned", "target": 8000, "reward": 2500},
]
const NAMES := ["Иван", "Мария", "Георги", "Елена", "Петър", "Анна", "Димитър", "София", "Николай", "Виктория", "Стоян", "Калина"]
const SKIN := [Color(0.98, 0.8, 0.64), Color(0.9, 0.68, 0.5), Color(0.72, 0.5, 0.36), Color(0.55, 0.38, 0.26)]
const CLOTHES := [Color(0.9, 0.3, 0.3), Color(0.2, 0.5, 0.95), Color(0.2, 0.8, 0.45), Color(0.95, 0.75, 0.15), Color(0.65, 0.35, 0.9), Color(0.95, 0.5, 0.15), Color(0.15, 0.75, 0.75), Color(0.95, 0.45, 0.65)]

var state: Dictionary = {}
var mode := "menu" # menu / play / panel / pause
var clock_min := 480.0 # 08:00
var spawn_timer := 4.0
var msg_timer := 0.0
var last_msg := ""
var empty_msg_cd := 0.0
var autosave_timer := 10.0
var build_queue: Array = []
var worker_timer := 6.0
var quality_high := true
var rng := RandomNumberGenerator.new()

var player: CharacterBody3D
var cam_pivot: Node3D
var pitch := 0.0
var sun: DirectionalLight3D
var env: Environment
var shelf_root: Node3D
var customers: Array = []
var clouds: Array = []
var worker_node: Node3D
var worker_arms: Array = []
var mat_cache: Dictionary = {}

var hud: CanvasLayer
var lbl_money: Label
var lbl_goal: Label
var lbl_prompt: Label
var lbl_msg: Label
var lbl_cross: Label
var build_bar: ProgressBar
var menu_box: PanelContainer
var panel: PanelContainer
var panel_title: Label
var panel_body: VBoxContainer
var interact_points: Array = []
var current_point: Dictionary = {}
var panel_from_menu := false


func default_state() -> Dictionary:
	return {
		"money": 200, "parts": 12, "day": 1, "xp": 0,
		"storage": {"0": 2}, "shelf": {},
		"upgrades": {"shelf": 0, "speed": 0, "worker": 0, "ads": 0},
		"sold": 0, "earned": 0, "goal": 0,
	}


func _ready() -> void:
	rng.randomize()
	state = default_state()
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


# ---------------------------------------------------------------- материали
func mat(color: Color) -> StandardMaterial3D:
	var key := color.to_html()
	if mat_cache.has(key):
		return mat_cache[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = 0.85
	mat_cache[key] = m
	return m


func mat_glow(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = 1.6
	return m


func mat_glass() -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.2, 0.45, 0.85, 0.6)
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.roughness = 0.15
	return m


# ---------------------------------------------------------------- примитиви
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


func add_label3d(parent: Node3D, pos: Vector3, text: String, size := 96, color := Color.WHITE) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.modulate = color
	l.outline_size = 12
	l.outline_modulate = Color(0, 0, 0, 0.55)
	l.position = pos
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	parent.add_child(l)
	return l


# ---------------------------------------------------------------- среда
func _build_environment() -> void:
	var we := WorldEnvironment.new()
	env = Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sm.sky_top_color = Color(0.2, 0.5, 0.95)
	sm.sky_horizon_color = Color(0.75, 0.88, 1.0)
	sm.ground_bottom_color = Color(0.3, 0.45, 0.3)
	sm.ground_horizon_color = Color(0.75, 0.88, 1.0)
	sky.sky_material = sm
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	env.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color = Color(0.85, 0.88, 0.95)
	env.ambient_light_energy = 0.55
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.3
	env.adjustment_contrast = 1.06
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.75, 0.88, 1.0)
	env.fog_density = 0.004
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_energy = 1.25
	sun.light_color = Color(1.0, 0.96, 0.88)
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 90.0
	add_child(sun)


func _tree(pos: Vector3, s := 1.0) -> void:
	var t := Node3D.new()
	t.position = pos
	add_child(t)
	add_cyl(t, Vector3(0, 0.8 * s, 0), 0.16 * s, 0.22 * s, 1.6 * s, Color(0.45, 0.3, 0.18))
	add_sphere(t, Vector3(0, 2.1 * s, 0), 1.05 * s, Color(0.2, 0.62, 0.28))
	add_sphere(t, Vector3(0.65 * s, 1.7 * s, 0.25 * s), 0.7 * s, Color(0.28, 0.72, 0.32))
	add_sphere(t, Vector3(-0.6 * s, 1.8 * s, -0.2 * s), 0.65 * s, Color(0.16, 0.55, 0.24))


func _building(pos: Vector3, w: float, h: float, color: Color, roof: Color) -> void:
	var b := Node3D.new()
	b.position = pos
	add_child(b)
	add_box(b, Vector3(0, h / 2.0, 0), Vector3(w, h, 6), color, true)
	var prism := PrismMesh.new()
	prism.size = Vector3(w + 0.6, 1.6, 6.6)
	_mesh(b, prism, Vector3(0, h + 0.8, 0), roof)
	for fx in range(-1, 2):
		for fy in range(1, int(h / 2.2) + 1):
			add_box(b, Vector3(fx * w * 0.3, fy * 2.2, 3.03), Vector3(0.9, 1.1, 0.06), Color(0.75, 0.9, 1.0))


func _build_world() -> void:
	# Земя, улица, тротоар
	add_box(self, Vector3(0, -0.26, 0), Vector3(90, 0.5, 90), Color(0.35, 0.72, 0.35), true)
	add_box(self, Vector3(0, 0.01, 16), Vector3(90, 0.06, 8), Color(0.16, 0.16, 0.2), true)
	add_box(self, Vector3(0, 0.03, 8), Vector3(90, 0.08, 8), Color(0.6, 0.58, 0.55), true)
	for i in range(-8, 9):
		add_box(self, Vector3(i * 4.0, 0.06, 16), Vector3(1.8, 0.02, 0.25), Color(1, 1, 1))

	# Магазин: под, стени с врата, витрини, табела
	add_box(self, Vector3(0, 0.06, -1), Vector3(14.4, 0.12, 10.4), Color(0.85, 0.65, 0.42), true)
	var wall := Color(0.98, 0.72, 0.42)
	var trim := Color(0.95, 0.45, 0.12)
	add_box(self, Vector3(0, 1.7, -6), Vector3(14.4, 3.4, 0.35), wall, true) # задна
	add_box(self, Vector3(-7.2, 1.7, -1), Vector3(0.35, 3.4, 10.4), wall, true) # лява
	add_box(self, Vector3(7.2, 1.7, -1), Vector3(0.35, 3.4, 10.4), wall, true) # дясна
	add_box(self, Vector3(-4.35, 1.7, 4), Vector3(5.7, 3.4, 0.35), wall, true) # предна лява
	add_box(self, Vector3(4.35, 1.7, 4), Vector3(5.7, 3.4, 0.35), wall, true) # предна дясна
	add_box(self, Vector3(0, 3.05, 4), Vector3(3.0, 0.7, 0.35), wall, true) # над вратата
	add_box(self, Vector3(0, 3.62, 4), Vector3(15.0, 0.45, 1.4), trim, true) # фриз
	add_box(self, Vector3(0, 3.62, -6), Vector3(15.0, 0.45, 0.8), trim)
	add_box(self, Vector3(-7.2, 3.62, -1), Vector3(0.8, 0.45, 10.8), trim)
	add_box(self, Vector3(7.2, 3.62, -1), Vector3(0.8, 0.45, 10.8), trim)
	for gx in [-4.35, 4.35]:
		var glass := add_box(self, Vector3(gx, 1.75, 4.22), Vector3(4.4, 2.2, 0.06), Color.WHITE)
		(glass as MeshInstance3D).material_override = mat_glass()
		add_box(self, Vector3(gx, 2.9, 4.25), Vector3(4.6, 0.14, 0.1), trim)
		add_box(self, Vector3(gx, 0.6, 4.25), Vector3(4.6, 0.14, 0.1), trim)
	# Табела
	add_box(self, Vector3(0, 4.55, 4.1), Vector3(8.6, 1.25, 0.3), Color(0.12, 0.25, 0.55))
	var sign := add_label3d(self, Vector3(0, 4.58, 4.45), " TOY DEALER ", 150, Color(1, 0.85, 0.25))
	sign.billboard = BaseMaterial3D.BILLBOARD_DISABLED
	# Вътрешно осветление
	for lx in [-4.0, 0.0, 4.0]:
		var omni := OmniLight3D.new()
		omni.position = Vector3(lx, 3.1, -1)
		omni.light_energy = 0.65
		omni.omni_range = 7.0
		omni.light_color = Color(1, 0.93, 0.8)
		add_child(omni)
		add_sphere(self, Vector3(lx, 3.25, -1), 0.16, Color(1, 0.95, 0.75))

	# Рафтове по задната стена
	shelf_root = Node3D.new()
	add_child(shelf_root)
	for sx in [-4.6, 0.0, 4.6]:
		var unit := Node3D.new()
		unit.position = Vector3(sx, 0, -5.35)
		add_child(unit)
		add_box(unit, Vector3(-1.7, 1.25, 0), Vector3(0.16, 2.5, 0.8), Color(0.5, 0.35, 0.2), true)
		add_box(unit, Vector3(1.7, 1.25, 0), Vector3(0.16, 2.5, 0.8), Color(0.5, 0.35, 0.2), true)
		for lvl in range(4):
			add_box(unit, Vector3(0, 0.25 + lvl * 0.72, 0), Vector3(3.55, 0.12, 0.85), Color(0.65, 0.45, 0.27), lvl == 0)
	add_label3d(self, Vector3(0, 3.0, -5.2), "РАФТОВЕ — E", 46, Color(1, 1, 1))

	# Работна маса (сглобяване)
	var bench := Node3D.new()
	bench.position = Vector3(-5.9, 0, 0.6)
	add_child(bench)
	add_box(bench, Vector3(0, 0.95, 0), Vector3(2.2, 0.16, 1.2), Color(0.55, 0.38, 0.22), true)
	for lx in [-0.95, 0.95]:
		for lz in [-0.45, 0.45]:
			add_box(bench, Vector3(lx, 0.45, lz), Vector3(0.14, 0.9, 0.14), Color(0.4, 0.28, 0.16))
	add_box(bench, Vector3(-0.6, 1.18, 0), Vector3(0.55, 0.3, 0.55), Color(0.9, 0.3, 0.3))
	add_cyl(bench, Vector3(0.35, 1.2, -0.25), 0.05, 0.05, 0.5, Color(0.3, 0.3, 0.35), Vector3(0, 0, PI / 2.4))
	add_sphere(bench, Vector3(0.75, 1.2, 0.25), 0.17, Color(0.35, 0.7, 0.95))
	add_label3d(self, Vector3(-5.9, 2.15, 0.6), " СГЛОБЯВАНЕ — E", 46)

	# Доставчик (сандъци отвън)
	var sup := Node3D.new()
	sup.position = Vector3(5.6, 0, 8.2)
	add_child(sup)
	add_box(sup, Vector3(0, 0.55, 0), Vector3(1.6, 1.1, 1.6), Color(0.72, 0.52, 0.3), true)
	add_box(sup, Vector3(0.25, 1.5, -0.15), Vector3(1.25, 0.85, 1.25), Color(0.8, 0.6, 0.36), true, 0.35)
	add_box(sup, Vector3(-1.35, 0.4, 0.5), Vector3(0.95, 0.8, 0.95), Color(0.66, 0.47, 0.27), true, -0.2)
	add_label3d(self, Vector3(5.6, 2.75, 8.2), " ДОСТАВЧИК\nчасти по 4 € — E", 46, Color(1, 0.9, 0.5))

	# Табло за ъпгрейди
	add_box(self, Vector3(6.95, 1.6, 0.6), Vector3(0.18, 2.2, 2.6), Color(0.15, 0.4, 0.35), true)
	add_label3d(self, Vector3(6.6, 2.35, 0.6), " ЪПГРЕЙДИ — E", 46, Color(0.7, 1, 0.85))

	# Каса
	add_box(self, Vector3(3.4, 0.55, 2.6), Vector3(2.4, 1.1, 1.0), Color(0.25, 0.55, 0.85), true)
	add_box(self, Vector3(3.4, 1.28, 2.6), Vector3(0.7, 0.4, 0.55), Color(0.2, 0.2, 0.25))
	add_label3d(self, Vector3(3.4, 2.0, 2.6), " КАСА", 46)

	# Легло за сън
	var bed := Node3D.new()
	bed.position = Vector3(-6.0, 0, -4.4)
	add_child(bed)
	add_box(bed, Vector3(0, 0.35, 0), Vector3(1.5, 0.5, 2.6), Color(0.35, 0.5, 0.9), true)
	add_box(bed, Vector3(0, 0.68, -0.95), Vector3(1.2, 0.22, 0.6), Color(1, 1, 1))
	add_box(bed, Vector3(0, 0.62, 0.35), Vector3(1.55, 0.14, 1.7), Color(0.9, 0.35, 0.45))
	add_label3d(self, Vector3(-6.0, 1.7, -4.4), " СЪН — E", 46)

	# Работник (появява се след ъпгрейд)
	worker_node = _make_person(Color(0.15, 0.65, 0.55), Color(0.9, 0.68, 0.5), "Работник")
	worker_node.position = Vector3(-5.9, 0, -0.75)
	worker_node.rotation.y = 0.0
	worker_node.visible = false
	add_child(worker_node)

	# Околност: сгради, дървета, лампи, облаци, цветя
	_building(Vector3(-16, 0, -2), 9, 8, Color(0.95, 0.75, 0.6), Color(0.75, 0.3, 0.25))
	_building(Vector3(16.5, 0, -3), 10, 10, Color(0.7, 0.85, 0.95), Color(0.3, 0.4, 0.7))
	_building(Vector3(-15, 0, 24), 11, 7, Color(0.85, 0.9, 0.7), Color(0.5, 0.35, 0.2))
	_building(Vector3(15, 0, 25), 10, 9, Color(0.95, 0.7, 0.75), Color(0.65, 0.3, 0.4))
	_building(Vector3(0, 0, -18), 14, 11, Color(0.8, 0.8, 0.9), Color(0.35, 0.35, 0.55))
	for tp in [Vector3(-10, 0, 9), Vector3(10.5, 0, 10), Vector3(-11, 0, -6), Vector3(11, 0, -7), Vector3(-20, 0, 12), Vector3(21, 0, 13)]:
		_tree(tp, rng.randf_range(0.9, 1.35))
	for lx in [-12.0, -4.0, 4.0, 12.0]:
		add_cyl(self, Vector3(lx, 1.9, 11.6), 0.07, 0.09, 3.8, Color(0.25, 0.25, 0.3))
		var bulb := add_sphere(self, Vector3(lx, 3.95, 11.6), 0.24, Color(1, 0.92, 0.65))
		bulb.material_override = mat_glow(Color(1, 0.9, 0.6))
	for i in range(26):
		var fx := rng.randf_range(-9.5, 9.5)
		if absf(fx) < 1.8:
			fx += 3.0
		add_sphere(self, Vector3(fx, 0.22, rng.randf_range(5.2, 6.4)), 0.13, CLOTHES[i % CLOTHES.size()])
		add_cyl(self, Vector3(fx, 0.1, 5.8), 0.03, 0.03, 0.2, Color(0.2, 0.6, 0.25))
	for i in range(7):
		var cloud := Node3D.new()
		cloud.position = Vector3(rng.randf_range(-35, 35), rng.randf_range(16, 23), rng.randf_range(-30, 25))
		add_child(cloud)
		for j in range(4):
			var cs := add_sphere(cloud, Vector3(j * 1.5 - 2.2, rng.randf_range(-0.2, 0.3), rng.randf_range(-0.5, 0.5)), rng.randf_range(1.1, 1.8), Color(1, 1, 1), 0.55)
			cs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		clouds.append(cloud)

	interact_points = [
		{"id": "supplier", "pos": Vector3(5.6, 0, 8.2), "prompt": "[E] Доставчик — купи части"},
		{"id": "bench", "pos": Vector3(-5.9, 0, 0.6), "prompt": "[E] Работна маса — сглоби играчка"},
		{"id": "shelf", "pos": Vector3(0, 0, -4.4), "prompt": "[E] Рафтове — сложи играчки за продан"},
		{"id": "upgrades", "pos": Vector3(6.6, 0, 0.6), "prompt": "[E] Ъпгрейди"},
		{"id": "bed", "pos": Vector3(-6.0, 0, -4.4), "prompt": "[E] Спи — нов ден (наем 25 €)"},
	]


func _make_person(shirt: Color, skin: Color, label_text := "") -> Node3D:
	var p := Node3D.new()
	var pants := Color(0.25, 0.3, 0.55)
	add_box(p, Vector3(0, 1.02, 0), Vector3(0.62, 0.78, 0.36), shirt) # тяло
	add_sphere(p, Vector3(0, 1.68, 0), 0.3, skin) # глава
	add_sphere(p, Vector3(0, 1.82, -0.04), 0.31, Color(0.3, 0.2, 0.12), 0.72) # коса
	add_sphere(p, Vector3(-0.11, 1.7, 0.27), 0.045, Color(0.1, 0.1, 0.1))
	add_sphere(p, Vector3(0.11, 1.7, 0.27), 0.045, Color(0.1, 0.1, 0.1))
	var arm_l := Node3D.new()
	arm_l.position = Vector3(-0.4, 1.32, 0)
	p.add_child(arm_l)
	add_box(arm_l, Vector3(0, -0.3, 0), Vector3(0.18, 0.62, 0.2), shirt)
	add_sphere(arm_l, Vector3(0, -0.66, 0), 0.1, skin)
	var arm_r := Node3D.new()
	arm_r.position = Vector3(0.4, 1.32, 0)
	p.add_child(arm_r)
	add_box(arm_r, Vector3(0, -0.3, 0), Vector3(0.18, 0.62, 0.2), shirt)
	add_sphere(arm_r, Vector3(0, -0.66, 0), 0.1, skin)
	var leg_l := Node3D.new()
	leg_l.position = Vector3(-0.17, 0.66, 0)
	p.add_child(leg_l)
	add_box(leg_l, Vector3(0, -0.3, 0), Vector3(0.22, 0.62, 0.24), pants)
	add_box(leg_l, Vector3(0, -0.63, 0.06), Vector3(0.24, 0.12, 0.36), Color(0.15, 0.15, 0.15))
	var leg_r := Node3D.new()
	leg_r.position = Vector3(0.17, 0.66, 0)
	p.add_child(leg_r)
	add_box(leg_r, Vector3(0, -0.3, 0), Vector3(0.22, 0.62, 0.24), pants)
	add_box(leg_r, Vector3(0, -0.63, 0.06), Vector3(0.24, 0.12, 0.36), Color(0.15, 0.15, 0.15))
	p.set_meta("arm_l", arm_l)
	p.set_meta("arm_r", arm_r)
	p.set_meta("leg_l", leg_l)
	p.set_meta("leg_r", leg_r)
	if label_text != "":
		add_label3d(p, Vector3(0, 2.35, 0), label_text, 56, Color(1, 1, 1))
	return p


func make_toy_visual(toy_idx: int) -> Node3D:
	var t: Dictionary = TOYS[toy_idx]
	var c: Color = t["color"]
	var v := Node3D.new()
	match toy_idx:
		0: # Мече
			add_sphere(v, Vector3(0, 0.22, 0), 0.2, c)
			add_sphere(v, Vector3(0, 0.48, 0), 0.16, c)
			add_sphere(v, Vector3(-0.13, 0.62, 0), 0.07, c)
			add_sphere(v, Vector3(0.13, 0.62, 0), 0.07, c)
			add_sphere(v, Vector3(0, 0.44, 0.14), 0.07, Color(0.95, 0.85, 0.65))
		1: # Количка
			add_box(v, Vector3(0, 0.16, 0), Vector3(0.55, 0.18, 0.3), c)
			add_box(v, Vector3(-0.03, 0.33, 0), Vector3(0.3, 0.16, 0.27), Color(0.7, 0.9, 1))
			for wx in [-0.18, 0.18]:
				for wz in [-0.16, 0.16]:
					add_cyl(v, Vector3(wx, 0.09, wz), 0.09, 0.09, 0.06, Color(0.12, 0.12, 0.12), Vector3(PI / 2, 0, 0))
		2: # Робот
			add_box(v, Vector3(0, 0.26, 0), Vector3(0.36, 0.42, 0.26), c)
			add_box(v, Vector3(0, 0.6, 0), Vector3(0.3, 0.24, 0.24), Color(0.8, 0.85, 0.9))
			add_sphere(v, Vector3(-0.07, 0.62, 0.13), 0.04, Color(0.1, 0.9, 0.4))
			add_sphere(v, Vector3(0.07, 0.62, 0.13), 0.04, Color(0.1, 0.9, 0.4))
			add_cyl(v, Vector3(0, 0.82, 0), 0.02, 0.02, 0.18, Color(0.4, 0.4, 0.45))
			add_sphere(v, Vector3(0, 0.94, 0), 0.05, Color(0.95, 0.3, 0.3))
		3: # Динозавър
			add_box(v, Vector3(0, 0.3, 0), Vector3(0.55, 0.34, 0.3), c)
			add_box(v, Vector3(0.36, 0.52, 0), Vector3(0.26, 0.24, 0.24), c)
			add_cyl(v, Vector3(-0.42, 0.34, 0), 0.02, 0.11, 0.42, c, Vector3(0, 0, PI / 2.3))
			for lx in [-0.18, 0.18]:
				add_box(v, Vector3(lx, 0.08, 0), Vector3(0.13, 0.18, 0.2), c)
			add_sphere(v, Vector3(0.44, 0.58, 0.1), 0.04, Color(0.1, 0.1, 0.1))
		4: # Ракета
			add_cyl(v, Vector3(0, 0.36, 0), 0.15, 0.17, 0.55, Color(0.92, 0.92, 0.95))
			add_cyl(v, Vector3(0, 0.78, 0), 0.0, 0.15, 0.3, c)
			add_sphere(v, Vector3(0, 0.45, 0.15), 0.07, Color(0.4, 0.8, 1))
			for a in range(3):
				var ang := a * TAU / 3.0
				add_box(v, Vector3(sin(ang) * 0.19, 0.14, cos(ang) * 0.19), Vector3(0.05, 0.26, 0.16), c, false, ang)
		5: # Замък
			add_box(v, Vector3(0, 0.26, 0), Vector3(0.55, 0.5, 0.4), Color(0.75, 0.75, 0.82))
			for tx in [-0.24, 0.24]:
				add_cyl(v, Vector3(tx, 0.42, 0), 0.11, 0.12, 0.8, Color(0.82, 0.82, 0.88))
				add_cyl(v, Vector3(tx, 0.95, 0), 0.0, 0.15, 0.28, c)
			add_box(v, Vector3(0, 0.18, 0.21), Vector3(0.16, 0.34, 0.04), Color(0.35, 0.22, 0.12))
		_: # Дракон
			add_sphere(v, Vector3(0, 0.3, 0), 0.26, c)
			add_sphere(v, Vector3(0.3, 0.52, 0), 0.17, c)
			add_cyl(v, Vector3(0.48, 0.46, 0), 0.05, 0.1, 0.24, c, Vector3(0, 0, -PI / 2))
			add_box(v, Vector3(-0.1, 0.58, -0.3), Vector3(0.4, 0.04, 0.34), Color(0.95, 0.65, 0.2), false, 0.5)
			add_box(v, Vector3(-0.1, 0.58, 0.3), Vector3(0.4, 0.04, 0.34), Color(0.95, 0.65, 0.2), false, -0.5)
			add_cyl(v, Vector3(-0.4, 0.26, 0), 0.02, 0.09, 0.4, c, Vector3(0, 0, PI / 2.4))
	return v


# ---------------------------------------------------------------- играч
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
	# Ръце в първо лице
	add_box(cam, Vector3(0.52, -0.52, -0.9), Vector3(0.09, 0.09, 0.3), Color(0.2, 0.5, 0.95))
	add_sphere(cam, Vector3(0.52, -0.51, -1.08), 0.065, Color(0.95, 0.75, 0.58))


# ---------------------------------------------------------------- UI
func _lbl(parent: Node, text: String, size := 22, color := Color.WHITE) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", color)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 2)
	l.add_theme_constant_override("shadow_offset_y", 2)
	parent.add_child(l)
	return l


func _btn(parent: Node, text: String, fn: Callable, size := 24) -> Button:
	var b := Button.new()
	b.text = text
	b.add_theme_font_size_override("font_size", size)
	b.custom_minimum_size = Vector2(0, 48)
	b.pressed.connect(fn)
	parent.add_child(b)
	return b


func _panel_style() -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(0.07, 0.1, 0.18, 0.94)
	s.corner_radius_top_left = 18
	s.corner_radius_top_right = 18
	s.corner_radius_bottom_left = 18
	s.corner_radius_bottom_right = 18
	s.border_color = Color(1, 0.62, 0.15)
	s.set_border_width_all(3)
	s.set_content_margin_all(22)
	return s


func _build_ui() -> void:
	hud = CanvasLayer.new()
	add_child(hud)
	lbl_money = _lbl(hud, "", 30, Color(1, 0.92, 0.55))
	lbl_money.position = Vector2(18, 12)
	lbl_goal = _lbl(hud, "", 21, Color(0.85, 0.95, 1))
	lbl_goal.anchor_left = 1.0
	lbl_goal.anchor_right = 1.0
	lbl_goal.offset_left = -472
	lbl_goal.offset_right = -18
	lbl_goal.offset_top = 14
	lbl_goal.offset_bottom = 84
	lbl_goal.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	lbl_goal.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	lbl_cross = _lbl(hud, "•", 30)
	lbl_cross.set_anchors_preset(Control.PRESET_CENTER)
	lbl_cross.position = Vector2(-8, -22)
	lbl_msg = _lbl(hud, "", 26, Color(1, 1, 1))
	lbl_msg.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	lbl_msg.position = Vector2(-450, -128)
	lbl_msg.size = Vector2(900, 40)
	lbl_msg.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl_prompt = _lbl(hud, "", 27, Color(1, 0.85, 0.4))
	lbl_prompt.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	lbl_prompt.position = Vector2(-450, -82)
	lbl_prompt.size = Vector2(900, 40)
	lbl_prompt.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	build_bar = ProgressBar.new()
	build_bar.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	build_bar.position = Vector2(-180, -168)
	build_bar.size = Vector2(360, 26)
	build_bar.max_value = 100
	build_bar.visible = false
	hud.add_child(build_bar)
	var hint := _lbl(hud, "WASD движение · Shift спринт · E действие · Esc пауза", 17, Color(1, 1, 1, 0.75))
	hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint.position = Vector2(16, -34)

	# Главно меню
	menu_box = PanelContainer.new()
	menu_box.add_theme_stylebox_override("panel", _panel_style())
	menu_box.set_anchors_preset(Control.PRESET_CENTER)
	menu_box.position = Vector2(-280, -300)
	menu_box.size = Vector2(560, 600)
	hud.add_child(menu_box)
	var mv := VBoxContainer.new()
	mv.add_theme_constant_override("separation", 14)
	menu_box.add_child(mv)
	var title := _lbl(mv, " TOY DEALER SIM", 46, Color(1, 0.75, 0.25))
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var sub := _lbl(mv, "3D магазин за играчки с бот клиенти.\nКупувай части → сглобявай → продавай → стани TOY BOSS!", 21)
	sub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	if FileAccess.file_exists(SAVE_PATH):
		_btn(mv, "▶ Продължи играта", func() -> void: load_game(); start_play(), 30)
	_btn(mv, " Нова игра", func() -> void: new_game(); start_play(), 30)
	_btn(mv, " Как се играе", func() -> void: open_panel("help"), 26)
	_btn(mv, " Графика: висока / ниска", func() -> void: toggle_quality(), 24)
	var foot := _lbl(mv, "WASD + мишка · E за действие · Shift спринт", 18, Color(0.8, 0.85, 0.95))
	foot.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	# Универсален панел
	panel = PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _panel_style())
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.position = Vector2(-340, -320)
	panel.size = Vector2(680, 640)
	panel.visible = false
	hud.add_child(panel)
	var pv := VBoxContainer.new()
	pv.add_theme_constant_override("separation", 10)
	panel.add_child(pv)
	var head := HBoxContainer.new()
	pv.add_child(head)
	panel_title = _lbl(head, "", 34, Color(1, 0.8, 0.35))
	panel_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_btn(head, "", func() -> void: close_panel(), 28)
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pv.add_child(scroll)
	panel_body = VBoxContainer.new()
	panel_body.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	panel_body.add_theme_constant_override("separation", 9)
	scroll.add_child(panel_body)


func show_menu() -> void:
	mode = "menu"
	lbl_money.visible = false
	lbl_goal.visible = false
	lbl_cross.visible = false
	menu_box.visible = true
	panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func start_play() -> void:
	mode = "play"
	lbl_money.visible = true
	lbl_goal.visible = true
	lbl_cross.visible = true
	menu_box.visible = false
	panel.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	update_hud()
	show_msg("Добре дошъл! Купи части от доставчика и сглоби играчки ")


func toggle_quality() -> void:
	quality_high = not quality_high
	sun.shadow_enabled = quality_high
	get_viewport().msaa_3d = Viewport.MSAA_4X if quality_high else Viewport.MSAA_DISABLED
	show_msg("Графика: " + ("висока " if quality_high else "ниска (по-бърза) "))


func rank_name() -> String:
	var r: String = RANKS[0]["name"]
	for rank in RANKS:
		if int(state["xp"]) >= int(rank["xp"]):
			r = rank["name"]
	return r


func shelf_capacity() -> int:
	return 12 + int(state["upgrades"]["shelf"]) * 8


func count_in(d: Dictionary) -> int:
	var n := 0
	for k in d.keys():
		n += int(d[k])
	return n


func clock_text() -> String:
	var h := int(clock_min) / 60
	var m := int(clock_min) % 60
	return "%02d:%02d" % [h, m]


func update_hud() -> void:
	if lbl_money == null:
		return
	lbl_money.text = " %d €  Части: %d  Рафт: %d/%d  Склад: %d\n Ден %d · %s  %s (%d XP)" % [
		int(state["money"]), int(state["parts"]), count_in(state["shelf"]), shelf_capacity(),
		count_in(state["storage"]), int(state["day"]), clock_text(), rank_name(), int(state["xp"])]
	var gi := int(state["goal"])
	if gi < GOALS.size():
		var g: Dictionary = GOALS[gi]
		lbl_goal.text = " Цел: %s\n%d / %d · награда %d €" % [g["text"], int(state[g["key"]]), int(g["target"]), int(g["reward"])]
	else:
		lbl_goal.text = " Всички цели са изпълнени! Ти си TOY BOSS!"


func show_msg(text: String) -> void:
	if text == last_msg and msg_timer > 0.0:
		return
	last_msg = text
	lbl_msg.text = text
	msg_timer = 3.2


# ---------------------------------------------------------------- панели
func open_panel(id: String) -> void:
	if mode == "menu":
		panel_from_menu = true
	mode = "panel"
	panel.visible = true
	menu_box.visible = false
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	for c in panel_body.get_children():
		c.queue_free()
	match id:
		"supplier":
			panel_title.text = " Доставчик на части"
			_lbl(panel_body, "Част = %d €. Имаш %d € и %d части." % [PART_PRICE, int(state["money"]), int(state["parts"])], 23)
			for n in [10, 25, 50, 100]:
				var cost: int = n * PART_PRICE
				var b := _btn(panel_body, "Купи %d части — %d €" % [n, cost], func() -> void: buy_parts(n); open_panel("supplier"))
				b.disabled = int(state["money"]) < cost
		"bench":
			panel_title.text = " Сглобяване на играчки"
			_lbl(panel_body, "Части: %d · в опашката: %d/3. Готовите отиват в склада." % [int(state["parts"]), build_queue.size()], 22)
			for i in range(TOYS.size()):
				var t: Dictionary = TOYS[i]
				var have := int(state["storage"].get(str(i), 0)) + int(state["shelf"].get(str(i), 0))
				var b := _btn(panel_body, "%s — %d части · продава се за %d € · имаш %d" % [t["name"], int(t["parts"]), int(t["price"]), have],
					func() -> void: queue_build(i); open_panel("bench"))
				b.disabled = int(state["parts"]) < int(t["parts"]) or build_queue.size() >= 3
		"shelf":
			panel_title.text = " Рафтове за продан"
			_lbl(panel_body, "На рафта: %d/%d. Клиентите купуват само от рафта!" % [count_in(state["shelf"]), shelf_capacity()], 22)
			var all_btn := _btn(panel_body, " Сложи всичко от склада на рафта", func() -> void: move_all_to_shelf(); open_panel("shelf"))
			all_btn.disabled = count_in(state["storage"]) == 0 or count_in(state["shelf"]) >= shelf_capacity()
			for i in range(TOYS.size()):
				var t: Dictionary = TOYS[i]
				var in_storage := int(state["storage"].get(str(i), 0))
				var on_shelf := int(state["shelf"].get(str(i), 0))
				if in_storage == 0 and on_shelf == 0:
					continue
				var b := _btn(panel_body, "%s — склад %d · рафт %d · сложи 1" % [t["name"], in_storage, on_shelf],
					func() -> void: move_one_to_shelf(i); open_panel("shelf"))
				b.disabled = in_storage == 0 or count_in(state["shelf"]) >= shelf_capacity()
		"upgrades":
			panel_title.text = " Ъпгрейди"
			_lbl(panel_body, "Пари: %d €" % int(state["money"]), 23)
			var up: Dictionary = state["upgrades"]
			var defs := [
				["shelf", " По-големи рафтове (+8 място)", 150, 5],
				["speed", " По-бързо сглобяване", 200, 5],
				["ads", " Реклама (повече клиенти)", 250, 5],
				["worker", "‍ Работник (сглобява сам)", 600, 1],
			]
			for d in defs:
				var key: String = d[0]
				var lvl := int(up[key])
				var max_lvl: int = d[3]
				var cost := int(d[2]) * (lvl + 1)
				var label: String = d[1]
				if lvl >= max_lvl:
					var b := _btn(panel_body, "%s — МАКС " % label, func() -> void: pass)
					b.disabled = true
				else:
					var b2 := _btn(panel_body, "%s · ниво %d/%d — %d €" % [label, lvl, max_lvl, cost],
						func() -> void: buy_upgrade(key, cost); open_panel("upgrades"))
					b2.disabled = int(state["money"]) < cost
		"help":
			panel_title.text = " Как се играе"
			_lbl(panel_body, "1) Купи части от доставчика отвън (E).\n2) Сглоби играчки на работната маса (E).\n3) Сложи ги на рафтовете (E при рафтовете).\n4) Клиентите влизат сами и купуват — печелиш пари и XP.\n5) Купувай ъпгрейди и работник от таблото.\n6) Вечер спи в леглото за нов ден (наем 25 €).\n\nКонтроли: WASD + мишка, Shift спринт, E действие, Esc пауза/затваряне.\nИграта се запазва сама. Целта: стани TOY BOSS! ", 23)
			_btn(panel_body, "▶ Играй", func() -> void: close_panel())
		"pause":
			panel_title.text = "⏸ Пауза"
			_btn(panel_body, "▶ Продължи", func() -> void: close_panel(), 28)
			_btn(panel_body, " Как се играе", func() -> void: open_panel("help"), 24)
			_btn(panel_body, " Графика: висока / ниска", func() -> void: toggle_quality(), 24)
			_btn(panel_body, " Запази сега", func() -> void: save_game(); show_msg("Запазено "), 24)
			_btn(panel_body, " Главно меню", func() -> void: save_game(); show_menu(), 24)


func close_panel() -> void:
	panel.visible = false
	if panel_from_menu:
		panel_from_menu = false
		show_menu()
		return
	if mode == "panel" or mode == "pause":
		mode = "play"
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	update_hud()


# ---------------------------------------------------------------- икономика
func buy_parts(n: int) -> bool:
	var cost := n * PART_PRICE
	if int(state["money"]) < cost:
		show_msg("Нямаш достатъчно пари за %d части " % n)
		return false
	state["money"] = int(state["money"]) - cost
	state["parts"] = int(state["parts"]) + n
	show_msg("Купи %d части за %d € " % [n, cost])
	update_hud()
	save_game()
	return true


func build_time(toy_idx: int) -> float:
	var base: float = TOYS[toy_idx]["time"]
	return base * pow(0.82, int(state["upgrades"]["speed"]))


func queue_build(toy_idx: int) -> bool:
	var need := int(TOYS[toy_idx]["parts"])
	if build_queue.size() >= 3:
		show_msg("Опашката е пълна (3) ⏳")
		return false
	if int(state["parts"]) < need:
		show_msg("Трябват ти %d части, имаш %d " % [need, int(state["parts"])])
		return false
	state["parts"] = int(state["parts"]) - need
	build_queue.append({"toy": toy_idx, "timer": build_time(toy_idx), "total": build_time(toy_idx)})
	show_msg("Сглобяваш: %s " % TOYS[toy_idx]["name"])
	update_hud()
	return true


func finish_build(toy_idx: int) -> void:
	var k := str(toy_idx)
	state["storage"][k] = int(state["storage"].get(k, 0)) + 1
	show_msg("Готово: %s е в склада Сложи го на рафта!" % TOYS[toy_idx]["name"])
	update_hud()
	save_game()


func move_one_to_shelf(toy_idx: int) -> bool:
	var k := str(toy_idx)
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
	for i in range(TOYS.size()):
		while move_one_to_shelf(i):
			moved += 1
	if moved > 0:
		show_msg("Сложи %d играчки на рафта " % moved)
	return moved


func buy_upgrade(key: String, cost: int) -> bool:
	if int(state["money"]) < cost:
		show_msg("Нямаш %d € " % cost)
		return false
	state["money"] = int(state["money"]) - cost
	state["upgrades"][key] = int(state["upgrades"][key]) + 1
	if key == "worker":
		worker_node.visible = true
		show_msg("Работникът започна работа ‍ Сглобява сам, когато има части!")
	else:
		show_msg("Ъпгрейд купен ")
	update_hud()
	save_game()
	return true


func add_xp(n: int) -> void:
	var before := rank_name()
	state["xp"] = int(state["xp"]) + n
	if rank_name() != before:
		show_msg(" Нов ранг: %s!" % rank_name())


func check_goals() -> void:
	var gi := int(state["goal"])
	while gi < GOALS.size():
		var g: Dictionary = GOALS[gi]
		if int(state[g["key"]]) >= int(g["target"]):
			state["money"] = int(state["money"]) + int(g["reward"])
			show_msg(" Цел изпълнена: %s (+%d €)" % [g["text"], int(g["reward"])])
			gi += 1
			state["goal"] = gi
		else:
			break


func sell_toy(toy_idx: int, buyer: String) -> bool:
	var k := str(toy_idx)
	if int(state["shelf"].get(k, 0)) <= 0:
		return false
	state["shelf"][k] = int(state["shelf"][k]) - 1
	var price := int(TOYS[toy_idx]["price"])
	var tip := 0
	if rng.randf() < 0.25:
		tip = maxi(2, price / 10)
	state["money"] = int(state["money"]) + price + tip
	state["sold"] = int(state["sold"]) + 1
	state["earned"] = int(state["earned"]) + price + tip
	add_xp(int(TOYS[toy_idx]["xp"]))
	refresh_shelf_visuals()
	check_goals()
	update_hud()
	if tip > 0:
		show_msg("%s купи %s за %d € + %d € бакшиш " % [buyer, TOYS[toy_idx]["name"], price, tip])
	else:
		show_msg("%s купи %s за %d € " % [buyer, TOYS[toy_idx]["name"], price])
	save_game()
	return true


func sleep_day() -> void:
	for c in customers:
		(c["node"] as Node3D).queue_free()
	customers.clear()
	state["day"] = int(state["day"]) + 1
	var rent := 25
	var bonus := 20 + int(state["day"]) * 2
	state["money"] = int(state["money"]) - rent + bonus
	clock_min = 480.0
	spawn_timer = 5.0
	show_msg(" Ден %d! Наем -%d €, дневен бонус +%d €" % [int(state["day"]), rent, bonus])
	update_hud()
	save_game()


func refresh_shelf_visuals() -> void:
	if shelf_root == null:
		return
	for c in shelf_root.get_children():
		c.queue_free()
	var slot := 0
	for i in range(TOYS.size()):
		var n := int(state["shelf"].get(str(i), 0))
		for j in range(n):
			if slot >= 36:
				break
			var unit := slot / 12
			var within := slot % 12
			var lvl := within / 4
			var col := within % 4
			var v := make_toy_visual(i)
			v.position = Vector3(-4.6 + unit * 4.6 - 1.25 + col * 0.84, 0.32 + lvl * 0.72, -5.3)
			v.scale = Vector3.ONE * 0.82
			shelf_root.add_child(v)
			slot += 1


# ---------------------------------------------------------------- клиенти
func spawn_customer() -> void:
	var shirt: Color = CLOTHES[rng.randi() % CLOTHES.size()]
	var skin: Color = SKIN[rng.randi() % SKIN.size()]
	var cname: String = NAMES[rng.randi() % NAMES.size()]
	var node := _make_person(shirt, skin, cname)
	var from_left := rng.randf() < 0.5
	node.position = Vector3(-16.0 if from_left else 16.0, 0.05, 13.5)
	add_child(node)
	var shelf_x: float = [-4.6, 0.0, 4.6][rng.randi() % 3]
	var path: Array = [
		Vector3(0, 0.05, 11.0),
		Vector3(0, 0.05, 5.2),
		Vector3(0, 0.05, 1.5),
		Vector3(shelf_x, 0.05, -3.7),
	]
	customers.append({
		"node": node, "name": cname, "path": path, "wp": 0,
		"state": "enter", "wait": 0.0, "phase": rng.randf() * TAU,
	})


func _customer_leave(c: Dictionary) -> void:
	c["state"] = "leave"
	c["path"] = [Vector3(0, 0.05, 1.5), Vector3(0, 0.05, 5.2), Vector3(0, 0.05, 11.0),
		Vector3(-16.0 if rng.randf() < 0.5 else 16.0, 0.05, 13.5)]
	c["wp"] = 0


func _customer_buy(c: Dictionary) -> void:
	var available: Array = []
	for i in range(TOYS.size()):
		if int(state["shelf"].get(str(i), 0)) > 0:
			available.append(i)
	if available.is_empty():
		if empty_msg_cd <= 0.0:
			show_msg("%s си тръгна — рафтовете са празни Сложи играчки!" % c["name"])
			empty_msg_cd = 12.0
	else:
		# По-скъпите играчки се купуват малко по-рядко.
		var pick: int = available[rng.randi() % available.size()]
		if rng.randf() < 0.85 or available.size() == 1:
			sell_toy(pick, c["name"])
			var held := make_toy_visual(pick)
			held.position = Vector3(0.45, 0.95, 0.35)
			held.scale = Vector3.ONE * 0.8
			(c["node"] as Node3D).add_child(held)
		else:
			show_msg("%s разгледа, но не купи нищо " % c["name"])
	_customer_leave(c)


func update_customers(delta: float) -> void:
	var done: Array = []
	for c in customers:
		var node: Node3D = c["node"]
		if c["state"] == "browse":
			c["wait"] = float(c["wait"]) - delta
			node.rotation.y = PI # гледа към рафта (-Z)
			if float(c["wait"]) <= 0.0:
				_customer_buy(c)
			continue
		var path: Array = c["path"]
		if int(c["wp"]) >= path.size():
			if c["state"] == "enter":
				c["state"] = "browse"
				c["wait"] = rng.randf_range(1.6, 3.2)
			else:
				done.append(c)
			continue
		var target: Vector3 = path[int(c["wp"])]
		var to := target - node.position
		to.y = 0.0
		if to.length() < 0.25:
			c["wp"] = int(c["wp"]) + 1
			continue
		var dir := to.normalized()
		node.position += dir * 2.3 * delta
		node.rotation.y = atan2(dir.x, dir.z)
		c["phase"] = float(c["phase"]) + delta * 9.0
		var swing := sin(float(c["phase"])) * 0.55
		(node.get_meta("arm_l") as Node3D).rotation.x = swing
		(node.get_meta("arm_r") as Node3D).rotation.x = -swing
		(node.get_meta("leg_l") as Node3D).rotation.x = -swing
		(node.get_meta("leg_r") as Node3D).rotation.x = swing
		node.position.y = 0.05 + absf(sin(float(c["phase"]))) * 0.05
	for c in done:
		(c["node"] as Node3D).queue_free()
		customers.erase(c)


# ---------------------------------------------------------------- запазване
func save_game() -> void:
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))
		f.close()


func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		state = default_state()
		return
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if f == null:
		state = default_state()
		return
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if parsed is Dictionary:
		var fresh := default_state()
		for k in fresh.keys():
			if parsed.has(k):
				fresh[k] = parsed[k]
		state = fresh
	else:
		state = default_state()
	worker_node.visible = int(state["upgrades"]["worker"]) > 0
	refresh_shelf_visuals()
	update_hud()


func new_game() -> void:
	state = default_state()
	build_queue.clear()
	for c in customers:
		(c["node"] as Node3D).queue_free()
	customers.clear()
	clock_min = 480.0
	worker_node.visible = false
	player.position = Vector3(0, 0.2, 10.5)
	player.rotation.y = 0.0
	pitch = 0.0
	refresh_shelf_visuals()
	update_hud()
	save_game()


# ---------------------------------------------------------------- вход и цикъл
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and mode == "play":
		var mm := event as InputEventMouseMotion
		player.rotation.y -= mm.relative.x * 0.0026
		pitch = clampf(pitch - mm.relative.y * 0.0026, -1.35, 1.35)
		cam_pivot.rotation.x = pitch
	if event is InputEventKey:
		var k := event as InputEventKey
		if not k.pressed or k.echo:
			return
		if k.keycode == KEY_ESCAPE:
			if mode == "panel":
				close_panel()
			elif mode == "play":
				mode = "pause"
				open_panel("pause")
				mode = "pause"
		elif k.keycode == KEY_E and mode == "play" and not current_point.is_empty():
			match String(current_point["id"]):
				"bed":
					sleep_day()
				_:
					open_panel(String(current_point["id"]))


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
	var speed := 9.0 if Input.is_key_pressed(KEY_SHIFT) else 5.6
	var dir := (player.global_transform.basis * Vector3(input_dir.x, 0, input_dir.y))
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
	if player.position.y < -5.0:
		player.position = Vector3(0, 0.5, 10.5)
		player.velocity = Vector3.ZERO


func _process(delta: float) -> void:
	for cloud in clouds:
		(cloud as Node3D).position.x += delta * 0.55
		if (cloud as Node3D).position.x > 42.0:
			(cloud as Node3D).position.x = -42.0
	if msg_timer > 0.0:
		msg_timer -= delta
		if msg_timer <= 0.0:
			lbl_msg.text = ""
			last_msg = ""
	if mode != "play":
		lbl_prompt.text = ""
		return
	empty_msg_cd = maxf(0.0, empty_msg_cd - delta)

	# Време и слънце: 08:00–22:00 за около 6 минути
	clock_min += delta * (840.0 / 360.0)
	if clock_min >= 1320.0:
		clock_min = 1320.0
		show_msg(" Вечер е! Легни да спиш в леглото ")
	var day_t := clampf((clock_min - 480.0) / 840.0, 0.0, 1.0)
	sun.rotation_degrees = Vector3(lerpf(-18.0, -95.0, day_t), -35.0, 0)
	sun.light_energy = lerpf(0.55, 1.3, sin(day_t * PI))
	sun.light_color = Color(1, 0.75, 0.55).lerp(Color(1, 0.97, 0.9), sin(day_t * PI))
	update_hud()

	# Клиенти
	spawn_timer -= delta
	var max_customers := 3 + int(state["upgrades"]["ads"])
	if spawn_timer <= 0.0 and clock_min < 1260.0 and customers.size() < max_customers:
		spawn_customer()
		spawn_timer = rng.randf_range(6.0, 11.0) * pow(0.85, int(state["upgrades"]["ads"]))
	update_customers(delta)

	# Сглобяване
	if not build_queue.is_empty():
		var job: Dictionary = build_queue[0]
		job["timer"] = float(job["timer"]) - delta
		build_bar.visible = true
		build_bar.value = 100.0 * (1.0 - float(job["timer"]) / float(job["total"]))
		if float(job["timer"]) <= 0.0:
			build_queue.pop_front()
			finish_build(int(job["toy"]))
	else:
		build_bar.visible = false

	# Работник: сглобява най-добрата достъпна играчка сам
	if int(state["upgrades"]["worker"]) > 0:
		worker_timer -= delta
		var swing := sin(Time.get_ticks_msec() / 160.0) * 0.7
		(worker_node.get_meta("arm_l") as Node3D).rotation.x = -1.0 + swing
		(worker_node.get_meta("arm_r") as Node3D).rotation.x = -1.0 - swing
		if worker_timer <= 0.0:
			worker_timer = 7.0
			var best := -1
			for i in range(TOYS.size()):
				if int(state["parts"]) >= int(TOYS[i]["parts"]):
					best = i
			if best >= 0 and int(state["parts"]) > 6:
				state["parts"] = int(state["parts"]) - int(TOYS[best]["parts"])
				var k := str(best)
				state["storage"][k] = int(state["storage"].get(k, 0)) + 1
				show_msg("‍ Работникът сглоби %s" % TOYS[best]["name"])
				move_all_to_shelf()
				update_hud()

	# Най-близка точка за действие
	current_point = {}
	var best_dist := 3.0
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


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST:
		save_game()


# ---------------------------------------------------------------- автотест
func _run_autotest() -> void:
	new_game()
	start_play()
	assert(buy_parts(10), "buy_parts")
	assert(int(state["parts"]) == 22, "parts count")
	assert(queue_build(0), "queue_build")
	build_queue[0]["timer"] = 0.01
	await get_tree().create_timer(0.4).timeout
	assert(int(state["storage"].get("0", 0)) == 3, "storage after build")
	assert(move_all_to_shelf() == 3, "move to shelf")
	spawn_customer()
	spawn_customer()
	assert(customers.size() == 2, "customers spawned")
	var money_before := int(state["money"])
	Engine.time_scale = 12.0
	await get_tree().create_timer(36.0).timeout
	Engine.time_scale = 1.0
	assert(int(state["sold"]) >= 1, "customer bought by himself")
	assert(int(state["money"]) > money_before, "money grew")
	assert(buy_upgrade("shelf", 150) or int(state["money"]) < 150, "upgrade logic")
	sleep_day()
	assert(int(state["day"]) == 2, "next day")
	save_game()
	load_game()
	assert(int(state["day"]) == 2, "save/load")
	print("AUTOTEST OK money=", state["money"], " sold=", state["sold"], " day=", state["day"])
	get_tree().quit()


func _run_screenshot() -> void:
	await get_tree().create_timer(0.6).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/toy-menu.png")
	new_game()
	state["shelf"] = {"0": 4, "1": 3, "2": 2, "3": 2, "4": 1}
	state["storage"] = {}
	refresh_shelf_visuals()
	start_play()
	player.position = Vector3(0, 0.2, 13.5)
	player.rotation.y = 0.0
	spawn_customer()
	spawn_customer()
	await get_tree().create_timer(1.2).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/toy-shop.png")
	player.position = Vector3(0, 0.2, 1.0)
	await get_tree().create_timer(0.8).timeout
	get_viewport().get_texture().get_image().save_png("/tmp/toy-inside.png")
	print("SCREENSHOTS OK")
	get_tree().quit()
