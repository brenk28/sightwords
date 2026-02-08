extends Control
## Main scene controller. Builds the full UI layout and coordinates
## the word display, settings panel, auto-advance timer, and toast notifications.

var settings_panel: Control
var hint_label: Label
var count_label: Label
var _word_display: CenterContainer
var _auto_timer: float = 0.0

const WordDisplay = preload("res://scripts/word_display.gd")
const SettingsPanel = preload("res://scripts/settings_panel.gd")


func _ready() -> void:
	# Background
	var bg := ColorRect.new()
	bg.color = Color(0.96, 0.97, 0.98)  # slate-50
	bg.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	add_child(bg)

	# Main margin container
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 20)
	margin.add_theme_constant_override("margin_bottom", 20)
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	add_child(margin)

	# Main vertical layout
	var vbox := VBoxContainer.new()
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_child(vbox)

	# Header
	_build_header(vbox)

	# Word display area (expands to fill)
	_word_display = WordDisplay.new()
	vbox.add_child(_word_display)

	# Footer
	_build_footer(vbox)

	# Settings overlay (hidden)
	settings_panel = SettingsPanel.new()
	settings_panel.visible = false
	settings_panel.settings_saved.connect(_on_settings_saved)
	add_child(settings_panel)

	# Connect signals
	GameState.index_changed.connect(_on_index_changed)
	GameState.settings_changed.connect(_on_settings_changed)

	# Initial state
	_update_count()


func _build_header(parent: Control) -> void:
	var header := HBoxContainer.new()
	header.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(header)

	var title := Label.new()
	title.text = "Sight Words"
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.31, 0.27, 0.90))  # indigo-600
	header.add_child(title)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(spacer)

	var settings_btn := Button.new()
	settings_btn.text = "Settings"
	settings_btn.flat = true
	settings_btn.add_theme_font_size_override("font_size", 18)
	settings_btn.add_theme_color_override("font_color", Color(0.5, 0.5, 0.5))

	var hover_color := Color(0.31, 0.27, 0.90)
	settings_btn.add_theme_color_override("font_hover_color", hover_color)
	settings_btn.pressed.connect(_on_settings_pressed)
	header.add_child(settings_btn)


func _build_footer(parent: Control) -> void:
	var footer := VBoxContainer.new()
	footer.alignment = BoxContainer.ALIGNMENT_CENTER
	footer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	parent.add_child(footer)

	var top_spacer := Control.new()
	top_spacer.custom_minimum_size = Vector2(0, 16)
	footer.add_child(top_spacer)

	hint_label = Label.new()
	hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	hint_label.add_theme_font_size_override("font_size", 16)
	hint_label.add_theme_color_override("font_color", Color(0.6, 0.6, 0.6))
	hint_label.text = "Click anywhere or press spacebar to continue"
	footer.add_child(hint_label)

	count_label = Label.new()
	count_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	count_label.add_theme_font_size_override("font_size", 14)
	count_label.add_theme_color_override("font_color", Color(0.7, 0.7, 0.7))
	footer.add_child(count_label)

	var bottom_spacer := Control.new()
	bottom_spacer.custom_minimum_size = Vector2(0, 16)
	footer.add_child(bottom_spacer)


func _update_count() -> void:
	if count_label == null:
		return
	var total := GameState.get_word_count()
	if total > 0:
		count_label.text = "Word %d of %d" % [GameState.current_index + 1, total]
	else:
		count_label.text = "No words added"


func _show_toast(message: String) -> void:
	var toast_panel := PanelContainer.new()
	var style := StyleBoxFlat.new()
	style.bg_color = Color(0.2, 0.2, 0.2, 0.9)
	style.corner_radius_top_left = 8
	style.corner_radius_top_right = 8
	style.corner_radius_bottom_left = 8
	style.corner_radius_bottom_right = 8
	style.content_margin_left = 20
	style.content_margin_right = 20
	style.content_margin_top = 12
	style.content_margin_bottom = 12
	toast_panel.add_theme_stylebox_override("panel", style)

	var toast_label := Label.new()
	toast_label.text = message
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.add_theme_font_size_override("font_size", 16)
	toast_label.add_theme_color_override("font_color", Color.WHITE)
	toast_panel.add_child(toast_label)

	# Position at bottom center
	toast_panel.anchor_left = 0.5
	toast_panel.anchor_top = 1.0
	toast_panel.anchor_right = 0.5
	toast_panel.anchor_bottom = 1.0
	toast_panel.offset_left = -120
	toast_panel.offset_right = 120
	toast_panel.offset_top = -80
	toast_panel.offset_bottom = -40
	toast_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE

	add_child(toast_panel)

	# Animate: wait 2s then fade out and remove
	var tween := create_tween()
	tween.tween_interval(2.0)
	tween.tween_property(toast_panel, "modulate:a", 0.0, 0.5)
	tween.tween_callback(toast_panel.queue_free)


func _advance_word() -> void:
	GameState.next_word()
	if GameState.speech_enabled and TTSManager.is_supported():
		TTSManager.speak(GameState.get_current_word())


func _unhandled_input(event: InputEvent) -> void:
	# Don't handle input when settings are open
	if settings_panel.visible:
		return
	if event is InputEventKey:
		if event.pressed and event.keycode == KEY_SPACE:
			get_viewport().set_input_as_handled()
			_advance_word()


func _process(delta: float) -> void:
	if GameState.auto_advance and not settings_panel.visible:
		_auto_timer += delta
		if _auto_timer >= 3.0:
			_auto_timer = 0.0
			_advance_word()
	else:
		_auto_timer = 0.0


# --- Signal handlers ---

func _on_index_changed(_index: int) -> void:
	_update_count()


func _on_settings_changed() -> void:
	_update_count()


func _on_settings_pressed() -> void:
	settings_panel.show_settings()


func _on_settings_saved() -> void:
	_show_toast("Settings saved successfully!")
