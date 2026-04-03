extends RefCounted

class_name ChessMove

var from_x: int = 0
var from_y: int = 0
var to_x: int = 0
var to_y: int = 0
var captured_piece: ChessPiece = null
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

func copy() -> ChessMove:
	var m: ChessMove = ChessMove.new()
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
