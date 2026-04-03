extends Node

class_name GameManager

signal game_state_changed(state: int)
signal player_switched(color: int)

var board: ChessBoard = ChessBoard.new()
var game_mode: int = ChessConstants.MODE_PVP
var ai: ChessAI = null
var selected_square: Vector2i = Vector2i(-1, -1)
var legal_moves: Array[ChessMove] = []
var last_move: ChessMove = null

var board_view: BoardView = null
var status_label: Label = null
var turn_label: Label = null

func _ready() -> void:
	board.init()

func set_board_view(view: BoardView) -> void:
	board_view = view
	board_view.set_board(board)
	board_view.square_clicked.connect(_on_square_clicked)

func set_status_label(label: Label) -> void:
	status_label = label

func set_turn_label(label: Label) -> void:
	turn_label = label

func start_game(mode: int) -> void:
	game_mode = mode
	board.init()
	selected_square = Vector2i(-1, -1)
	legal_moves.clear()
	last_move = null

	if game_mode == ChessConstants.MODE_PVE_BLACK:
		ai = ChessAI.new()
		ai.init(ChessConstants.COLOR_BLACK)
	elif game_mode == ChessConstants.MODE_PVE_WHITE:
		ai = ChessAI.new()
		ai.init(ChessConstants.COLOR_WHITE)
	else:
		ai = null

	_update_ui()
	_try_ai_move()

func reset_game() -> void:
	start_game(game_mode)

func _on_square_clicked(x: int, y: int) -> void:
	if board.get_game_state() == ChessConstants.STATE_CHECKMATE or board.get_game_state() == ChessConstants.STATE_STALEMATE:
		return

	if board.get_game_state() == ChessConstants.STATE_PROMOTION:
		return

	var current_player: int = board.get_current_player()
	if game_mode != ChessConstants.MODE_PVP:
		if ai and current_player == ai._color:
			return

	var piece: ChessPiece = board.get_piece(x, y)

	if selected_square.x != -1:
		var move: ChessMove = _find_move(x, y)
		if move:
			_make_move(move)
		elif piece.type != ChessConstants.PIECE_NONE and piece.color == current_player:
			_select_square(x, y)
		else:
			_clear_selection()
	else:
		if piece.type != ChessConstants.PIECE_NONE and piece.color == current_player:
			_select_square(x, y)

func _select_square(x: int, y: int) -> void:
	selected_square = Vector2i(x, y)
	legal_moves = board.get_legal_moves(x, y)

	if board_view:
		board_view.set_selected_square(x, y)
		board_view.set_highlighted_moves(legal_moves)

func _clear_selection() -> void:
	selected_square = Vector2i(-1, -1)
	legal_moves.clear()

	if board_view:
		board_view.clear_selection()

func _find_move(to_x: int, to_y: int) -> ChessMove:
	for move in legal_moves:
		if move.to_x == to_x and move.to_y == to_y:
			return move
	return null

func _make_move(move: ChessMove) -> void:
	if move.is_promotion:
		_show_promotion_dialog(move)
		return

	_complete_move(move)

func _complete_move(move: ChessMove) -> void:
	board.make_move(move)
	last_move = move
	_clear_selection()

	if board_view:
		board_view.set_last_move(last_move)

	_update_ui()
	_try_ai_move()

func _try_ai_move() -> void:
	if not ai:
		return

	var current_player: int = board.get_current_player()
	var state: int = board.get_game_state()

	if state == ChessConstants.STATE_CHECKMATE or state == ChessConstants.STATE_STALEMATE:
		return

	if current_player == ai._color:
		await get_tree().process_frame
		await get_tree().create_timer(0.3).timeout

		var ai_move: ChessMove = ai.get_best_move(board, 3)
		if ai_move:
			if ai_move.is_promotion:
				ai_move.promotion_type = ChessConstants.PIECE_QUEEN
			_complete_move(ai_move)

func _show_promotion_dialog(move: ChessMove) -> void:
	board.set_game_state(ChessConstants.STATE_PROMOTION)

	var dialog: AcceptDialog = AcceptDialog.new()
	dialog.title = "选择升变棋子"
	dialog.unresizable = true

	var hbox: HBoxContainer = HBoxContainer.new()
	dialog.add_child(hbox)

	var types: Array[int] = [ChessConstants.PIECE_QUEEN, ChessConstants.PIECE_ROOK, ChessConstants.PIECE_BISHOP, ChessConstants.PIECE_KNIGHT]
	var names: Array[String] = ["后", "车", "象", "马"]

	for i in range(types.size()):
		var btn: Button = Button.new()
		btn.text = names[i]
		btn.custom_minimum_size = Vector2(60, 40)
		btn.pressed.connect(_on_promotion_selected.bind(types[i], move, dialog))
		hbox.add_child(btn)

	dialog.canceled.connect(_on_promotion_cancelled.bind(move, dialog))

	add_child(dialog)
	dialog.popup_centered()

func _on_promotion_selected(piece_type: int, move: ChessMove, dialog: AcceptDialog) -> void:
	move.promotion_type = piece_type
	dialog.queue_free()
	_complete_move(move)

func _on_promotion_cancelled(move: ChessMove, dialog: AcceptDialog) -> void:
	dialog.queue_free()
	board.set_game_state(ChessConstants.STATE_PLAYING)

func _update_ui() -> void:
	var state: int = board.get_game_state()
	var current_player: int = board.get_current_player()

	if turn_label:
		var color_name: String = "白方" if current_player == ChessConstants.COLOR_WHITE else "黑方"
		turn_label.text = "当前回合: " + color_name

	if status_label:
		match state:
			ChessConstants.STATE_PLAYING:
				status_label.text = ""
			ChessConstants.STATE_CHECK:
				status_label.text = "将军!"
			ChessConstants.STATE_CHECKMATE:
				var winner: String = "黑方" if current_player == ChessConstants.COLOR_WHITE else "白方"
				status_label.text = "将死! " + winner + " 获胜!"
			ChessConstants.STATE_STALEMATE:
				status_label.text = "和棋 (无子可动)"
			ChessConstants.STATE_PROMOTION:
				status_label.text = "选择升变棋子"

	game_state_changed.emit(state)
	player_switched.emit(current_player)
