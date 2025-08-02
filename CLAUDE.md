基于 tsdl 实现贪吃蛇，文档都用中文

## 项目概述
使用 OCaml 和 tsdl (SDL2 绑定) 实现一个在终端环境下运行的贪吃蛇游戏。

## 技术栈
- 语言：OCaml
- 图形库：tsdl (OCaml SDL2 绑定)
- 构建系统：dune
- 运行环境：终端/控制台

## 游戏功能
- 基础贪吃蛇游戏机制（移动、吃食物、增长）
- 使用 SDL2 进行图形渲染
- 键盘控制（方向键或 WASD）
- 游戏结束检测（撞墙或撞到自己）
- 分数显示
- 游戏速度随分数增加

## 代码风格
- 优先使用函数式编程风格
- 模块化设计，清晰的代码结构
- 使用 OCaml 的类型系统确保代码安全性

## 项目结构
```
tsdl_snake/
├── dune-project
├── bin/
│   ├── dune
│   └── main.ml
├── lib/
│   ├── dune
│   ├── game.ml       # 游戏核心逻辑
│   ├── game.mli      # 游戏接口
│   ├── snake.ml      # 蛇的数据结构和操作
│   ├── snake.mli     # 蛇的接口
│   ├── render.ml     # SDL 渲染逻辑
│   └── render.mli    # 渲染接口
└── CLAUDE.md
```

# important-instruction-reminders
Do what has been asked; nothing more, nothing less.
NEVER create files unless they're absolutely necessary for achieving your goal.
ALWAYS prefer editing an existing file to creating a new one.
NEVER proactively create documentation files (*.md) or README files. Only create documentation files if explicitly requested by the User.