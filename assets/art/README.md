# 美术资源目录

将原始美术文件按以下结构放置，表中通过 `res://assets/...` 路径引用。

```
assets/art/
├── tiles/          # 地图瓦片 {地形}_{变体}.png，16x16 或 32x32
├── characters/     # 角色精灵表 {角色名}_sheet.png
├── items/          # 物品图标 {item_id}.png，16x16
├── crops/          # 作物生长 {crop_id}_stage{N}.png
├── buildings/      # 建筑
├── ui/             # UI 素材
└── vfx/            # 特效
assets/audio/
├── bgm/
└── sfx/
```

在 Godot 工程中通过软链引用：

```bash
cd godot && ln -s ../assets assets
```

导入设置：像素风格项目使用 Nearest 纹理过滤（已在 project.godot 配置）。
