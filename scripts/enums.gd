extends RefCounted

class_name ChessEnums

# 棋子类型
enum PieceType {
	NONE = 0,
	KING = 1,
	QUEEN = 2,
	ROOK = 3,
	BISHOP = 4,
	KNIGHT = 5,
	PAWN = 6
}

# 棋子颜色
enum PieceColor {
	WHITE = 0,
	BLACK = 1
}

# 游戏模式
enum GameMode {
	PVP = 0,
	PVE_WHITE = 1,
	PVE_BLACK = 2
}

# 游戏状态
enum GameState {
	MENU = 0,
	PLAYING = 1,
	CHECK = 2,
	CHECKMATE = 3,
	STALEMATE = 4,
	PROMOTION = 5
}

# 棋盘常量
const BOARD_SIZE: int = 8
