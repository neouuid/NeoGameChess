extends Node2D

class_name MainGame

# 常量定义
const PIECE_NONE: int = 0
const PIECE_KING: int = 1
const PIECE_QUEEN: int = 2
const PIECE_ROOK: int = 3
const PIECE_BISHOP: int = 4
const PIECE_KNIGHT: int = 5
const PIECE_PAWN: int = 6

const COLOR_WHITE: int = 0
const COLOR_BLACK: int = 1

const MODE_PVP: int = 0
const MODE_PVE_WHITE: int = 1
const MODE_PVE_BLACK: int = 2

const STATE_MENU: int = 0
const STATE_PLAYING: int = 1
const STATE_CHECK: int = 2
const STATE_CHECKMATE: int = 3
const STATE_STALEMATE: int = 4
const STATE_PROMOTION: int = 5

const BOARD_SIZE: int = 8

const COLOR_LIGHT: Color = Color(0.93, 0.82, 0.65)
const COLOR_DARK: Color = Color(0.65, 0.46, 0.32)
const COLOR_HIGHLIGHT: Color = Color(0.2, 0.8, 0.2, 0.5)
const COLOR_SELECTED: Color = Color(0.8, 0.8, 0.2, 0.5)
const COLOR_CHECK: Color = Color(1.0, 0.2, 0.2, 0.5)
const COLOR_MOVE: Color = Color(0.3, 0.5, 0.9, 0.4)

# 棋子类
class Piece extends RefCounted:
	var type: int = PIECE_NONE
	var color: int = COLOR_WHITE
	var has_moved: bool = false

	func init_piece(p_type: int = PIECE_NONE, p_color: int = COLOR_WHITE) -> void:
		type = p_type
		color = p_color
		has_moved = false

	func copy_piece() -> Piece:
		var p: Piece = Piece.new()
		p.type = type
		p.color = color
		p.has_moved = has_moved
		return p

# 移动类
class Move extends RefCounted:
	var from_x: int = 0
	var from_y: int = 0
	var to_x: int = 0
	var to_y: int = 0
	var captured_piece: Piece = null
	var is_castle_kingside: bool = false
	var is_castle_queenside: bool = false
	var is_en_passant: bool = false
	var is_promotion: bool = false
	var promotion_type: int = PIECE_QUEEN

	func init_move(fx: int = 0, fy: int = 0, tx: int = 0, ty: int = 0) -> void:
		from_x = fx
		from_y = fy
		to_x = tx
		to_y = ty

	func copy_move() -> Move:
		var m: Move = Move.new()
		m.from_x = from_x
		m.from_y = from_y
		m.to_x = to_x
		m.to_y = to_y
		m.captured_piece = captured_piece
		m.is_castle_kingside = is_castle_kingside
		m.is_castle_queenside = is_castle_queenside
		m.is_en_passant = is_en_passant
		m.is_promotion = is_promotion
		m.promotion_type = promotion_type
		return m

# 棋盘类
class GameChessBoard extends RefCounted:
	var board: Array = []
	var current_player: int = COLOR_WHITE
	var move_history: Array[Move] = []
	var en_passant_target: Vector2i = Vector2i(-1, -1)
	var castling_rights: Dictionary = {}
	var halfmove_clock: int = 0
	var fullmove_number: int = 1

	func init_board() -> void:
		_reset_board()
		_init_castling_rights()

	func _reset_board() -> void:
		board = []
		for y in range(BOARD_SIZE):
			var row: Array[Piece] = []
			for x in range(BOARD_SIZE):
				row.append(Piece.new())
			board.append(row)
		_setup_pieces()
		current_player = COLOR_WHITE
		move_history = []
		en_passant_target = Vector2i(-1, -1)
		halfmove_clock = 0
		fullmove_number = 1

	func _init_castling_rights() -> void:
		castling_rights = {
			"white_kingside": true,
			"white_queenside": true,
			"black_kingside": true,
			"black_queenside": true
		}

	func _setup_pieces() -> void:
		var back_row: Array[int] = [
			PIECE_ROOK, PIECE_KNIGHT, PIECE_BISHOP, PIECE_QUEEN,
			PIECE_KING, PIECE_BISHOP, PIECE_KNIGHT, PIECE_ROOK
		]
		for x in range(BOARD_SIZE):
			var p0: Piece = Piece.new()
			p0.init_piece(back_row[x], COLOR_BLACK)
			board[0][x] = p0
			var p1: Piece = Piece.new()
			p1.init_piece(PIECE_PAWN, COLOR_BLACK)
			board[1][x] = p1
			var p6: Piece = Piece.new()
			p6.init_piece(PIECE_PAWN, COLOR_WHITE)
			board[6][x] = p6
			var p7: Piece = Piece.new()
			p7.init_piece(back_row[x], COLOR_WHITE)
			board[7][x] = p7

	func get_piece(x: int, y: int) -> Piece:
		if x < 0 or x >= BOARD_SIZE or y < 0 or y >= BOARD_SIZE:
			return Piece.new()
		return board[y][x]

	func set_piece(x: int, y: int, piece: Piece) -> void:
		if x >= 0 and x < BOARD_SIZE and y >= 0 and y < BOARD_SIZE:
			board[y][x] = piece

	func is_in_bounds(x: int, y: int) -> bool:
		return x >= 0 and x < BOARD_SIZE and y >= 0 and y < BOARD_SIZE

	func is_square_attacked(x: int, y: int, by_color: int) -> bool:
		for fy in range(BOARD_SIZE):
			for fx in range(BOARD_SIZE):
				var piece: Piece = board[fy][fx]
				if piece.type != PIECE_NONE and piece.color == by_color:
					var moves: Array[Move] = get_pseudo_legal_moves(fx, fy)
					for move: Move in moves:
						if move.to_x == x and move.to_y == y:
							return true
		return false

	func is_in_check(color: int) -> bool:
		var king_pos: Vector2i = _find_king(color)
		if king_pos.x == -1:
			return false
		var enemy_color: int = COLOR_BLACK if color == COLOR_WHITE else COLOR_WHITE
		return is_square_attacked(king_pos.x, king_pos.y, enemy_color)

	func _find_king(color: int) -> Vector2i:
		for y in range(BOARD_SIZE):
			for x in range(BOARD_SIZE):
				var piece: Piece = board[y][x]
				if piece.type == PIECE_KING and piece.color == color:
					return Vector2i(x, y)
		return Vector2i(-1, -1)

	func get_pseudo_legal_moves(x: int, y: int) -> Array[Move]:
		var moves: Array[Move] = []
		var piece: Piece = board[y][x]
		if piece.type == PIECE_NONE:
			return moves
		match piece.type:
			PIECE_PAWN:
				_add_pawn_moves(moves, x, y, piece.color)
			PIECE_KNIGHT:
				_add_knight_moves(moves, x, y, piece.color)
			PIECE_BISHOP:
				var dirs1: Array = [[1, 1], [1, -1], [-1, 1], [-1, -1]]
				_add_sliding_moves(moves, x, y, piece.color, dirs1)
			PIECE_ROOK:
				var dirs2: Array = [[1, 0], [-1, 0], [0, 1], [0, -1]]
				_add_sliding_moves(moves, x, y, piece.color, dirs2)
			PIECE_QUEEN:
				var dirs3: Array = [[1, 1], [1, -1], [-1, 1], [-1, -1], [1, 0], [-1, 0], [0, 1], [0, -1]]
				_add_sliding_moves(moves, x, y, piece.color, dirs3)
			PIECE_KING:
				_add_king_moves(moves, x, y, piece.color)
		return moves

	func _add_pawn_moves(moves: Array[Move], x: int, y: int, color: int) -> void:
		var direction: int = -1 if color == COLOR_WHITE else 1
		var start_row: int = 6 if color == COLOR_WHITE else 1
		var promotion_row: int = 0 if color == COLOR_WHITE else 7
		var new_y: int = y + direction
		if is_in_bounds(x, new_y) and board[new_y][x].type == PIECE_NONE:
			if new_y == promotion_row:
				for prom_type: int in [PIECE_QUEEN, PIECE_ROOK, PIECE_BISHOP, PIECE_KNIGHT]:
					var move: Move = Move.new()
					move.init_move(x, y, x, new_y)
					move.is_promotion = true
					move.promotion_type = prom_type
					moves.append(move)
			else:
				var m1: Move = Move.new()
				m1.init_move(x, y, x, new_y)
				moves.append(m1)
			if y == start_row:
				new_y = y + 2 * direction
				if is_in_bounds(x, new_y) and board[new_y][x].type == PIECE_NONE:
					var m2: Move = Move.new()
					m2.init_move(x, y, x, new_y)
					moves.append(m2)
		for dx: int in [-1, 1]:
			new_y = y + direction
			var new_x: int = x + dx
			if is_in_bounds(new_x, new_y):
				var target: Piece = board[new_y][new_x]
				if target.type != PIECE_NONE and target.color != color:
					if new_y == promotion_row:
						for prom_type: int in [PIECE_QUEEN, PIECE_ROOK, PIECE_BISHOP, PIECE_KNIGHT]:
							var move: Move = Move.new()
							move.init_move(x, y, new_x, new_y)
							move.captured_piece = target
							move.is_promotion = true
							move.promotion_type = prom_type
							moves.append(move)
					else:
						var move: Move = Move.new()
						move.init_move(x, y, new_x, new_y)
						move.captured_piece = target
						moves.append(move)
		if en_passant_target.x != -1:
			for dx: int in [-1, 1]:
				new_y = y + direction
				var new_x: int = x + dx
				if new_x == en_passant_target.x and new_y == en_passant_target.y:
					var move: Move = Move.new()
					move.init_move(x, y, new_x, new_y)
					move.is_en_passant = true
					move.captured_piece = board[y][new_x]
					moves.append(move)

	func _add_knight_moves(moves: Array[Move], x: int, y: int, color: int) -> void:
		var offsets: Array[Vector2i] = [
			Vector2i(1, 2), Vector2i(1, -2), Vector2i(-1, 2), Vector2i(-1, -2),
			Vector2i(2, 1), Vector2i(2, -1), Vector2i(-2, 1), Vector2i(-2, -1)
		]
		for offset: Vector2i in offsets:
			var nx: int = x + offset.x
			var ny: int = y + offset.y
			if is_in_bounds(nx, ny):
				var target: Piece = board[ny][nx]
				if target.type == PIECE_NONE or target.color != color:
					var move: Move = Move.new()
					move.init_move(x, y, nx, ny)
					if target.type != PIECE_NONE:
						move.captured_piece = target
					moves.append(move)

	func _add_sliding_moves(moves: Array[Move], x: int, y: int, color: int, directions: Array) -> void:
		for dir: Variant in directions:
			var dx: int = dir[0]
			var dy: int = dir[1]
			var nx: int = x + dx
			var ny: int = y + dy
			while is_in_bounds(nx, ny):
				var target: Piece = board[ny][nx]
				if target.type == PIECE_NONE:
					var m: Move = Move.new()
					m.init_move(x, y, nx, ny)
					moves.append(m)
				else:
					if target.color != color:
						var move: Move = Move.new()
						move.init_move(x, y, nx, ny)
						move.captured_piece = target
						moves.append(move)
					break
				nx += dx
				ny += dy

	func _add_king_moves(moves: Array[Move], x: int, y: int, color: int) -> void:
		for dx: int in [-1, 0, 1]:
			for dy: int in [-1, 0, 1]:
				if dx == 0 and dy == 0:
					continue
				var nx: int = x + dx
				var ny: int = y + dy
				if is_in_bounds(nx, ny):
					var target: Piece = board[ny][nx]
					if target.type == PIECE_NONE or target.color != color:
						var move: Move = Move.new()
						move.init_move(x, y, nx, ny)
						if target.type != PIECE_NONE:
							move.captured_piece = target
						moves.append(move)
		var king_side: String = "white_kingside" if color == COLOR_WHITE else "black_kingside"
		var queen_side: String = "white_queenside" if color == COLOR_WHITE else "black_queenside"
		var king_row: int = 7 if color == COLOR_WHITE else 0
		if castling_rights.get(king_side, false):
			if board[king_row][5].type == PIECE_NONE and board[king_row][6].type == PIECE_NONE:
				var enemy_color: int = COLOR_BLACK if color == COLOR_WHITE else COLOR_WHITE
				if not is_square_attacked(4, king_row, enemy_color) and not is_square_attacked(5, king_row, enemy_color) and not is_square_attacked(6, king_row, enemy_color):
					var move: Move = Move.new()
					move.init_move(4, king_row, 6, king_row)
					move.is_castle_kingside = true
					moves.append(move)
		if castling_rights.get(queen_side, false):
			if board[king_row][1].type == PIECE_NONE and board[king_row][2].type == PIECE_NONE and board[king_row][3].type == PIECE_NONE:
				var enemy_color: int = COLOR_BLACK if color == COLOR_WHITE else COLOR_WHITE
				if not is_square_attacked(4, king_row, enemy_color) and not is_square_attacked(3, king_row, enemy_color) and not is_square_attacked(2, king_row, enemy_color):
					var move: Move = Move.new()
					move.init_move(4, king_row, 2, king_row)
					move.is_castle_queenside = true
					moves.append(move)

	func get_legal_moves(x: int, y: int) -> Array[Move]:
		var pseudo_moves: Array[Move] = get_pseudo_legal_moves(x, y)
		var legal_moves: Array[Move] = []
		for move: Move in pseudo_moves:
			if _is_move_legal(move):
				legal_moves.append(move)
		return legal_moves

	func _is_move_legal(move: Move) -> bool:
		var piece: Piece = board[move.from_y][move.from_x]
		var original_color: int = piece.color
		var saved_state: Dictionary = _save_state()
		_make_move_internal(move)
		var legal: bool = not is_in_check(original_color)
		_restore_state(saved_state)
		return legal

	func _save_state() -> Dictionary:
		var state: Dictionary = {}
		state["board"] = []
		for y in range(BOARD_SIZE):
			var row: Array[Piece] = []
			for x in range(BOARD_SIZE):
				row.append(board[y][x].copy_piece())
			state["board"].append(row)
		state["en_passant"] = en_passant_target
		state["castling"] = castling_rights.duplicate()
		state["halfmove"] = halfmove_clock
		state["fullmove"] = fullmove_number
		return state

	func _restore_state(state: Dictionary) -> void:
		board = state["board"]
		en_passant_target = state["en_passant"]
		castling_rights = state["castling"]
		halfmove_clock = state["halfmove"]
		fullmove_number = state["fullmove"]

	func make_move(move: Move) -> void:
		_make_move_internal(move)
		move_history.append(move.copy_move())
		if current_player == COLOR_BLACK:
			fullmove_number += 1
		current_player = COLOR_BLACK if current_player == COLOR_WHITE else COLOR_WHITE

	func _make_move_internal(move: Move) -> void:
		var piece: Piece = board[move.from_y][move.from_x]
		var captured: Piece = board[move.to_y][move.to_x]
		if piece.type == PIECE_PAWN or captured.type != PIECE_NONE:
			halfmove_clock = 0
		else:
			halfmove_clock += 1
		en_passant_target = Vector2i(-1, -1)
		if piece.type == PIECE_PAWN and abs(move.to_y - move.from_y) == 2:
			var ep_y: int = (move.from_y + move.to_y) / 2
			en_passant_target = Vector2i(move.from_x, ep_y)
		if move.is_en_passant:
			board[move.from_y][move.to_x] = Piece.new()
		if move.is_castle_kingside:
			var rook: Piece = board[move.from_y][7]
			board[move.from_y][5] = rook
			board[move.from_y][7] = Piece.new()
			rook.has_moved = true
		if move.is_castle_queenside:
			var rook: Piece = board[move.from_y][0]
			board[move.from_y][3] = rook
			board[move.from_y][0] = Piece.new()
			rook.has_moved = true
		board[move.to_y][move.to_x] = piece
		board[move.from_y][move.from_x] = Piece.new()
		piece.has_moved = true
		if move.is_promotion:
			piece.type = move.promotion_type
		if piece.type == PIECE_KING:
			if piece.color == COLOR_WHITE:
				castling_rights["white_kingside"] = false
				castling_rights["white_queenside"] = false
			else:
				castling_rights["black_kingside"] = false
				castling_rights["black_queenside"] = false
		if piece.type == PIECE_ROOK:
			if piece.color == COLOR_WHITE:
				if move.from_x == 0 and move.from_y == 7:
					castling_rights["white_queenside"] = false
				if move.from_x == 7 and move.from_y == 7:
					castling_rights["white_kingside"] = false
			else:
				if move.from_x == 0 and move.from_y == 0:
					castling_rights["black_queenside"] = false
				if move.from_x == 7 and move.from_y == 0:
					castling_rights["black_kingside"] = false

	func get_all_legal_moves(color: int) -> Array[Move]:
		var all_moves: Array[Move] = []
		for y in range(BOARD_SIZE):
			for x in range(BOARD_SIZE):
				var piece: Piece = board[y][x]
				if piece.type != PIECE_NONE and piece.color == color:
					all_moves.append_array(get_legal_moves(x, y))
		return all_moves

	func is_checkmate(color: int) -> bool:
		if not is_in_check(color):
			return false
		return get_all_legal_moves(color).is_empty()

	func is_stalemate(color: int) -> bool:
		if is_in_check(color):
			return false
		return get_all_legal_moves(color).is_empty()

	func copy_board() -> GameChessBoard:
		var new_board: GameChessBoard = GameChessBoard.new()
		new_board.board = []
		for y in range(BOARD_SIZE):
			var row: Array[Piece] = []
			for x in range(BOARD_SIZE):
				row.append(board[y][x].copy_piece())
			new_board.board.append(row)
		new_board.current_player = current_player
		new_board.en_passant_target = en_passant_target
		new_board.castling_rights = castling_rights.duplicate()
		new_board.halfmove_clock = halfmove_clock
		new_board.fullmove_number = fullmove_number
		for move: Move in move_history:
			new_board.move_history.append(move.copy_move())
		return new_board

# AI类
class GameChessAI extends RefCounted:
	var ai_board: GameChessBoard
	var ai_color: int
	var depth: int

	const PIECE_VALUES: Dictionary = {
		PIECE_PAWN: 100,
		PIECE_KNIGHT: 320,
		PIECE_BISHOP: 330,
		PIECE_ROOK: 500,
		PIECE_QUEEN: 900,
		PIECE_KING: 20000
	}

	func init_ai(p_board: GameChessBoard, p_color: int, p_depth: int = 3) -> void:
		ai_board = p_board
		ai_color = p_color
		depth = p_depth

	func get_best_move() -> Move:
		var moves: Array[Move] = ai_board.get_all_legal_moves(ai_color)
		if moves.is_empty():
			return null
		var best_move: Move = moves[0]
		var best_score: int = -1000000
		for move: Move in moves:
			var new_board: GameChessBoard = ai_board.copy_board()
			new_board.make_move(move)
			var score: int = _minimax(new_board, depth - 1, -1000000, 1000000, false)
			if score > best_score:
				best_score = score
				best_move = move
		return best_move

	func _minimax(node: GameChessBoard, depth: int, alpha: int, beta: int, maximizing: bool) -> int:
		if depth == 0:
			return _evaluate_board(node)
		var current_color: int = node.current_player
		var moves: Array[Move] = node.get_all_legal_moves(current_color)
		if moves.is_empty():
			if node.is_checkmate(current_color):
				var depth_val: int = depth if maximizing else -depth
				return -99999 + depth_val
			return 0
		if maximizing:
			var max_eval: int = -1000000
			for move: Move in moves:
				var new_board: GameChessBoard = node.copy_board()
				new_board.make_move(move)
				var eval: int = _minimax(new_board, depth - 1, alpha, beta, false)
				max_eval = max(max_eval, eval)
				alpha = max(alpha, eval)
				if beta <= alpha:
					break
			return max_eval
		else:
			var min_eval: int = 1000000
			for move: Move in moves:
				var new_board: GameChessBoard = node.copy_board()
				new_board.make_move(move)
				var eval: int = _minimax(new_board, depth - 1, alpha, beta, true)
				min_eval = min(min_eval, eval)
				beta = min(beta, eval)
				if beta <= alpha:
					break
			return min_eval

	func _evaluate_board(node: GameChessBoard) -> int:
		var score: int = 0
		for y in range(BOARD_SIZE):
			for x in range(BOARD_SIZE):
				var piece: Piece = node.board[y][x]
				if piece.type != PIECE_NONE:
					var value: int = PIECE_VALUES.get(piece.type, 0)
					if piece.color == ai_color:
						score += value
					else:
						score -= value
		return score

# UI节点
@onready var canvas_layer: CanvasLayer = $CanvasLayer
@onready var menu_panel: VBoxContainer = $CanvasLayer/MenuPanel
var game_panel: Control = Control.new()
var status_label: Label = Label.new()
var back_btn: Button = Button.new()

# 游戏状态
var game_state: int = STATE_MENU
var game_mode: int = MODE_PVP
var board: GameChessBoard
var ai: GameChessAI

# 棋盘显示
var square_size: float = 80.0
var board_offset: Vector2 = Vector2.ZERO
var selected_square: Vector2i = Vector2i(-1, -1)
var legal_moves: Array = []
var flipped: bool = false
var last_move: Move = null

func _ready() -> void:
	$CanvasLayer/MenuPanel/PvpButton.pressed.connect(_on_pvp_pressed)
	$CanvasLayer/MenuPanel/PveWhiteButton.pressed.connect(_on_pve_white_pressed)
	$CanvasLayer/MenuPanel/PveBlackButton.pressed.connect(_on_pve_black_pressed)
	print("国际象棋游戏加载成功")

func _on_pvp_pressed() -> void:
	_start_game(MODE_PVP)

func _on_pve_white_pressed() -> void:
	_start_game(MODE_PVE_WHITE)

func _on_pve_black_pressed() -> void:
	_start_game(MODE_PVE_BLACK)

func _start_game(mode: int) -> void:
	game_mode = mode
	game_state = STATE_PLAYING
	board = GameChessBoard.new()
	board.init_board()
	selected_square = Vector2i(-1, -1)
	legal_moves = []
	last_move = null
	flipped = (mode == MODE_PVE_BLACK)

	if mode == MODE_PVE_BLACK:
		ai = GameChessAI.new()
		ai.init_ai(board, COLOR_WHITE, 3)
	elif mode == MODE_PVE_WHITE:
		ai = GameChessAI.new()
		ai.init_ai(board, COLOR_BLACK, 3)

	_show_game_ui()
	game_panel.queue_redraw()

func _show_game_ui() -> void:
	menu_panel.visible = false

	if game_panel.get_parent() == null:
		game_panel.name = "GamePanel"
		game_panel.set_anchors_preset(Control.PRESET_FULL_RECT)
		game_panel.size = get_viewport().get_visible_rect().size
		game_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		game_panel.draw.connect(_on_game_panel_draw)
		game_panel.gui_input.connect(_on_game_panel_input)
		canvas_layer.add_child(game_panel)

		if status_label.get_parent() == null:
			status_label.name = "StatusLabel"
			status_label.text = "白方回合"
			status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			status_label.anchors_preset = Control.PRESET_TOP_WIDE
			status_label.offset_top = 10
			status_label.custom_minimum_size.y = 40
			canvas_layer.add_child(status_label)

		if back_btn.get_parent() == null:
			back_btn.name = "BackButton"
			back_btn.text = "返回菜单"
			back_btn.custom_minimum_size = Vector2(120, 40)
			back_btn.anchors_preset = Control.PRESET_TOP_LEFT
			back_btn.offset_top = 10
			back_btn.offset_left = 10
			back_btn.pressed.connect(_on_back_pressed)
			canvas_layer.add_child(back_btn)

	_update_status()

func _on_back_pressed() -> void:
	_show_menu_ui()

func _show_menu_ui() -> void:
	game_state = STATE_MENU
	menu_panel.visible = true
	if game_panel.get_parent() != null:
		game_panel.queue_free()
		game_panel = Control.new()
	if status_label.get_parent() != null:
		status_label.queue_free()
		status_label = Label.new()
	if back_btn.get_parent() != null:
		back_btn.queue_free()
		back_btn = Button.new()

func _on_game_panel_draw() -> void:
	if game_state != STATE_PLAYING and game_state != STATE_CHECK:
		return
	_draw_board()

func _draw_board() -> void:
	var view_size: Vector2 = get_viewport_rect().size
	var board_pixel_size: float = min(view_size.x, view_size.y - 100) * 0.9
	square_size = board_pixel_size / BOARD_SIZE
	board_offset.x = (view_size.x - board_pixel_size) / 2
	board_offset.y = (view_size.y - board_pixel_size) / 2 + 30

	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			_draw_square(x, y)

	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			_draw_piece(x, y)

	_draw_highlights()

func _draw_square(x: int, y: int) -> void:
	var draw_x: int = x
	var draw_y: int = y
	if flipped:
		draw_x = 7 - x
		draw_y = 7 - y
	var color: Color = COLOR_LIGHT if (x + y) % 2 == 0 else COLOR_DARK
	var rect: Rect2 = Rect2(
		board_offset.x + draw_x * square_size,
		board_offset.y + draw_y * square_size,
		square_size,
		square_size
	)
	game_panel.draw_rect(rect, color)

func _draw_piece(x: int, y: int) -> void:
	if board == null:
		return
	var piece: Piece = board.get_piece(x, y)
	if piece == null or piece.type == PIECE_NONE:
		return
	var symbol: String = _get_piece_symbol(piece.type, piece.color)
	var draw_x: int = x
	var draw_y: int = y
	if flipped:
		draw_x = 7 - x
		draw_y = 7 - y
	var center: Vector2 = Vector2(
		board_offset.x + draw_x * square_size + square_size / 2,
		board_offset.y + draw_y * square_size + square_size / 2
	)
	var font_size: int = int(square_size * 0.7)
	var font: Font = ThemeDB.fallback_font
	_draw_text_outline(symbol, center, font, font_size, piece.color == COLOR_WHITE)

func _get_piece_symbol(piece_type: int, color: int) -> String:
	var white_symbols: Dictionary = {1: "♔", 2: "♕", 3: "♖", 4: "♗", 5: "♘", 6: "♙"}
	var black_symbols: Dictionary = {1: "♚", 2: "♛", 3: "♜", 4: "♝", 5: "♞", 6: "♟"}
	if color == COLOR_WHITE:
		return white_symbols.get(piece_type, "?")
	else:
		return black_symbols.get(piece_type, "?")

func _draw_text_outline(text: String, center: Vector2, font: Font, font_size: int, is_white: bool) -> void:
	var text_color: Color
	if is_white:
		text_color = Color(1.0, 1.0, 1.0)
	else:
		text_color = Color(0.05, 0.05, 0.05)
	var outline_color: Color
	if is_white:
		outline_color = Color(0.2, 0.2, 0.2)
	else:
		outline_color = Color(0.0, 0.0, 0.0)
	var string_size: Vector2 = font.get_string_size(text, HORIZONTAL_ALIGNMENT_CENTER, -1, font_size)
	var baseline: float = center.y + string_size.y / 2 - font.get_descent(font_size)

	for dx: int in [-2, 0, 2]:
		for dy: int in [-2, 0, 2]:
			if dx != 0 or dy != 0:
				game_panel.draw_string(
					font,
					Vector2(center.x + dx - string_size.x / 2, baseline + dy),
					text,
					HORIZONTAL_ALIGNMENT_CENTER,
					-1,
					font_size,
					outline_color
				)

	game_panel.draw_string(
		font,
		Vector2(center.x - string_size.x / 2, baseline),
		text,
		HORIZONTAL_ALIGNMENT_CENTER,
		-1,
		font_size,
		text_color
	)

func _draw_highlights() -> void:
	if last_move != null:
		_draw_square_highlight(last_move.from_x, last_move.from_y, Color(1.0, 0.9, 0.3, 0.4))
		_draw_square_highlight(last_move.to_x, last_move.to_y, Color(1.0, 0.9, 0.3, 0.4))

	if selected_square.x != -1:
		_draw_square_highlight(selected_square.x, selected_square.y, COLOR_SELECTED)

	for move: Move in legal_moves:
		var piece: Piece = board.get_piece(move.to_x, move.to_y)
		if piece != null and piece.type != PIECE_NONE:
			_draw_square_highlight(move.to_x, move.to_y, COLOR_MOVE)
		else:
			_draw_dot_highlight(move.to_x, move.to_y)

	if board != null:
		if board.is_in_check(board.current_player):
			var king_pos: Vector2i = _find_king_in_board(board.current_player)
			if king_pos.x != -1:
				_draw_square_highlight(king_pos.x, king_pos.y, COLOR_CHECK)

func _find_king_in_board(color: int) -> Vector2i:
	if board == null:
		return Vector2i(-1, -1)
	for y in range(BOARD_SIZE):
		for x in range(BOARD_SIZE):
			var piece: Piece = board.get_piece(x, y)
			if piece != null and piece.type == PIECE_KING and piece.color == color:
				return Vector2i(x, y)
	return Vector2i(-1, -1)

func _draw_square_highlight(x: int, y: int, color: Color) -> void:
	var draw_x: int = x
	var draw_y: int = y
	if flipped:
		draw_x = 7 - x
		draw_y = 7 - y
	var rect: Rect2 = Rect2(
		board_offset.x + draw_x * square_size,
		board_offset.y + draw_y * square_size,
		square_size,
		square_size
	)
	game_panel.draw_rect(rect, color)

func _draw_dot_highlight(x: int, y: int) -> void:
	var draw_x: int = x
	var draw_y: int = y
	if flipped:
		draw_x = 7 - x
		draw_y = 7 - y
	var center: Vector2 = Vector2(
		board_offset.x + draw_x * square_size + square_size / 2,
		board_offset.y + draw_y * square_size + square_size / 2
	)
	var radius: float = square_size * 0.15
	game_panel.draw_circle(center, radius, COLOR_HIGHLIGHT)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if game_state == STATE_PLAYING or game_state == STATE_CHECK:
			var logger: GameLogger = GameLogger.new()
			logger.write_debug(str("[_unhandled_input] 鼠标点击: ", event.position))

func _on_game_panel_input(event: InputEvent) -> void:
	if game_state != STATE_PLAYING and game_state != STATE_CHECK:
		return
	if game_mode != MODE_PVP:
		if board != null:
			var is_ai_turn: bool = false
			if game_mode == MODE_PVE_WHITE and board.current_player == COLOR_BLACK:
				is_ai_turn = true
			if game_mode == MODE_PVE_BLACK and board.current_player == COLOR_WHITE:
				is_ai_turn = true
			if is_ai_turn:
				return

	if event is InputEventMouseButton:
		if event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
			var sq: Vector2i = _get_square_from_pos(event.position)
			
			# 引入 logger 记录点击日志
			var logger: GameLogger = GameLogger.new()
			logger.write_debug(str("鼠标左键点击: ", event.position, " 对应棋盘坐标: ", sq))
			
			if sq.x >= 0 and sq.x < BOARD_SIZE and sq.y >= 0 and sq.y < BOARD_SIZE:
				_handle_square_click(sq.x, sq.y)
				logger.write_debug(str("已处理格子点击: ", sq.x, ", ", sq.y, " 当前选中状态: ", selected_square, " 可用步数: ", legal_moves.size()))

func _get_square_from_pos(pos: Vector2) -> Vector2i:
	var local_pos: Vector2 = pos - board_offset
	var x: int = int(local_pos.x / square_size)
	var y: int = int(local_pos.y / square_size)
	if flipped:
		x = 7 - x
		y = 7 - y
	return Vector2i(x, y)

func _handle_square_click(x: int, y: int) -> void:
	if selected_square.x == -1:
		if board != null:
			var piece: Piece = board.get_piece(x, y)
			if piece != null and piece.type != PIECE_NONE and piece.color == board.current_player:
				selected_square = Vector2i(x, y)
				legal_moves = board.get_legal_moves(x, y)
				game_panel.queue_redraw()
	else:
		var made_move: bool = false
		for move: Move in legal_moves:
			if move.to_x == x and move.to_y == y:
				if move.is_promotion:
					move.promotion_type = PIECE_QUEEN
				_make_move(move)
				made_move = true
				break
		if not made_move:
			if board != null:
				var piece: Piece = board.get_piece(x, y)
				if piece != null and piece.type != PIECE_NONE and piece.color == board.current_player:
					selected_square = Vector2i(x, y)
					legal_moves = board.get_legal_moves(x, y)
				else:
					selected_square = Vector2i(-1, -1)
					legal_moves = []
			else:
				selected_square = Vector2i(-1, -1)
				legal_moves = []
		game_panel.queue_redraw()

func _make_move(move: Move) -> void:
	board.make_move(move)
	last_move = move
	selected_square = Vector2i(-1, -1)
	legal_moves = []
	_check_game_state()

	if game_state == STATE_PLAYING or game_state == STATE_CHECK:
		if game_mode != MODE_PVP:
			var is_ai_turn: bool = false
			if game_mode == MODE_PVE_WHITE and board.current_player == COLOR_BLACK:
				is_ai_turn = true
			if game_mode == MODE_PVE_BLACK and board.current_player == COLOR_WHITE:
				is_ai_turn = true
			if is_ai_turn:
				await get_tree().create_timer(0.5).timeout
				_make_ai_move()

	_update_status()
	game_panel.queue_redraw()

func _make_ai_move() -> void:
	if ai == null or board == null:
		return
	ai.ai_board = board
	var best_move: Move = ai.get_best_move()
	if best_move != null:
		_make_move(best_move)

func _check_game_state() -> void:
	if board.is_checkmate(board.current_player):
		game_state = STATE_CHECKMATE
	elif board.is_stalemate(board.current_player):
		game_state = STATE_STALEMATE
	elif board.is_in_check(board.current_player):
		game_state = STATE_CHECK
	else:
		game_state = STATE_PLAYING

func _update_status() -> void:
	if status_label.get_parent() == null:
		return
	match game_state:
		STATE_PLAYING:
			if board.current_player == COLOR_WHITE:
				status_label.text = "白方回合"
			else:
				status_label.text = "黑方回合"
		STATE_CHECK:
			if board.current_player == COLOR_WHITE:
				status_label.text = "将军！白方回合"
			else:
				status_label.text = "将军！黑方回合"
		STATE_CHECKMATE:
			var winner: String
			if board.current_player == COLOR_WHITE:
				winner = "黑方"
			else:
				winner = "白方"
			status_label.text = "将死！" + winner + "获胜！"
		STATE_STALEMATE:
			status_label.text = "和棋！"
