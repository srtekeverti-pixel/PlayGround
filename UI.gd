extends Control

signal start_pressed
signal action_pressed
signal topping_selected(kind: String)
signal help_pressed

var money_label: Label
var day_label: Label
var served_label: Label
var guest_icon: Label
var guest_name: Label
var order_label: Label
var mood_label: Label
var step_title: Label
var hint_label: Label
var tools_row: HBoxContainer
var action_button: Button
var viewport_3d: SubViewport
var viewport_container: SubViewportContainer
var overlay: ColorRect
var popup_title: Label
var popup_text: Label
var popup_button: Button

func _ready() -> void:
	_build_ui()

func get_viewport_3d() -> SubViewport:
	return viewport_3d

func set_stats(money: int, day: int, served: int) -> void:
	money_label.text = "🪙 %d" % money
	day_label.text = "☀ ДЕНЬ %d" % day
	served_label.text = "👥 %d / 5" % served

func set_customer(icon: String, name: String, order: String, mood: String) -> void:
	guest_icon.text = icon
	guest_name.text = name
	order_label.text = order
	mood_label.text = mood

func set_step(title: String, hint: String, action: String, selected := "") -> void:
	step_title.text = title
	hint_label.text = hint
	action_button.text = action
	for child in tools_row.get_children():
		child.queue_free()
	if title.contains("ТОППИНГИ"):
		_add_tool("🧀", "Сыр", "Сыр", selected)
		_add_tool("🍕", "Пепперони", "Пепперони", selected)
		_add_tool("🍄", "Грибы", "Грибы", selected)
	elif title.contains("ПЕЧЬ"):
		_add_tool("🔥", "200°", "Температура", "")
		_add_tool("⏱️", "5–8 сек", "Таймер", "")
	elif title.contains("НАРЕЗКА"):
		_add_tool("🔪", "Свайп", "Нарезка", "")
		_add_tool("🍕", "6 кусков", "Порции", "")
	else:
		_add_tool("✨", "СВЕЖОЕ", "Статус", "")

func set_timer(seconds: float, burning: bool) -> void:
	if burning:
		hint_label.text = "🔥 ПЕРЕДЕРЖАЛ! СКОРЕЕ ДОСТАВАЙ · %dс" % int(seconds)
	elif seconds >= 2.5:
		hint_label.text = "🔥 ИДЕАЛЬНО! ДОСТАВАЙ СЕЙЧАС · %dс" % int(seconds)
	else:
		hint_label.text = "ПЕЧЬ РАБОТАЕТ · ЕЩЁ %dс" % maxi(0, int(5.0 - seconds))

func show_intro() -> void:
	_show_popup("ПИЦЦА-ХАОС! 🍕", "Добро пожаловать в самую сумасшедшую пиццерию города!\n\nРаскатывай, добавляй топпинги и следи за печью. Управление — касаниями!", "НАЧАТЬ СМЕНУ", func():
		overlay.visible = false
		start_pressed.emit()
	)

func show_help() -> void:
	_show_popup("КАК ИГРАТЬ? 👨‍🍳", "① Свайпай кругом по пицце — тесто.\n② Размажь основу пальцем — соус.\n③ Выбери топпинг и тапни по пицце.\n④ В печи достань пиццу через 3–8 секунд.\n⑤ Нарежь, упакуй и отдай заказ!\n\nМожно нажимать большую кнопку снизу, чтобы закончить шаг.", "ПОНЯТНО!", func(): overlay.visible = false)

func show_result(title: String, message: String, button_text: String, callback: Callable) -> void:
	_show_popup(title, message, button_text, callback)

func show_toast(message: String) -> void:
	mood_label.text = message

func _show_popup(title: String, message: String, button_text: String, callback: Callable) -> void:
	popup_title.text = title
	popup_text.text = message
	popup_button.text = button_text
	for connection in popup_button.pressed.get_connections():
		popup_button.pressed.disconnect(connection.callable)
	popup_button.pressed.connect(callback)
	overlay.visible = true

func _build_ui() -> void:
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var background := ColorRect.new()
	background.color = Color("f4dfc0")
	background.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)
	var margin := MarginContainer.new()
	margin.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 15)
	margin.add_theme_constant_override("margin_right", 15)
	margin.add_theme_constant_override("margin_top", 13)
	margin.add_theme_constant_override("margin_bottom", 16)
	add_child(margin)
	var column := VBoxContainer.new()
	column.add_theme_constant_override("separation", 10)
	margin.add_child(column)

	var header := HBoxContainer.new()
	header.custom_minimum_size.y = 44
	column.add_child(header)
	var brand := _label("🍕 ПИЦЦА-ХАОС!", 20, Color("492a20"), true)
	brand.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header.add_child(brand)
	day_label = _pill("☀ ДЕНЬ 1", Color("fff1d0"))
	header.add_child(day_label)
	money_label = _pill("🪙 0", Color("ffe7a2"))
	header.add_child(money_label)

	var guest_panel := _panel(Color("fff6e5"), Color("e8c99e"), 18)
	guest_panel.custom_minimum_size.y = 114
	column.add_child(guest_panel)
	var guest_row := HBoxContainer.new()
	guest_row.add_theme_constant_override("separation", 12)
	guest_panel.add_child(guest_row)
	guest_icon = _label("👨‍💼", 48, Color.WHITE)
	guest_icon.custom_minimum_size.x = 68
	guest_icon.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guest_row.add_child(guest_icon)
	var guest_column := VBoxContainer.new()
	guest_column.add_theme_constant_override("separation", 3)
	guest_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	guest_row.add_child(guest_column)
	guest_name = _label("НОВЫЙ КЛИЕНТ", 12, Color("bd6745"), true)
	guest_column.add_child(guest_name)
	order_label = _label("Добро пожаловать!", 16, Color("492a20"), true)
	order_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	order_label.size_flags_vertical = Control.SIZE_EXPAND_FILL
	guest_column.add_child(order_label)
	mood_label = _label("Ждёт заказ…", 11, Color("9b704f"), true)
	guest_column.add_child(mood_label)

	viewport_container = SubViewportContainer.new()
	viewport_container.stretch = true
	viewport_container.size_flags_vertical = Control.SIZE_EXPAND_FILL
	viewport_container.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	viewport_container.custom_minimum_size = Vector2(0, 260)
	viewport_container.mouse_filter = Control.MOUSE_FILTER_STOP
	column.add_child(viewport_container)
	viewport_3d = SubViewport.new()
	viewport_3d.size = Vector2i(540, 600)
	viewport_3d.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	viewport_container.add_child(viewport_3d)

	var action_panel := _panel(Color("fff3dc"), Color("e9c99e"), 20)
	column.add_child(action_panel)
	var action_column := VBoxContainer.new()
	action_column.add_theme_constant_override("separation", 8)
	action_panel.add_child(action_column)
	var title_row := HBoxContainer.new()
	action_column.add_child(title_row)
	step_title = _label("ШАГ 1 · ТЕСТО", 13, Color("492a20"), true)
	step_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_row.add_child(step_title)
	served_label = _label("👥 0 / 5", 11, Color("9b704f"), true)
	title_row.add_child(served_label)
	hint_label = _label("Проведи пальцем кругом по основе.", 12, Color("855c42"), true)
	action_column.add_child(hint_label)
	tools_row = HBoxContainer.new()
	tools_row.add_theme_constant_override("separation", 7)
	action_column.add_child(tools_row)
	var footer := HBoxContainer.new()
	footer.add_theme_constant_override("separation", 8)
	action_column.add_child(footer)
	var help_button := _button("❔ ПОМОЩЬ", Color("f2dfc1"), Color("65442f"), 13)
	help_button.custom_minimum_size = Vector2(112, 54)
	help_button.pressed.connect(func(): help_pressed.emit())
	footer.add_child(help_button)
	action_button = _button("🍞 Раскатать тесто", Color("ed5541"), Color.WHITE, 17)
	action_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	action_button.custom_minimum_size.y = 54
	action_button.pressed.connect(func(): action_pressed.emit())
	footer.add_child(action_button)

	overlay = ColorRect.new()
	overlay.color = Color(0.20, 0.12, 0.08, 0.78)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.visible = false
	add_child(overlay)
	var center := CenterContainer.new()
	center.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	var card := _panel(Color("fff3dc"), Color("f3d293"), 25)
	card.custom_minimum_size = Vector2(340, 300)
	center.add_child(card)
	var card_column := VBoxContainer.new()
	card_column.add_theme_constant_override("separation", 12)
	card_column.alignment = BoxContainer.ALIGNMENT_CENTER
	card.add_child(card_column)
	popup_title = _label("ПИЦЦА-ХАОС!", 25, Color("492a20"), true)
	popup_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	card_column.add_child(popup_title)
	popup_text = _label("Добро пожаловать!", 15, Color("805b43"), true)
	popup_text.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	popup_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	popup_text.custom_minimum_size.y = 155
	card_column.add_child(popup_text)
	popup_button = _button("НАЧАТЬ СМЕНУ", Color("4d9a67"), Color.WHITE, 17)
	popup_button.custom_minimum_size.y = 58
	card_column.add_child(popup_button)

func _add_tool(icon: String, caption: String, kind: String, selected: String) -> void:
	var button := _button(icon + "\n" + caption, Color("ffe18a") if kind == selected else Color("f1e0c4"), Color("593a27"), 13)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	button.custom_minimum_size.y = 54
	button.pressed.connect(func(): topping_selected.emit(kind))
	tools_row.add_child(button)

func _label(text: String, size: int, color: Color, bold := false) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_color", color)
	if bold:
		label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.08))
	return label

func _pill(text: String, color: Color) -> Label:
	var label := _label(text, 12, Color("56392a"), true)
	label.add_theme_stylebox_override("normal", _style(color, color.darkened(0.12), 14, 8))
	return label

func _button(text: String, fill: Color, foreground: Color, size: int) -> Button:
	var button := Button.new()
	button.text = text
	button.add_theme_font_size_override("font_size", size)
	button.add_theme_color_override("font_color", foreground)
	button.add_theme_color_override("font_hover_color", foreground)
	button.add_theme_stylebox_override("normal", _style(fill, fill.darkened(0.16), 15, 7))
	button.add_theme_stylebox_override("hover", _style(fill.lightened(0.06), fill.darkened(0.1), 15, 7))
	button.add_theme_stylebox_override("pressed", _style(fill.darkened(0.1), fill.darkened(0.22), 15, 3))
	return button

func _panel(fill: Color, border: Color, radius: int) -> PanelContainer:
	var panel := PanelContainer.new()
	panel.add_theme_stylebox_override("panel", _style(fill, border, radius, 11))
	return panel

func _style(fill: Color, border: Color, radius: int, padding: int) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(2)
	style.set_corner_radius_all(radius)
	style.set_content_margin_all(padding)
	return style
