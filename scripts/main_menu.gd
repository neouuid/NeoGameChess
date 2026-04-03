extends Node2D

var canvas_layer: CanvasLayer
var menu_panel: VBoxContainer
var game_panel: Control
var board_view: BoardView
var status_label: Label
var turn_label: Label

var game_manager: GameManager

func _ready() -> void:
	_setup_ui()
	game_manager = GameManager.new()
	add_child(game_manager)
	game_manager.set_board_view(board_view)
	game_manager.set_status_label(status_label)
	game_manager.set_turn_label(turn_label)
	_show_menu()

func _setup_ui() -> void:
	canvas_layer = CanvasLayer.new()
	add_child(canvas_layer)

	_create_menu_panel()
	_create_game_panel()

func _create_menu_panel() -> void:
	menu_panel = VBoxContainer.new()
	menu_panel.name = "MenuPanel"
	canvas_layer.add_child(menu_panel)

	menu_panel.anchors_preset = Control.PRESET_CENTER
	menu_panel.offset_left = -150
	menu_panel.offset_top = -200
	menu_panel.offset_right = 150
	menu_panel.offset_bottom = 200
	menu_panel.grow_horizontal = Control.GROW_DIRECTION_BOTH
	menu_panel.grow_vertical = Control.GROW_DIRECTION_BOTH

	var title: Label = Label.new()
	title.text = "国际象棋"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	title.custom_minimum_size.y = 50
	menu_panel.add_child(title)

	var sep1: HSeparator = HSeparator.new()
	menu_panel.add_child(sep1)

	var pvp_btn: Button = Button.new()
	pvp_btn.text = "人人对战"
	pvp_btn.custom_minimum_size.y = 50
	pvp_btn.pressed.connect(_on_pvp_pressed)
	menu_panel.add_child(pvp_btn)

	var pve_white_btn: Button = Button.new()
	pve_white_btn.text = "人机对战 (执白)"
	pve_white_btn.custom_minimum_size.y = 50
	pve_white_btn.pressed.connect(_on_pve_white_pressed)
	menu_panel.add_child(pve_white_btn)

	var pve_black_btn: Button = Button.new()
	pve_black_btn.text = "人机对战 (执黑)"
	pve_black_btn.custom_minimum_size.y = 50
	pve_black_btn.pressed.connect(_on_pve_black_pressed)
	menu_panel.add_child(pve_black_btn)

func _create_game_panel() -> void:
	game_panel = Control.new()
	game_panel.name = "GamePanel"
	game_panel.anchors_preset = Control.PRESET_FULL_RECT
	canvas_layer.add_child(game_panel)

	var top_bar: HBoxContainer = HBoxContainer.new()
	top_bar.anchors_preset = Control.PRESET_TOP_WIDE
	top_bar.offset_bottom = 50
	top_bar.grow_horizontal = Control.GROW_DIRECTION_END
	game_panel.add_child(top_bar)

	var back_btn: Button = Button.new()
	back_btn.text = "返回菜单"
	back_btn.pressed.connect(_on_back_pressed)
	top_bar.add_child(back_btn)

	var sep2: HSeparator = HSeparator.new()
	top_bar.add_child(sep2)

	var reset_btn: Button = Button.new()
	reset_btn.text = "重新开始"
	reset_btn.pressed.connect(_on_reset_pressed)
	top_bar.add_child(reset_btn)

	var sep3: HSeparator = HSeparator.new()
	top_bar.add_child(sep3)

	turn_label = Label.new()
	turn_label.text = "当前回合: 白方"
	turn_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	turn_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	turn_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(turn_label)

	var sep4: HSeparator = HSeparator.new()
	top_bar.add_child(sep4)

	status_label = Label.new()
	status_label.text = ""
	status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	status_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(status_label)

	var board_container: CenterContainer = CenterContainer.new()
	board_container.anchors_preset = Control.PRESET_FULL_RECT
	board_container.offset_top = 60
	board_container.grow_horizontal = Control.GROW_DIRECTION_BOTH
	board_container.grow_vertical = Control.GROW_DIRECTION_BOTH
	game_panel.add_child(board_container)

	board_view = BoardView.new()
	board_view.name = "BoardView"
	board_view.custom_minimum_size = Vector2(480, 480)
	board_container.add_child(board_view)

func _show_menu() -> void:
	menu_panel.visible = true
	game_panel.visible = false

func _show_game() -> void:
	menu_panel.visible = false
	game_panel.visible = true

func _on_pvp_pressed() -> void:
	_show_game()
	game_manager.start_game(ChessConstants.MODE_PVP)

func _on_pve_white_pressed() -> void:
	_show_game()
	game_manager.start_game(ChessConstants.MODE_PVE_BLACK)

func _on_pve_black_pressed() -> void:
	_show_game()
	game_manager.start_game(ChessConstants.MODE_PVE_WHITE)

func _on_back_pressed() -> void:
	_show_menu()

func _on_reset_pressed() -> void:
	game_manager.reset_game()
