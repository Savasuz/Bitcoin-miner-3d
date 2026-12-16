extends Control
var coins: int = 0
var level: int = 1
var running := false
var balance: Label
var upgrade: Button
var start: Button
var fans: Array[Node3D] = []
func _ready():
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
		refresh()
func improve():
	if coins >= 50*level:
		coins -= 50*level
		level += 1
		refresh()
func refresh():
	balance.text = "%d virtual SAT | LVL %d" % [coins,level]
	upgrade.text = "Kuchaytirish: %d SAT" % (50*level)
	upgrade.disabled = coins < 50*level
func _process(delta):
	if running:
		for fan in fans:
			fan.rotate_z(delta*8)
