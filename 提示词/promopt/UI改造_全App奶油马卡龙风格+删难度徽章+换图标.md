---
AIGC:
    Label: "1"
    ContentProducer: 001191440300708461136T1XGW3
    ProduceID: 1e6681906ba353515652363d40e031ff_cfd2756ba55c11f1903b525400f8a581
    ReservedCode1: NvgEgmMN8MktwRf+5KNo0NGNxffhNPEP9Mb7WfFuuZInNYewVZnu3ph8ul/2yeybet/3nWvCxBqSMoep2YJWaTaTdTHSn3kIDp40t7i+Crcg7YZSpvemKnBs1r8dkokK7DVpWHiMSnkCvaC6rIqXO1KG+LiCd9T0dRDhyfnXC38QINM7Bku+eRh4pBM=
    ContentPropagator: 001191440300708461136T1XGW3
    PropagateID: 1e6681906ba353515652363d40e031ff_cfd2756ba55c11f1903b525400f8a581
    ReservedCode2: NvgEgmMN8MktwRf+5KNo0NGNxffhNPEP9Mb7WfFuuZInNYewVZnu3ph8ul/2yeybet/3nWvCxBqSMoep2YJWaTaTdTHSn3kIDp40t7i+Crcg7YZSpvemKnBs1r8dkokK7DVpWHiMSnkCvaC6rIqXO1KG+LiCd9T0dRDhyfnXC38QINM7Bku+eRh4pBM=
---

# 脑力健身房（SiWeiTiCao_v1）全 App UI 改造执行文档

> 目标对齐用户提供的 3 张参考图（奶油底、马卡龙低饱和色系、圆润卡片、圆润字体、带彩色圆底衬的线性图标）。
> 原则：**不新增任何额外组件**，仅基于现有组件/页面改样式；不改 viewmodel/repository/model 逻辑；保留功能性符号。

---

## 一、四项改造目标

1. **删除玩法介绍页中三个难度的"简/普/难"徽章文字**（仅删单字徽章，保留"简单/普通/困难"标题文字）。
2. **全 App 风格统一为参考图风格**：浅奶油底色 + 马卡龙低饱和卡片 + 圆润大圆角 + 浅灰描边 + 彩色图标圆底衬。
3. **重新设计 13 个 ic_*.svg 线性图标**（更饱满、更圆润，stroke-width=2，去细碎感）。
4. **合适位置可用 emoji 点缀**（如难度选择、空状态、标语等，不破坏布局）。

---

## 二、设计令牌对齐（改造基准，不得偏离）

### 全局风格基线（对齐参考图）
- **页面背景**：统一为奶油色系。参考图背景≈#FAFAF0。项目现有 `getHomeTheme().pageBackgroundColor = #F9F7F2`，全 App 页面背景向此收敛；各模块页面用 `getModuleTheme().pageBackgroundColor`（已是马卡龙系）。
- **卡片**：大圆角（`LayoutTokens.CARD_RADIUS=26` 已满足）、浅灰描边（`SemanticColorTokens.DIVIDER=#F0E4DA` 或模块 `cardBorderColor`）、柔和阴影（模块 `cardLightShadowColor`）。
- **图标圆底衬**：现有 `LayoutTokens.ICON_CONTAINER_SIZE=54 / ICON_CONTAINER_RADIUS=20` 已满足"彩色圆形底衬"；小尺寸用 `ICON_CONTAINER_SIZE_SM=36 / ICON_CONTAINER_RADIUS_SM=12`。
- **字体**：统一 `FontTokens.ROUNDED_FONT`（圆体），标题加粗、描述灰细（参考图风格）。
- **去除偏冷/偏艳渐变**：BeginnerGuideDialog（#F5F7FB→暖奶油）、视觉记忆两页（#EFF6FF→#E6EFFF 冷蓝收敛为模块马卡龙蓝紫系或奶油底）、速算记录（#EFF7F1→#E4F0E8）等，统一向奶油/马卡龙低饱和收敛。

### 文本/语义色（SemanticColorTokens）
- 主文本 `#5D4E50`、次要 `#9A8C8E`、三级 `#C9B9BA`、品牌玫粉 `#F68FB1`。

### 圆角令牌（LayoutTokens）
- 卡片 `CARD_RADIUS=26`、按钮 `BUTTON_RADIUS=26`、弹窗 `DIALOG_RADIUS=26`、返回键 `BACK_BUTTON_RADIUS=20`。页面内硬编码小圆角（如 20/24）可向令牌收敛，但**不强制**改动不影响观感的局部。

---

## 三、改造点明细

### A. 删除"简/普/难"徽章（3 个玩法介绍页）

| 文件 | 现状 | 改法 |
|---|---|---|
| `pages\QuickArithmeticTutorialPage.ets` | `getLevelEmoji()` 返回'简/普/难'（L95-103），难度卡片渲染 36×36 圆形徽章（L303 附近） | 删除徽章 Text 块（含 width/height/borderRadius/backgroundColor 那段）；删除 `getLevelEmoji` 函数（若不再引用）；保留 `getLevelTitle`（简单/普通/困难）与 `getLevelBadgeColor/Bg`（若无其他引用则一并删除） |
| `pages\ReverseInstructionTutorialPage.ets` | `getLevelEmoji()` 返回'简/普/难'（L90-98），难度卡片渲染 38×38 圆形徽章（L315 附近） | 同上：删除徽章 Text 块与 getLevelEmoji 函数，保留标题文字 |
| `pages\VisualMemoryTutorialPage.ets` | 硬编码 `Text('简')`L163 / `Text('普')`L207 / `Text('难')`L251（34×34 圆形徽章） | 删除这三个 Text 徽章块；保留下方的'简单/普通/困难'标题文字 |

> 删除徽章后，难度卡片建议以"简单/普通/困难"标题文字 + 彩色选中边框/底衬突出当前选中项，布局保持三列等宽（layoutWeight(1)），不新增组件。

### B. 全 App 风格统一（奶油底 + 马卡龙）

按 UI 清单逐页收敛，重点处理自带偏冷/偏艳渐变的页面：

| 文件 | 现状 | 改法 |
|---|---|---|
| `components\BeginnerGuideDialog.ets` | 弹窗背景渐变 #FFFFFF→#F5F7FB（偏冷白） | 改为暖奶油渐变（如 #FFFFFF→#FBF6EE 或直接奶油白），描边 #80FFFFFF 保留 |
| `pages\VisualMemoryTutorialPage.ets` / `VisualMemoryGamePage.ets` | 冷蓝渐变 #EFF6FF→#E6EFFF | 收敛为奶油底 + 马卡龙蓝紫点缀（模块主色 #7B6FE8 相关），或直接奶油底 #F9F7F2 系 |
| `pages\QuickArithmeticRecordPage.ets` | #EFF7F1→#E4F0E8 | 向奶油底收敛（可保留薄荷马卡龙轻微渐变） |
| `pages\QuickArithmeticGamePage.ets` | #FFF6EE→#FFF0E6 | 已暖，向奶油收敛微调即可 |
| `pages\ReverseInstruction*.ets`（3 页） | #FFF6E0→#FFEFD0 暖黄 | 已暖，向奶油收敛微调 |
| `pages\ColorReaction*.ets`（2 页） | 粉/蓝渐变 | 已马卡龙，微调向奶油收敛 |
| `pages\Whimsy*.ets`（2 页） | #FFF0E5→#FFFBF0 系 | 已暖，保留 |
| `pages\Index.ets` 顶部问候卡 | 纯粉底 #F79BB8、圆角32、白字（历史已按附件改） | 保留，确认与参考图首页一致 |
| `pages\RootTabsPage.ets` | 底部 Tab 栏 WHITE_ALPHA、Divider #1A6C5CE7 | 底部栏保持奶油白；Divider 改浅灰 `SemanticColorTokens.DIVIDER` 或 #E8E2D8；选中态 Tab 图标与文字用品牌色 |

> 其余无渐变页面（ProgressPage/ProfilePage/LevelPage/ManualPage 等）若已是奶油白底+圆角卡片，仅做图标换新即可。

### C. 重新设计 SVG 图标（stroke-width=2，更圆润饱满）

新图标统一规范：
- `viewBox="0 0 24 24"`，`fill="none"`，`stroke="currentColor"`，`stroke-width="2"`，`stroke-linecap="round"`，`stroke-linejoin="round"`。
- 线条更粗（1.8→2）、圆角端头，造型更简洁圆润，去掉细碎内线。

| 图标 | 用途 | 新造型 |
|---|---|---|
| ic_number | 数字侦探（放大镜+数字） | 放大镜镜片内含数字"1/2/3"点状，柄圆润 |
| ic_poem | 诗画对韵（书本） | 翻开的书 + 书页，圆角 |
| ic_logic | 逻辑谜题（逻辑/网格） | 圆角拼图块或节点连线图 |
| ic_riddle | 脑筋急转弯（灯泡） | 灯泡 + 问号 |
| ic_whimsy | 奇思妙想铺（星/彩虹） | 笑脸太阳/星星，圆润 |
| ic_color | 色彩反应（调色盘） | 调色盘带圆点 |
| ic_math | 速算（计算器） | 圆角计算器 + 按键点 |
| ic_memory | 视觉记忆（眼睛/记忆） | 眼睛 + 瞳孔 |
| ic_target | 指令反着来（靶心/上下箭头） | 圆润靶心或双向箭头环 |
| ic_pin | 指南/图钉 | 圆头图钉 |
| ic_check | 速算玩法页步骤对勾 | 圆润大对勾（保持简单） |
| ic_trash | 速算游戏页删除 | 圆角垃圾桶（保持简单） |
| ic_strength | 指令反着来记录（力量/闪电） | 圆润闪电或哑铃 |
| ic_quote | 孤立未用（可改造为金句引号） | 圆润双引号（不强制，可保留或更新） |

### D. emoji 使用（合适处点缀）

- 玩法介绍页难度选择：可把删除的"简/普/难"徽章替换为 emoji（如 简单=🍃/😊、普通=⭐/🌿、困难=🔥/🌶️），保持 36-38 尺寸圆形底衬结构，或仅作装饰文字。
- 首页/空状态/标语：可加轻量 emoji 点缀。
- 不破坏布局、不改 viewmodel 数据。

---

## 四、验收清单

1. 3 个玩法介绍页不再出现"简/普/难"单字徽章，难度标题仍保留。
2. 全 App 页面背景为奶油/马卡龙低饱和，无冷白（#F5F7FB/#E6EFFF）残留。
3. 13 个被引用 ic_*.svg 已替换为新造型，引用点无需改代码（文件名不变）。
4. 图标圆底衬、圆角卡片、浅灰描边一致，风格与参考图统一。
5. 未新增任何组件文件；viewmodel/repository/model 零改动。
6. 页面可正常编译（无残留引用已删函数的报错）。

---

## 五、执行方式

- 按文件逐个修改，先改 3 个玩法页删徽章 → 再改组件/页面背景收敛 → 再替换 SVG → emoji 点缀。
- 改动仅限 ets 源码与 media 下 SVG，涉及删除的函数引用需全局检索确认无残留。
*（内容由AI生成，仅供参考）*
