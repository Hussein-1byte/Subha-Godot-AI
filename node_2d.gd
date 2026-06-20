extends Node2D

@onready var title_label := $UI/CenterContainer/MainVBox/TitleLabel
@onready var options := $UI/CenterContainer/MainVBox/OptionButton
@onready var count_label := $UI/CenterContainer/MainVBox/CountLabel
@onready var tasbeeh_button := $UI/CenterContainer/MainVBox/Button
@onready var reset_button := $UI/CenterContainer/MainVBox/ResetButton
@onready var confirm_reset := $ConfirmReset

var adhkar = ["سبحان الله", "الحمد لله", "لا إله إلا الله", "الله أكبر"]
var counts := {}
var current_index := 0
const SAVE_PATH := "user://adhkar.dat"

func _ready() -> void:
	for zikr in adhkar:
		if not counts.has(zikr):
			counts[zikr] = 0

	if options:
		var c = Callable(self, "_on_OptionButton_item_selected")
		if not options.is_connected("item_selected", c):
			options.connect("item_selected", c)
	if tasbeeh_button:
		var c2 = Callable(self, "_on_button_pressed")
		if not tasbeeh_button.is_connected("pressed", c2):
			tasbeeh_button.connect("pressed", c2)
	if reset_button:
		var c3 = Callable(self, "_on_reset_pressed")
		if not reset_button.is_connected("pressed", c3):
			reset_button.connect("pressed", c3)
	if confirm_reset:
		var c4 = Callable(self, "_on_confirm_reset_confirmed")
		if not confirm_reset.is_connected("confirmed", c4):
			confirm_reset.connect("confirmed", c4)

	load_counts()
	update_label()
	adjust_fonts()
	style_confirm_dialog()

func _on_button_pressed() -> void:
	var key = adhkar[current_index]
	counts[key] += 1
	update_label()
	save_counts()

func _on_reset_pressed() -> void:
	if confirm_reset:
		confirm_reset.popup()
	else:
		_on_confirm_reset_confirmed()

func _on_confirm_reset_confirmed() -> void:
	var key = adhkar[current_index]
	counts[key] = 0
	update_label()
	save_counts()

func _on_OptionButton_item_selected(index: int) -> void:
	current_index = index
	update_label()

func update_label() -> void:
	var key = adhkar[current_index]
	if count_label:
		count_label.text = str(counts.get(key, 0))
	if title_label:
		title_label.text = adhkar[current_index]

func save_counts() -> void:
	var f = FileAccess.open(SAVE_PATH, FileAccess.ModeFlags.WRITE)
	if f:
		f.store_var(counts)
		f.close()

func load_counts() -> void:
	if FileAccess.file_exists(SAVE_PATH):
		var f = FileAccess.open(SAVE_PATH, FileAccess.ModeFlags.READ)
		if f:
			var v = f.get_var()
			f.close()
			if typeof(v) == TYPE_DICTIONARY:
				for k in v.keys():
					if counts.has(k):
						counts[k] = int(v[k])

func adjust_fonts() -> void:
	var rect = get_viewport().get_visible_rect()
	var h = rect.size.y
	if h <= 0:
		return
	if title_label:
		title_label.add_theme_font_size_override("font_size", int(h * 0.03))
	if options:
		options.add_theme_font_size_override("font_size", int(h * 0.025))
	if count_label:
		count_label.add_theme_font_size_override("font_size", int(h * 0.09))
	if tasbeeh_button:
		tasbeeh_button.add_theme_font_size_override("font_size", int(h * 0.04))
	if reset_button:
		reset_button.add_theme_font_size_override("font_size", int(h * 0.03))

func style_confirm_dialog() -> void:
	if not confirm_reset:
		return

	var dlg = confirm_reset

	var ok_btn: Button = null
	if dlg.has_method("get_ok_button"):
		ok_btn = dlg.get_ok_button() as Button
	else:
		for child in dlg.get_children():
			if child is Button:
				ok_btn = child as Button
				break

	var lbl: Label = null
	if dlg.has_method("get_label"):
		lbl = dlg.get_label() as Label
	else:
		for child in dlg.get_children():
			if child is Label:
				lbl = child as Label
				break

	var sb := StyleBoxFlat.new()
	sb.bg_color = Color("#1B4332")
	sb.corner_radius_top_left = 18
	sb.corner_radius_top_right = 18
	sb.corner_radius_bottom_left = 18
	sb.corner_radius_bottom_right = 18
	# لا نعدّل عرض الحدود هنا لأن الخاصية المستخدمة لم تكن موجودة في نسختك
	sb.content_margin_left = 22
	sb.content_margin_right = 22
	sb.content_margin_top = 20
	sb.content_margin_bottom = 20

	dlg.add_theme_stylebox_override("panel", sb)

	if lbl:
		lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.add_theme_font_size_override("font_size", 32)
		lbl.add_theme_color_override("font_color", Color("#F8F8F2"))

	if ok_btn:
		var ok_style := StyleBoxFlat.new()
		ok_style.bg_color = Color("#2D6C47")
		# استخدام corner_radius_all إن وُجد؛ إن لم يوجد فالمحرك يتجاهل الخاصية
		if ok_style.has_property("corner_radius_all"):
			ok_style.corner_radius_all = 12
		else:
			ok_style.corner_radius_top_left = 12
			ok_style.corner_radius_top_right = 12
			ok_style.corner_radius_bottom_left = 12
			ok_style.corner_radius_bottom_right = 12
		ok_style.content_margin_left = 16
		ok_style.content_margin_right = 16
		ok_style.content_margin_top = 12
		ok_style.content_margin_bottom = 12
		ok_btn.add_theme_stylebox_override("normal", ok_style)
		ok_btn.add_theme_stylebox_override("hover", ok_style)
		ok_btn.add_theme_stylebox_override("pressed", ok_style)
		ok_btn.add_theme_font_size_override("font_size", 26)
		ok_btn.add_theme_color_override("font_color", Color("#F8F8F2"))
		ok_btn.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER

	dlg.add_theme_color_override("modal_window_color", Color(0, 0, 0, 0.6))
	dlg.add_theme_color_override("overlay_color", Color(0, 0, 0, 0.6))
	dlg.add_theme_color_override("modal_overlay_color", Color(0, 0, 0, 0.6))
