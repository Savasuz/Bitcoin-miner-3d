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
func _ready():
	load_progress()
	var bg = ColorRect.new()
	bg.color = Color("#10151f")
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	var box = VBoxContainer.new()
	add_child(box)
	box.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	box.offset_left = 20
	box.offset_right = -20
	box.offset_top = 24
	box.add_theme_constant_override("separation", 14)
	var title = Label.new()
	title.text = "BITCOIN MINER 3D"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 30)
	title.modulate = Color("#ffb42e")
	box.add_child(title)
	balance = Label.new()
	balance.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	balance.add_theme_font_size_override("font_size", 24)
	box.add_child(balance)
	var view = SubViewportContainer.new()
	view.custom_minimum_size = Vector2(0, 300)
	view.stretch = true
	box.add_child(view)
	var vp = SubViewport.new()
	vp.size = Vector2i(440,300)
	view.add_child(vp)
	var camera = Camera3D.new()
	vp.add_child(camera)
	camera.position = Vector3(5,4,7)
	camera.look_at(Vector3(0,1,0))
	camera.current = true
	var light = DirectionalLight3D.new()
	vp.add_child(light)
	light.rotation_degrees = Vector3(-45,-30,0)
	for i in range(3):
		var rig = MeshInstance3D.new()
		rig.mesh = BoxMesh.new()
		rig.mesh.size = Vector3(1.2,2,0.8)
		rig.position = Vector3((i-1)*1.5,1,0)
		var mat = StandardMaterial3D.new()
		mat.albedo_color = Color("#52647a")
		rig.material_override = mat
		vp.add_child(rig)
		for y in [0.5,1.5]:
			var fan = Node3D.new()
			vp.add_child(fan)
			fan.position = Vector3(rig.position.x,y,0.45)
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
	box.add_child(start)
	start.pressed.connect(toggle)
	upgrade = Button.new()
	upgrade.custom_minimum_size.y = 60
	box.add_child(upgrade)
	upgrade.pressed.connect(improve)
	bonus = Button.new()
	bonus.custom_minimum_size.y = 52
	box.add_child(bonus)
	bonus.pressed.connect(claim_bonus)
	var note = Label.new()
	note.text = "Sinov rejimi: virtual SAT.\nHaqiqiy BTC to'lovlari ulanmagan."
	note.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(note)
	var timer = Timer.new()
	timer.wait_time = 1
	add_child(timer)
	timer.timeout.connect(tick)
	timer.start()
	refresh()
func toggle():
	running = not running
	start.text = "Mining to'xtatish" if running else "Mining boshlash"
func tick():
	if running:
		coins += level
		save_progress()
		refresh()
func improve():
	if coins >= 50*level:
		coins -= 50*level
		level += 1
		save_progress()
		refresh()
func refresh():
	balance.text = "%d virtual SAT | LVL %d" % [coins,level]
	upgrade.text = "Kuchaytirish: %d SAT" % (50*level)
	upgrade.disabled = coins < 50*level
	bonus.disabled = last_bonus >= today()
	bonus.text = "Kunlik bonus olindi" if bonus.disabled else "Kunlik bonus: 100 virtual SAT"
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
	cfg.set_value("game", "level", level)
	cfg.set_value("game", "last_bonus", last_bonus)
	cfg.save("user://progress.cfg")
func load_progress():
	var cfg = ConfigFile.new()
	if cfg.load("user://progress.cfg") == OK:
		coins = maxi(0, int(cfg.get_value("game", "coins", 0)))
		level = clampi(int(cfg.get_value("game", "level", 1)), 1, 100000)
		last_bonus = int(cfg.get_value("game", "last_bonus", -1))
