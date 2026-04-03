extends RefCounted

# 独立的国际象棋逻辑模块
# 包含所有游戏规则和状态管类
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

const BOARD_SIZE: int = 8

# 棋子类
class Piece extends RefCounted:
	var type: int = PIECE_NONE
	var color: int = COLOR_WHITE
	var has_moved: bool = false

	func init(p_type: int = PIECE_NONE, p_color: int = COLOR_WHITE) -> void:
		type = p_type
		color = p_color
		has_moved = false

	func copy() -> Piece:
		var p: Piece = Piece.new()
		p.type = type
		p.color = color
		p.has_moved = has_moved
		return p

	func get_symbol() -> String:
		var symbols: Dictionary = {
			PIECE_NONE: ".",
			PIECE_KING: "K",
			PIECE_QUEEN: "Q",
			PIECE_ROOK: "R",
			PIECE_BISHOP: "B",
			PIECE_KNIGHT: "N",
			PIECE_PAWN: "P"
		}
		var s: String = symbols.get(type, ".")
		if color == COLOR_BLACK:
			return s.to_lower()
		return s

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

	func init(fx: int = 0, fy: int = 0, tx: int = 0, ty: int = 0) -> void:
		from_x = fx
		from_y = fy
		to_x = tx
		to_y = ty

	func copy() -> Move:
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

	func get_uci() -> String:
		var files: String = "abcdefgh"
		var ranks: String = "87654321"
		var result: String = files[from_x] + ranks[from_y] + files[to_x] + ranks[to_y]
		if is_promotion:
			var prom_chars: Dictionary = {PIECE_QUEEN: "q", PIECE_ROOK: "r", PIECE_BISHOP: "b", PIECE_KNIGHT: "n"}
			result += prom_chars.get(promotion_type, "q")
		return result

	func to_string() -> String:
		return get_uci()

# 棋盘类
class ChessBoard extends RefCounted:
	var board: Array[Array[Piece]] = []
	var current_player: int = COLOR_WHITE
	var move_history: Array[Move] = []
	var en_passant_target: Vector2i = Vector2i(-1, -1)
	var castling_rights: Dictionary = {}
	var halfmove_clock: int = 0
	var fullmove_number: int = 1

	func init() -> void:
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
			board[0][x] = Piece.new(back_row[x], COLOR_BLACK)
			board[1][x] = Piece.new(PIECE_PAWN, COLOR_BLACK)
			board[6][x] = Piece.new(PIECE_PAWN, COLOR_WHITE)
			board[7][x] = Piece.new(back_row[x], COLOR_WHITE)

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
				_add_sliding_moves(moves, x, y, piece.color, [[1, 1], [1, -1], [-1, 1], [-1, -1]])
			PIECE_ROOK:
				_add_sliding_moves(moves, x, y, piece.color, [[1, 0], [-1, 0], [0, 1], [0, -1]])
			PIECE_QUEEN:
				_add_sliding_moves(moves, x, y, piece.color, [[1, 1], [1, -1], [-1, 1], [-1, -1], [1, 0], [-1, 0], [0, 1], [0, -1]])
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
					var move: Move = Move.new(x, y, x, new_y)
					move.is_promotion = true
					move.promotion_type = prom_type
					moves.append(move)
			else:
				moves.append(Move.new(x, y, x, new_y))

			if y == start_row:
				new_y = y + 2 * direction
				if is_in_bounds(x, new_y) and board[new_y][x].type == PIECE_NONE:
					moves.append(Move.new(x, y, x, new_y))

		for dx: int in [-1, 1]:
			new_y = y + direction
			var new_x: int = x + dx
			if is_in_bounds(new_x, new_y):
				var target: Piece = board[new_y][new_x]
				if target.type != PIECE_NONE and target.color != color:
					if new_y == promotion_row:
						for prom_type: int in [PIECE_QUEEN, PIECE_ROOK, PIECE_BISHOP, PIECE_KNIGHT]:
							var move: Move = Move.new(x, y, new_x, new_y)
							move.captured_piece = target
							move.is_promotion = true
							move.promotion_type = prom_type
							moves.append(move)
					else:
						var move: Move = Move.new(x, y, new_x, new_y)
						move.captured_piece = target
						moves.append(move)

		if en_passant_target.x != -1:
			for dx: int in [-1, 1]:
				new_y = y + direction
				var new_x: int = x + dx
				if new_x == en_passant_target.x and new_y == en_passant_target.y:
					var move: Move = Move.new(x, y, new_x, new_y)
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
					var move: Move = Move.new(x, y, nx, ny)
					if target.type != PIECE_NONE:
						move.captured_piece = target
					moves.append(move)

	func _add_sliding_moves(moves: Array[Move], x: int, y: int, color: int, directions: Array[Array[int]]) -> void:
		for dir: Variant in directions:
			var dx: int = dir[0]
			var dy: int = dir[1]
			var nx: int = x + dx
			var ny: int = y + dy
			while is_in_bounds(nx, ny):
				var target: Piece = board[ny][nx]
				if target.type == PIECE_NONE:
					moves.append(Move.new(x, y, nx, ny))
				else:
					if target.color != color:
						var move: Move = Move.new(x, y, nx, ny)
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
						var move: Move = Move.new(x, y, nx, ny)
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
					var move: Move = Move.new(4, king_row, 6, king_row)
					move.is_castle_kingside = true
					moves.append(move)

		if castling_rights.get(queen_side, false):
			if board[king_row][1].type == PIECE_NONE and board[king_row][2].type == PIECE_NONE and board[king_row][3].type == PIECE_NONE:
				var enemy_color: int = COLOR_BLACK if color == COLOR_WHITE else COLOR_WHITE
				if not is_square_attacked(4, king_row, enemy_color) and not is_square_attacked(3, king_row, enemy_color) and not is_square_attacked(2, king_row, enemy_color):
					var move: Move = Move.new(4, king_row, 2, king_row)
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
				row.append(board[y][x].copy())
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
		move_history.append(move.copy())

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
			var ep_y: int = (move.from_y + move.to_y) // 2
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

	func is_draw() -> bool:
		if halfmove_clock >= 100:
			return true
		return false

	func get_game_result() -> Dictionary:
		var result: Dictionary = {
			"finished": false,
			"winner": -1,
			"reason": ""
		}

		if is_checkmate(current_player):
			result["finished"] = true
			result["winner"] = COLOR_BLACK if current_player == COLOR_WHITE else COLOR_WHITE
			result["reason"] = "将死"
		elif is_stalemate(current_player):
			result["finished"] = true
			result["reason"] = "和棋 (无子可动)"
		elif is_draw():
			result["finished"] = true
			result["reason"] = "和棋 (50回合规则)"

		return result

	func copy() -> ChessBoard:
		var new_board: ChessBoard = ChessBoard.new()
		new_board.board = []
		for y in range(BOARD_SIZE):
			var row: Array[Piece] = []
			for x in range(BOARD_SIZE):
				row.append(board[y][x].copy())
			new_board.board.append(row)
		new_board.current_player = current_player
		new_board.en_passant_target = en_passant_target
		new_board.castling_rights = castling_rights.duplicate()
		new_board.halfmove_clock = halfmove_clock
		new_board.fullmove_number = fullmove_number
		for move: Move in move_history:
			new_board.move_history.append(move.copy())
		return new_board

	func to_string() -> String:
		var s: String = ""
		for y in range(BOARD_SIZE):
			for x in range(BOARD_SIZE):
				s += board[y][x].get_symbol() + " "
			s += "\n"
		return s

# AI类，使用Minimax算法
class ChessAI extends RefCounted:
	var board: ChessBoard
	var color: int
	var depth: int

	const PIECE_VALUES: Dictionary = {
		PIECE_PAWN: 100,
		PIECE_KNIGHT: 320,
		PIECE_BISHOP: 330,
		PIECE_ROOK: 500,
		PIECE_QUEEN: 900,
		PIECE_KING: 20000
	}

	const PAWN_TABLE: Array[Array[int]] = [
		[0, 0, 0, 0, 0, 0, 0, 0],
		[50, 50, 50, 50, 50, 50, 50, 50],
		[10, 10, 20, 30, 30, 20, 10, 10],
		[5, 5, 10, 25, 25, 10, 5, 5],
		[0, 0, 0, 20, 20, 0, 0, 0],
		[5, -5, -10, 0, 0, -10, -5, 5],
		[5, 10, 10, -20, -20, 10, 10, 5],
		[0, 0, 0, 0, 0, 0, 0, 0]
	]

	const KNIGHT_TABLE: Array[Array[int]] = [
		[-50, -40, -30, -30, -30, -30, -40, -50],
		[-40, -20, 0, 0, 0, 0, -20, -40],
		[-30, 0, 10, 15, 15, 10, 0, -30],
		[-30, 5, 15, 20, 20, 15, 5, -30],
		[-30, 0, 15, 20, 20, 15, 0, -30],
		[-30, 5, 10, 15, 15, 10, 5, -30],
		[-40, -20, 0, 5, 5, 0, -20, -40],
		[-50, -40, -30, -30, -30, -30, -40, -50]
	]

	const BISHOP_TABLE: Array[Array[int]] = [
		[-20, -10, -10, -10, -10, -10, -10, -20],
		[-10, 0, 0, 0, 0, 0, 0, -10],
		[-10, 0, 5, 10, 10, 5, 0, -10],
		[-10, 5, 5, 10, 10, 5, 5, -10],
		[-10, 0, 10, 10, 10, 10, 0, -10],
		[-10, 10, 10, 10, 10, 10, 10, -10],
		[-10, 5, 0, 0, 0, 0, 5, -10],
		[-20, -10, -10, -10, -10, -10, -10, -20]
	]

	const ROOK_TABLE: Array[Array[int]] = [
		[0, 0, 0, 0, 0, 0, 0, 0],
		[5, 10, 10, 10, 10, 10, 10, 5],
		[-5, 0, 0, 0, 0, 0, 0, -5],
		[-5, 0, 0, 0, 0, 0, 0, -5],
		[-5, 0, 0, 0, 0, 0, 0, -5],
		[-5, 0, 0, 0, 0, 0, 0, -5],
		[-5, 0, 0, 0, 0, 0, 0, -5],
		[0, 0, 0, 5, 5, 0, 0, 0]
	]

	const QUEEN_TABLE: Array[Array[int]] = [
		[-20, -10, -10, -5, -5, -10, -10, -20],
		[-10, 0, 0, 0, 0, 0, 0, -10],
		[-10, 0, 5, 5, 5, 5, 0, -10],
		[-5, 0, 5, 5, 5, 5, 0, -5],
		[0, 0, 5, 5, 5, 5, 0, -5],
		[-10, 5, 5, 5, 5, 5, 0, -10],
		[-10, 0, 5, 0, 0, 0, 0, -10],
		[-20, -10, -10, -5, -5, -10, -10, -20]
	]

	const KING_TABLE: Array[Array[int]] = [
		[-30, -40, -40, -50, -50, -40, -40, -30],
		[-30, -40, -40, -50, -50, -40, -40, -30],
		[-30, -40, -40, -50, -50, -40, -40, -30],
		[-30, -40, -40, -50, -50, -40, -40, -30],
		[-20, -30, -30, -40, -40, -30, -30, -20],
		[-10, -20, -20, -20, -20, -20, -20, -10],
		[20, 20, 0, 0, 0, 0, 20, 20],
		[20, 30, 10, 0, 0, 10, 30, 20]
	]

	func init(p_board: ChessBoard, p_color: int, p_depth: int = 3) -> void:
		board = p_board
		color = p_color
		depth = p_depth

	func get_best_move() -> Move:
		var moves: Array[Move] = board.get_all_legal_moves(color)
		if moves.is_empty():
			return null

		var best_move: Move = moves[0]
		var best_score: int = -1000000

		for move: Move in moves:
			var new_board: ChessBoard = board.copy()
			new_board.make_move(move)
			var score: int = _minimax(new_board, depth - 1, -1000000, 1000000, false)
			if score > best_score:
				best_score = score
				best_move = move

		return best_move

	func _minimax(node: ChessBoard, depth: int, alpha: int, beta: int, maximizing: bool) -> int:
		if depth == 0:
			return _evaluate_board(node)

		var current_color: int = node.current_player
		var moves: Array[Move] = node.get_all_legal_moves(current_color)

		if moves.is_empty():
			if node.is_in_check(current_color):
				return -99999 + (depth if maximizing else -depth)
			return 0

		if maximizing:
			var max_eval: int = -1000000
			for move: Move in moves:
				var new_board: ChessBoard = node.copy()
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
				var new_board: ChessBoard = node.copy()
				new_board.make_move(move)
				var eval: int = _minimax(new_board, depth - 1, alpha, beta, true)
				min_eval = min(min_eval, eval)
				beta = min(beta, eval)
				if beta <= alpha:
					break
			return min_eval

	func _evaluate_board(node: ChessBoard) -> int:
		var score: int = 0
		for y in range(BOARD_SIZE):
			for x in range(BOARD_SIZE):
				var piece: Piece = node.board[y][x]
				if piece.type != PIECE_NONE:
					var value: int = PIECE_VALUES.get(piece.type, 0)
					var pos_value: int = _get_position_value(piece.type, x, y, piece.color)
					if piece.color == color:
						score += value + pos_value
					else:
						score -= value + pos_value
		return score

	func _get_position_value(piece_type: int, x: int, y: int, piece_color: int) -> int:
		var table: Array[Array[int]]
		match piece_type:
			PIECE_PAWN:
				table = PAWN_TABLE
			PIECE_KNIGHT:
				table = KNIGHT_TABLE
			PIECE_BISHOP:
				table = BISHOP_TABLE
			PIECE_ROOK:
				table = ROOK_TABLE
			PIECE_QUEEN:
				table = QUEEN_TABLE
			PIECE_KING:
				table = KING_TABLE
			_:
				return 0

		var actual_y: int = y if piece_color == COLOR_BLACK else (7 - y)
		if actual_y >= 0 and actual_y < BOARD_SIZE and x >= 0 and x < BOARD_SIZE:
			return table[actual_y][x]
		return 0
