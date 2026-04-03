extends Node

class_name SimpleChess

# 简单的单文件国际象棋实现
# 避免循环依赖问题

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
