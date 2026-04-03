extends RefCounted

class_name ChessAI

var _color: int = ChessConstants.COLOR_BLACK
var _board: ChessBoard = null

const PIECE_VALUES: Dictionary = {
	ChessConstants.PIECE_PAWN: 100,
	ChessConstants.PIECE_KNIGHT: 320,
	ChessConstants.PIECE_BISHOP: 330,
	ChessConstants.PIECE_ROOK: 500,
	ChessConstants.PIECE_QUEEN: 900,
	ChessConstants.PIECE_KING: 20000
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

func init(ai_color: int) -> void:
	_color = ai_color

func get_best_move(board: ChessBoard, depth: int = 3) -> ChessMove:
	_board = board
	var moves: Array[ChessMove] = _board.get_all_legal_moves(_color)
	if moves.is_empty():
		return null

	var best_move: ChessMove = null
	var best_score: int = -999999

	_order_moves(moves)

	for move in moves:
		var test_board: ChessBoard = _board.copy()
		if move.is_promotion:
			move.promotion_type = ChessConstants.PIECE_QUEEN
		test_board.make_move(move)

		var score: int = _minimax(test_board, depth - 1, -999999, 999999, false)

		if score > best_score:
			best_score = score
			best_move = move

	return best_move

func _order_moves(moves: Array[ChessMove]) -> void:
	moves.sort_custom(func(a: ChessMove, b: ChessMove) -> bool:
		var a_capture: bool = a.captured_piece != null
		var b_capture: bool = b.captured_piece != null
		if a_capture and not b_capture:
			return true
		if not a_capture and b_capture:
			return false
		return true)

func _minimax(board: ChessBoard, depth: int, alpha: int, beta: int, maximizing: bool) -> int:
	if depth == 0:
		return _evaluate_board(board)

	var color: int = _color if maximizing else 1 - _color
	var moves: Array[ChessMove] = board.get_all_legal_moves(color)

	if moves.is_empty():
		if board.is_in_check(color):
			return -999999 + (3 - depth) if maximizing else 999999 - (3 - depth)
		return 0

	_order_moves(moves)

	if maximizing:
		var max_eval: int = -999999
		for move in moves:
			var test_board: ChessBoard = board.copy()
			if move.is_promotion:
				move.promotion_type = ChessConstants.PIECE_QUEEN
			test_board.make_move(move)

			var eval: int = _minimax(test_board, depth - 1, alpha, beta, false)
			max_eval = max(max_eval, eval)
			alpha = max(alpha, eval)
			if beta <= alpha:
				break
		return max_eval
	else:
		var min_eval: int = 999999
		for move in moves:
			var test_board: ChessBoard = board.copy()
			if move.is_promotion:
				move.promotion_type = ChessConstants.PIECE_QUEEN
			test_board.make_move(move)

			var eval: int = _minimax(test_board, depth - 1, alpha, beta, true)
			min_eval = min(min_eval, eval)
			beta = min(beta, eval)
			if beta <= alpha:
				break
		return min_eval

func _evaluate_board(board: ChessBoard) -> int:
	var score: int = 0

	for y in range(ChessConstants.BOARD_SIZE):
		for x in range(ChessConstants.BOARD_SIZE):
			var piece: ChessPiece = board.get_piece(x, y)
			if piece.type != ChessConstants.PIECE_NONE:
				var piece_value: int = _get_piece_value(piece.type, x, y, piece.color)
				if piece.color == _color:
					score += piece_value
				else:
					score -= piece_value

	return score

func _get_piece_value(piece_type: int, x: int, y: int, color: int) -> int:
	var base_value: int = PIECE_VALUES.get(piece_type, 0)
	var position_value: int = 0

	var table_y: int = y if color == ChessConstants.COLOR_WHITE else 7 - y

	match piece_type:
		ChessConstants.PIECE_PAWN:
			position_value = PAWN_TABLE[table_y][x]
		ChessConstants.PIECE_KNIGHT:
			position_value = KNIGHT_TABLE[table_y][x]
		ChessConstants.PIECE_BISHOP:
			position_value = BISHOP_TABLE[table_y][x]
		ChessConstants.PIECE_ROOK:
			position_value = ROOK_TABLE[table_y][x]
		ChessConstants.PIECE_QUEEN:
			position_value = QUEEN_TABLE[table_y][x]
		ChessConstants.PIECE_KING:
			position_value = KING_TABLE[table_y][x]

	return base_value + position_value
