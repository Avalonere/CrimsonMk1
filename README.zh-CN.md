# Crimson Mk.I

[English](README.md)

《僚机计划》（**Project Wingman**）2.1.1A 的 UE4SS 脚本模组。让你的 PW-Mk.I 拥有战役最终 BOSS 的武器、阶段和血量，或者换上更夸张的自创武装 Overdrive。不修改任何游戏文件，也不影响其他飞机。（图片会剧透最终 BOSS 的飞机和武器。）

**下载：** [Nexus Mods](https://www.nexusmods.com/projectwingman/mods/938) 或 [GitHub Releases](https://github.com/Avalonere/CrimsonMk1/releases)

**演示视频：** [Bilibili](https://www.bilibili.com/video/BV16yS8ztE5r/)

![四个阶段](screenshots/01-four-phases.jpg)

| Crimson | Overdrive |
|---|---|
| ![轨道炮球](screenshots/08-railgun-spheres.jpg) | ![光束和弹丸穿过碳铀球时分裂](screenshots/13-overdrive-splitting.jpg) |
| ![轨道炮连射击中飞艇](screenshots/06-railgun-airship.jpg) | ![过载](screenshots/17-overdrive-overload.jpg) |
| ![前方没有目标时的轨道炮连射](screenshots/05-railgun-cone.jpg) | ![碳铀光束](screenshots/10-overdrive-beam.jpg) |
| 微型导弹连射、轨道炮连射、碳铀球和轨道炮球；数量、射速和血量都取自佣兵难度 BOSS 战的实测 | 穿过碳铀球会分裂的碳铀光束或强化实弹机炮（在机库里选择）、轨道打击、制导高炮弹幕、游戏里没有启用的核导弹、哨兵光束或自动高炮，以及高炮尾迹；第 4 阶段还能燃烧血量，让所有火力同时过载 |

## 安装

1. 把 [UE4SS](https://github.com/UE4SS-RE/RE-UE4SS/releases) 4.0.0 或更新版本装到 `ProjectWingman\Binaries\Win64`。
2. 把压缩包里的 `CrimsonMk1` 文件夹复制到 `ProjectWingman\Binaries\Win64\ue4ss\Mods`。
3. 在机库里选择 PW-Mk.I，从第一关起就有。

启动游戏时默认是 Crimson，也就是 BOSS 版。`F7` 开关 Crimson，`F6` 开关 Overdrive，从下一次出击开始生效。飞行中按 `F5` 可随时关闭或开启轨道炮、光束和机炮的瞄准辅助。武器、按键和主要设置见 [README_CN.txt](README_CN.txt)，每一项设置在 [config.lua](CrimsonMk1/Scripts/config.lua) 里都有说明（英文为主）。

用键盘测试过单人战役关卡，以及前线-59 和征服模式的开头。手柄和 VR 没有测试过。

## 关于 AI

代码和文字由 AI 助手（Claude）在作者的指导下编写。模组不含 AI 生成的图片、声音或模型，截图都是游戏实拍。

## 许可和致谢

代码采用 [MIT 许可证](LICENSE)。《僚机计划》以及截图中的一切内容归 Sector D2 所有，本仓库不包含游戏素材。轨道武器的想法来自 CIF Experimental Weapons 模组。
