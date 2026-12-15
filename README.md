# Mac新装 · FestiveMac

**跟着中国传统节日给 Mac 换装的桌面特效。** 12 个节日主题按本地农历自动轮换：飘落的节日小物会堆在窗口和 Dock 上，Q 版伙伴在桌面上走动，节日飞行彩蛋、屏保、壁纸和配乐也一起换。

> 本项目基于开源项目 [SnowTale](https://github.com/zeyu-snowtale/SnowTale)（MIT 许可证）二次开发。物理积雪、伙伴 AI、清扫车、圣诞主题等引擎部分来自 SnowTale，详见文末「来源与许可」。

![桌面总览](docs/截图/桌面总览.jpg)

## 十二个节日

| 节日 | 飘落与堆积 | 伙伴手持物 | 飞行彩蛋 | 奇景 | 自动换装时段 |
|---|---|---|---|---|---|
| 春节 | 雪、红包、福字、元宝 | 红包、鞭炮、元宝 | 金龙贺岁 | 烟花 | 腊月廿三到正月十二 |
| 元宵 | 花灯、汤圆、火星、彩纸（不下雪） | 橘灯、兔子灯、汤圆 | 舞龙 | 孔明灯 | 正月十三到十七 |
| 清明 | 杏花、柳叶、青团 | 柳枝、青团、风筝 | 沙燕风筝 | 蝶群 | 清明前后各两天 |
| 端午 | 荷瓣、粽子、五彩绳 | 粽子、香囊、艾草 | 飞天龙舟 | 蜻蜓 | 五月初一到初六 |
| 夏至 | 荷瓣、西瓜、蒲扇 | 蒲扇、西瓜、莲蓬 | 金凤迎夏 | 蜻蜓 | 夏至前后一天 |
| 七夕 | 星星、喜鹊羽、心 | 红线、喜鹊、荷花灯 | 鹊桥相会 | 流星雨 | 七月初五到初八 |
| 中秋 | 桂花、月饼、灯笼 | 月饼、兔子灯、桂花 | 嫦娥奔月 | 孔明灯 | 八月十二到十七 |
| 国庆 | 金星、红绸、灯笼 | 小红旗、气球、中国结 | 白鸽衔红绸 | 烟花 | 9 月 30 日到 10 月 7 日 |
| 重阳 | 菊花、茱萸 | 菊花、茱萸、重阳糕 | 仙鹤 | 雁阵南飞 | 九月初七到初十 |
| 冬至 | 雪、饺子、汤圆 | 饺子、手炉 | 松鹤迎阳 | 红梅随风 | 冬至前一天和当天 |
| 圣诞 | 雪 | 圣诞伙伴原版 | 圣诞老人与驯鹿 | 流星 | 冬至过后到 12 月 26 日 |
| 腊八 | 雪、红枣、花生 | 腊八粥、腊梅、腊八蒜 | 大雁北飞 | 腊梅随风 | 腊月初六到初八 |

- **两个节日之间**沿用上一个节日的主题，所以任何一天都有节日气氛。
- 农历和节气由 macOS 系统日历推算，**不联网**。
- 也可以在面板里手动选主题，再点「跟随日历」恢复自动。

## 还有什么

- **同步壁纸**：换主题时把桌面壁纸换成该节日的水墨山水（烟花、孔明灯、龙舟、银河、圆月……），关闭即还原你原来的壁纸。
- **屏保**：每个节日一幅会动的山水屏保，圣诞是暖光木屋。
- **配乐**：每个主题 10–13 首。原创曲按民乐「起承转合」由程序作曲，在你的 Mac 上首次播放时本机合成；也可以导入自己的音乐。
- **互动**：在窗口顶部的积雪上横划滚出球，三球叠起会变成该节日的人偶（元宵是花灯娃）；伙伴可以拖拽抛起，高处落下会撑开油纸伞。
- **录屏模式**：特效窗口默认不出现在截图里；面板底栏打开「🎬 录屏」后，⌘⇧5、QuickTime、OBS 都能录到。

![屏保总览](docs/截图/屏保总览.jpg)

| 伙伴与节日手持物 | 叠球人偶 |
|---|---|
| ![伙伴](docs/截图/伙伴手持物.png) | ![人偶](docs/截图/叠球人偶.png) |

## 安装

需要 macOS 13 或更新版本，以及 Xcode Command Line Tools（`xcode-select --install`）。

```bash
git clone https://github.com/Hugh20210/FestiveMac.git
cd FestiveMac
./build.sh --install      # 编译并安装到 /Applications/Mac新装.app
```

应用是本机 ad-hoc 签名，没有经过 Apple 公证。从别处拷来的 `.app` 第一次打开时，要在 Finder 里右键选「打开」。

## 使用

- 左键点菜单栏图标：打开控制面板（主题、强度、大小、风向、厚度、伙伴、音乐、屏保、壁纸……）。
- 右键或双击菜单栏图标：快速换主题、暂停、退出。
- 辅助功能权限可选，只用来更精确地贴合 Dock 的外形。
- 设置自动保存；不收集任何数据。

## 开发自检

```bash
BIN=build/Mac新装.app/Contents/MacOS/MacXinZhuang
$BIN --snapshot 输出目录 [主题编号] [desk|burst|wonder|saver|panel|buddies|figure|wallpaper]   # 离屏渲染成 PNG
$BIN --calendar 2027          # 列出 2027–2028 年自动换装的日程
$BIN --scores                 # 打印全部原创曲的简谱
$BIN --synth-test 相思         # 合成一首到缓存
$BIN --render-music 输出目录   # 渲染全部曲目
```

主题编号：春节 5、元宵 6、清明 7、端午 8、七夕 9、中秋 10、国庆 11、重阳 12、冬至 13、腊八 14、夏至 15、圣诞 4。

| 文件 | 内容 |
|---|---|
| `Theme.swift` | 主题的颜色、文案、手感；节气、节日推算与自动换装 |
| `Festivals.swift` | 节日飘落小物、角落景物、飞行彩蛋 |
| `BuddyProps.swift` `SeasonBuddies.swift` | 伙伴角色与节日手持物 |
| `SeasonScene.swift` | 奇景、叠球人偶、飞鸟 |
| `SeasonSaver.swift` `Wallpaper.swift` | 屏保山水与壁纸渲染 |
| `MusicSynth.swift` | 曲谱、程序作曲、合成与缓存 |
| `SnowScene*.swift` `SnowPhysics.swift` | 引擎：堆积、滚球、伙伴 AI、清扫车、挂饰（源自 SnowTale） |
| `AppDelegate.swift` `PanelUI.swift` | 菜单栏与控制面板 |

开发过程记录在 [docs/接力日志.md](docs/接力日志.md)。

## 来源与许可

- **SnowTale**：本项目由 [zeyu-snowtale/SnowTale](https://github.com/zeyu-snowtale/SnowTale) 二次开发而来。引擎（积雪物理、滚球与雪人、伙伴 AI、清扫车、顶部彩灯）、圣诞主题、圣诞木屋屏保照片均来自 SnowTale，版权归 Shi Yike 与 SnowTale Contributors，按 MIT 许可证使用，原许可证见 [licenses/SnowTale-LICENSE.txt](licenses/SnowTale-LICENSE.txt)。
- **本项目新增部分**：十二个节日主题、农历与节气推算、节日美术与伙伴、屏保山水、壁纸同步、程序作曲与合成，以 MIT 许可证发布，见 [LICENSE](LICENSE)。
- **圣诞曲目**（5 首录音）：Kevin MacLeod（[incompetech.com](https://incompetech.com/)），[CC BY 4.0](https://creativecommons.org/licenses/by/4.0/)。
- **公有领域旋律**：《茉莉花》《送别》《新年好》《友谊地久天长》、几首传统圣诞颂歌、《小星星》《欢乐颂》，由本项目重新编配并程序合成。
