extends Node3D
## PROJECT VENTURE v0.1 - playable vertical slice.
## Accra-inspired open city, third-person character, fashion showroom,
## business simulation in Ghana cedis, customers, traffic, pedestrians,
## touch + keyboard controls, local JSON save. All systems below are real
## and wired; art is procedural stylised 3D pending licensed realistic assets.

const SAVE_PATH := "user://project_venture_save.json"
const SKIN_TONES := [Color(0.35,0.20,0.12), Color(0.45,0.28,0.17), Color(0.58,0.38,0.25), Color(0.72,0.52,0.38)]
const TOPS := [
	{"name":"White Oxford Shirt","price":180,"color":Color(0.95,0.95,0.93)},
	{"name":"Kente Accent Shirt","price":320,"color":Color(0.85,0.45,0.08)},
	{"name":"Emerald Blazer","price":650,"color":Color(0.05,0.35,0.25)},
	{"name":"Black T-Shirt","price":120,"color":Color(0.08,0.08,0.09)},
	{"name":"Sky Blue Dress Shirt","price":240,"color":Color(0.35,0.60,0.85)},
	{"name":"Burgundy Jacket","price":580,"color":Color(0.42,0.08,0.14)},
]
const BOTTOMS := [
	{"name":"Navy Trousers","price":220,"color":Color(0.10,0.14,0.32)},
	{"name":"Khaki Chinos","price":190,"color":Color(0.62,0.54,0.38)},
	{"name":"Black Jeans","price":260,"color":Color(0.12,0.12,0.14)},
	{"name":"White Trousers","price":240,"color":Color(0.92,0.90,0.85)},
]
const SHOES := [
	{"name":"Brown Loafers","price":300,"color":Color(0.35,0.20,0.10)},
	{"name":"White Sneakers","price":380,"color":Color(0.95,0.95,0.95)},
	{"name":"Black Oxfords","price":450,"color":Color(0.05,0.05,0.06)},
]
const HAIRS := ["Short Crop","Fade","Twists","Bald","Long"]

var state := {}
var player: CharacterBody3D
var cam_yaw := 0.0
var cam_pitch := -0.32
var camera: Camera3D
var torso_mesh: MeshInstance3D
var leg_l: MeshInstance3D
var leg_r: MeshInstance3D
var arm_l: MeshInstance3D
var arm_r: MeshInstance3D
var head_mesh: MeshInstance3D
var hair_mesh: MeshInstance3D
var shoe_l: MeshInstance3D
var shoe_r: MeshInstance3D
var mannequin_parts := {}
var walk_phase := 0.0
var running := false
var joy_vector := Vector2.ZERO
var joy_touch_id := -1
var cam_touch_id := -1
var npcs: Array = []
var cars: Array = []
var zones: Array = []  # {pos:Vector3, radius, id, label}
var near_zone := ""
var in_showroom := false
var day_timer := 0.0
var rng := RandomNumberGenerator.new()
var sun: DirectionalLight3D

var hud_label: Label
var prompt_label: Label
var toast_label: Label
var menu_panel: PanelContainer
var fashion_panel: PanelContainer
var business_panel: PanelContainer
var settings_panel: PanelContainer
var map_panel: PanelContainer
var fashion_text: Label
var business_text: Label
var name_edit: LineEdit
var players: Dictionary = {}

func default_state(mode: String) -> Dictionary:
	var cash := 5000.0
	var biz := {"name":"", "inventory":0, "price":80.0, "unit_cost":35.0, "quality":1,
		"employees":0, "reputation":3.0, "marketing":0.0, "revenue_total":0.0,
		"expenses_total":0.0, "units_sold":0, "supplier":"Accra Wholesale"}
	if mode == "creative":
		cash = 100000.0
	elif mode == "owner":
		cash = 12000.0
		biz = {"name":"Osu Style Hub","inventory":60,"price":95.0,"unit_cost":38.0,"quality":2,
			"employees":2,"reputation":3.8,"marketing":1.0,"revenue_total":0.0,
			"expenses_total":0.0,"units_sold":0,"supplier":"Accra Wholesale"}
	return {"mode":mode, "cash":cash, "day":1, "skin":1, "hair":0,
		"top":0, "bottom":0, "shoe":0, "owned_tops":[0], "owned_bottoms":[0],
		"owned_shoes":[0], "favourites":[], "business":biz,
		"pos":[0.0,1.0,14.0], "music_vol":0.6, "sfx_vol":0.9, "shadows":true}

func _ready() -> void:
	rng.randomize()
	state = default_state("entrepreneur")
	_build_audio()
	_build_world()
	_build_player()
	_build_npcs_and_traffic()
	_build_ui()
	_apply_outfit()
	_update_hud()
	_show_menu(true)
	_play("music")
	_play("ambience")

# ---------- helpers ----------
func mat(c: Color, rough := 0.85, metallic := 0.0, emission := 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = rough
	m.metallic = metallic
	if emission > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emission
	return m

func box(parent: Node, pos: Vector3, size: Vector3, c: Color, collide := false, rough := 0.85) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = size
	mi.mesh = b
	mi.material_override = mat(c, rough)
	mi.position = pos
	parent.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var shape := BoxShape3D.new()
		shape.size = size
		cs.shape = shape
		body.add_child(cs)
		body.position = pos
		parent.add_child(body)
	return mi

func cyl(parent: Node, pos: Vector3, radius: float, height: float, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = radius
	cm.bottom_radius = radius
	cm.height = height
	mi.mesh = cm
	mi.material_override = mat(c)
	mi.position = pos
	parent.add_child(mi)
	return mi

func sphere(parent: Node, pos: Vector3, radius: float, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = radius
	sm.height = radius * 2.0
	mi.mesh = sm
	mi.material_override = mat(c)
	mi.position = pos
	parent.add_child(mi)
	return mi

func sign3d(text: String, pos: Vector3, c: Color, size := 96) -> void:
	var l := Label3D.new()
	l.text = text
	l.font_size = size
	l.modulate = c
	l.outline_size = 12
	l.outline_modulate = Color(0,0,0,0.85)
	l.position = pos
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	add_child(l)

func money(v: float) -> String:
	return "GH₵ " + ("%.0f" % v)

# ---------- audio ----------
func _build_audio() -> void:
	for n in ["cash","click","door","footstep","success","error","music","ambience"]:
		var p := AudioStreamPlayer.new()
		var path: String = "res://audio/" + n + ".wav"
		if ResourceLoader.exists(path):
			p.stream = load(path)
			if (n == "music" or n == "ambience") and p.stream is AudioStreamWAV:
				(p.stream as AudioStreamWAV).loop_mode = AudioStreamWAV.LOOP_FORWARD
				(p.stream as AudioStreamWAV).loop_end = int((p.stream as AudioStreamWAV).get_length() * 22050.0)
		add_child(p)
		players[n] = p
	if players.has("music"):
		players["music"].volume_db = -18.0
	if players.has("ambience"):
		players["ambience"].volume_db = -24.0

func _play(n: String) -> void:
	if players.has(n) and players[n].stream:
		if n == "music" or n == "ambience":
			players[n].volume_db = linear_to_db(maxf(state.get("music_vol",0.6),0.001)) - 12.0
		else:
			players[n].volume_db = linear_to_db(maxf(state.get("sfx_vol",0.9),0.001))
		players[n].play()

# ---------- world ----------
func _build_world() -> void:
	var we := WorldEnvironment.new()
	var env := Environment.new()
	env.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var psm := ProceduralSkyMaterial.new()
	psm.sky_top_color = Color(0.10,0.35,0.75)
	psm.sky_horizon_color = Color(0.55,0.70,0.85)
	psm.ground_bottom_color = Color(0.35,0.30,0.25)
	sky.sky_material = psm
	env.sky = sky
	env.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	env.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	env.fog_enabled = true
	env.fog_light_color = Color(0.80,0.85,0.90)
	env.fog_density = 0.0015
	env.ambient_light_energy = 0.55
	env.tonemap_exposure = 0.82
	env.adjustment_enabled = true
	env.adjustment_saturation = 1.25
	env.adjustment_contrast = 1.08
	we.environment = env
	add_child(we)

	sun = DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-52, -35, 0)
	sun.light_energy = 1.0
	sun.shadow_enabled = true
	sun.directional_shadow_max_distance = 120.0
	add_child(sun)

	# Ground + pavements + roads (city block grid, Accra-inspired)
	box(self, Vector3(0,-0.55,0), Vector3(240,1,240), Color(0.28,0.42,0.24), true)
	for i in range(-2,3):
		box(self, Vector3(i*36,-0.02,0), Vector3(10,0.08,220), Color(0.16,0.16,0.18))   # N-S roads
		box(self, Vector3(0,-0.01,i*36), Vector3(220,0.08,10), Color(0.16,0.16,0.18))   # E-W roads
		for j in range(-10,11):
			box(self, Vector3(i*36,0.03,j*10), Vector3(0.35,0.02,4), Color(0.95,0.85,0.30))
			box(self, Vector3(j*10,0.04,i*36), Vector3(4,0.02,0.35), Color(0.95,0.85,0.30))
	for i in range(-2,3):
		for j in range(-2,3):
			box(self, Vector3(i*36+9,0.02,j*36+9), Vector3(8,0.10,8), Color(0.72,0.70,0.66))

	# Buildings with lit windows
	var palette := [Color(0.92,0.88,0.80), Color(0.85,0.62,0.45), Color(0.65,0.75,0.82),
		Color(0.88,0.78,0.60), Color(0.70,0.55,0.48), Color(0.95,0.93,0.90)]
	var spots := []
	for gx in range(-2,3):
		for gz in range(-2,3):
			if gx == 0 and gz == 0:
				continue
			spots.append(Vector2(gx*36+18, gz*36+18))
			spots.append(Vector2(gx*36-18, gz*36+18))
	var idx := 0
	for s in spots:
		var h: float = rng.randf_range(9.0, 30.0)
		var w: float = rng.randf_range(11.0, 16.0)
		var c: Color = palette[idx % palette.size()]
		box(self, Vector3(s.x,h/2.0,s.y), Vector3(w,h,w), c, true, 0.7)
		box(self, Vector3(s.x,h+0.3,s.y), Vector3(w+0.6,0.6,w+0.6), Color(0.35,0.22,0.16))
		var floors := int(h / 3.0)
		for f in range(floors):
			for k in range(-2,3):
				var lit := rng.randf() > 0.45
				var wc := Color(1.0,0.85,0.45) if lit else Color(0.20,0.30,0.42)
				var win := box(self, Vector3(s.x + k*(w/5.5), 2.2+f*3.0, s.y - w/2.0 - 0.06),
					Vector3(1.4,1.8,0.1), wc, false, 0.25)
				if lit:
					win.material_override = mat(wc, 0.3, 0.0, 0.7)
		idx += 1

	# Hero locations around the central plaza
	_hero_building(Vector3(-18,0,-14), "VENTURE FASHION", Color(0.05,0.35,0.25), "showroom")
	_hero_building(Vector3(18,0,-14), "OSU MARKET", Color(0.85,0.45,0.08), "market")
	_hero_building(Vector3(-18,0,16), "ACCRA BANK", Color(0.10,0.20,0.45), "bank")
	_hero_building(Vector3(18,0,16), "YOUR BUSINESS HQ", Color(0.42,0.08,0.14), "business")
	_hero_building(Vector3(0,0,-34), "CAFÉ AROMA", Color(0.40,0.25,0.15), "cafe")
	_hero_building(Vector3(0,0,38), "SUPERMARKET", Color(0.15,0.45,0.60), "supermarket")

	# Plaza, trees, lamps, vendor stalls
	cyl(self, Vector3(0,0.15,0), 7.0, 0.3, Color(0.80,0.76,0.68))
	cyl(self, Vector3(0,1.0,0), 1.6, 1.6, Color(0.55,0.65,0.75))
	sphere(self, Vector3(0,2.6,0), 0.9, Color(0.45,0.70,0.90))
	sign3d("OXFORD STREET • OSU", Vector3(0,6.5,0), Color(1,0.85,0.3), 72)
	for i in range(28):
		var a := rng.randf() * TAU
		var r := rng.randf_range(14.0, 95.0)
		var p := Vector3(cos(a)*r, 0, sin(a)*r)
		cyl(self, p + Vector3(0,1.4,0), 0.18, 2.8, Color(0.35,0.22,0.12))
		sphere(self, p + Vector3(0,3.6,0), rng.randf_range(1.4,2.1), Color(0.18,0.45,0.20))
	for i in range(16):
		var p := Vector3(-90 + i*12, 0, 6.2)
		cyl(self, p + Vector3(0,2.2,0), 0.09, 4.4, Color(0.25,0.25,0.28))
		sphere(self, p + Vector3(0,4.5,0), 0.28, Color(1.0,0.9,0.6))
	for i in range(6):
		var p := Vector3(-24 + i*9, 0, 27)
		box(self, p + Vector3(0,0.8,0), Vector3(3.2,1.6,2.0), Color(0.70,0.50,0.30), true)
		box(self, p + Vector3(0,2.3,0), Vector3(3.8,0.18,2.8),
			[Color(0.85,0.20,0.15),Color(0.95,0.75,0.10),Color(0.10,0.55,0.35)][i % 3])
		for k in range(5):
			sphere(self, p + Vector3(-1.2+k*0.6, 1.75, 0.5), 0.22,
				[Color(0.95,0.55,0.10),Color(0.85,0.15,0.15),Color(0.55,0.80,0.25)][k % 3])
	sign3d("STREET VENDORS", Vector3(0,4.2,27), Color(1,1,1), 64)
	_build_showroom_interior()

func _hero_building(pos: Vector3, label: String, accent: Color, zone_id: String) -> void:
	box(self, pos + Vector3(0,5,0), Vector3(16,10,12), Color(0.94,0.91,0.85), true, 0.6)
	box(self, pos + Vector3(0,10.4,0), Vector3(17,0.8,13), accent)
	box(self, pos + Vector3(0,2.2,6.1), Vector3(10,4.4,0.25), Color(0.35,0.60,0.80), false, 0.15)
	box(self, pos + Vector3(0,1.8,6.25), Vector3(2.6,3.6,0.2), Color(0.15,0.15,0.18))
	box(self, pos + Vector3(0,4.9,6.3), Vector3(12,1.3,0.3), accent)
	sign3d(label, pos + Vector3(0,7.6,6.6), Color(1,1,1), 88)
	for k in range(-3,4):
		if k == 0:
			continue
		box(self, pos + Vector3(k*2.1,7.4,6.05), Vector3(1.5,1.9,0.12), Color(0.25,0.40,0.55), false, 0.2)
	zones.append({"pos":pos + Vector3(0,0,9.5), "radius":5.0, "id":zone_id, "label":label})

func _build_showroom_interior() -> void:
	# Interior placed far from city; entering teleports here (real room, racks, mirror).
	var o := Vector3(300, 0, 300)
	box(self, o + Vector3(0,-0.25,0), Vector3(26,0.5,20), Color(0.88,0.84,0.78), true, 0.35)
	box(self, o + Vector3(0,4,-10), Vector3(26,8,0.5), Color(0.96,0.94,0.90), true)
	box(self, o + Vector3(-13,4,0), Vector3(0.5,8,20), Color(0.92,0.90,0.86), true)
	box(self, o + Vector3(13,4,0), Vector3(0.5,8,20), Color(0.92,0.90,0.86), true)
	box(self, o + Vector3(0,4,10), Vector3(26,8,0.5), Color(0.92,0.90,0.86), true)
	sign3d("VENTURE FASHION SHOWROOM", o + Vector3(0,6.8,-9.4), Color(0.05,0.35,0.25), 80)
	# Clothing racks with coloured garments
	for r in range(4):
		var rp := o + Vector3(-9 + r*6, 0, -6)
		cyl(self, rp + Vector3(-1.8,1.1,0), 0.06, 2.2, Color(0.6,0.6,0.65))
		cyl(self, rp + Vector3(1.8,1.1,0), 0.06, 2.2, Color(0.6,0.6,0.65))
		var rail := cyl(self, rp + Vector3(0,2.2,0), 0.05, 3.7, Color(0.6,0.6,0.65))
		rail.rotation_degrees = Vector3(0,0,90)
		for k in range(6):
			var col: Color = TOPS[(r+k) % TOPS.size()]["color"]
			box(self, rp + Vector3(-1.5+k*0.6,1.45,0), Vector3(0.5,1.4,0.12), col)
	# Full-length mirror + mannequin wearing current outfit (try-on preview)
	var mirror := box(self, o + Vector3(9.5,2.2,-9.6), Vector3(3.2,4.4,0.15), Color(0.75,0.88,0.95), false, 0.05)
	mirror.material_override = mat(Color(0.75,0.88,0.95), 0.05, 0.9)
	sign3d("MIRROR", o + Vector3(9.5,4.9,-9.3), Color(0.2,0.3,0.4), 56)
	mannequin_parts = _make_human(o + Vector3(9.5,0,-7.6), 1.0)
	zones.append({"pos":o + Vector3(0,0,8), "radius":4.0, "id":"exit_showroom", "label":"EXIT SHOWROOM"})
	zones.append({"pos":o + Vector3(0,0,-4), "radius":7.0, "id":"fashion", "label":"BROWSE & TRY ON"})
	var lamp := OmniLight3D.new()
	lamp.position = o + Vector3(0,6,0)
	lamp.light_energy = 1.4
	lamp.omni_range = 24.0
	add_child(lamp)

# ---------- characters ----------
func _make_human(pos: Vector3, scale_f := 1.0) -> Dictionary:
	var root := Node3D.new()
	root.position = pos
	root.scale = Vector3.ONE * scale_f
	add_child(root)
	var parts := {}
	parts["torso"] = box(root, Vector3(0,1.15,0), Vector3(0.62,0.78,0.34), Color.WHITE)
	parts["head"] = sphere(root, Vector3(0,1.82,0), 0.24, SKIN_TONES[1])
	parts["hair"] = sphere(root, Vector3(0,1.94,-0.03), 0.25, Color(0.05,0.04,0.04))
	parts["hair"].scale = Vector3(1,0.72,1)
	parts["arm_l"] = box(root, Vector3(-0.42,1.12,0), Vector3(0.17,0.72,0.19), SKIN_TONES[1])
	parts["arm_r"] = box(root, Vector3(0.42,1.12,0), Vector3(0.17,0.72,0.19), SKIN_TONES[1])
	parts["leg_l"] = box(root, Vector3(-0.17,0.42,0), Vector3(0.22,0.84,0.24), Color(0.1,0.14,0.32))
	parts["leg_r"] = box(root, Vector3(0.17,0.42,0), Vector3(0.22,0.84,0.24), Color(0.1,0.14,0.32))
	parts["shoe_l"] = box(root, Vector3(-0.17,0.06,0.07), Vector3(0.24,0.12,0.42), Color(0.35,0.2,0.1))
	parts["shoe_r"] = box(root, Vector3(0.17,0.06,0.07), Vector3(0.24,0.12,0.42), Color(0.35,0.2,0.1))
	# simple face: eyes
	sphere(root, Vector3(-0.09,1.86,0.21), 0.032, Color(0.03,0.03,0.03))
	sphere(root, Vector3(0.09,1.86,0.21), 0.032, Color(0.03,0.03,0.03))
	parts["root"] = root
	return parts

func _build_player() -> void:
	player = CharacterBody3D.new()
	player.position = Vector3(0,1,14)
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.38
	cap.height = 1.8
	cs.shape = cap
	cs.position = Vector3(0,0.95,0)
	player.add_child(cs)
	add_child(player)
	var parts := _make_human(Vector3.ZERO)
	# Reparent visual under player
	var root: Node3D = parts["root"]
	remove_child(root)
	player.add_child(root)
	root.position = Vector3.ZERO
	torso_mesh = parts["torso"]; head_mesh = parts["head"]; hair_mesh = parts["hair"]
	arm_l = parts["arm_l"]; arm_r = parts["arm_r"]
	leg_l = parts["leg_l"]; leg_r = parts["leg_r"]
	shoe_l = parts["shoe_l"]; shoe_r = parts["shoe_r"]
	camera = Camera3D.new()
	camera.fov = 62.0
	add_child(camera)

func _apply_outfit() -> void:
	var skin: Color = SKIN_TONES[int(state["skin"])]
	var top_c: Color = TOPS[int(state["top"])]["color"]
	var bot_c: Color = BOTTOMS[int(state["bottom"])]["color"]
	var shoe_c: Color = SHOES[int(state["shoe"])]["color"]
	for target in [{"torso":torso_mesh,"head":head_mesh,"hair":hair_mesh,"arm_l":arm_l,"arm_r":arm_r,
			"leg_l":leg_l,"leg_r":leg_r,"shoe_l":shoe_l,"shoe_r":shoe_r}, mannequin_parts]:
		if target.is_empty():
			continue
		target["torso"].material_override = mat(top_c, 0.75)
		target["head"].material_override = mat(skin, 0.55)
		target["arm_l"].material_override = mat(skin, 0.55)
		target["arm_r"].material_override = mat(skin, 0.55)
		target["leg_l"].material_override = mat(bot_c, 0.8)
		target["leg_r"].material_override = mat(bot_c, 0.8)
		target["shoe_l"].material_override = mat(shoe_c, 0.4)
		target["shoe_r"].material_override = mat(shoe_c, 0.4)
		var hair_i := int(state["hair"])
		target["hair"].visible = hair_i != 3
		target["hair"].scale = Vector3(1, 1.25, 1) if hair_i == 4 else Vector3(1, 0.72, 1)
		target["hair"].position.y = 1.86 if hair_i == 4 else 1.94

func _build_npcs_and_traffic() -> void:
	var npc_cols := [Color(0.85,0.25,0.2),Color(0.2,0.5,0.85),Color(0.95,0.75,0.15),
		Color(0.15,0.6,0.35),Color(0.6,0.3,0.75),Color(0.95,0.5,0.15)]
	for i in range(18):
		var p := Vector3(rng.randf_range(-70,70), 0, rng.randf_range(-70,70))
		var parts := _make_human(p, rng.randf_range(0.92,1.02))
		parts["torso"].material_override = mat(npc_cols[i % npc_cols.size()], 0.8)
		parts["head"].material_override = mat(SKIN_TONES[i % SKIN_TONES.size()], 0.55)
		npcs.append({"root":parts["root"], "target":p, "speed":rng.randf_range(1.2,2.2),
			"phase":rng.randf()*TAU, "leg_l":parts["leg_l"], "leg_r":parts["leg_r"],
			"arm_l":parts["arm_l"], "arm_r":parts["arm_r"], "customer": i < 6})
	for i in range(8):
		var car := Node3D.new()
		var col: Color = npc_cols[i % npc_cols.size()]
		box(car, Vector3(0,0.55,0), Vector3(1.9,0.65,4.2), col, false, 0.3)
		box(car, Vector3(0,1.15,-0.2), Vector3(1.7,0.6,2.2), Color(0.15,0.22,0.32), false, 0.15)
		for wx in [-0.85,0.85]:
			for wz in [-1.4,1.4]:
				var wheel := cyl(car, Vector3(wx,0.35,wz), 0.35, 0.25, Color(0.05,0.05,0.06))
				wheel.rotation_degrees = Vector3(0,0,90)
		var lane := (i % 4 - 1.5) * 36.0
		var vertical := i % 2 == 0
		car.position = Vector3(lane + 2.4, 0, rng.randf_range(-90,90)) if vertical \
			else Vector3(rng.randf_range(-90,90), 0, lane - 2.4)
		if not vertical:
			car.rotation_degrees.y = 90
		add_child(car)
		cars.append({"root":car, "vertical":vertical, "speed":rng.randf_range(7.0,12.0) * (1 if i % 3 else -1)})

# ---------- UI ----------
func _style(c: Color) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = c
	s.corner_radius_top_left = 16; s.corner_radius_top_right = 16
	s.corner_radius_bottom_left = 16; s.corner_radius_bottom_right = 16
	s.content_margin_left = 22; s.content_margin_right = 22
	s.content_margin_top = 18; s.content_margin_bottom = 18
	return s

func _btn(parent: Node, text: String, fn: Callable, big := false) -> Button:
	var b := Button.new()
	b.text = text
	b.custom_minimum_size = Vector2(300 if big else 210, 58 if big else 48)
	b.add_theme_font_size_override("font_size", 24 if big else 19)
	b.add_theme_stylebox_override("normal", _style(Color(0.05,0.35,0.25,0.96)))
	b.add_theme_stylebox_override("hover", _style(Color(0.08,0.48,0.34,0.98)))
	b.add_theme_stylebox_override("pressed", _style(Color(0.85,0.55,0.08,0.98)))
	b.pressed.connect(func() -> void: _play("click"); fn.call())
	parent.add_child(b)
	return b

func _panel(title: String) -> Array:
	var layer := get_node("UI") as CanvasLayer
	var p := PanelContainer.new()
	p.set_anchors_preset(Control.PRESET_CENTER)
	p.add_theme_stylebox_override("panel", _style(Color(0.06,0.09,0.10,0.94)))
	p.visible = false
	layer.add_child(p)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 10)
	p.add_child(v)
	var t := Label.new()
	t.text = title
	t.add_theme_font_size_override("font_size", 32)
	t.add_theme_color_override("font_color", Color(1,0.85,0.3))
	v.add_child(t)
	return [p, v]

func _label(parent: Node, text: String, size := 20) -> Label:
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", size)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size = Vector2(560, 0)
	parent.add_child(l)
	return l

func _build_ui() -> void:
	var layer := CanvasLayer.new()
	layer.name = "UI"
	add_child(layer)
	hud_label = Label.new()
	hud_label.position = Vector2(18,14)
	hud_label.add_theme_font_size_override("font_size", 26)
	hud_label.add_theme_color_override("font_shadow_color", Color.BLACK)
	hud_label.add_theme_constant_override("shadow_offset_x", 2)
	hud_label.add_theme_constant_override("shadow_offset_y", 2)
	layer.add_child(hud_label)
	prompt_label = Label.new()
	prompt_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	prompt_label.position = Vector2(-260,-120)
	prompt_label.size = Vector2(520,50)
	prompt_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	prompt_label.add_theme_font_size_override("font_size", 26)
	layer.add_child(prompt_label)
	toast_label = Label.new()
	toast_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	toast_label.position = Vector2(-400,64)
	toast_label.size = Vector2(800,60)
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 25)
	toast_label.add_theme_color_override("font_color", Color(1,0.9,0.4))
	layer.add_child(toast_label)

	# Touch controls: joystick zone (left), buttons (right). Drag right side = camera.
	var joy := Label.new()
	joy.text = "◯\nMOVE"
	joy.position = Vector2(36,520)
	joy.add_theme_font_size_override("font_size", 30)
	joy.modulate = Color(1,1,1,0.55)
	layer.add_child(joy)
	var interact := _btn(layer, "INTERACT", func() -> void: _interact())
	interact.position = Vector2(1020,540)
	var run_b := _btn(layer, "RUN", func() -> void: running = not running; _toast("Running " + ("ON" if running else "OFF")))
	run_b.position = Vector2(1020,470)
	var biz_b := _btn(layer, "BUSINESS", func() -> void: _open_business())
	biz_b.position = Vector2(1020,90)
	var map_b := _btn(layer, "MAP", func() -> void: _toggle(map_panel))
	map_b.position = Vector2(1020,150)
	var save_b := _btn(layer, "SAVE", func() -> void: save_game(); _toast("Game saved ✓"))
	save_b.position = Vector2(1020,210)

	# Main menu
	var mp := _panel("PROJECT VENTURE")
	menu_panel = mp[0]
	_label(mp[1], "Build your life and your business in Accra.\nChoose a mode to start:", 22)
	_btn(mp[1], "▶  ENTREPRENEUR  (start GH₵ 5,000)", func() -> void: _start_mode("entrepreneur"), true)
	_btn(mp[1], "▶  BUSINESS OWNER  (inherit Osu Style Hub)", func() -> void: _start_mode("owner"), true)
	_btn(mp[1], "▶  CREATIVE  (GH₵ 100,000, no pressure)", func() -> void: _start_mode("creative"), true)
	_btn(mp[1], "↻  CONTINUE SAVED GAME", func() -> void:
		if load_game(): _show_menu(false); _toast("Welcome back to Accra!")
		else: _toast("No saved game yet — start a mode first."), true)
	_btn(mp[1], "⚙  SETTINGS", func() -> void: _toggle(settings_panel), true)
	_label(mp[1], "Move: left thumb / WASD • Camera: drag right side / mouse • Interact: button / E • Run: SHIFT", 16)

	# Fashion / character panel
	var fp := _panel("VENTURE FASHION — TRY ON & BUY")
	fashion_panel = fp[0]
	fashion_text = _label(fp[1], "", 20)
	_btn(fp[1], "Next Top  →", func() -> void: _cycle("top", TOPS))
	_btn(fp[1], "Next Trousers  →", func() -> void: _cycle("bottom", BOTTOMS))
	_btn(fp[1], "Next Shoes  →", func() -> void: _cycle("shoe", SHOES))
	_btn(fp[1], "Skin Tone  →", func() -> void:
		state["skin"] = (int(state["skin"]) + 1) % SKIN_TONES.size(); _apply_outfit(); _refresh_fashion())
	_btn(fp[1], "Hairstyle  →", func() -> void:
		state["hair"] = (int(state["hair"]) + 1) % HAIRS.size(); _apply_outfit(); _refresh_fashion())
	_btn(fp[1], "♥ Save as Favourite", func() -> void:
		state["favourites"].append([state["top"],state["bottom"],state["shoe"]])
		_play("success"); _toast("Favourite outfit saved ♥"))
	_btn(fp[1], "Close", func() -> void: fashion_panel.visible = false)

	# Business panel
	var bp := _panel("BUSINESS DASHBOARD")
	business_panel = bp[0]
	business_text = _label(bp[1], "", 20)
	name_edit = LineEdit.new()
	name_edit.placeholder_text = "Type your business name here…"
	name_edit.custom_minimum_size = Vector2(560,50)
	name_edit.add_theme_font_size_override("font_size", 20)
	bp[1].add_child(name_edit)
	_btn(bp[1], "🏢 Start / Rename Business (GH₵ 1,500 setup)", func() -> void: _start_business())
	_btn(bp[1], "📦 Buy 20 Stock (supplier)", func() -> void: _buy_stock(20))
	_btn(bp[1], "🔁 Switch Supplier", func() -> void: _switch_supplier())
	_btn(bp[1], "Price + GH₵ 5", func() -> void: _change_price(5))
	_btn(bp[1], "Price − GH₵ 5", func() -> void: _change_price(-5))
	_btn(bp[1], "📣 Advertise (GH₵ 300)", func() -> void: _advertise())
	_btn(bp[1], "👥 Hire Employee (GH₵ 150/day)", func() -> void: _hire())
	_btn(bp[1], "⭐ Upgrade Product Quality (GH₵ 800)", func() -> void: _upgrade_quality())
	_btn(bp[1], "🌙 End Day — Serve Customers & Accounts", func() -> void: end_day())
	_btn(bp[1], "Close", func() -> void: business_panel.visible = false)

	# Settings
	var sp := _panel("SETTINGS")
	settings_panel = sp[0]
	_label(sp[1], "Music and sound, graphics quality and shadows.", 20)
	_btn(sp[1], "Music Volume +", func() -> void:
		state["music_vol"] = clampf(float(state["music_vol"]) + 0.2, 0.0, 1.0); _play("music"))
	_btn(sp[1], "Music Volume −", func() -> void:
		state["music_vol"] = clampf(float(state["music_vol"]) - 0.2, 0.0, 1.0); _play("music"))
	_btn(sp[1], "Sound Effects +", func() -> void:
		state["sfx_vol"] = clampf(float(state["sfx_vol"]) + 0.2, 0.0, 1.0); _play("cash"))
	_btn(sp[1], "Shadows On / Off (performance)", func() -> void:
		state["shadows"] = not bool(state["shadows"]); sun.shadow_enabled = bool(state["shadows"]))
	_btn(sp[1], "Graphics: High / Balanced", func() -> void:
		var vp := get_viewport()
		vp.scaling_3d_scale = 0.7 if vp.scaling_3d_scale > 0.8 else 1.0
		_toast("Render scale: " + str(vp.scaling_3d_scale)))
	_btn(sp[1], "Close", func() -> void: settings_panel.visible = false)

	# Map
	var map_p := _panel("MAP — OSU, ACCRA")
	map_panel = map_p[0]
	_label(map_p[1], "• VENTURE FASHION — west of plaza: try on & buy outfits\n• OSU MARKET — east: discover product ideas\n• ACCRA BANK — south-west: check your money\n• YOUR BUSINESS HQ — south-east: run your company\n• CAFÉ AROMA — north • SUPERMARKET — south\n• Street vendors along the south road", 20)
	_btn(map_p[1], "Close", func() -> void: map_panel.visible = false)

func _toggle(p: PanelContainer) -> void:
	p.visible = not p.visible

func _show_menu(show: bool) -> void:
	menu_panel.visible = show
	if show:
		fashion_panel.visible = false
		business_panel.visible = false

func _start_mode(mode: String) -> void:
	state = default_state(mode)
	in_showroom = false
	player.position = Vector3(0,1,14)
	_apply_outfit()
	_update_hud()
	_show_menu(false)
	_play("success")
	_toast("Day 1 in Accra. Visit VENTURE FASHION or YOUR BUSINESS HQ!")
	save_game()

func _toast(msg: String) -> void:
	toast_label.text = msg
	var tw := create_tween()
	toast_label.modulate = Color(1,1,1,1)
	tw.tween_interval(3.2)
	tw.tween_property(toast_label, "modulate:a", 0.0, 0.8)

func _update_hud() -> void:
	var biz: Dictionary = state["business"]
	var biz_name: String = biz["name"] if String(biz["name"]) != "" else "No business yet"
	hud_label.text = "%s   •   Day %d   •   %s" % [money(float(state["cash"])), int(state["day"]), biz_name]

# ---------- fashion ----------
func _cycle(key: String, items: Array) -> void:
	var next_i := (int(state[key]) + 1) % items.size()
	var owned_key := "owned_" + key + "s"
	var owned: Array = state[owned_key]
	if not owned.has(next_i):
		var price := float(items[next_i]["price"])
		if float(state["cash"]) < price:
			_play("error")
			_toast("Not enough money for " + String(items[next_i]["name"]) + " (" + money(price) + ")")
			_refresh_fashion()
			return
		state["cash"] = float(state["cash"]) - price
		owned.append(next_i)
		state[owned_key] = owned
		_play("cash")
		_toast("Purchased " + String(items[next_i]["name"]) + " for " + money(price))
	else:
		_play("door")
	state[key] = next_i
	_apply_outfit()
	_update_hud()
	_refresh_fashion()
	save_game()

func _refresh_fashion() -> void:
	fashion_text.text = "Cash: %s\nTop: %s (%s)\nTrousers: %s (%s)\nShoes: %s (%s)\nSkin tone %d • Hair: %s • Favourites saved: %d\nTap Next to try on. Unowned items are bought at the listed price and worn immediately — check the mirror mannequin." % [
		money(float(state["cash"])),
		TOPS[int(state["top"])]["name"], money(float(TOPS[int(state["top"])]["price"])),
		BOTTOMS[int(state["bottom"])]["name"], money(float(BOTTOMS[int(state["bottom"])]["price"])),
		SHOES[int(state["shoe"])]["name"], money(float(SHOES[int(state["shoe"])]["price"])),
		int(state["skin"]) + 1, HAIRS[int(state["hair"])], (state["favourites"] as Array).size()]

# ---------- business simulation ----------
func _open_business() -> void:
	_refresh_business()
	business_panel.visible = true

func _refresh_business() -> void:
	var b: Dictionary = state["business"]
	if String(b["name"]) == "":
		business_text.text = "You have no business yet.\nSpot a problem in Accra, name your company below, and pay the GH₵ 1,500 setup (registration, stall/shop deposit, signage).\nThen buy stock, set your price, advertise, and end the day to serve customers."
	else:
		var margin := float(b["price"]) - float(b["unit_cost"])
		business_text.text = "%s — Day %d\nCash: %s • Stock: %d units • Price: %s • Cost/unit: %s • Margin/unit: %s\nSupplier: %s • Quality level: %d • Employees: %d\nReputation: %.1f / 5 • Marketing boost: %.1f\nLifetime revenue: %s • Lifetime expenses: %s • Units sold: %d\nDaily fixed costs: rent GH₵ 200 + electricity GH₵ 60 + salaries GH₵ %d" % [
			b["name"], int(state["day"]), money(float(state["cash"])), int(b["inventory"]),
			money(float(b["price"])), money(float(b["unit_cost"])), money(margin),
			b["supplier"], int(b["quality"]), int(b["employees"]),
			float(b["reputation"]), float(b["marketing"]),
			money(float(b["revenue_total"])), money(float(b["expenses_total"])),
			int(b["units_sold"]), int(b["employees"]) * 150]
		name_edit.text = String(b["name"])

func _spend(amount: float, what: String) -> bool:
	if state["mode"] != "creative" and float(state["cash"]) < amount:
		_play("error")
		_toast("Not enough cash for " + what + " (" + money(amount) + ")")
		return false
	state["cash"] = float(state["cash"]) - amount
	var b: Dictionary = state["business"]
	b["expenses_total"] = float(b["expenses_total"]) + amount
	state["business"] = b
	return true

func _start_business() -> void:
	var b: Dictionary = state["business"]
	var nm := name_edit.text.strip_edges()
	if nm == "":
		nm = "Venture Trading Co."
	if String(b["name"]) == "":
		if not _spend(1500.0, "business setup"):
			return
		b["inventory"] = int(b["inventory"]) + 20
		_toast("🎉 " + nm + " is open! 20 starter units in stock.")
	else:
		_toast("Business renamed to " + nm)
	b["name"] = nm
	state["business"] = b
	_play("success")
	_update_hud(); _refresh_business(); save_game()

func _buy_stock(n: int) -> void:
	var b: Dictionary = state["business"]
	if String(b["name"]) == "":
		_toast("Start your business first.")
		return
	var cost := float(b["unit_cost"]) * n
	if not _spend(cost, "stock"):
		return
	b["inventory"] = int(b["inventory"]) + n
	state["business"] = b
	_play("cash")
	_toast("Bought %d units for %s from %s" % [n, money(cost), b["supplier"]])
	_update_hud(); _refresh_business(); save_game()

func _switch_supplier() -> void:
	var b: Dictionary = state["business"]
	var suppliers := [
		{"name":"Accra Wholesale","cost":35.0,"quality":1},
		{"name":"Tema Importers (cheap, lower quality)","cost":26.0,"quality":0},
		{"name":"Premium Ghana Makers (costly, high quality)","cost":48.0,"quality":2},
	]
	var cur := 0
	for i in range(suppliers.size()):
		if String(suppliers[i]["name"]) == String(b["supplier"]):
			cur = i
	var nxt: Dictionary = suppliers[(cur + 1) % suppliers.size()]
	b["supplier"] = nxt["name"]
	b["unit_cost"] = nxt["cost"]
	b["quality"] = maxi(1, int(nxt["quality"]))
	state["business"] = b
	_toast("Supplier: " + String(nxt["name"]) + " — " + money(float(nxt["cost"])) + "/unit")
	_refresh_business(); save_game()

func _change_price(delta: float) -> void:
	var b: Dictionary = state["business"]
	b["price"] = clampf(float(b["price"]) + delta, 10.0, 500.0)
	state["business"] = b
	_refresh_business(); save_game()

func _advertise() -> void:
	var b: Dictionary = state["business"]
	if String(b["name"]) == "":
		_toast("Start your business first.")
		return
	if not _spend(300.0, "advertising"):
		return
	b["marketing"] = float(b["marketing"]) + 1.0
	state["business"] = b
	_play("success")
	_toast("📣 Radio + social ads running. More customers tomorrow.")
	_update_hud(); _refresh_business(); save_game()

func _hire() -> void:
	var b: Dictionary = state["business"]
	if String(b["name"]) == "":
		_toast("Start your business first.")
		return
	b["employees"] = int(b["employees"]) + 1
	state["business"] = b
	_toast("Hired! Staff now %d — better service, GH₵ 150/day each." % int(b["employees"]))
	_refresh_business(); save_game()

func _upgrade_quality() -> void:
	var b: Dictionary = state["business"]
	if String(b["name"]) == "":
		_toast("Start your business first.")
		return
	if not _spend(800.0, "quality upgrade"):
		return
	b["quality"] = int(b["quality"]) + 1
	b["reputation"] = clampf(float(b["reputation"]) + 0.3, 1.0, 5.0)
	state["business"] = b
	_play("success")
	_toast("⭐ Quality upgraded to level %d. Customers notice." % int(b["quality"]))
	_update_hud(); _refresh_business(); save_game()

func end_day() -> void:
	var b: Dictionary = state["business"]
	if String(b["name"]) == "":
		_toast("Start a business before ending the day.")
		return
	# Customer simulation: demand from reputation, quality, marketing,
	# staff service capacity, and price elasticity around a GH₵ 80 reference.
	var price_factor := clampf(80.0 / maxf(float(b["price"]), 1.0), 0.25, 2.2)
	var demand := 14.0 * (0.55 + float(b["reputation"]) * 0.22) \
		* (0.8 + float(b["quality"]) * 0.18) \
		* (1.0 + float(b["marketing"]) * 0.35) \
		* price_factor \
		* rng.randf_range(0.75, 1.3)
	var capacity := 18 + int(b["employees"]) * 16
	var wanted := int(minf(demand, float(capacity)))
	var sold := mini(wanted, int(b["inventory"]))
	var lost := wanted - sold
	var revenue := sold * float(b["price"])
	var fixed := 200.0 + 60.0 + int(b["employees"]) * 150.0
	if state["mode"] == "creative":
		fixed = 0.0
	b["inventory"] = int(b["inventory"]) - sold
	b["units_sold"] = int(b["units_sold"]) + sold
	b["revenue_total"] = float(b["revenue_total"]) + revenue
	b["expenses_total"] = float(b["expenses_total"]) + fixed
	b["marketing"] = maxf(0.0, float(b["marketing"]) - 0.5)
	# Reputation responds to stock-outs, price fairness and quality.
	if lost > 4:
		b["reputation"] = clampf(float(b["reputation"]) - 0.25, 1.0, 5.0)
	elif sold > 0 and float(b["price"]) <= 95.0:
		b["reputation"] = clampf(float(b["reputation"]) + 0.12, 1.0, 5.0)
	if float(b["price"]) > 140.0:
		b["reputation"] = clampf(float(b["reputation"]) - 0.15, 1.0, 5.0)
	state["business"] = b
	state["cash"] = float(state["cash"]) + revenue - fixed
	state["day"] = int(state["day"]) + 1
	_play("cash" if revenue > 0 else "error")
	var profit := revenue - fixed
	_toast("Day %d report: %d customers, sold %d, revenue %s, costs %s, profit %s%s" % [
		int(state["day"]) - 1, wanted, sold, money(revenue), money(fixed), money(profit),
		"  ⚠ %d left — out of stock!" % lost if lost > 0 else ""])
	_update_hud(); _refresh_business(); save_game()

# ---------- interaction ----------
func _interact() -> void:
	match near_zone:
		"showroom":
			_play("door")
			in_showroom = true
			player.position = Vector3(300, 1, 306)
			cam_yaw = PI
			_toast("Welcome to Venture Fashion. Walk to the racks and INTERACT.")
		"exit_showroom":
			_play("door")
			in_showroom = false
			player.position = Vector3(-18, 1, -2)
			fashion_panel.visible = false
		"fashion":
			_refresh_fashion()
			fashion_panel.visible = true
		"business":
			_open_business()
		"market":
			_play("success")
			_toast("Market insight: customers pay more for quality + fair price. Stock out and reputation falls.")
			_open_business()
		"bank":
			_play("cash")
			_toast("Accra Bank: balance %s • Day %d • Keep 1 week of costs as reserve." % [money(float(state["cash"])), int(state["day"])])
		"cafe":
			if _spend(45.0, "coffee"):
				_play("success"); _toast("☕ Café Aroma: coffee bought. Networking tip — advertise before weekends.")
				_update_hud(); save_game()
		"supermarket":
			if _spend(120.0, "groceries"):
				_play("cash"); _toast("🛒 Groceries bought for home.")
				_update_hud(); save_game()
		"":
			pass

# ---------- input, movement, simulation tick ----------
func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		var t := event as InputEventScreenTouch
		if t.pressed and t.position.x < 420 and t.position.y > 380:
			joy_touch_id = t.index
		elif t.pressed and t.position.x > 520:
			cam_touch_id = t.index
		if not t.pressed:
			if t.index == joy_touch_id:
				joy_touch_id = -1
				joy_vector = Vector2.ZERO
			if t.index == cam_touch_id:
				cam_touch_id = -1
	elif event is InputEventScreenDrag:
		var d := event as InputEventScreenDrag
		if d.index == joy_touch_id:
			joy_vector = (joy_vector + d.relative * 0.02).limit_length(1.0)
		elif d.index == cam_touch_id:
			cam_yaw -= d.relative.x * 0.006
			cam_pitch = clampf(cam_pitch - d.relative.y * 0.005, -1.0, 0.25)
	elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_RIGHT):
		var m := event as InputEventMouseMotion
		cam_yaw -= m.relative.x * 0.005
		cam_pitch = clampf(cam_pitch - m.relative.y * 0.004, -1.0, 0.25)
	elif event is InputEventKey and event.pressed and not event.echo:
		var k := event as InputEventKey
		if k.keycode == KEY_E:
			_interact()
		elif k.keycode == KEY_B:
			_open_business()
		elif k.keycode == KEY_M:
			_toggle(map_panel)
		elif k.keycode == KEY_ESCAPE:
			_show_menu(true)

func _physics_process(delta: float) -> void:
	if menu_panel.visible:
		# Slow menu orbit over the plaza.
		cam_yaw += delta * 0.08
		camera.position = Vector3(sin(cam_yaw) * 34.0, 16.0, cos(cam_yaw) * 34.0)
		camera.look_at(Vector3(0, 3, 0))
		_tick_world(delta)
		return
	var input_vec := Vector2.ZERO
	if Input.is_key_pressed(KEY_W) or Input.is_key_pressed(KEY_UP): input_vec.y -= 1
	if Input.is_key_pressed(KEY_S) or Input.is_key_pressed(KEY_DOWN): input_vec.y += 1
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT): input_vec.x -= 1
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT): input_vec.x += 1
	if joy_vector.length() > 0.12:
		input_vec = joy_vector
	var speed := 8.5 if (running or Input.is_key_pressed(KEY_SHIFT)) else 4.6
	var basis_yaw := Basis(Vector3.UP, cam_yaw)
	var dir := (basis_yaw * Vector3(input_vec.x, 0, input_vec.y))
	dir.y = 0
	if dir.length() > 0.05:
		dir = dir.normalized()
		player.velocity.x = dir.x * speed
		player.velocity.z = dir.z * speed
		var target_yaw := atan2(dir.x, dir.z)
		player.rotation.y = lerp_angle(player.rotation.y, target_yaw, delta * 12.0)
		walk_phase += delta * speed * 1.9
		if int(walk_phase * 2.0) != int((walk_phase - delta * speed * 1.9) * 2.0):
			_play("footstep")
	else:
		player.velocity.x = move_toward(player.velocity.x, 0.0, delta * 30.0)
		player.velocity.z = move_toward(player.velocity.z, 0.0, delta * 30.0)
	player.velocity.y -= 22.0 * delta
	if player.is_on_floor() and player.velocity.y < 0:
		player.velocity.y = -1.0
	player.move_and_slide()
	if not in_showroom:
		player.position.x = clampf(player.position.x, -105, 105)
		player.position.z = clampf(player.position.z, -105, 105)
	# Limb swing animation (procedural walk/run cycle)
	var swing := sin(walk_phase) * (0.65 if speed > 6.0 else 0.45) if dir.length() > 0.05 else 0.0
	leg_l.rotation.x = swing
	leg_r.rotation.x = -swing
	arm_l.rotation.x = -swing * 0.8
	arm_r.rotation.x = swing * 0.8
	# Third-person camera
	var cam_offset := Basis(Vector3.UP, cam_yaw) * Basis(Vector3.RIGHT, cam_pitch) * Vector3(0, 2.2, 7.5)
	camera.position = player.position + cam_offset + Vector3(0, 1.2, 0)
	camera.look_at(player.position + Vector3(0, 1.6, 0))
	# Interaction zones
	near_zone = ""
	var best := 999.0
	for z in zones:
		var d: float = player.position.distance_to(z["pos"])
		if d < float(z["radius"]) and d < best:
			best = d
			near_zone = String(z["id"])
			prompt_label.text = "✦ " + String(z["label"]) + " — tap INTERACT"
	if near_zone == "":
		prompt_label.text = ""
	_tick_world(delta)
	# A game day also passes automatically every 4 real minutes.
	day_timer += delta
	if day_timer > 240.0:
		day_timer = 0.0
		if String(state["business"]["name"]) != "":
			end_day()

func _tick_world(delta: float) -> void:
	for n in npcs:
		var root: Node3D = n["root"]
		var target: Vector3 = n["target"]
		if root.position.distance_to(target) < 1.2:
			# Customers drift toward shops/HQ; pedestrians wander the city.
			if bool(n["customer"]) and rng.randf() > 0.5:
				target = Vector3(18, 0, 24) + Vector3(rng.randf_range(-4,4), 0, rng.randf_range(-3,3))
			else:
				target = Vector3(rng.randf_range(-80,80), 0, rng.randf_range(-80,80))
			n["target"] = target
		var dir := (target - root.position)
		dir.y = 0
		if dir.length() > 0.1:
			dir = dir.normalized()
			root.position += dir * float(n["speed"]) * delta
			root.rotation.y = lerp_angle(root.rotation.y, atan2(dir.x, dir.z), delta * 6.0)
			n["phase"] = float(n["phase"]) + delta * 7.0
			var s := sin(float(n["phase"])) * 0.45
			(n["leg_l"] as MeshInstance3D).rotation.x = s
			(n["leg_r"] as MeshInstance3D).rotation.x = -s
			(n["arm_l"] as MeshInstance3D).rotation.x = -s * 0.7
			(n["arm_r"] as MeshInstance3D).rotation.x = s * 0.7
	for c in cars:
		var root: Node3D = c["root"]
		if bool(c["vertical"]):
			root.position.z += float(c["speed"]) * delta
			root.rotation.y = 0 if float(c["speed"]) > 0 else PI
			if absf(root.position.z) > 105: root.position.z = -signf(float(c["speed"])) * 105
		else:
			root.position.x += float(c["speed"]) * delta
			root.rotation.y = PI / 2.0 if float(c["speed"]) > 0 else -PI / 2.0
			if absf(root.position.x) > 105: root.position.x = -signf(float(c["speed"])) * 105

# ---------- save / load ----------
func save_game() -> void:
	state["pos"] = [player.position.x, player.position.y, player.position.z]
	var f := FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(state))
		f.close()

func load_game() -> bool:
	if not FileAccess.file_exists(SAVE_PATH):
		return false
	var f := FileAccess.open(SAVE_PATH, FileAccess.READ)
	if not f:
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	f.close()
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	state = parsed
	var p: Array = state.get("pos", [0,1,14])
	player.position = Vector3(float(p[0]), float(p[1]) + 0.5, float(p[2]))
	in_showroom = player.position.x > 200.0
	sun.shadow_enabled = bool(state.get("shadows", true))
	_apply_outfit()
	_update_hud()
	return true

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_APPLICATION_PAUSED:
		if not menu_panel.visible:
			save_game()
