---
name: farm-game-project
description: Godot 4 星露谷类 2D 农场游戏（GD_CCG26）项目架构、已实现功能、策划表转表流程与开发约定。在开发新功能、修改策划表、添加场景/Autoload、或需要了解项目全貌时自动使用。用户说「更新项目 skill」「sync skill」「刷新 skill」时执行 skill 更新流程。
metadata:
  last_updated: "2026-07-22"
  godot_version: "4.3"
  project_version: "0.2.0"
---

# FarmGame 项目 Skill

## 快速定位

| 项 | 值 |
|----|-----|
| 引擎 | Godot 4.3，2D 俯视角像素风 |
| 工程根目录 | `godot/`（用 Godot 打开此目录） |
| 入口场景 | `godot/game/scenes/main/main.tscn` |
| 设计总览 | `docs/开发方案.md` |
| 当前状态快照 | `references/project-state.md`（更新 skill 时同步） |

## 已实现功能

### 基础设施
- **Autoload 单例**：`GameState`、`EventBus`、`DataManager`、`SaveManager`、`TimeManager`
- **数据驱动**：`data/source/*.csv` → `python3 tools/table_converter/convert.py` → `godot/data/*.json`
- **美术目录**：`assets/art/`，通过 `godot/assets` 软链引用（`godot/setup_assets_link.sh`）
- **农场场景骨架**：`godot/game/scenes/world/farm.tscn`（未接入主入口）

### 地牢战斗 V1 ✅
- 设计：`docs/地牢战斗设计.md`
- 场景：`godot/game/scenes/dungeon/`
- 管理器：`DungeonManager`
- 战斗核心：`godot/game/combat/`（`CombatEntity`、`Hitbox`、`Hurtbox`）
- 策划表：`enemies`、`weapons`、`dungeon_floors`、`loot_tables`
- 操作：WASD 移动，J/左键攻击，E 下梯子

### 钓鱼系统 V2 ✅
- 设计：`docs/钓鱼系统设计.md`
- 场景：`godot/game/scenes/fishing/`
- 管理器：`FishingManager`
- UI：`godot/game/ui/fishing_minigame.tscn`、`fishing_hud.tscn`
- 策划表：`fish`、`fishing_rods`、`fishing_spots`
- 操作：F 抛竿/控杆，空格控杆，走进水域钓鱼

### 主场景切换
- `main.tscn` 同时挂载 `Dungeon` 与 `FishingPond`
- 默认显示钓鱼池塘；**Tab** 切换地牢/钓鱼

## 未实现（规划中的）

- 农场种植（耕地/浇水/作物生长）— 表已备 `crops.csv`
- NPC 对话/日程/商店 — 表已备 `npcs`、`dialogues`、`schedules`、`shops`
- 完整背包 UI、存档集成钓鱼/地牢进度
- 真实美术资源（当前用 ColorRect 占位）

## 目录结构

```
/
├── .cursor/skills/farm-game-project/   # 本 skill
├── docs/                                # 设计文档
├── data/source/                         # 策划 CSV 源表
├── tools/table_converter/               # 转表（schema.yaml + convert.py）
├── assets/art/                          # 美术原始资源
└── godot/                               # Godot 工程
    ├── project.godot
    ├── data/                            # 转表 JSON 输出
    └── game/
        ├── autoload/                    # 全局单例
        ├── combat/                      # 战斗组件
        ├── scenes/
        │   ├── main/                    # 入口
        │   ├── player/                # 战斗玩家
        │   ├── dungeon/               # 地牢
        │   ├── fishing/               # 钓鱼
        │   ├── enemies/               # 怪物
        │   └── world/                 # 农场（骨架）
        └── ui/                        # HUD / 小游戏 UI
```

## 架构约定（必须遵守）

### 1. 数据流
```
CSV (data/source/) → convert.py → JSON (godot/data/) → DataManager → 各系统
```
- 新增表：同时改 `data/source/*.csv`、`tools/table_converter/schema.yaml`，再跑转表
- 表第二行是类型注释（`#string`、`#int[]` 等），转表时跳过
- 数组分隔符：`;`；外键写法：`ref:表名`

### 2. 跨系统通信
- **全局状态** → `GameState`（金钱、季节、背包 `inventory`、钓鱼等级等）
- **事件通知** → `EventBus` 信号（禁止系统间硬编码直接调用对方 UI）
- **配置查询** → `DataManager.get_*()` 方法，不直接读 JSON 文件

### 3. 场景与角色
- 每个玩法模块独立场景目录（`dungeon/`、`fishing/`）
- 模块专属 Manager 作 Autoload（如 `DungeonManager`、`FishingManager`）
- 玩家角色按场景分化：`player/`（战斗）、`fishing/fisherman`（钓鱼）

### 4. 碰撞层（project.godot）
| 层 | 名称 | 用途 |
|----|------|------|
| 1 | world | 地形 |
| 2 | player | 玩家 |
| 3 | enemy | 敌人 |
| 4 | player_attack | 玩家攻击 |
| 5 | enemy_attack | 敌人接触伤害 |
| 6 | loot | 掉落物 |

### 5. 输入映射
| Action | 键 | 用途 |
|--------|-----|------|
| move_* | WASD | 移动 |
| attack | J / 左键 | 地牢攻击 |
| interact | E | 下梯子 |
| fish_cast | F | 抛竿 |
| fish_reel | F / 空格 | 钓鱼控杆 |
| switch_scene | Tab | 切换地牢/钓鱼 |

### 6. 代码风格
- GDScript，沿用现有命名：`snake_case` 文件/变量，`PascalCase` 类名
- 新功能最小 diff，匹配周边代码风格
- 不引入与任务无关的重构

## 添加新玩法模块 checklist

1. 在 `docs/` 写设计文档
2. 添加 CSV + 更新 `schema.yaml` + 跑转表
3. 如需全局状态：扩展 `GameState`；如需事件：扩展 `EventBus`
4. 创建 `game/scenes/<模块>/` 场景
5. 如需持久逻辑：新增 Autoload Manager，注册到 `project.godot`
6. 接入 `main.tscn` 或世界切换逻辑
7. **更新本 skill**（见下方）

## 更新本 Skill 的流程

> 完成结构性变更（新模块、新表、新 Autoload、目录重组）后必须执行。

### 触发方式（任一说即可）

| 触发 | 示例 |
|------|------|
| 显式指令 | `/farm-game-project` 后说「更新 skill」 |
| 自然语言 | 「更新项目 skill」「sync skill」「刷新 skill」「同步 agent skill」 |
| 功能完成 | 「XX 功能做完了，更新 skill」 |
| 提交前 | 「提交前更新 project skill」 |

### 更新步骤

1. **扫描变更**：`git diff` 或检查 `godot/game/`、`data/source/`、`docs/`、`project.godot`
2. **更新** `references/project-state.md`：
   - 已实现功能列表
   - 策划表清单
   - Autoload 列表
   - 场景模块树
   - 输入映射
   - `last_updated` 日期
3. **更新** 本文件 `SKILL.md`：
   - `metadata.last_updated`
   - `metadata.project_version`（小功能 +0.0.1，新模块 +0.1.0）
   - 「已实现功能」「未实现」章节
4. **更新** `docs/开发方案.md` 对应阶段勾选（如有）
5. 一并提交 skill 变更

### 无需更新 skill 的情况

- 纯数值调参（改 CSV 数值）
- 单文件 bug 修复，无架构变化
- 美术资源替换

## 常用命令

```bash
# 转表
python3 tools/table_converter/convert.py

# 仅转指定表
python3 tools/table_converter/convert.py --only items,fish

# 校验
python3 tools/table_converter/convert.py --validate

# 创建 assets 软链
cd godot && bash setup_assets_link.sh
```

## 深入阅读

| 主题 | 文件 |
|------|------|
| 总体方案 | `docs/开发方案.md` |
| 地牢战斗 | `docs/地牢战斗设计.md` |
| 钓鱼 | `docs/钓鱼系统设计.md` |
| 当前状态快照 | `references/project-state.md` |
| 转表 schema | `tools/table_converter/schema.yaml` |
