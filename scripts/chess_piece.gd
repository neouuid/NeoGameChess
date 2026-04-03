extends RefCounted

class_name ChessPiece

var type: int = 0
var color: int = 0
var has_moved: bool = false

func init(p_type: int = 0, p_color: int = 0) -> void:
	type = p_type
	color = p_color
	has_moved = false

func copy() -> ChessPiece:
	var p: ChessPiece = ChessPiece.new()
	p.type = type
	p.color = color
	p.has_moved = has_moved
	return p
