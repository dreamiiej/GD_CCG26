# 项目状态快照

> 由 `.cursor/skills/farm-game-project/SKILL.md` 引用。更新 skill 时同步此文件。

- **last_updated**: 2026-07-22
- **project_version**: 0.2.0
- **godot_version**: 4.3

## Autoload 单例

| 名称 | 路径 | 职责 |
|------|------|------|
| GameState | `game/autoload/game_state.gd` | 金钱、季节、HP、背包、钓鱼等级/经验、装备 |
| EventBus | `game/autoload/event_bus.gd` | 全局信号总线 |
| DataManager | `game/autoload/data_manager.gd` | 加载 JSON 配置，提供查询/抽卡 |
| SaveManager | `game/autoload/save_manager.gd` | 存档读写（基础，未覆盖全部系统） |
| TimeManager | `game/autoload/time_manager.gd` | 游戏时间推进 |
| DungeonManager | `game/autoload/dungeon_manager.gd` | 地牢楼层、刷怪计数、清层 |
| FishingManager | `game/autoload/fishing_manager.gd` | 钓鱼状态机、抽鱼、结算 |

## 策划表（13 张）

| 表名 | CSV | 状态 |
|------|-----|------|
| items | `data/source/items.csv` | 使用中 |
| crops | `data/source/crops.csv` | 仅数据，未实现玩法 |
| shops | `data/source/shops.csv` | 仅数据 |
| npcs | `data/source/npcs.csv` | 仅数据 |
| dialogues | `data/source/dialogues.csv` | 仅数据 |
| schedules | `data/source/schedules.csv` | 仅数据 |
| enemies | `data/source/enemies.csv` | 地牢 ✅ |
| weapons | `data/source/weapons.csv` | 地牢 ✅ |
| dungeon_floors | `data/source/dungeon_floors.csv` | 地牢 ✅ |
| loot_tables | `data/source/loot_tables.csv` | 地牢 ✅ |
| fish | `data/source/fish.csv` | 钓鱼 ✅ |
| fishing_rods | `data/source/fishing_rods.csv` | 钓鱼 ✅ |
| fishing_spots | `data/source/fishing_spots.csv` | 钓鱼 ✅ |

## 场景模块

```
main.tscn
├── Dungeon/          dungeon.tscn — 地牢战斗
└── FishingPond/      fishing_pond.tscn — 钓鱼（默认显示）

独立未接入主入口：
└── world/farm.tscn   — 农场骨架
```

## 已实现玩法

### 地牢战斗
- 房间生成 `dungeon_generator.gd`
- 玩家挥剑 `player/player.gd` + `combat/`
- 3 种怪物 `enemies/enemy.gd`
- 掉落拾取 `dungeon/loot_drop.gd`
- 梯子下楼 `dungeon/ladder.gd`
- HUD `ui/combat_hud.tscn`

### 钓鱼
- 池塘场景 `fishing/fishing_pond.tscn`
- 钓点 `fishing/fishing_spot.gd`
- 渔夫 `fishing/fisherman.gd`
- 控杆小游戏 `ui/fishing_minigame.gd`
- HUD `ui/fishing_hud.tscn`
- 6 种鱼、2 种钓竿

## EventBus 信号一览

**通用**: `day_started`, `day_ended`, `season_changed`, `item_collected`, `money_changed`

**地牢**: `player_hp_changed`, `player_died`, `enemy_killed`, `floor_cleared`, `floor_changed`, `loot_picked`, `attack_performed`

**钓鱼**: `fishing_cast`, `fishing_bite`, `fishing_minigame_start`, `fishing_success`, `fishing_failed`, `fishing_state_changed`, `fishing_level_up`

## GameState 关键字段

```
money, current_day, current_season_index, current_year
player_hp, player_max_hp, equipped_weapon, equipped_rod
inventory (Dictionary), dungeon_loot, fishing_level, fishing_exp
```

## 待办（按 docs/开发方案.md）

- [ ] 农场 TileMap 种植系统
- [ ] 背包 UI
- [ ] NPC 对话/商店
- [ ] 存档覆盖钓鱼/地牢
- [ ] 真实美术资源
