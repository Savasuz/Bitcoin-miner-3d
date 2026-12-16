extends Control
var coins: int = 0
var level: int = 1
var running := false
var last_bonus: int = -1
var bonus: Button
var balance: Label
var upgrade: Button
var start: Button
var fans: Array[Node3D] = []
var status: Label
var progress: ProgressBar
var total_mined: int = 0
var equipment: int = 0
var cooling: int = 0
var heat: float = 0.0
var mission_day: int = -1
var mission_mined: int = 0
var mission_claimed: bool = false
var shop: Button
var mission: Button
var thermal: Label
var farm_view: SubViewport
var farm_slots: Array[Node3D] = []
var sound: AudioStreamPlayer
var muted := false
var energy: float = 100.0
var battery: int = 0
var energy_bar: ProgressBar
var session_seconds: int = 0
var best_power: int = 1
var quality_high := true
var language := 0
var language_button: Button
var stats_button: Button
var disclaimer: Label
var feedback: Label
var brushed_texture: NoiseTexture2D
var fan_audio: AudioStreamPlayer
var wallet_button: Button
var scene_view: SubViewportContainer
var orbit_camera: Camera3D
var orbit_angle := 0.55
var orbit_distance := 8.0
var rigs: Array[MeshInstance3D] = []
var accent_lights: Array[OmniLight3D] = []
func _ready():
	DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	load_progress()
	brushed_texture = NoiseTexture2D.new()
	brushed_texture.width = 256
	brushed_texture.height = 256
	brushed_texture.seamless = true
	var noise = FastNoiseLite.new()
	noise.frequency = 0.12
	brushed_texture.noise = noise
	var gradient = Gradient.new()
	gradient.colors = PackedColorArray([Color("#777777"), Color("#eeeeee")])
	brushed_texture.color_ramp = gradient
	var bg = ColorRect.new()
	bg.color = Color("#10151f")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var scroll = ScrollContainer.new()
	add_child(scroll)
	scroll.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	scroll.offset_left = 16
	scroll.offset_right = -16
	scroll.offset_top = 20
	scroll.offset_bottom = -16
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	var box = VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.add_child(box)
	box.add_theme_constant_override("separation", 6)
	var brand = Label.new()
	brand.text = "₿"
	brand.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	brand.add_theme_font_size_override("font_size", 42)
	brand.modulate = Color("#ffb42e")
	box.add_child(brand)
	var pulse = create_tween().set_loops()
	pulse.tween_property(brand,"modulate",Color("#ffe5a0"),1.2)
	pulse.tween_property(brand,"modulate",Color("#ffb42e"),1.2)
	var title = Label.new()
	title.text = "BITCOIN MINER 3D"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.modulate = Color("#ffb42e")
	box.add_child(title)
	var subtitle = Label.new()
	subtitle.text = "MINING FARM  /  SIMULATOR"
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.modulate = Color("#8da5c5")
	box.add_child(subtitle)
	balance = Label.new()
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	balance.add_theme_font_size_override("font_size", 24)
	box.add_child(balance)
	status = Label.new()
	status.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(status)
	progress = ProgressBar.new()
	progress.custom_minimum_size.y = 12
	progress.show_percentage = false
	box.add_child(progress)
	var view = SubViewportContainer.new()
	view.custom_minimum_size = Vector2(0, 240)
	view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	view.stretch = true
	scene_view = view
	box.add_child(view)
	var vp = SubViewport.new()
	vp.size = Vector2i(440,300)
	view.add_child(vp)
	farm_view = vp
	var camera = Camera3D.new()
	vp.add_child(camera)
	camera.position = Vector3(4.8,4.0,7.5)
	camera.fov = 55
	camera.look_at(Vector3(0,1,0))
	camera.current = true
	orbit_camera = camera
	view.gui_input.connect(orbit_input)
	var world = WorldEnvironment.new()
	world.environment = Environment.new()
	world.environment.background_mode = Environment.BG_COLOR
	world.environment.background_color = Color("#101827")
	world.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	world.environment.ambient_light_color = Color("#a9bce0")
	world.environment.ambient_light_energy = 0.65
	vp.add_child(world)
	var floor_mesh = MeshInstance3D.new()
	floor_mesh.mesh = BoxMesh.new()
	floor_mesh.mesh.size = Vector3(8,0.15,5)
	floor_mesh.position.y = -0.1
	var floor_mat = StandardMaterial3D.new()
	floor_mat.albedo_color = Color("#263449")
	floor_mesh.material_override = floor_mat
	vp.add_child(floor_mesh)
	for i in range(9):
		add_structure(vp, Vector3(i-4,0.005,-1), Vector3(0.025,0.02,5), Color("#46536a"))
	for i in range(6):
		add_structure(vp, Vector3(0,0.005,i-3), Vector3(8,0.02,0.025), Color("#46536a"))
	add_structure(vp, Vector3(0,1.7,-3.4), Vector3(8,3.4,0.15), Color("#202b3b"))
	for x in [-3.6,0.0,3.6]:
		add_structure(vp, Vector3(x,1.7,-3.25), Vector3(0.12,3.4,0.15), Color("#52647a"))
		var strip_light = OmniLight3D.new()
		strip_light.position = Vector3(x,2.8,-2.9)
		strip_light.light_color = Color("#ffb42e")
		strip_light.light_energy = 1.1
		strip_light.omni_range = 4.0
		vp.add_child(strip_light)
		add_structure(vp, Vector3(x,2.8,-3.12), Vector3(0.08,0.9,0.08), Color("#ffb42e"))
	var light = DirectionalLight3D.new()
	vp.add_child(light)
	light.rotation_degrees = Vector3(-45,-30,0)
	for i in range(6):
		var rig = MeshInstance3D.new()
		rig.mesh = BoxMesh.new()
		rig.mesh.size = Vector3(1.2,2,0.8)
		rig.position = Vector3((i%3-1)*1.5,1,-2.0*floori(i/3.0))
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color("#52647a")
		mat.metallic = 0.7
		mat.roughness = 0.35
		mat.albedo_texture = brushed_texture
		mat.uv1_scale = Vector3(2,12,1)
		rig.material_override = mat
		vp.add_child(rig)
		rigs.append(rig)
		for side in [-1,1]:
			var rail = MeshInstance3D.new()
			rail.mesh = BoxMesh.new()
			rail.mesh.size = Vector3(0.09,2.08,0.9)
			rail.position.x = side * 0.58
			rail.material_override = metal_material(Color("#242b35"))
			rig.add_child(rail)
		for slot in range(12):
			var vent = MeshInstance3D.new()
			vent.mesh = BoxMesh.new()
			vent.mesh.size = Vector3(0.035,0.045,0.65)
			vent.position = Vector3(0.61,-0.8+slot*0.14,0)
			vent.material_override = metal_material(Color("#10151c"))
			rig.add_child(vent)
		farm_slots.append(rig)
		for k in range(5):
			var strip = MeshInstance3D.new()
			strip.mesh = BoxMesh.new()
			strip.mesh.size = Vector3(0.85,0.035,0.04)
			strip.position = Vector3(0,0.12*k-0.25,0.42)
			var glow = StandardMaterial3D.new()
			glow.albedo_color = Color("#30d9a0")
			glow.emission_enabled = true
			glow.emission = Color("#30d9a0")
			strip.material_override = glow
			rig.add_child(strip)
		var lamp = OmniLight3D.new()
		lamp.position = rig.position + Vector3(0,0.6,0.8)
		lamp.light_color = Color("#39c9a0")
		lamp.light_energy = 0.5
		lamp.omni_range = 2.0
		vp.add_child(lamp)
		accent_lights.append(lamp)
		farm_slots.append(lamp)
		for y in [0.5,1.5]:
			var fan = Node3D.new()
			vp.add_child(fan)
			fan.position = rig.position + Vector3(0,y-1,0.45)
			farm_slots.append(fan)
			var ring = MeshInstance3D.new()
			ring.mesh = TorusMesh.new()
			ring.mesh.inner_radius = 0.32
			ring.mesh.outer_radius = 0.43
			ring.rotation_degrees.x = 90
			ring.position = Vector3(0,y-1,0.46)
			ring.material_override = metal_material(Color("#171d27"))
			rig.add_child(ring)
			for j in range(4):
				var blade = MeshInstance3D.new()
				blade.mesh = BoxMesh.new()
				blade.mesh.size = Vector3(0.65,0.09,0.08)
				blade.rotation.z = j*PI/4
				fan.add_child(blade)
			fans.append(fan)
	start = Button.new()
	start.text = "Mining boshlash"
	start.custom_minimum_size.y = 60
	style_button(start, true)
	box.add_child(start)
	start.pressed.connect(toggle)
	upgrade = Button.new()
	upgrade.custom_minimum_size.y = 60
	style_button(upgrade, false)
	box.add_child(upgrade)
	upgrade.pressed.connect(improve)
	bonus = Button.new()
	bonus.custom_minimum_size.y = 52
	style_button(bonus, false)
	box.add_child(bonus)
	bonus.pressed.connect(claim_bonus)
	thermal = Label.new()
	thermal.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(thermal)
	feedback = Label.new()
	feedback.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback.modulate = Color("#ffce70")
	box.add_child(feedback)
	energy_bar = ProgressBar.new()
	energy_bar.custom_minimum_size.y = 16
	energy_bar.max_value = 100
	box.add_child(energy_bar)
	var actions = HBoxContainer.new()
	box.add_child(actions)
	shop = Button.new()
	shop.text = "Uskunalar"
	shop.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop.custom_minimum_size.y = 48
	style_button(shop, false)
	actions.add_child(shop)
	shop.pressed.connect(open_shop)
	mission = Button.new()
	mission.text = "Topshiriqlar"
	mission.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	style_button(mission, false)
	actions.add_child(mission)
	mission.pressed.connect(open_mission)
	stats_button = Button.new()
	stats_button.text = "Statistika va yutuqlar"
	stats_button.custom_minimum_size.y = 48
	style_button(stats_button, false)
	box.add_child(stats_button)
	stats_button.pressed.connect(show_stats)
	var audio_button = Button.new()
	audio_button.text = "Ovoz: ON"
	audio_button.custom_minimum_size.y = 40
	style_button(audio_button, false)
	box.add_child(audio_button)
	audio_button.pressed.connect(func():
		muted = not muted
		audio_button.text = "Ovoz: OFF" if muted else "Ovoz: ON"
		refresh()
		play_feedback())
	sound = AudioStreamPlayer.new()
	add_child(sound)
	var quality = Button.new()
	quality.text = "Grafika: HD"
	quality.custom_minimum_size.y = 38
	style_button(quality, false)
	box.add_child(quality)
	quality.pressed.connect(func():
		quality_high = not quality_high
		scene_view.stretch_shrink = 1 if quality_high else 2
		quality.text = "Grafika: HD" if quality_high else "Grafika: ECO"
		for lamp in accent_lights:
			lamp.visible = quality_high)
	wallet_button = Button.new()
	wallet_button.custom_minimum_size.y = 42
	style_button(wallet_button, false)
	box.add_child(wallet_button)
	wallet_button.pressed.connect(show_wallet)
	language_button = Button.new()
	language_button.custom_minimum_size.y = 36
	style_button(language_button, false)
	box.add_child(language_button)
	language_button.pressed.connect(func():
		language = (language+1)%3
		save_progress()
		refresh())
	var note = Label.new()
	disclaimer = note
	note.text = "Sinov rejimi: virtual SAT.\nHaqiqiy BTC to'lovlari ulanmagan."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)
	var timer = Timer.new()
	timer.wait_time = 1
	add_child(timer)
	timer.timeout.connect(tick)
	timer.start()
	refresh()
func add_structure(parent: Node, pos: Vector3, dimensions: Vector3, tint: Color):
	var part = MeshInstance3D.new()
	part.mesh = BoxMesh.new()
	part.mesh.size = dimensions
	part.position = pos
	part.material_override = metal_material(tint)
	parent.add_child(part)

func metal_material(tint: Color) -> StandardMaterial3D:
	var m = StandardMaterial3D.new()
	m.albedo_color = tint
	m.metallic = 0.8
	m.roughness = 0.42
	m.albedo_texture = brushed_texture
	return m

func orbit_input(event: InputEvent):
	if event is InputEventScreenDrag or (event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT)):
		orbit_angle -= event.relative.x * 0.008
	elif event is InputEventMagnifyGesture:
		orbit_distance = clampf(orbit_distance / event.factor, 4.5, 12.0)
	else:
		return
	orbit_camera.position = Vector3(sin(orbit_angle)*orbit_distance,4.0,cos(orbit_angle)*orbit_distance-0.8)
	orbit_camera.look_at(Vector3(0,1,-0.8))

func style_button(button: Button, primary: bool):
	var panel = StyleBoxFlat.new()
	panel.bg_color = Color("#e8a52d") if primary else Color("#202c40")
	panel.set_corner_radius_all(12)
	panel.border_color = Color("#e9b85d") if primary else Color("#42516a")
	panel.set_border_width_all(1)
	button.add_theme_stylebox_override("normal", panel)
	var pressed_panel = panel.duplicate() as StyleBoxFlat
	pressed_panel.bg_color = panel.bg_color.darkened(0.25)
	button.add_theme_stylebox_override("pressed", pressed_panel)
	var hover_panel = panel.duplicate() as StyleBoxFlat
	hover_panel.bg_color = panel.bg_color.lightened(0.12)
	button.add_theme_stylebox_override("hover", hover_panel)
	button.add_theme_font_size_override("font_size", 20)
	button.add_theme_color_override("font_color", Color("#111827") if primary else Color("#f4e7ca"))

func play_feedback():
	if muted or not is_instance_valid(sound):
		return
	var wave = AudioStreamWAV.new()
	wave.format = AudioStreamWAV.FORMAT_16_BITS
	wave.mix_rate = 22050
	var samples = PackedByteArray()
	samples.resize(4410)
	for i in range(2205):
		var envelope = 1.0 - float(i)/2205.0
		var value = int(sin(TAU * 660.0 * i / 22050.0) * 3500 * envelope)
		samples.encode_s16(i*2,value)
	wave.data = samples
	sound.stream = wave
	sound.play()

func toggle():
	play_feedback()
	running = not running
	start.text = "Mining to'xtatish" if running else "Mining boshlash"
	refresh()
func power() -> int:
	return level + equipment * 3

func tick():
	if mission_day != today():
		mission_day = today()
		mission_mined = 0
		mission_claimed = false
	if running:
		energy = maxf(0, energy - maxf(0.15,0.6 + equipment*0.12 - battery*0.1))
		if energy <= 0:
			running = false
			start.text = "Mining boshlash"
			refresh()
			return
		heat = clampf(heat + maxf(0.1, 1.5 + equipment * 0.2 - cooling * 0.5), 0, 100)
		var earned = maxi(1, floori(power() / 2.0)) if heat >= 80 else power()
		coins += earned
		total_mined += earned
		session_seconds += 1
		best_power = maxi(best_power, earned)
		mission_mined += earned
		save_progress()
	else:
		heat = maxf(0, heat - 3 - cooling)
		energy = minf(100, energy + 2 + battery*0.5)
		save_progress()
	refresh()

func open_shop():
	var d = ConfirmationDialog.new()
	d.title = "ASIC uskunalar do‘koni"
	d.dialog_text = "ASIC moduli: +3 SAT/s\nNarxi: %d virtual SAT\nSovutish: %d SAT\nBatareya: %d SAT" % [150*(equipment+1), 100*(cooling+1), 120*(battery+1)]
	d.ok_button_text = "ASIC olish"
	d.add_button("Sovutish", true, "cool")
	d.add_button("Batareya", true, "battery")
	add_child(d)
	d.confirmed.connect(func():
		var cost = 150*(equipment+1)
		if coins >= cost:
			coins -= cost
			equipment += 1
			feedback.text = "ASIC +1  /  +3 SAT/s"
			play_feedback()
			save_progress()
			refresh()
		d.queue_free())
	d.custom_action.connect(func(action):
		if action == "battery":
			var price = 120*(battery+1)
			if coins >= price:
				coins -= price
				battery += 1
				feedback.text = "Battery +1"
				play_feedback()
				save_progress()
				refresh()
		if action == "cool":
			var cost = 100*(cooling+1)
			if coins >= cost:
				coins -= cost
				cooling += 1
				feedback.text = "Cooling +1"
				play_feedback()
				save_progress()
				refresh()
		d.queue_free())
	d.canceled.connect(d.queue_free)
	d.popup_centered(Vector2i(420,260))

func open_mission():
	var d = ConfirmationDialog.new()
	d.title = ["Kunlik topshiriq", "Daily mission", "Ежедневное задание"][language]
	d.dialog_text = "500 virtual SAT qazib oling.\nNatija: %d / 500\nMukofot: 200 virtual SAT" % mission_mined
	d.ok_button_text = ["Mukofotni olish", "Claim reward", "Получить награду"][language]
	add_child(d)
	d.get_ok_button().disabled = mission_claimed or mission_mined < 500
	d.confirmed.connect(func():
		if not mission_claimed and mission_mined >= 500:
			mission_claimed = true
			coins += 200
			save_progress()
			refresh()
		d.queue_free())
	d.canceled.connect(d.queue_free)
	d.popup_centered(Vector2i(420,240))
func improve():
	play_feedback()
	if coins >= 50*level:
		coins -= 50*level
		level += 1
		feedback.text = "LEVEL UP  •  %d" % level
		save_progress()
		refresh()
func show_stats():
	var dialog = AcceptDialog.new()
	dialog.title = "Mining statistikasi"
	dialog.dialog_text = "Jami qazilgan: %d virtual SAT\nDaraja: %d\nUskuna quvvati: %d SAT/s\nRekord: %d SAT/s\nMining vaqti: %d daqiqa\nYutuq: %s" % [total_mined, level, power(), best_power, floori(session_seconds/60.0), "Mining ustasi" if level >= 10 else ("Muhandis" if level >= 5 else "Boshlovchi")]
	add_child(dialog)
	dialog.confirmed.connect(dialog.queue_free)
	dialog.canceled.connect(dialog.queue_free)
	dialog.popup_centered(Vector2i(400,240))

func show_wallet():
	var d = AcceptDialog.new()
	d.title = ["Virtual hamyon", "Virtual wallet", "Виртуальный кошелёк"][language]
	d.dialog_text = ["Balans: %d virtual SAT\nHaqiqiy BTC: ulanmagan\nYechib olish mavjud emas.", "Balance: %d virtual SAT\nReal BTC: not connected\nWithdrawals unavailable.", "Баланс: %d virtual SAT\nРеальный BTC: не подключён\nВывод недоступен."][language] % coins
	add_child(d)
	d.confirmed.connect(d.queue_free)
	d.canceled.connect(d.queue_free)
	d.popup_centered(Vector2i(400,220))

func refresh():
	wallet_button.text = ["Virtual hamyon", "Virtual wallet", "Виртуальный кошелёк"][language]
	if is_instance_valid(fan_audio) and fan_audio.stream != null:
		if running and not muted and not fan_audio.playing:
			fan_audio.play()
		elif (not running or muted) and fan_audio.playing:
			fan_audio.stop()
	stats_button.text = ["Statistika va yutuqlar", "Stats and achievements", "Статистика и достижения"][language]
	disclaimer.text = ["Sinov rejimi: virtual SAT.\nHaqiqiy BTC to‘lovlari ulanmagan.", "Simulation: virtual SAT.\nReal BTC payouts are not enabled.", "Симуляция: виртуальные SAT.\nВыплаты BTC не подключены."][language]
	language_button.text = ["Til: O‘zbekcha", "Language: English", "Язык: Русский"][language]
	shop.text = ["Uskunalar", "Equipment", "Оборудование"][language]
	mission.text = ["Topshiriqlar", "Missions", "Задания"][language]
	start.text = (["Mining to‘xtatish", "Stop mining", "Остановить"][language] if running else ["Mining boshlash", "Start mining", "Начать майнинг"][language])
	energy_bar.value = energy
	energy_bar.tooltip_text = "Energiya / Energy"
	for i in range(farm_slots.size()):
		farm_slots[i].visible = floori(i/4.0) < mini(6,3+equipment)
	thermal.text = "Harorat: %d%%  |  ASIC: %d  |  Sovutish: %d" % [int(heat),equipment,cooling]
	thermal.modulate = Color("#ff795f") if heat >= 80 else Color("#a9c9e8")
	status.text = ["ONLINE • MINING FAOL", "ONLINE • MINING ACTIVE", "ONLINE • МАЙНИНГ"][language] if running else ["STANDBY • TAYYOR", "STANDBY • READY", "STANDBY • ГОТОВ"][language]
	status.modulate = Color("#35d5a0") if running else Color("#a4b2c7")
	progress.max_value = 50*level
	progress.value = mini(coins,50*level)
	for lamp in accent_lights:
		lamp.light_energy = 1.4 if running else 0.2
	balance.text = "%d virtual SAT | LVL %d\n%d SAT/soniya" % [coins,level,(maxi(1, floori(power()/2.0)) if heat >= 80 else power()) if running else 0]
	upgrade.text = ["Kuchaytirish: %d SAT", "Upgrade: %d SAT", "Улучшить: %d SAT"][language] % (50*level)
	upgrade.disabled = coins < 50*level
	bonus.disabled = last_bonus >= today()
	bonus.text = ["Kunlik bonus olindi", "Daily bonus claimed", "Бонус получен"][language] if bonus.disabled else ["Kunlik bonus: 100 virtual SAT", "Daily bonus: 100 virtual SAT", "Бонус: 100 virtual SAT"][language]
func _process(delta):
	if running:
		for fan in fans:
			fan.rotate_z(delta*8)

func today() -> int:
	return int(Time.get_unix_time_from_system() / 86400.0)
func claim_bonus():
	if last_bonus < today():
		last_bonus = today()
		coins += 100
		save_progress()
		refresh()
func save_progress():
	var cfg = ConfigFile.new()
	cfg.set_value("game", "coins", coins)
	cfg.set_value("game", "total_mined", total_mined)
	cfg.set_value("game", "equipment", equipment)
	cfg.set_value("game", "battery", battery)
	cfg.set_value("game", "session_seconds", session_seconds)
	cfg.set_value("game", "best_power", best_power)
	cfg.set_value("game", "energy", energy)
	cfg.set_value("game", "language", language)
	cfg.set_value("game", "cooling", cooling)
	cfg.set_value("game", "mission_day", mission_day)
	cfg.set_value("game", "mission_mined", mission_mined)
	cfg.set_value("game", "mission_claimed", mission_claimed)
	cfg.set_value("game", "level", level)
	cfg.set_value("game", "last_bonus", last_bonus)
	cfg.save("user://progress.cfg")
func load_progress():
	var cfg = ConfigFile.new()
	if cfg.load("user://progress.cfg") == OK:
		coins = maxi(0, int(cfg.get_value("game", "coins", 0)))
		total_mined = maxi(0, int(cfg.get_value("game", "total_mined", 0)))
		equipment = maxi(0, int(cfg.get_value("game", "equipment", 0)))
		battery = maxi(0, int(cfg.get_value("game", "battery", 0)))
		session_seconds = maxi(0, int(cfg.get_value("game", "session_seconds", 0)))
		best_power = maxi(1, int(cfg.get_value("game", "best_power", 1)))
		energy = clampf(float(cfg.get_value("game", "energy", 100.0)),0,100)
		language = clampi(int(cfg.get_value("game", "language", 0)),0,2)
		cooling = maxi(0, int(cfg.get_value("game", "cooling", 0)))
		mission_day = int(cfg.get_value("game", "mission_day", -1))
		mission_mined = int(cfg.get_value("game", "mission_mined", 0))
		mission_claimed = bool(cfg.get_value("game", "mission_claimed", false))
		level = clampi(int(cfg.get_value("game", "level", 1)), 1, 100000)
		last_bonus = int(cfg.get_value("game", "last_bonus", -1))
