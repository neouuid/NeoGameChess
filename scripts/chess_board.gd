extends RefCounted

class_name ChessBoard

var _board: Array[Array[ChessPiece]] = []
var _current_player: int = 0
var _move_history: Array[ChessMove] = []
var _en_passant_target: Vector2i = Vector2i(-1, -1)
var _white_king_pos: Vector2i = Vector2i(4, 0)
var _black_king_pos: Vector2i = Vector2i(4, 7)
var _game_state: int = 1

func init() -> void:
	_initialize_board()

func _initialize_board() -> void:
	_board.clear()
	for _y in range(ChessConstants.BOARD_SIZE):
		var row: Array[ChessPiece] = []
		for _x in range(ChessConstants.BOARD_SIZE):
			row.append(ChessPiece.new())
		_board.append(row)

	_place_back_row(0, ChessConstants.COLOR_WHITE)
	_place_pawn_row(1, ChessConstants.COLOR_WHITE)
	_place_pawn_row(6, ChessConstants.COLOR_BLACK)
	_place_back_row(7, ChessConstants.COLOR_BLACK)

	_current_player = ChessConstants.COLOR_WHITE
	_move_history.clear()
	_en_passant_target = Vector2i(-1, -1)
	_white_king_pos = Vector2i(4, 0)
	_black_king_pos = Vector2i(4, 7)
	_game_state = ChessConstants.STATE_PLAYING

func _place_back_row(y: int, color: int) -> void:
	_board[0][y] = ChessPiece.new(ChessConstants.PIECE_ROOK, color)
	_board[1][y] = ChessPiece.new(ChessConstants.PIECE_KNIGHT, color)
	_board[2][y] = ChessPiece.new(ChessConstants.PIECE_BISHOP, color)
	_board[3][y] = ChessPiece.new(ChessConstants.PIECE_QUEEN, color)
	_board[4][y] = ChessPiece.new(ChessConstants.PIECE_KING, color)
	_board[5][y] = ChessPiece.new(ChessConstants.PIECE_BISHOP, color)
	_board[6][y] = ChessPiece.new(ChessConstants.PIECE_KNIGHT, color)
	_board[7][y] = ChessPiece.new(ChessConstants.PIECE_ROOK, color)

func _place_pawn_row(y: int, color: int) -> void:
	for x in range(ChessConstants.BOARD_SIZE):
		_board[x][y] = ChessPiece.new(ChessConstants.PIECE_PAWN, color)

func get_piece(x: int, y: int) -> ChessPiece:
	if x < 0 or x >= ChessConstants.BOARD_SIZE or y < 0 or y >= ChessConstants.BOARD_SIZE:
		return null
	return _board[x][y]

func set_piece(x: int, y: int, piece: ChessPiece) -> void:
	if x >= 0 and x < ChessConstants.BOARD_SIZE and y >= 0 and y < ChessConstants.BOARD_SIZE:
		_board[x][y] = piece

func get_current_player() -> int:
	return _current_player

func get_game_state() -> int:
	return _game_state

func set_game_state(state: int) -> void:
	_game_state = state

func get_en_passant_target() -> Vector2i:
	return _en_passant_target

func get_king_pos(color: int) -> Vector2i:
	if color == ChessConstants.COLOR_WHITE:
		return _white_king_pos
	return _black_king_pos

func get_all_legal_moves(color: int) -> Array[ChessMove]:
	var moves: Array[ChessMove] = []
	for y in range(ChessConstants.BOARD_SIZE):
		for x in range(ChessConstants.BOARD_SIZE):
			var piece: ChessPiece = _board[x][y]
			if piece.type != ChessConstants.PIECE_NONE and piece.color == color:
				moves.append_array(get_legal_moves(x, y))
	return moves

func get_legal_moves(x: int, y: int) -> Array[ChessMove]:
	var moves: Array[ChessMove] = []
	var piece: ChessPiece = _board[x][y]
	if piece.type == ChessConstants.PIECE_NONE:
		return moves

	match piece.type:
		ChessConstants.PIECE_PAWN:
			moves = _get_pawn_moves(x, y, piece.color)
		ChessConstants.PIECE_ROOK:
			moves = _get_rook_moves(x, y, piece.color)
		ChessConstants.PIECE_KNIGHT:
			moves = _get_knight_moves(x, y, piece.color)
		ChessConstants.PIECE_BISHOP:
			moves = _get_bishop_moves(x, y, piece.color)
		ChessConstants.PIECE_QUEEN:
			moves = _get_queen_moves(x, y, piece.color)
		ChessConstants.PIECE_KING:
			moves = _get_king_moves(x, y, piece.color)

	var legal_moves: Array[ChessMove] = []
	for move in moves:
		if _is_move_safe(move):
			legal_moves.append(move)

	return legal_moves

func _get_pawn_moves(x: int, y: int, color: int) -> Array[ChessMove]:
	var moves: Array[ChessMove] = []
	var direction: int = 1 if color == ChessConstants.COLOR_WHITE else -1
	var start_y: int = 1 if color == ChessConstants.COLOR_WHITE else 6
	var promotion_y: int = 7 if color == ChessConstants.COLOR_WHITE else 0

	if _is_valid_pos(x, y + direction) and _board[x][y + direction].type == ChessConstants.PIECE_NONE:
		if y + direction == promotion_y:
			var m: ChessMove = ChessMove.new(x, y, x, y + direction)
			m.is_promotion = true
			moves.append(m)
		else:
			moves.append(ChessMove.new(x, y, x, y + direction))

		if y == start_y and _board[x][y + 2 * direction].type == ChessConstants.PIECE_NONE:
			moves.append(ChessMove.new(x, y, x, y + 2 * direction))

	for dx in [-1, 1]:
		var nx: int = x + dx
		var ny: int = y + direction
		if _is_valid_pos(nx, ny):
			var target: ChessPiece = _board[nx][ny]
			if target.type != ChessConstants.PIECE_NONE and target.color != color:
				if ny == promotion_y:
					var m: ChessMove = ChessMove.new(x, y, nx, ny)
					m.is_promotion = true
					m.captured_piece = target.copy()
					moves.append(m)
				else:
					var m: ChessMove = ChessMove.new(x, y, nx, ny)
					m.captured_piece = target.copy()
					moves.append(m)

	if _en_passant_target.x != -1:
		for dx in [-1, 1]:
			if x + dx == _en_passant_target.x and y == _en_passant_target.y - direction:
				var m: ChessMove = ChessMove.new(x, y, x + dx, y + direction)
				m.is_en_passant = true
				var captured_y: int = y
				m.captured_piece = _board[x + dx][captured_y].copy()
				moves.append(m)

	return moves

func _get_rook_moves(x: int, y: int, color: int) -> Array[ChessMove]:
	var moves: Array[ChessMove] = []
	var dirs: Array[Vector2i] = [Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1)]

	for dir in dirs:
		var nx: int = x + dir.x
		var ny: int = y + dir.y
		while _is_valid_pos(nx, ny):
			var target: ChessPiece = _board[nx][ny]
			if target.type == ChessConstants.PIECE_NONE:
				moves.append(ChessMove.new(x, y, nx, ny))
			else:
				if target.color != color:
					var m: ChessMove = ChessMove.new(x, y, nx, ny)
					m.captured_piece = target.copy()
					moves.append(m)
				break
			nx += dir.x
			ny += dir.y

	return moves

func _get_knight_moves(x: int, y: int, color: int) -> Array[ChessMove]:
	var moves: Array[ChessMove] = []
	var offsets: Array[Vector2i] = [
		Vector2i(2, 1), Vector2i(2, -1), Vector2i(-2, 1), Vector2i(-2, -1),
		Vector2i(1, 2), Vector2i(1, -2), Vector2i(-1, 2), Vector2i(-1, -2)
	]

	for offset in offsets:
		var nx: int = x + offset.x
		var ny: int = y + offset.y
		if _is_valid_pos(nx, ny):
			var target: ChessPiece = _board[nx][ny]
			if target.type == ChessConstants.PIECE_NONE:
				moves.append(ChessMove.new(x, y, nx, ny))
			elif target.color != color:
				var m: ChessMove = ChessMove.new(x, y, nx, ny)
				m.captured_piece = target.copy()
				moves.append(m)

	return moves

func _get_bishop_moves(x: int, y: int, color: int) -> Array[ChessMove]:
	var moves: Array[ChessMove] = []
	var dirs: Array[Vector2i] = [Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)]

	for dir in dirs:
		var nx: int = x + dir.x
		var ny: int = y + dir.y
		while _is_valid_pos(nx, ny):
			var target: ChessPiece = _board[nx][ny]
			if target.type == ChessConstants.PIECE_NONE:
				moves.append(ChessMove.new(x, y, nx, ny))
			else:
				if target.color != color:
					var m: ChessMove = ChessMove.new(x, y, nx, ny)
					m.captured_piece = target.copy()
					moves.append(m)
				break
			nx += dir.x
			ny += dir.y

	return moves

func _get_queen_moves(x: int, y: int, color: int) -> Array[ChessMove]:
	var moves: Array[ChessMove] = []
	moves.append_array(_get_rook_moves(x, y, color))
	moves.append_array(_get_bishop_moves(x, y, color))
	return moves

func _get_king_moves(x: int, y: int, color: int) -> Array[ChessMove]:
	var moves: Array[ChessMove] = []
	var offsets: Array[Vector2i] = [
		Vector2i(1, 0), Vector2i(-1, 0), Vector2i(0, 1), Vector2i(0, -1),
		Vector2i(1, 1), Vector2i(1, -1), Vector2i(-1, 1), Vector2i(-1, -1)
	]

	for offset in offsets:
		var nx: int = x + offset.x
		var ny: int = y + offset.y
		if _is_valid_pos(nx, ny):
			var target: ChessPiece = _board[nx][ny]
			if target.type == ChessConstants.PIECE_NONE:
				moves.append(ChessMove.new(x, y, nx, ny))
			elif target.color != color:
				var m: ChessMove = ChessMove.new(x, y, nx, ny)
				m.captured_piece = target.copy()
				moves.append(m)

	if not _board[x][y].has_moved and not is_in_check(color):
		if _can_castle_kingside(color):
			var m: ChessMove = ChessMove.new(x, y, x + 2, y)
			m.is_castle_kingside = true
			moves.append(m)
		if _can_castle_queenside(color):
			var m: ChessMove = ChessMove.new(x, y, x - 2, y)
			m.is_castle_queenside = true
			moves.append(m)

	return moves

func _can_castle_kingside(color: int) -> bool:
	var y: int = 0 if color == ChessConstants.COLOR_WHITE else 7
	var rook: ChessPiece = _board[7][y]
	if rook.type != ChessConstants.PIECE_ROOK or rook.has_moved:
		return false
	if _board[5][y].type != ChessConstants.PIECE_NONE or _board[6][y].type != ChessConstants.PIECE_NONE:
		return false
	if _is_square_attacked(5, y, color) or _is_square_attacked(6, y, color):
		return false
	return true

func _can_castle_queenside(color: int) -> bool:
	var y: int = 0 if color == ChessConstants.COLOR_WHITE else 7
	var rook: ChessPiece = _board[0][y]
	if rook.type != ChessConstants.PIECE_ROOK or rook.has_moved:
		return false
	if _board[1][y].type != ChessConstants.PIECE_NONE or _board[2][y].type != ChessConstants.PIECE_NONE or _board[3][y].type != ChessConstants.PIECE_NONE:
		return false
	if _is_square_attacked(2, y, color) or _is_square_attacked(3, y, color):
		return false
	return true

func _is_valid_pos(x: int, y: int) -> bool:
	return x >= 0 and x < ChessConstants.BOARD_SIZE and y >= 0 and y < ChessConstants.BOARD_SIZE

func _is_square_attacked(x: int, y: int, defender_color: int) -> bool:
	var attacker_color: int = 1 - defender_color
	for y2 in range(ChessConstants.BOARD_SIZE):
		for x2 in range(ChessConstants.BOARD_SIZE):
			var piece: ChessPiece = _board[x2][y2]
			if piece.type != ChessConstants.PIECE_NONE and piece.color == attacker_color:
				if _can_piece_attack(x2, y2, x, y, piece):
					return true
	return false

func _can_piece_attack(from_x: int, from_y: int, to_x: int, to_y: int, piece: ChessPiece) -> bool:
	var dx: int = to_x - from_x
	var dy: int = to_y - from_y

	match piece.type:
		ChessConstants.PIECE_PAWN:
			var dir: int = 1 if piece.color == ChessConstants.COLOR_WHITE else -1
			return dy == dir and abs(dx) == 1
		ChessConstants.PIECE_ROOK:
			if dx != 0 and dy != 0:
				return false
			return _is_path_clear(from_x, from_y, to_x, to_y)
		ChessConstants.PIECE_KNIGHT:
			return (abs(dx) == 2 and abs(dy) == 1) or (abs(dx) == 1 and abs(dy) == 2)
		ChessConstants.PIECE_BISHOP:
			if abs(dx) != abs(dy):
				return false
			return _is_path_clear(from_x, from_y, to_x, to_y)
		ChessConstants.PIECE_QUEEN:
			if dx != 0 and dy != 0 and abs(dx) != abs(dy):
				return false
			return _is_path_clear(from_x, from_y, to_x, to_y)
		ChessConstants.PIECE_KING:
			return abs(dx) <= 1 and abs(dy) <= 1

	return false

func _is_path_clear(from_x: int, from_y: int, to_x: int, to_y: int) -> bool:
	var dx: int = sign(to_x - from_x)
	var dy: int = sign(to_y - from_y)
	var x: int = from_x + dx
	var y: int = from_y + dy

	while x != to_x or y != to_y:
		if _board[x][y].type != ChessConstants.PIECE_NONE:
			return false
		x += dx
		y += dy

	return true

func is_in_check(color: int) -> bool:
	var king_pos: Vector2i = get_king_pos(color)
	return _is_square_attacked(king_pos.x, king_pos.y, color)

func _is_move_safe(move: ChessMove) -> bool:
	var saved_board: Array[Array[ChessPiece]] = _copy_board()
	var saved_white_king: Vector2i = _white_king_pos
	var saved_black_king: Vector2i = _black_king_pos
	var saved_en_passant: Vector2i = _en_passant_target

	_make_move_internal(move, true)
	var safe: bool = not is_in_check(_board[move.to_x][move.to_y].color)

	_restore_board(saved_board)
	_white_king_pos = saved_white_king
	_black_king_pos = saved_black_king
	_en_passant_target = saved_en_passant

	return safe

func _copy_board() -> Array[Array[ChessPiece]]:
	var copy: Array[Array[ChessPiece]] = []
	for y in range(ChessConstants.BOARD_SIZE):
		var row: Array[ChessPiece] = []
		for x in range(ChessConstants.BOARD_SIZE):
			row.append(_board[x][y].copy())
		copy.append(row)
	return copy

func _restore_board(saved: Array[Array[ChessPiece]]) -> void:
	for y in range(ChessConstants.BOARD_SIZE):
		for x in range(ChessConstants.BOARD_SIZE):
			_board[x][y] = saved[x][y]

func make_move(move: ChessMove) -> void:
	_make_move_internal(move, false)
	_move_history.append(move.copy())
	_switch_player()
	_update_game_state()

func _make_move_internal(move: ChessMove, is_simulation: bool) -> void:
	var piece: ChessPiece = _board[move.from_x][move.from_y]

	if piece.type == ChessConstants.PIECE_KING:
		if piece.color == ChessConstants.COLOR_WHITE:
			_white_king_pos = Vector2i(move.to_x, move.to_y)
		else:
			_black_king_pos = Vector2i(move.to_x, move.to_y)

	if move.is_en_passant:
		var captured_y: int = move.from_y
		_board[move.to_x][captured_y] = ChessPiece.new()

	if move.is_castle_kingside:
		var y: int = move.from_y
		_board[5][y] = _board[7][y]
		_board[5][y].has_moved = true
		_board[7][y] = ChessPiece.new()
	elif move.is_castle_queenside:
		var y: int = move.from_y
		_board[3][y] = _board[0][y]
		_board[3][y].has_moved = true
		_board[0][y] = ChessPiece.new()

	_en_passant_target = Vector2i(-1, -1)
	if piece.type == ChessConstants.PIECE_PAWN and abs(move.to_y - move.from_y) == 2:
		_en_passant_target = Vector2i(move.to_x, (move.from_y + move.to_y) // 2)

	_board[move.to_x][move.to_y] = piece
	_board[move.from_x][move.from_y] = ChessPiece.new()
	piece.has_moved = true

	if move.is_promotion and not is_simulation:
		piece.type = move.promotion_type

func _switch_player() -> void:
	_current_player = 1 - _current_player

func _update_game_state() -> void:
	var has_legal_moves: bool = get_all_legal_moves(_current_player).size() > 0
	var in_check: bool = is_in_check(_current_player)

	if not has_legal_moves:
		if in_check:
			_game_state = ChessConstants.STATE_CHECKMATE
		else:
			_game_state = ChessConstants.STATE_STALEMATE
	elif in_check:
		_game_state = ChessConstants.STATE_CHECK
	else:
		_game_state = ChessConstants.STATE_PLAYING

func copy() -> ChessBoard:
	var new_board: ChessBoard = ChessBoard.new()
	new_board._board = _copy_board()
	new_board._current_player = _current_player
	new_board._white_king_pos = _white_king_pos
	new_board._black_king_pos = _black_king_pos
	new_board._en_passant_target = _en_passant_target
	new_board._game_state = _game_state
	return new_board
