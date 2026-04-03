extends Control

class_name BoardView

signal square_clicked(x: int, y: int)

@export var square_size: float = 80.0

var _board: ChessBoard = null
var _highlighted_moves: Array[ChessMove] = []
var _selected_square: Vector2i = Vector2i(-1, -1)
var _last_move: ChessMove = null
var _dark_color: Color = Color(0.4, 0.27, 0.2)
var _light_color: Color = Color(0.92, 0.83, 0.72)
var _highlight_color: Color = Color(0.2, 0.8, 0.2, 0.5)
var _selected_color: Color = Color(0.8, 0.8, 0.2, 0.6)
var _last_move_color: Color = Color(0.8, 0.6, 0.2, 0.4)

func _ready() -> void:
	_mouse_filter = MouseFilter.STOP

func set_board(board: ChessBoard) -> void:
	_board = board
	queue_redraw()

func set_highlighted_moves(moves: Array[ChessMove]) -> void:
	_highlighted_moves = moves
	queue_redraw()

func set_selected_square(x: int, y: int) -> void:
	_selected_square = Vector2i(x, y)
	queue_redraw()

func set_last_move(move: ChessMove) -> void:
	_last_move = move
	queue_redraw()

func clear_selection() -> void:
	_selected_square = Vector2i(-1, -1)
	_highlighted_moves.clear()
	queue_redraw()

func update_square_size() -> void:
	var available_size: Vector2 = size
	var min_size: float = min(available_size.x, available_size.y)
	square_size = min_size / ChessConstants.BOARD_SIZE
	queue_redraw()

func _draw() -> void:
	if not _board:
		return

	var offset: Vector2 = _get_board_offset()

	for y in range(ChessConstants.BOARD_SIZE):
		for x in range(ChessConstants.BOARD_SIZE):
			var is_dark: bool = (x + y) % 2 == 1
			var rect: Rect2 = Rect2(offset.x + x * square_size, offset.y + y * square_size, square_size, square_size)
			draw_rect(rect, _dark_color if is_dark else _light_color)

	if _last_move:
		var from_rect: Rect2 = Rect2(offset.x + _last_move.from_x * square_size, offset.y + _last_move.from_y * square_size, square_size, square_size)
		draw_rect(from_rect, _last_move_color)
		var to_rect: Rect2 = Rect2(offset.x + _last_move.to_x * square_size, offset.y + _last_move.to_y * square_size, square_size, square_size)
		draw_rect(to_rect, _last_move_color)

	if _selected_square.x != -1:
		var rect: Rect2 = Rect2(offset.x + _selected_square.x * square_size, offset.y + _selected_square.y * square_size, square_size, square_size)
		draw_rect(rect, _selected_color)

	for move in _highlighted_moves:
		var rect: Rect2 = Rect2(offset.x + move.to_x * square_size, offset.y + move.to_y * square_size, square_size, square_size)
		if _board.get_piece(move.to_x, move.to_y).type != ChessConstants.PIECE_NONE:
			draw_circle(rect.position + Vector2(square_size / 2, square_size / 2), square_size * 0.45, Color(0, 0, 0, 0))
			draw_circle(rect.position + Vector2(square_size / 2, square_size / 2), square_size * 0.4, Color(1, 0, 0, 0.3))
		else:
			draw_circle(rect.position + Vector2(square_size / 2, square_size / 2), square_size * 0.15, _highlight_color)

	for y in range(ChessConstants.BOARD_SIZE):
		for x in range(ChessConstants.BOARD_SIZE):
			var piece: ChessPiece = _board.get_piece(x, y)
			if piece.type != ChessConstants.PIECE_NONE:
				_draw_piece(offset.x + x * square_size, offset.y + y * square_size, piece)

func _get_board_offset() -> Vector2:
	var board_width: float = ChessConstants.BOARD_SIZE * square_size
	var board_height: float = ChessConstants.BOARD_SIZE * square_size
	return Vector2((size.x - board_width) / 2, (size.y - board_height) / 2)

func _draw_piece(x: float, y: float, piece: ChessPiece) -> void:
	var center: Vector2 = Vector2(x + square_size / 2, y + square_size / 2)
	var piece_scale: float = square_size * 0.4
	var is_white: bool = piece.color == ChessConstants.COLOR_WHITE
	var fg_color: Color = Color(1, 1, 1) if is_white else Color(0.1, 0.1, 0.1)
	var outline_color: Color = Color(0.1, 0.1, 0.1) if is_white else Color(0.8, 0.8, 0.8)

	match piece.type:
		ChessConstants.PIECE_KING:
			_draw_king(center, piece_scale, fg_color, outline_color)
		ChessConstants.PIECE_QUEEN:
			_draw_queen(center, piece_scale, fg_color, outline_color)
		ChessConstants.PIECE_ROOK:
			_draw_rook(center, piece_scale, fg_color, outline_color)
		ChessConstants.PIECE_BISHOP:
			_draw_bishop(center, piece_scale, fg_color, outline_color)
		ChessConstants.PIECE_KNIGHT:
			_draw_knight(center, piece_scale, fg_color, outline_color)
		ChessConstants.PIECE_PAWN:
			_draw_pawn(center, piece_scale, fg_color, outline_color)

func _draw_king(center: Vector2, scale: float, fg: Color, outline: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	points.append(center + Vector2(-scale * 0.8, scale * 0.8))
	points.append(center + Vector2(scale * 0.8, scale * 0.8))
	points.append(center + Vector2(scale * 0.6, scale * 0.3))
	points.append(center + Vector2(scale * 0.4, scale * 0.2))
	points.append(center + Vector2(scale * 0.4, -scale * 0.3))
	points.append(center + Vector2(scale * 0.7, -scale * 0.3))
	points.append(center + Vector2(scale * 0.7, -scale * 0.5))
	points.append(center + Vector2(scale * 0.4, -scale * 0.5))
	points.append(center + Vector2(scale * 0.4, -scale * 0.7))
	points.append(center + Vector2(scale * 0.1, -scale * 0.7))
	points.append(center + Vector2(scale * 0.1, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.1, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.1, -scale * 0.7))
	points.append(center + Vector2(-scale * 0.4, -scale * 0.7))
	points.append(center + Vector2(-scale * 0.4, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.7, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.7, -scale * 0.3))
	points.append(center + Vector2(-scale * 0.4, -scale * 0.3))
	points.append(center + Vector2(-scale * 0.4, scale * 0.2))
	points.append(center + Vector2(-scale * 0.6, scale * 0.3))
	_draw_colored_polygon(points, fg, outline, 3.0)

func _draw_queen(center: Vector2, scale: float, fg: Color, outline: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	points.append(center + Vector2(-scale * 0.8, scale * 0.8))
	points.append(center + Vector2(scale * 0.8, scale * 0.8))
	points.append(center + Vector2(scale * 0.5, scale * 0.2))
	points.append(center + Vector2(scale * 0.5, -scale * 0.2))
	points.append(center + Vector2(scale * 0.7, -scale * 0.7))
	points.append(center + Vector2(scale * 0.4, -scale * 0.5))
	points.append(center + Vector2(scale * 0.2, -scale * 0.75))
	points.append(center + Vector2(0, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.2, -scale * 0.75))
	points.append(center + Vector2(-scale * 0.4, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.7, -scale * 0.7))
	points.append(center + Vector2(-scale * 0.5, -scale * 0.2))
	points.append(center + Vector2(-scale * 0.5, scale * 0.2))
	_draw_colored_polygon(points, fg, outline, 3.0)

func _draw_rook(center: Vector2, scale: float, fg: Color, outline: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	points.append(center + Vector2(-scale * 0.7, scale * 0.8))
	points.append(center + Vector2(scale * 0.7, scale * 0.8))
	points.append(center + Vector2(scale * 0.5, scale * 0.4))
	points.append(center + Vector2(scale * 0.5, -scale * 0.4))
	points.append(center + Vector2(scale * 0.7, -scale * 0.4))
	points.append(center + Vector2(scale * 0.7, -scale * 0.7))
	points.append(center + Vector2(scale * 0.4, -scale * 0.7))
	points.append(center + Vector2(scale * 0.4, -scale * 0.5))
	points.append(center + Vector2(scale * 0.15, -scale * 0.5))
	points.append(center + Vector2(scale * 0.15, -scale * 0.7))
	points.append(center + Vector2(-scale * 0.15, -scale * 0.7))
	points.append(center + Vector2(-scale * 0.15, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.4, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.4, -scale * 0.7))
	points.append(center + Vector2(-scale * 0.7, -scale * 0.7))
	points.append(center + Vector2(-scale * 0.7, -scale * 0.4))
	points.append(center + Vector2(-scale * 0.5, -scale * 0.4))
	points.append(center + Vector2(-scale * 0.5, scale * 0.4))
	_draw_colored_polygon(points, fg, outline, 3.0)

func _draw_bishop(center: Vector2, scale: float, fg: Color, outline: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	points.append(center + Vector2(-scale * 0.7, scale * 0.8))
	points.append(center + Vector2(scale * 0.7, scale * 0.8))
	points.append(center + Vector2(scale * 0.35, scale * 0.3))
	points.append(center + Vector2(scale * 0.35, -scale * 0.1))
	points.append(center + Vector2(scale * 0.25, -scale * 0.5))
	points.append(center + Vector2(scale * 0.15, -scale * 0.75))
	points.append(center + Vector2(0, -scale * 0.8))
	points.append(center + Vector2(-scale * 0.15, -scale * 0.75))
	points.append(center + Vector2(-scale * 0.25, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.35, -scale * 0.1))
	points.append(center + Vector2(-scale * 0.35, scale * 0.3))
	_draw_colored_polygon(points, fg, outline, 3.0)
	draw_line(center + Vector2(-scale * 0.15, -scale * 0.1), center + Vector2(scale * 0.15, scale * 0.1), outline, 2.0)
	draw_line(center + Vector2(scale * 0.15, -scale * 0.1), center + Vector2(-scale * 0.15, scale * 0.1), outline, 2.0)

func _draw_knight(center: Vector2, scale: float, fg: Color, outline: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	points.append(center + Vector2(-scale * 0.6, scale * 0.8))
	points.append(center + Vector2(scale * 0.5, scale * 0.8))
	points.append(center + Vector2(scale * 0.4, scale * 0.3))
	points.append(center + Vector2(scale * 0.5, scale * 0.0))
	points.append(center + Vector2(scale * 0.35, -scale * 0.3))
	points.append(center + Vector2(scale * 0.4, -scale * 0.6))
	points.append(center + Vector2(scale * 0.2, -scale * 0.75))
	points.append(center + Vector2(-scale * 0.1, -scale * 0.7))
	points.append(center + Vector2(-scale * 0.3, -scale * 0.5))
	points.append(center + Vector2(-scale * 0.5, -scale * 0.3))
	points.append(center + Vector2(-scale * 0.55, scale * 0.0))
	points.append(center + Vector2(-scale * 0.5, scale * 0.2))
	_draw_colored_polygon(points, fg, outline, 3.0)

func _draw_pawn(center: Vector2, scale: float, fg: Color, outline: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	points.append(center + Vector2(-scale * 0.6, scale * 0.8))
	points.append(center + Vector2(scale * 0.6, scale * 0.8))
	points.append(center + Vector2(scale * 0.4, scale * 0.4))
	points.append(center + Vector2(scale * 0.3, scale * 0.2))
	points.append(center + Vector2(scale * 0.25, -scale * 0.1))
	points.append(center + Vector2(scale * 0.3, -scale * 0.35))
	points.append(center + Vector2(scale * 0.15, -scale * 0.55))
	points.append(center + Vector2(0, -scale * 0.6))
	points.append(center + Vector2(-scale * 0.15, -scale * 0.55))
	points.append(center + Vector2(-scale * 0.3, -scale * 0.35))
	points.append(center + Vector2(-scale * 0.25, -scale * 0.1))
	points.append(center + Vector2(-scale * 0.3, scale * 0.2))
	points.append(center + Vector2(-scale * 0.4, scale * 0.4))
	_draw_colored_polygon(points, fg, outline, 3.0)

func _draw_colored_polygon(points: PackedVector2Array, fill: Color, border: Color, border_width: float) -> void:
	draw_colored_polygon(points, fill)
	for i in range(points.size()):
		var p1: Vector2 = points[i]
		var p2: Vector2 = points[(i + 1) % points.size()]
		draw_line(p1, p2, border, border_width)

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		var offset: Vector2 = _get_board_offset()
		var x: int = int(floor((event.position.x - offset.x) / square_size))
		var y: int = int(floor((event.position.y - offset.y) / square_size))
		if x >= 0 and x < ChessConstants.BOARD_SIZE and y >= 0 and y < ChessConstants.BOARD_SIZE:
			square_clicked.emit(x, y)

func _notification(what: int) -> void:
	if what == NOTIFICATION_RESIZED:
		update_square_size()
