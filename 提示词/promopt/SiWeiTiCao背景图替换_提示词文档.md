---
AIGC:
    Label: "1"
    ContentProducer: 001191440300708461136T1XGW3
    ProduceID: 1e6681906ba353515652363d40e031ff_7a06dfafa7b411f199d2525400287e28
    ReservedCode1: KDOLFdnqHT6CSuJSa3TElJqNaiUfySahf7eOERiR69nwjYYunxoA5CYVtf8UHcSDuPstcf3aUDfHZx4TGiaOClRURAQPMU08dEAUrnM3N80FU+HCcm4jOObl17Eti2cP0hjN8JslW4WE6pd/+sSKimB2WO2JApdSo2dHG7if7ps4/k9Hc3Qf+mJXUsg=
    ContentPropagator: 001191440300708461136T1XGW3
    PropagateID: 1e6681906ba353515652363d40e031ff_7a06dfafa7b411f199d2525400287e28
    ReservedCode2: KDOLFdnqHT6CSuJSa3TElJqNaiUfySahf7eOERiR69nwjYYunxoA5CYVtf8UHcSDuPstcf3aUDfHZx4TGiaOClRURAQPMU08dEAUrnM3N80FU+HCcm4jOObl17Eti2cP0hjN8JslW4WE6pd/+sSKimB2WO2JApdSo2dHG7if7ps4/k9Hc3Qf+mJXUsg=
---

# SiWeiTiCao_v1 各模块背景图替换 — 执行提示词（Prompt）

> 目标工程：`D:\v\SiWeiTiCao_v1`（HarmonyOS / ArkTS / ArkUI）
> 素材目录：`D:\v\SiWeiTiCao_v1\background_picture`
> 适用对象：开发协作 Agent（或 DevEco Studio 手工实现对照）

---

## 一、任务概述

将 `background_picture` 文件夹中的 5 张图片，分别应用到以下 5 个模块的指定页面作为背景或装饰图，并设置合理透明度，以保证「背景图完整可见 + 前景文字/控件清晰」两者兼顾。

| 图片（原尺寸 / 宽高比） | 应用模块 | 应用位置 | 用途 |
| --- | --- | --- | --- |
| `shijuejiyi.png`（1583×2813，竖版 0.56） | 视觉记忆 | “开始”按钮页 + 答题页 | 整页背景 |
| `luojimiti.png`（1941×1951，方形 0.99） | 逻辑谜题 | 答题页题目内容区域**右下角** | 角落装饰图 |
| `zhilingfanzhelai.png`（1366×1366，方形 1.00） | 指令反着来 | “开始”按钮页 + 游戏页 | 整页背景 |
| `shuzizhentan1.png`（572×234，横幅 2.44） | 数字侦探 | 答题页题目内容**卡片背景** | 卡片背景图 |
| `susuantiaozhan.png`（1024×1024，方形 1.00） | 速算挑战 | “开始”按钮页 + 答题页 | 整页背景 |

模块 → 类型 / 文件映射：

| 模块名 | ModuleType | 答题页文件 | “开始”按钮页文件 |
| --- | --- | --- | --- |
| 视觉记忆 | —（独立玩法） | `pages/VisualMemoryGamePage.ets` | `pages/VisualMemoryTutorialPage.ets` |
| 逻辑谜题 | `LOGIC` | `pages/QuizPage.ets` + `components/QuestionArea.ets` | —（走 QuizPage 答题） |
| 指令反着来 | —（独立玩法） | `pages/ReverseInstructionGamePage.ets` | `pages/ReverseInstructionTutorialPage.ets` |
| 数字侦探 | `NUMBER` | `pages/QuizPage.ets` + `components/QuestionArea.ets` | —（走 QuizPage 答题） |
| 速算挑战 | —（独立玩法） | `pages/QuickArithmeticGamePage.ets` | `pages/QuickArithmeticTutorialPage.ets` |

---

## 二、资源准备（第一步必做）

1. 在 `entry/src/main/resources/rawfile/` 下新建子目录 `background_picture/`。
2. 把 `D:\v\SiWeiTiCao_v1\background_picture\` 中 5 张 png 复制进该子目录（保持原文件名）。
   - 复制后引用方式统一用：`$rawfile('background_picture/shijuejiyi.png')` 等。
   - 可选优化：超大图（shijuejiyi 1583×2813 > 1.5MB、luojimiti 1.94M 像素、zhilingfanzhelai 853KB）建议先用 Pillow 等比压缩到 < 500KB 再入库，避免包体膨胀与渲染卡顿；压缩不改变原文件。

---

## 三、逐条改动说明

### 3.1 视觉记忆 — 整页背景（shijuejiyi.png）

- **“开始”按钮页**：`pages/VisualMemoryTutorialPage.ets`
- **答题页**：`pages/VisualMemoryGamePage.ets`

做法（两个文件一致）：
1. 定位 `build()` 的根 `Stack()`。当前第一层是一个铺满的 `Column()`（带 `linearGradient` 或纯色背景），随后是多组装饰 `Circle()`。
2. 在根 `Stack()` 的最底层（即那个背景 `Column()` 之前，作为真正的底层）插入：
   ```
   Image($rawfile('background_picture/shijuejiyi.png'))
     .width('100%')
     .height('100%')
     .objectFit(ImageFit.Cover)
     .opacity(0.35)
   ```
3. 背景 Column/Circle 保留在图片上层即可（或视观感将其 opacity 调低/去掉），保证「完整看到背景图」。
4. 透明度建议初始 0.3~0.45，实机看效果后微调；竖版图 Cover 铺满不裁主体。

---

### 3.2 逻辑谜题 — 题目内容区右下角装饰（luojimiti.png）

- **文件**：`components/QuestionArea.ets`（QuizPage 内被复用，仅 `moduleType === ModuleType.LOGIC` 时生效）；如需页面级定位也可在 `pages/QuizPage.ets` 处理。

做法：
1. `QuestionArea` 的根 `Stack()` 内追加一个 `Image($rawfile('background_picture/luojimiti.png'))`。
2. 用 `if (this.moduleType === ModuleType.LOGIC)` 包裹，仅逻辑谜题模块显示，其它模块不出现。
3. 定位到题目内容区域右下角：
   - 方式 A：`Image` 上 `.alignSelf(ItemAlign.End)` + 外层容器靠右靠下；或
   - 方式 B：`.position({ x: '78%', y: '72%' })` + 固定尺寸（如 130×130vp）+ `.objectFit(ImageFit.Contain)`。
   - 建议加 `.opacity(0.9)` 或保持不透明作点缀，尺寸 100~160vp，不遮挡题干与详情文字。
4. 若与文字重叠，优先缩小尺寸或调低透明度。

---

### 3.3 指令反着来 — 整页背景（zhilingfanzhelai.png）

- **“开始”按钮页**：`pages/ReverseInstructionTutorialPage.ets`
- **游戏页**：`pages/ReverseInstructionGamePage.ets`

做法：与 3.1 完全相同——根 `Stack()` 最底层插入
```
Image($rawfile('background_picture/zhilingfanzhelai.png'))
  .width('100%')
  .height('100%')
  .objectFit(ImageFit.Cover)
  .opacity(0.35)
```
该图 1366×1366 方形，Cover 铺满即可完整显示。透明度 0.3~0.45，按需微调。

---

### 3.4 数字侦探 — 题目内容卡片背景（shuzizhentan1.png）

- **文件**：`components/QuestionArea.ets`（`moduleType === ModuleType.NUMBER` 时生效）

做法：
1. 注意：`QuestionArea` 已被诗画改造过（见本文件底部「已知现状」），卡片背景当前通过 `getCardBackgroundColor()` 返回颜色。本需求改为 **数字侦探模块的题目内容卡片铺背景图**。
2. 建议实现：
   ```
   if (this.moduleType === ModuleType.NUMBER) {
     // 卡片内先铺背景图
     Image($rawfile('background_picture/shuzizhentan1.png'))
       .width('100%')
       .height('100%')
       .objectFit(ImageFit.Cover)
       .opacity(0.9)
     // 其上叠一层半透明白色蒙层保证文字可读（如 #B3FFFFFF，约70%白）
   }
   ```
3. ⚠️ 该图是横幅（2.44：1），题目卡内容更高。若用 `ImageFit.Cover` 全卡铺图会大幅竖直裁切 —— 参考此前诗画模块经验：
   - 方案一：生成与卡片整体近似比例（如 1.0~1.6）的图片副本（如 `shuzizhentan1_card.png`），再 Cover，裁切最小；
   - 方案二：仅作为卡片下部横幅装饰（固定高 90~120vp、宽 100%），置于卡片底部，ImageFit.Fill/Contain 显示完整横幅。
4. 保证题目文字在蒙层之上清晰可见。

---

### 3.5 速算挑战 — 整页背景（susuantiaozhan.png）

- **“开始”按钮页**：`pages/QuickArithmeticTutorialPage.ets`
- **答题页**：`pages/QuickArithmeticGamePage.ets`

做法：与 3.1 完全相同——根 `Stack()` 最底层插入
```
Image($rawfile('background_picture/susuantiaozhan.png'))
  .width('100%')
  .height('100%')
  .objectFit(ImageFit.Cover)
  .opacity(0.35)
```
1024×1024 方形图，Cover 铺满完整显示，透明度 0.3~0.45 按需微调。

---

## 四、通用注意事项（踩坑提醒）

1. **背景图要放最底层**：插入到根 `Stack()` 内、原渐变 `Column()` 之前，避免被后续内容盖住或自身挡住控件。
2. **透明度理念**：「能看到完整背景图」≠ 亮度满值。整页背景请用 `opacity 0.3~0.45`；只有卡片/装饰类才允许更高（0.8~0.9+）。
3. **横幅图别硬 Cover**：`shuzizhentan1.png`（2.44:1）务必参考诗画模块 `card7~10` 的做法——必要时生成同比例副本再平铺，避免裁切错位；不要把原始资源覆盖掉，便于回退。
4. **不要动背景图源文件**：所有复制/压缩都写到 `rawfile/background_picture/` 副本，`D:\v\SiWeiTiCao_v1\background_picture\` 保持原样。
5. **UI 刷新要点**：若背景图索引是运行时随机，请将其声明为 `@State` 才能在切换时刷新（参照 QuizPage 的 `poemPageBgIndex`）。
6. **复用组件注意**：`QuestionArea` 被 QuizPage 通用复用（NUMBER/POEM/LOGIC/RIDDLE），新增逻辑必须按 `moduleType` 分支隔离，避免影响诗词/脑筋急转弯等其它模块。
7. **改完验证**：`hvigorw assembleHap` 或 DevEco Studio 构建，实机/模拟器逐模块确认背景图完整、文字可读。

---

## 五、验收标准

- [ ] 5 张图均已复制到 `entry/src/main/resources/rawfile/background_picture/`
- [ ] 视觉记忆：进“开始”页与答题页能看到完整的竖版水墨背景，无裁切变形，文字清晰
- [ ] 逻辑谜题：答题页题目内容区右下角出现 `luojimiti.png` 装饰，不遮挡题干与正文
- [ ] 指令反着来：开始页与游戏页背景为 `zhilingfanzhelai.png`，完整可见
- [ ] 数字侦探：题卡背景为 `shuzizhentan1.png`，横幅无过度裁切，题目文字可读
- [ ] 速算挑战：开始页与答题页背景为 `susuantiaozhan.png`，完整可见
- [ ] 诗画对韵 / 脑筋急转弯等其它模块页面表现不受影响
- [ ] 构建通过，无未使用 import / 变量告警

---

## 六、已知现状（供实施参考，勿重复改动）

- 诗画模块已实现「整页背景 1~6 随机 + 题目卡透明/无蒙层」：`QuizPage.ets` 内 `poemPageBgImages`（1~6）整页铺底 `opacity(0.3)`；`QuestionArea.ets` 内 `getCardBackgroundColor()` 对 POEM 返回透明（`#00000000`），卡片无背景图。
- `QuizPage.ets` 统一承载 NUMBER / POEM / LOGIC / RIDDLE 四类选择题答题，`QuestionArea` / `OptionButtons` 为其通用组件。
- 视觉记忆 / 指令反着来 / 速算挑战为独立玩法页，各有独立 `*TutorialPage`（“开始”页）与 `*GamePage`（游戏/答题页）。
- 各独立页面根容器均为 `Stack()` + 铺满渐变 `Column()` + 装饰 `Circle()`，改动时注意保留现有装饰层。
*（内容由AI生成，仅供参考）*
