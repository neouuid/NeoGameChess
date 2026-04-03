extends RefCounted

class_name ChessTypes

# 常量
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

# 棋子类
class Piece extends RefCounted:
	var type: int = 0
	var color: int = 0
	var has_moved: bool = false

	func init(p_type: int = 0, p_color: int = 0) -> void:
		type = p_type
		color = p_color
		has_moved = false

	func copy() -> Piece:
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
	var promotion_type: int = 2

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
