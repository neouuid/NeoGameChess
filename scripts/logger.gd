extends Node
class_name GameLogger

var log_path: String = ""

func _init() -> void:
	# 强制使用绝对路径写入项目根目录
	log_path = ProjectSettings.globalize_path("res://game_log.txt")

	clear_log()
	write_log("=== 游戏日志开始 ===")

func _write_to_file(message: String) -> void:
	var file: FileAccess = FileAccess.open(log_path, FileAccess.READ_WRITE)
	if file:
		file.seek_end()
		var timestamp: String = Time.get_datetime_string_from_system()
		file.store_line("[" + timestamp + "] " + message)
		file.close()
	else:
		var err: int = FileAccess.get_open_error()
		print("无法打开日志文件: ", err)
		var write_file: FileAccess = FileAccess.open(log_path, FileAccess.WRITE)
		if write_file:
			var timestamp: String = Time.get_datetime_string_from_system()
			write_file.store_line("[" + timestamp + "] " + message)
			write_file.close()

func write_log(message: String) -> void:
	print(message)
	_write_to_file(message)

func write_info(message: String) -> void:
	write_log("[INFO] " + message)

func write_warning(message: String) -> void:
	write_log("[WARNING] " + message)

func write_error(message: String) -> void:
	write_log("[ERROR] " + message)

func write_debug(message: String) -> void:
	write_log("[DEBUG] " + message)

func clear_log() -> void:
	var file: FileAccess = FileAccess.open(log_path, FileAccess.WRITE)
	if file:
		file.store_line("")
		file.close()
