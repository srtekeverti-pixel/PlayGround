extends Control

const KITCHEN_SCENE := preload("res://Kitchen.tscn")
const SAVE_PATH := "user://pizza_chaos.cfg"
const GUESTS := [
	{"icon": "👨‍💼", "name": "БИЗНЕСМЕН", "mood": "⌚ Торопится на совещание", "color": Color("4973a2"), "request": "Побыстрее, у меня совещание!"},
	{"icon": "🧑‍🎓", "name": "СТУДЕНТ", "mood": "💸 Считает монетки", "color": Color("7d62a0"), "request": "Можно побольше сыра за те же деньги?"},
	{"icon": "👵", "name": "БАБУШКА", "mood": "💛 Очень добрая", "color": Color("bc6880"), "request": "Внучок, положи от души!"},
	{"icon": "🐈", "name": "КОТ-ВОРОВ", "mood": "😼 Подозрительно щурится", "color": Color("d18b45"), "request": "Мяу. И никаких вопросов."}
]
const INGREDIENTS := ["Сыр", "Пепперони", "Грибы"]
const STEP_DATA := {
	"dough": ["ШАГ 1 · ТЕСТО", "Проведи пальцем кругом по основе.", "🍞 Раскатать тесто"],
	"sauce": ["ШАГ 2 · СОУС", "Удерживай палец и размажь соус по основе.", "🍅 Намазать соус"],
	"toppings": ["ШАГ 3 · ТОППИНГИ", "Выбери ингредиент, затем тапни по пицце.", "🔥 В печь"],
	"oven": ["ШАГ 4 · ПЕЧЬ", "Запусти таймер и достань вовремя!", "🔥 Поставить в печь"],
	"cut": ["ШАГ 5 · НАРЕЗКА", "Сделай 3 свайпа по пицце.", "🔪 Нарезать 6 кусочков"],
	"box": ["ШАГ 6 · УПАКОВКА", "Упакуй горячую пиццу.", "📦 В коробку"],
	"serve": ["ЗАКАЗ ГОТОВ", "Тапни, чтобы вручить заказ клиенту.", "🔔 Отдать заказ!"]
}

var ui: Control
var kitchen: Node3D
var current_step := "dough"
var money := 0
var day := 1
var day_served := 0
var served_total := 0
var helper_hired := false
var customer: Dictionary = {}
var recipe: Array[String] = []
var selected_topping := ""
var placed_toppings: Array[String] = []
var roll_progress := 0.0
var sauce_progress := 0.0
var cut_count := 0
var bake_started := 0.0
var bake_elapsed := 0.0
var bake_quality := ""
var touching := false
var last_point := Vector2.ZERO
var gesture_distance := 0.0
var last_angle := 0.0
var save_config := ConfigFile.new()

func _ready() -> void:
	randomize()
	ui = load("res://UI.tscn").instantiate()
	add_child(ui)
	ui.start_pressed.connect(_start_pressed)
	ui.action_pressed.connect(_on_action)
	ui.topping_selected.connect(_on_topping_selected)
	ui.help_pressed.connect(func(): ui.show_help())
	_load_progress()
	kitchen = KITCHEN_SCENE.instantiate()
	ui.get_viewport_3d().add_child(kitchen)
	_next_customer()
	ui.show_intro()

func _process(_delta: float) -> void:
	if current_step == "oven" and bake_started > 0.0:
		bake_elapsed = Time.get_ticks_msec() / 1000.0 - bake_started
		var burned := bake_elapsed > 8.0
		ui.set_timer(bake_elapsed, burned)
		if bake_elapsed > 8.0:
			bake_quality = "burnt"
			ui.action_button.text = "🔥 ДОСТАВАЙ СКОРЕЕ!"
		else:
			ui.action_button.text = "🍕 Достать пиццу!"

func _start_pressed() -> void:
	_refresh_stats()
	_refresh_step()

func _load_progress() -> void:
	var err := save_config.load(SAVE_PATH)
	if err == OK:
		money = int(save_config.get_value("progress", "money", 0))
		day = int(save_config.get_value("progress", "day", 1))
		served_total = int(save_config.get_value("progress", "served", 0))
		helper_hired = bool(save_config.get_value("progress", "helper", false))

func _save_progress() -> void:
	save_config.set_value("progress", "money", money)
	save_config.set_value("progress", "day", day)
	save_config.set_value("progress", "served", served_total)
	save_config.set_value("progress", "helper", helper_hired)
	save_config.save(SAVE_PATH)

func _refresh_stats() -> void:
	ui.set_stats(money, day, day_served)

func _refresh_step() -> void:
	var data: Array = STEP_DATA[current_step]
	ui.set_step(data[0], data[1], data[2], selected_topping)
	_refresh_stats()

func _next_customer() -> void:
	customer = GUESTS.pick_random()
	var chosen := INGREDIENTS.duplicate()
	chosen.shuffle()
	recipe = [chosen[0], chosen[1]]
	placed_toppings.clear()
	selected_topping = ""
	roll_progress = 0.0
	sauce_progress = 0.0
	cut_count = 0
	bake_started = 0.0
	bake_elapsed = 0.0
	bake_quality = ""
	current_step = "dough"
	kitchen.reset_pizza()
	kitchen.set_customer(customer.icon, customer.color)
	var quirky := ""
	if randf() < 0.28:
		quirky = "\nСрочно! Ананас и кот! 🐈" if randf() < 0.5 else "\nБез сыра… но с двойным сыром!"
	var order := "%s\n🍕 %s и %s%s" % [customer.request, recipe[0].to_lower(), recipe[1].to_lower(), quirky]
	ui.set_customer(customer.icon, customer.name, order, customer.mood)
	_refresh_step()

func _on_action() -> void:
	match current_step:
		"dough":
			if roll_progress < 0.3:
				ui.show_toast("Покрути пальцем по кругу! 🌀")
			else:
				current_step = "sauce"
				_refresh_step()
		"sauce":
			if sauce_progress < 90.0:
				ui.show_toast("Размажь соус по всей основе! 🍅")
			else:
				current_step = "toppings"
				_refresh_step()
		"toppings":
			if placed_toppings.size() < recipe.size():
				ui.show_toast("Добавь ещё %d топпинга!" % (recipe.size() - placed_toppings.size()))
			else:
				current_step = "oven"
				bake_started = 0.0
				_refresh_step()
		"oven":
			if bake_started <= 0.0:
				bake_started = Time.get_ticks_msec() / 1000.0
				ui.show_toast("Пицца в печи! Достань через 3–8 секунд 🔥")
				ui.action_button.text = "🍕 Достать пиццу!"
			else:
				_take_pizza_out()
		"cut":
			if cut_count < 3:
				ui.show_toast("Шеф ловко дорезал пиццу! 🔪")
			cut_count = 3
			current_step = "box"
			_refresh_step()
		"box":
			current_step = "serve"
			_refresh_step()
		"serve":
			_serve_order()

func _take_pizza_out() -> void:
	bake_elapsed = Time.get_ticks_msec() / 1000.0 - bake_started
	if bake_elapsed < 2.5:
		bake_quality = "raw"
	elif bake_elapsed <= 8.0:
		bake_quality = "perfect"
	else:
		bake_quality = "burnt"
	bake_started = 0.0
	current_step = "cut"
	_refresh_step()
	match bake_quality:
		"perfect": ui.show_toast("Идеально! ✨")
		"raw": ui.show_toast("Сырая! В следующий раз подержи дольше.")
		"burnt": ui.show_toast("Подгорела! Угольная корочка…")

func _serve_order() -> void:
	var recipe_ok := true
	for item in recipe:
		if not placed_toppings.has(item):
			recipe_ok = false
	var quality := "Идеально!" if bake_quality == "perfect" and recipe_ok else "Сгорело!" if bake_quality == "burnt" else "Сырое!" if bake_quality == "raw" else "Неплохо!"
	var base_pay := 16 if bake_quality == "perfect" else 5 if bake_quality == "burnt" else 8 if bake_quality == "raw" else 11
	var tip := randi_range(4, 10) if bake_quality == "perfect" and recipe_ok else 0
	var cat_theft := customer.name == "КОТ-ВОРОВ" and randf() < 0.5
	var total := base_pay + tip - (3 if cat_theft else 0)
	money += total
	day_served += 1
	served_total += 1
	_save_progress()
	_refresh_stats()
	var line := "Заказ принят!  +%d монет · чаевые %d 🪙" % [total, tip]
	if cat_theft:
		line += "\nКот стащил пепперони — минус 3 монеты! 😼"
	ui.show_result(quality, "%s\n%s\n\n%s" % [customer.name, line, "Отличная смена!" if day_served >= 5 else "Клиент уже ждёт следующий заказ!"], "ДАЛЬШЕ →", func():
		if day_served >= 5:
			_end_day()
		else:
			_next_customer()
	)

func _end_day() -> void:
	var bonus := ""
	if money >= 35 and not helper_hired:
		money -= 35
		helper_hired = true
		bonus = "\n\n🧑‍🍳 Помощник нанят за 35 монет! Он ускорит работу в следующие дни."
	day += 1
	day_served = 0
	_save_progress()
	_refresh_stats()
	ui.show_result("СМЕНА ОКОНЧЕНА! 🎉", "Ты обслужил 5 клиентов!\nВсего заработано: %d монет.%s\n\nГотовься к новому дню!" % [money, bonus], "НАЧАТЬ ДЕНЬ %d" % day, func(): _next_customer())

func _on_topping_selected(kind: String) -> void:
	selected_topping = kind
	_refresh_step()
	ui.show_toast("Выбрано: " + kind + " — тапни по пицце!")

func _input(event: InputEvent) -> void:
	if current_step == "dough" or current_step == "sauce" or current_step == "toppings" or current_step == "cut":
		if event is InputEventScreenTouch:
			if event.pressed:
				_begin_gesture(event.position)
			else:
				_end_gesture(event.position)
		elif event is InputEventScreenDrag:
			_move_gesture(event.position)
		elif event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				_begin_gesture(event.position)
			else:
				_end_gesture(event.position)
		elif event is InputEventMouseMotion and Input.is_mouse_button_pressed(MOUSE_BUTTON_LEFT):
			_move_gesture(event.position)

func _begin_gesture(screen_position: Vector2) -> void:
	var rect: Rect2 = ui.viewport_container.get_global_rect()
	if not rect.has_point(screen_position):
		return
	touching = true
	last_point = _to_viewport(screen_position, rect)
	gesture_distance = 0.0
	last_angle = _pizza_angle(last_point)
	if current_step == "sauce" and _inside_pizza(last_point):
		sauce_progress += 8.0
		kitchen.pizza.add_sauce_swirl()
		_refresh_step()
	elif current_step == "toppings" and selected_topping != "":
		_place_topping(last_point, rect)

func _move_gesture(screen_position: Vector2) -> void:
	if not touching:
		return
	var rect: Rect2 = ui.viewport_container.get_global_rect()
	var point := _to_viewport(screen_position, rect)
	var distance := point.distance_to(last_point)
	gesture_distance += distance
	if current_step == "dough":
		if _inside_pizza(point):
			var angle := _pizza_angle(point)
			var change := absf(angle - last_angle)
			if change > PI:
				change = TAU - change
			roll_progress += change
			last_angle = angle
			if roll_progress >= 0.3:
				ui.hint_label.text = "ТЕСТО РАСКАТАНО · нажми продолжить 🍞"
	elif current_step == "sauce" and _inside_pizza(point):
		sauce_progress += distance * 0.9
		kitchen.pizza.add_sauce_swirl()
		if sauce_progress >= 90:
			ui.hint_label.text = "СОУС РАЗМАЗАН · отлично! 🍅"
	elif current_step == "cut" and gesture_distance > 55.0:
		cut_count = mini(3, cut_count + 1)
		gesture_distance = 0.0
		ui.show_toast("Надрез %d / 3 🔪" % cut_count)
	last_point = point

func _end_gesture(screen_position: Vector2) -> void:
	if not touching:
		return
	var rect: Rect2 = ui.viewport_container.get_global_rect()
	var point := _to_viewport(screen_position, rect)
	if current_step == "toppings" and selected_topping != "":
		_place_topping(point, rect)
	elif current_step == "cut" and gesture_distance > 55.0:
		cut_count = mini(3, cut_count + 1)
		ui.show_toast("Надрез %d / 3 🔪" % cut_count)
	touching = false
	_refresh_stats()

func _place_topping(point: Vector2, rect: Rect2) -> void:
	var vp_size := Vector2(ui.get_viewport_3d().size)
	var world_point: Variant = kitchen.pizza_point(point, vp_size)
	if world_point == null:
		return
	if placed_toppings.size() >= recipe.size():
		ui.show_toast("Заказ уже украшен! Отправляй в печь 🔥")
		return
	placed_toppings.append(selected_topping)
	kitchen.drop_topping(selected_topping, world_point)
	ui.show_toast("%s падает на пиццу!" % selected_topping)

func _to_viewport(screen_position: Vector2, rect: Rect2) -> Vector2:
	var local := screen_position - rect.position
	return Vector2(local.x * float(ui.get_viewport_3d().size.x) / rect.size.x, local.y * float(ui.get_viewport_3d().size.y) / rect.size.y)

func _inside_pizza(point: Vector2) -> bool:
	var size := Vector2(ui.get_viewport_3d().size)
	var centered := Vector2((point.x - size.x * 0.5) / (size.x * 0.34), (point.y - size.y * 0.59) / (size.y * 0.24))
	return centered.length() < 1.25

func _pizza_angle(point: Vector2) -> float:
	var size := Vector2(ui.get_viewport_3d().size)
	return atan2((point.y - size.y * 0.59) / (size.y * 0.24), (point.x - size.x * 0.5) / (size.x * 0.34))
