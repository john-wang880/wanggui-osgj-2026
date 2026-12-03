# 望归

《望归》是为 OSGJ 2026 制作的 WASD 水乡探索短篇，使用 Godot 4.7.2。工程入口是 `game/project.godot`。

## 版本

v0.8.6 新增茶柜对拓。先在南市拓一张石尺，交给茶伯夹在柜边，再带第二张回来。走到木夹旁选「把两张拓片并排看」，可以按当初贴纸的高度对照铜钉和退水泥线。按 E、Esc 或点「收起拓片」回到茶铺。

`v0.8.5-dev-20261203` 保留迁移时的开发快照。`v0.8.4` 标签对应此前已验证的完整源码 ZIP 内容。

## 在云端检查启动

在安装了 Godot 4.7.2 的环境中，从仓库根目录运行：

```sh
godot --headless --editor --path game --import
godot --headless --path game --quit-after 120
```

本地试玩可用 Godot 打开 `game/project.godot`。WASD 走路，E 互动，M 展开地图。试玩说明、独立样档与素材来源见 `release/`。
