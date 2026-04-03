# 国际象棋 (neo-chess)

[![Godot CI](https://github.com/your-username/neo-chess/actions/workflows/godot-ci.yml/badge.svg)](https://github.com/your-username/neo-chess/actions/workflows/godot-ci.yml)
[![License](https://img.shields.io/badge/License-BSD_3--Clause-blue.svg)](https://opensource.org/licenses/BSD-3-Clause)
[![Godot Version](https://img.shields.io/badge/Godot-4.6-blue.svg)](https://godotengine.org/)

一个用Godot 4.6开发的完整国际象棋游戏，支持人人对战和人机对战。

## 功能特性

- 🎮 人人对战模式
- 🤖 人机对战模式（支持执白或执黑）
- 📱 自适应屏幕大小
- ♟️ 完整的国际象棋规则实现
  - 所有棋子的移动规则
  - 王车易位
  - 吃过路兵
  - 兵升变
  - 将军/将死检测
  - 和棋检测
- 🔒 全局静态类型GDScript
- 💾 支持导出为独立EXE

## 截图

（待添加）

## 最近更新 (Changelog)

- **UI与交互修复**：修复了因动态创建的 `game_panel` 尺寸为 `(0, 0)` 导致无法接收鼠标点击事件的问题。现在棋盘可以正常响应点击并高亮选中棋子。
- **GDScript 语法与类型修复**：
  - 修复了 `main.gd` 和 `chess_logic.gd` 中 `new_x` 变量未声明作用域的问题。
  - 补充了严格模式下的静态类型声明（如 `font: Font`, `for dx: int in ...` 等）。
  - 解决了内部类（如 `Piece`, `Move`）中的方法名冲突，将 `init` 和 `copy` 重命名为 `init_piece`/`init_move`、`copy_piece`/`copy_move`。
- **编码与乱码修复**：修复了因文件编码损坏导致的意外缩进报错，并将损坏的棋子符号（`�`）恢复为正确的 Unicode 国际象棋符号（`♔`, `♕` 等）。
- **日志系统**：引入了 `logger.gd`，自动将游戏运行中的关键调试信息（如鼠标点击坐标、棋盘状态）输出到项目根目录的 `game_log.txt` 中，方便排查问题。

## 快速开始

### 系统要求

- Godot 4.6 或更高版本
- Windows / macOS / Linux

### 安装和运行

1. 克隆仓库
   ```bash
   git clone https://github.com/your-username/neo-chess.git
   cd neo-chess
   ```

2. 使用Godot 4.6打开项目

3. 点击运行按钮

### 游戏模式

- **人人对战**：两位玩家轮流操作
- **人机对战（执白）**：你执白，AI执黑
- **人机对战（执黑）**：你执黑，AI执白

### 操作说明

- 点击棋子选中，高亮显示可移动位置
- 点击目标位置移动棋子
- 兵到达底线时选择升变棋子
- 顶部栏显示当前回合和游戏状态

## 项目结构

```
neo-chess/
├── .github/                # GitHub 相关文件
│   ├── ISSUE_TEMPLATE/    # Issue 模板
│   ├── workflows/          # GitHub Actions 工作流
│   └── PULL_REQUEST_TEMPLATE.md
├── scripts/
│   ├── enums.gd            # 枚举定义
│   ├── chess_board.gd      # 棋盘逻辑类
│   ├── chess_ai.gd         # AI对手实现
│   ├── board_view.gd       # 棋盘渲染
│   ├── game_manager.gd     # 游戏管理器
│   └── main_menu.gd        # 主菜单和UI
├── scenes/
│   └── main.tscn           # 主场景
├── project.godot           # 项目配置
├── export_presets.cfg      # 导出配置
├── LICENSE                 # BSD 3-Clause 许可证
└── README.md
```

## 导出为独立EXE

### Windows

1. 在Godot编辑器中打开项目
2. 进入 `项目` -> `导出`
3. 选择 `Windows Desktop` 预设
4. 点击 `导出项目` 或 `导出PCK/ZIP`
5. 选择导出路径，默认为 `export/neo-chess.exe`

### 导出要求

- Godot 4.6 或更高版本
- Windows 导出模板（可在Godot中下载：编辑器 -> 管理导出模板）

## 开发说明

### 代码规范

本项目使用Godot 4.6的GDScript 2.0，全局启用静态类型检查。

- 所有变量必须声明类型
- 函数必须指定返回类型
- 使用 `func` 定义函数时使用静态类型

### AI算法

AI使用minimax算法配合alpha-beta剪枝，深度为3层。棋子位置评估基于简化的Piece-Square Tables。

## 贡献

欢迎贡献！请参阅 [CONTRIBUTING.md](CONTRIBUTING.md)（待创建）了解详情。

1. Fork 本仓库
2. 创建特性分支 (`git checkout -b feature/AmazingFeature`)
3. 提交更改 (`git commit -m 'Add some AmazingFeature'`)
4. 推送到分支 (`git push origin feature/AmazingFeature`)
5. 开启一个 Pull Request

## 许可证

本项目采用 BSD 3-Clause 许可证 - 详见 [LICENSE](LICENSE) 文件。

## 致谢

- [Godot Engine](https://godotengine.org/) - 游戏引擎
- [Chess Programming Wiki](https://www.chessprogramming.org/) - 国际象棋编程资源

## 联系方式

- 项目地址：[https://github.com/your-username/neo-chess](https://github.com/your-username/neo-chess)
- 问题反馈：[Issues](https://github.com/your-username/neo-chess/issues)

---

**注意**：请将 `your-username` 替换为您的实际GitHub用户名。
