# 脑力健身房

基于 HarmonyOS `ArkTS + ArkUI` 的离线脑力训练 App，开发工具为 DevEco Studio。

## 项目概览

- 产品定位：无需联网、随开随练的思维训练工具
- 核心模块：数字侦探、诗画对韵、逻辑谜题、脑筋急转弯
- 附加模块：色彩反应（限时挑战小游戏）、速算挑战（60秒心算小游戏）、视觉记忆（空间记忆小游戏）、指令反着来（逆向思维限时小游戏）、奇思妙想铺（趣味问答阅读）
- 页面流转：应用入口为 `RootTabsPage` 底部 Tab 导航容器（训练/进度/指南/我的），训练子页面通过 router 全屏沉浸式跳转
- 数据形态：题库和金句库存放在本地 `rawfile`，用户训练进度、今日与累计训练时长、金句阅读进度存放在 `Preferences`
- 运行特性：纯离线、无账号体系、无云端同步

## 当前目录结构

```text
entry/
├── src/
│   ├── main/
│   │   ├── ets/
│   │   │   ├── entryability/          # UIAbility 生命周期
│   │   │   ├── entrybackupability/    # 备份恢复扩展（已关闭）
│   │   │   ├── pages/                 # 页面层
│   │   │   │   ├── RootTabsPage.ets   # @Entry 入口，4-Tab 容器 + 新手引导弹窗
│   │           │   │   ├── Index.ets          # TrainingTab 训练首页（9 卡片）
│   │   │   │   ├── ProgressPage.ets   # ProgressTab 进度页
│   │   │   │   ├── ManualPage.ets     # ManualTab 指南页
│   │   │   │   ├── ProfilePage.ets    # ProfileTab 我的页
│   │   │   │   ├── ModuleLevelPage.ets # 模块等级选择
│   │   │   │   ├── LevelPage.ets      # 等级关卡网格
│   │   │   │   ├── QuizPage.ets       # 答题页
│   │   │   │   ├── AchievementPage.ets # 成就页
│   │   │   │   ├── FavoriteListPage.ets # 收藏列表页
│   │   │   │   ├── ColorReactionTutorialPage.ets # 色彩反应玩法介绍
│   │   │   │   ├── ColorReactionGamePage.ets     # 色彩反应游戏页
│   │   │   │   ├── ColorReactionRecordPage.ets   # 色彩反应训练记录
│   │   │   │   ├── VisualMemoryTutorialPage.ets  # 视觉记忆玩法介绍
│   │   │   │   ├── VisualMemoryGamePage.ets      # 视觉记忆游戏页
│   │   │   │   ├── VisualMemoryRecordPage.ets    # 视觉记忆训练记录
│   │   │   │   ├── ReverseInstructionTutorialPage.ets # 指令反着来玩法介绍
│   │   │   │   ├── ReverseInstructionGamePage.ets     # 指令反着来游戏页
│   │           │   │   ├── ReverseInstructionRecordPage.ets   # 指令反着来训练记录
        │   │   ├── QuickArithmeticTutorialPage.ets # 速算挑战玩法介绍
        │   │   ├── QuickArithmeticGamePage.ets     # 速算挑战游戏页
        │   │   ├── QuickArithmeticRecordPage.ets   # 速算挑战训练记录
│   │   │   │   ├── WhimsyMainPage.ets            # 奇思妙想铺主页
│   │   │   │   └── WhimsyDetailPage.ets          # 奇思妙想铺详情页
│   │   │   ├── components/            # 复用 UI 组件
│   │   │   │   ├── ModuleCard.ets     # 首页模块卡片
│   │   │   │   ├── OptionButtons.ets  # 答题选项区
│   │   │   │   ├── QuestionArea.ets   # 题目显示区
│   │   │   │   ├── ResultDialog.ets   # 答题结果弹窗
│   │   │   │   └── BeginnerGuideDialog.ets # 新手引导弹窗
│   │   │   ├── model/                 # 领域模型
│   │   │   │   ├── ModuleType.ets     # ModuleType 枚举（含 WHIMSY）+ ModuleMeta
│   │   │   │   ├── Question.ets       # Question/QuestionOption/QuestionExplanation
│   │   │   │   ├── LevelQuestionItem.ets # 关卡状态项
│   │   │   │   ├── UserProgress.ets   # ModuleProgress + AppStats
│   │   │   │   ├── Achievement.ets    # 成就定义（8项）
│   │   │   │   ├── RecentActivityRecord.ets # 最近训练记录
│   │   │   │   ├── Snippet.ets        # 金句 + 延伸阅读
│   │   │   │   ├── ColorReactionTypes.ets # 色彩反应：ReactionMode/ColorReactionQuestion/COLOR_PALETTE/ReactionStats
│   │   │   │   ├── VisualMemoryTypes.ets # 视觉记忆：VisualMemoryLevel/VisualMemoryDifficulty/VisualMemoryRound/VisualMemoryStats
│           │   │   │   ├── ReverseInstructionTypes.ets # 指令反着来：ReverseInstructionLevel/ReverseQuestionType/ReverseBlock/ReverseInstructionStats/ReverseInstructionSnapshot
        │   │   │   ├── QuickArithmeticTypes.ets # 速算挑战：ArithmeticDifficulty/ArithmeticQuestion/ArithmeticRecord/QuickArithmeticStats
│   │   │   │   ├── WhimsyItem.ets     # 奇思妙想：问答项数据模型
│   │   │   │   └── enums/
│   │   │   │       └── Level.ets      # Level 枚举 (1-4)
│   │   │   ├── repository/            # 数据仓库接口与实现
│   │   │   │   ├── QuestionRepository.ets   # 题库接口
│           │   │   │   ├── ProgressRepository.ets   # 进度接口（含色彩反应+速算挑战统计）
│   │   │   │   ├── SnippetRepository.ets    # 金句加载与缓存
│   │   │   │   ├── WhimsyRepository.ets     # 奇思妙想数据与已读状态
│   │   │   │   └── impl/
│   │   │   │       ├── QuestionRepositoryImpl.ets # 题库解析实现
│           │   │   │       └── ProgressRepositoryImpl.ets # 进度持久化实现（含色彩反应+视觉记忆+指令反着来+速算挑战+引导状态）
│   │   │   ├── viewmodel/             # 页面状态组装
│   │   │   │   ├── IndexViewModel.ets       # 训练首页
│   │   │   │   ├── ModuleViewModel.ets      # 模块页
│   │   │   │   ├── LevelPageViewModel.ets   # 等级页
│   │   │   │   ├── QuizViewModel.ets        # 答题逻辑
│   │   │   │   ├── ProgressViewModel.ets    # 进度页
│   │   │   │   ├── ColorReactionViewModel.ets # 色彩反应出题与判定
│   │   │   │   ├── VisualMemoryViewModel.ets  # 视觉记忆出题与判定
│           │   │   │   ├── ReverseInstructionViewModel.ets # 指令反着来出题与判定
        │   │   │   ├── QuickArithmeticViewModel.ets # 速算挑战出题与判定
│   │   │   │   └── WhimsyViewModel.ets      # 奇思妙想页面模型
│   │   │   ├── utils/                 # 通用工具
│   │   │   │   ├── RawFileUtil.ets          # rawfile 读取公共方法
│   │   │   │   ├── LevelQuestionItemUtil.ets # 关卡状态构建
│   │   │   │   ├── ProgressValidator.ets    # 进度一致性校验
│   │   │   │   └── RouteParamUtil.ets       # 路由参数解析
│   │   │   └── constants/             # 全局常量
│   │   │       ├── AppConstants.ets         # 模块元数据、主题色板（含 WHIMSY 主题）
│   │   │       ├── FontTokens.ets           # 字体族名令牌（含 GAME_WORD）
│   │   │       ├── LayoutTokens.ets         # 布局尺寸令牌
│   │   │       ├── LevelConfig.ets          # 等级题数配置
│   │   │       └── SemanticColorTokens.ets  # 语义色令牌
│   │   ├── resources/
│   │   │   ├── base/
│   │   │   │   ├── element/           # 字符串、颜色、浮点数资源
│   │   │   │   ├── media/             # 图标与图片资源（已清理全部未引用文件）
│           │   │   │   └── profile/           # 页面注册（20 个已注册路由）、备份配置
│   │   │   ├── dark/                  # 暗色模式资源
│   │   │   └── rawfile/               # 本地数据与素材文件
│   │   │       ├── background_picture/ # 页面背景图（all 通用 + 4 个附加模块专属 + 答题类模块图 + 奇思妙想 + 新手引导，共 10 张）
│   │   │       ├── fonts/             # 自定义字体（6 个 ttf，EntryAbility 启动时注册）
│   │   │       ├── picture_gushi/     # 答题页故事配图（1-6.png）
│   │   │       ├── snippets/          # 金句数据 JSON（50条）
│   │   │       └── questions/         # 题库 JSON
│   │   │           ├── number/        # 数字侦探 4 级
│   │   │           ├── poem/          # 诗画对韵 4 级
│   │   │           ├── logic/         # 逻辑谜题 4 级
│   │   │           └── riddle/        # 脑筋急转弯 4 级（含 question_answer.json 供奇思妙想复用）
│   │   │       └── brain_spin.mp4     # 训练首页视频素材
│   │   └── module.json5
│   └── ohosTest/
├── build-profile.json5
└── oh-package.json5
```

## 目录职责

- `entry/src/main/ets/pages`
  - 页面层，包含 `RootTabsPage.ets`（@Entry 入口，含新手引导弹窗）、`Index.ets`（TrainingTab，9 卡片）、`ProgressPage.ets`（ProgressTab）、`ManualPage.ets`（ManualTab）、`ProfilePage.ets`（ProfileTab）、`ModuleLevelPage.ets`、`LevelPage.ets`、`QuizPage.ets`、`FavoriteListPage.ets`、`AchievementPage.ets`、`ColorReactionTutorialPage.ets`（色彩反应玩法介绍）、`ColorReactionGamePage.ets`（色彩反应游戏）、`ColorReactionRecordPage.ets`（色彩反应训练记录）、`VisualMemoryTutorialPage.ets`（视觉记忆玩法介绍）、`VisualMemoryGamePage.ets`（视觉记忆游戏）、`VisualMemoryRecordPage.ets`（视觉记忆训练记录）、`ReverseInstructionTutorialPage.ets`（指令反着来玩法介绍）、`ReverseInstructionGamePage.ets`（指令反着来游戏）、`ReverseInstructionRecordPage.ets`（指令反着来训练记录）、`QuickArithmeticTutorialPage.ets`（速算挑战玩法介绍）、`QuickArithmeticGamePage.ets`（速算挑战游戏）、`QuickArithmeticRecordPage.ets`（速算挑战训练记录）、`WhimsyMainPage.ets`（奇思妙想铺主页）、`WhimsyDetailPage.ets`（奇思妙想铺详情）
- `entry/src/main/ets/components`
  - 首页模块卡片（ModuleCard）、题目区（QuestionArea）、选项区（OptionButtons）、结果弹窗（ResultDialog）、新手引导弹窗（BeginnerGuideDialog）
- `entry/src/main/ets/model`
  - 题目、模块、关卡进度、等级枚举、成就、金句、训练记录、色彩反应类型与色板（ColorReactionTypes）、视觉记忆类型与难度（VisualMemoryTypes）、指令反着来类型与快照（ReverseInstructionTypes）、速算挑战类型与统计（QuickArithmeticTypes）、奇思妙想问答项（WhimsyItem）等领域模型
- `entry/src/main/ets/repository`
  - 题库读取（QuestionRepository + Impl）、金句加载（SnippetRepository）、奇思妙想数据与已读状态（WhimsyRepository，独立 Preferences `siwei_ticao_whimsy`）、本地进度持久化（ProgressRepository + Impl，含色彩反应统计、视觉记忆统计、指令反着来统计与快照、速算挑战统计、引导状态）
- `entry/src/main/ets/viewmodel`
  - 页面状态组装与业务逻辑编排（含色彩反应 ViewModel、视觉记忆 ViewModel、指令反着来 ViewModel、速算挑战 ViewModel、奇思妙想 ViewModel）
- `entry/src/main/ets/utils`
  - rawfile 读取公共方法、关卡状态构建、路由参数解析、进度一致性校验
- `entry/src/main/ets/constants`
  - 全局常量（AppConstants 含模块元数据与主题色板，含 WHIMSY 主题）、布局令牌、字体令牌（含 GAME_WORD）、语义色令牌、等级题数配置
- `entry/src/main/resources/rawfile/questions`
  - 四大模块按等级拆分的本地题库 JSON（4模块 × 4等级 = 16 文件），其中 `riddle/question_answer.json` 含 300 条问答数据供奇思妙想铺复用
- `entry/src/main/resources/rawfile/snippets`
  - 每日金句数据集（50 条），按 category 分为 logic/poem/creativity/wisdom
- `entry/src/main/resources/base/profile`
  - 页面注册（main_pages.json，20 个已注册路由）、备份恢复配置

## 当前实现状态

- 已完成四模块、四等级、共 440 关的本地题库接入
- 已完成首页进度总览、模块页等级统计、等级页关卡状态、答题页通用交互
- 已实现答对即通关、错答不展示答案、同关卡可重复进入
- 已实现今日训练时长与累计训练时长统计（8 个训练模块实际投入时间，H:MM:SS 格式展示），进度页训练总览左侧显示今日时长、右侧显示累计时长
- 已关闭应用备份恢复，保证全新安装和卸载重装后本地训练数据都从空白基准态开始
- 已新增全局进度页 `ProgressPage`，展示训练总览（今日训练时长 + 累计训练时长）、模块完成度与等级完成度矩阵
- 已新增个人中心页 `ProfilePage`，提供清空训练数据、最近训练记录、成就/收藏入口、App 版本信息与隐私说明
- 已实现数据可靠性与容错增强：Preferences 读取容错、写入落盘保障、题库 JSON 解析容错、题目结构校验、进度一致性检查与清洗
- 已实现收藏功能：答题页可收藏/取消收藏题目，我的 Tab 可查看收藏列表并重新进入答题
- 已实现成就系统：8 项成就定义与解锁判定（其中初出茅庐/百炼成钢/全能王者/持之以恒 4 项基于累计训练时长解锁，数字侦探/诗词达人/逻辑大师/脑洞大开 4 项基于模块通关解锁），成就页展示解锁状态与描述
- 已实现每日金句功能：指南页顶部展示随机金句卡片，支持展开/折叠延伸阅读、换一句、长按复制、已读标记与进度显示
- 已实现全页面背景图视觉风格：训练/进度/指南/我的 4 个 Tab 页、收藏列表页、成就页、模块页/等级页/答题页、4 个玩法介绍页、4 个游戏页、4 个训练记录页、奇思妙想铺主页与详情页，以及新手引导弹窗，均在 Stack 底层叠加 rawfile 背景图（objectFit Cover + opacity 0.35）：通用页使用 `all.png`，模块/等级/答题页按当前模块叠加 `luojimiti.png`/`naojingzizhuanwan.png`/`shuzizhengtan.png` 等，色彩反应系使用 `secaifanying.png`、视觉记忆系使用 `shijuejiyi.png`、指令反着来系使用 `zhilingfanzhelai.png`、速算挑战系使用 `susuantiaozhan.png`、奇思妙想铺两页使用 `qisimiaoxiangpu.png`，新手引导弹窗使用 `xinshouzhinan.png`
- 卡片半透明统一通过背景色 alpha 通道实现（80% 不透明→`#CC` 前缀、85%→`#D9` 前缀），不使用 `.opacity()` 以免文字同步变淡：我的页 7 张卡片 `#CCFFFFFF`、奇思妙想铺主页卡片 `#CCFFFDF5`、详情页卡片 `#D9FFFDF5`（已读）/`#D9FFFFFF`（未读）、四个玩法介绍页步骤/难度卡片为 `#D9` 系
- 已完成全项目冗余资源与死代码清理：删除 26 个未引用文件（24 个 media 图标/图片、背景图 zhinan.png、rawfile/meta 目录），清理未使用常量（LayoutTokens ICON_* 3 项）、未使用导入与只声明未调用的私有方法；指南页金句卡与模块说明卡、玩法介绍页均为纯文字卡片（图标已移除）；本轮死代码复查清理：3 处未使用 `SemanticColorTokens` 导入（QuestionArea/ColorReactionGamePage/VisualMemoryGamePage）、`VisualMemoryViewModel` 的 `getDifficultySubtitle/getDifficultyDesc` 与 `QuickArithmeticViewModel` 的 `createKeyboardKeys/getDifficultyDesc` 4 个未调用方法、`VisualMemoryGamePage` 死常量 `COLOR_CELL_TARGET`、`ReverseInstructionGamePage` 冗余的 `questionRound++`
- 页面标题统一 fontSize 22、TextAlign.Center
- 已新增色彩反应小游戏：训练首页卡片入口 → 玩法介绍页 → 60 秒限时游戏页，Stroop 效应范式（文字颜色/文字含义/背景颜色三种模式），运行时程序化出题、3 选项，最高分/总次数/最近 5 次记录持久化，训练记录页展示
- 已新增视觉记忆小游戏：训练首页卡片入口 → 玩法介绍页 → 多轮网格记忆游戏页，网格尺寸随轮次递增（4×4 ~ 8×8），3 难度（简单/普通/困难），记住亮格位置后点击还原，最高分/最佳轮次/总次数/最近 5 次记录持久化，训练记录页展示
- 已新增指令反着来小游戏：训练首页卡片入口 → 玩法介绍页 → 限时逆向思维游戏页 + 训练记录页，2×2 马卡龙四色方块，3 难度（简单 120s/普通 90s/困难 75s），3 种指令类型（正向颜色/反向颜色/方位），连对加分连错扣分，最高分/最少错误/总次数持久化，支持中途保存与继续，最近 10 条训练记录持久化
- 已新增速算挑战小游戏：训练首页卡片入口 → 玩法介绍页 → 60 秒限时心算游戏页 + 训练记录页，3 难度（简单：20 以内加减/普通：四则运算/困难：两步混合运算），屏幕数字键盘输入，答对/答错即时反馈，暂停三选一（保存退出/继续/放弃），最高答对/累计训练/最近 5 次记录持久化
- 已新增奇思妙想铺阅读模块：训练首页卡片入口 → 6 分组主页 → 分组详情页，复用脑筋急转弯 question_answer.json（300 条），已读状态持久化，不作为训练进度统计
- 已新增首次启动新手引导弹窗（BeginnerGuideDialog）：叠加背景图（xinshouzhinan.png）、9 个模块纯文字说明卡（无图标）、卡片底色极浅暖白 `#FFFDF9` + 近黑细边框、说明文字统一中深灰 `#4A4A4A`（满足 WCAG AA 对比度）、底部"开始训练"为马卡龙蓝 `#5585EE` 实底白字按钮（带近黑细边框）、"不再显示"为白底近黑描边文字按钮（字色 `#3A3A3A`），支持"不再显示"持久化

## 架构说明

- 分层方式：`Pages -> ViewModel -> Repository`
- 页面职责：
  - `RootTabsPage.ets` 应用入口 @Entry，底部 Tab 导航容器（训练/进度/指南/我的），`onPageShow` 递增 refreshTick 触发子组件刷新，`aboutToAppear` 检查是否首次启动并弹出新手引导
  - `Index.ets`（TrainingTab）展示四模块卡片 + 色彩反应卡片 + 速算挑战卡片 + 视觉记忆卡片 + 指令反着来卡片 + 奇思妙想铺卡片（共 9 卡片），`aboutToAppear` 异步触发进度一致性检查与成就检查，加载色彩反应最高分、视觉记忆最高分/最佳轮次、指令反着来最高分/最少错误、速算挑战最高答对
  - `ModuleLevelPage.ets` 展示模块内四个等级的完成情况
  - `LevelPage.ets` 展示某等级下的关卡解锁与通关状态，题库异常时提示不可用
  - `QuizPage.ets` 负责题目渲染、答题反馈和时长累计，支持收藏按钮与 fromFavorite 模式（答对后返回收藏页而非下一关），题库异常时展示友好提示
  - `ProgressPage.ets`（ProgressTab）展示训练总览（今日训练时长 + 累计训练时长）、模块完成度与等级完成度矩阵，通过 `@Prop refreshTick + @Watch` 自动刷新
  - `ManualPage.ets`（ManualTab）指南页，展示每日金句卡片与模块训练说明（均为纯文字卡片，无图标），金句卡片支持展开延伸阅读、换一句、长按复制、已读标记
  - `ProfilePage.ets`（ProfileTab）提供清空训练数据入口、最近训练记录（可展开）、今日统计、成就/收藏导航、App 版本信息与隐私说明；清空数据时同时清除主库与奇思妙想独立库（`siwei_ticao_whimsy`），确保所有状态回归初始态
  - `FavoriteListPage.ets` 展示已收藏题目列表，按模块+等级分组，点击进入答题页（fromFavorite 模式）
  - `AchievementPage.ets` 展示 8 项成就的解锁状态与描述（4 项基于累计训练时长，4 项基于模块全通关）
  - `ColorReactionTutorialPage.ets` 色彩反应玩法介绍页，3 步说明 + "开始挑战"按钮跳转游戏页
  - `ColorReactionGamePage.ets` 色彩反应 60 秒限时游戏页，Stroop 效应三种模式出题、3 圆形选项、得分/倒计时 HUD、ResultDialog 展示成绩，最高分与总次数持久化
  - `WhimsyMainPage.ets` 奇思妙想铺主页，6 分组卡片展示已读进度，点击进入详情页
  - `WhimsyDetailPage.ets` 奇思妙想铺分组详情页，可展开/折叠问答项，点击自动标记已读
- 数据职责：
  - `QuestionRepositoryImpl` 从 `rawfile/questions` 读取题库 JSON，内置解析容错与题目结构校验
  - `SnippetRepository` 从 `rawfile/snippets` 读取金句 JSON，内置结构校验与解析容错
  - `ProgressRepositoryImpl` 通过 `Preferences` 存储已完成题目 ID、收藏列表、已读金句 ID、最近训练记录、已解锁成就、今日统计、累计训练秒数、今日训练秒数（training_today_seconds）与今日训练日期（training_today_date，独立日期键避免与答题统计跨桶污染）、色彩反应统计（reaction_stats）、视觉记忆统计（visual_memory_stats）、指令反着来统计（reverse_instruction_stats）、指令反着来对局快照（reverse_instruction_snapshot）、速算挑战统计（quick_arithmetic_stats）、新手引导状态（guide_dismissed），`resetAllProgress` 同时清除主库与奇思妙想独立库，内置读取容错与写入落盘保障
  - `WhimsyRepository` 通过独立 `Preferences`（`siwei_ticao_whimsy`）存储已读问答项 ID（whimsy_read_status），从 `rawfile/questions/riddle/question_answer.json` 读取 300 条问答数据

## 数据规则

- 通关进度按模块分别存储，键名格式为 `completed_ids_${moduleType}`
- 收藏列表存储键名为 `favorites`，值为 JSON 序列化的题目 ID 数组
- 已读金句列表存储键名为 `read_snippet_ids`，值为 JSON 序列化的金句 ID 数组
- 累计训练时长以秒存储（键名 `training_total_seconds`），今日训练时长以秒存储（键名 `training_today_seconds`，独立日期键 `training_today_date` 按本地自然日 yyyy-MM-dd 隔天重置），进度页展示时均换算为 `H:MM:SS` 格式
- 最近训练记录存储键名为 `recent_activity`，值为 JSON 序列化的记录数组（上限 50 条）
- 已解锁成就存储键名为 `unlocked_achievements`，值为 JSON 序列化的成就 ID 数组（8 项成就中：初出茅庐/百炼成钢/全能王者/持之以恒基于累计训练时长判定，数字侦探/诗词达人/逻辑大师/脑洞大开基于模块全通关判定）
- 今日统计存储键名为 `today_date` + `today_total_count` + `today_correct_count`，按本地自然日 yyyy-MM-dd 比对重置
- 色彩反应统计存储键名为 `reaction_stats`（在 `siwei_ticao_progress` Preferences），值为 JSON 序列化的 ReactionStats 对象（highScore、totalPlays、recentRecords 最近 5 次）
- 视觉记忆统计存储键名为 `visual_memory_stats`（在 `siwei_ticao_progress` Preferences），值为 JSON 序列化的 VisualMemoryStats 对象（highScore、bestRound、totalPlays、recentRecords 最近 5 次）
- 指令反着来统计存储键名为 `reverse_instruction_stats`（在 `siwei_ticao_progress` Preferences），值为 JSON 序列化的 ReverseInstructionStats 对象（totalPlays、minErrors、bestScore、records：最近 10 条 ReverseInstructionRecord）
- 指令反着来对局快照存储键名为 `reverse_instruction_snapshot`（在 `siwei_ticao_progress` Preferences），值为 JSON 序列化的 ReverseInstructionSnapshot 对象（recordId、level、remainMs、score、correct、wrong、streak、questionIndex），用于"继续游戏"恢复
- 速算挑战统计存储键名为 `quick_arithmetic_stats`（在 `siwei_ticao_progress` Preferences），值为 JSON 序列化的 QuickArithmeticStats 对象（highScore、totalPlays、recentRecords：最近 5 条 ArithmeticRecord）
- 奇思妙想已读状态存储键名为 `whimsy_read_status`（在独立 `siwei_ticao_whimsy` Preferences），值为 JSON 序列化的已读项 ID 数组
- 新手引导状态存储键名为 `guide_dismissed`（在 `siwei_ticao_progress` Preferences），值为布尔值
- 备份恢复配置已关闭，重装后不会恢复历史训练数据
- 当前没有引入 `RelationalStore`、网络接口或云端账户数据
- 色彩反应游戏不作为 ModuleType 枚举成员，是独立小游戏，出题由 ColorReactionViewModel 程序化生成（无 rawfile 题库），使用 COLOR_PALETTE（6 色）+ ReactionMode（3 模式），已接入训练计时（trainingStartMs 起点计时模式，暂停期间时间计入，trainingSettled 防重复结算）
- 视觉记忆游戏不作为 ModuleType 枚举成员，是独立小游戏，出题由 VisualMemoryViewModel 程序化生成（无 rawfile 题库），使用 VISUAL_MEMORY_DIFFICULTIES（5 级递增难度参数）+ VisualMemoryLevel（3 难度），轮次内网格尺寸递增（4→8），已接入训练计时（trainingStartMs 起点计时模式，暂停期间时间计入，trainingSettled 防重复结算）
- 指令反着来游戏不作为 ModuleType 枚举成员，是独立小游戏，出题由 ReverseInstructionViewModel 程序化生成（无 rawfile 题库），使用 REVERSE_BLOCK_COLORS（4 马卡龙色）+ ReverseQuestionType（3 指令类型）+ REVERSE_DIFFICULTIES（3 难度），2×2 固定四色方块布局，评分规则：答对 +15、答错 -10（最低 0），连对 3 题额外 +10，已接入训练计时（trainingElapsedMs + trainingLastTickMs 已消耗时长累加模式，暂停期间时间不计入，恢复后 trainingElapsedMs=0 因前序时长已在 saveAndExit 中结算，trainingSettled 防重复结算）
- 速算挑战游戏不作为 ModuleType 枚举成员，是独立小游戏，出题由 QuickArithmeticViewModel 程序化生成（无 rawfile 题库），使用 ArithmeticDifficulty（3 难度：easy/normal/hard），ARITHMETIC_DIFFICULTIES 提供难度参数（模式标签/描述/答案输入限长），60 秒倒计时连续答题，答对数+1/答错数+1，已接入训练计时（trainingStartMs 起点计时模式，暂停期间时间计入，trainingSettled 防重复结算）
- 奇思妙想铺作为 ModuleType.WHIMSY 枚举成员，但不纳入训练进度统计（totalQuestions=0、showTrainButton=false），复用 riddle 模块的 question_answer.json，**不调用 addTrainingSeconds**（不作为训练记录，不计入训练时长）

## 数据可靠性与容错

- Preferences 读取容错：键值不存在或格式异常时返回安全默认值（空数组、0），通过 `console.warn` 记录日志
- 写入落盘保障：所有 `put()` 后调用 `flush()`，flush 失败仅输出错误日志，不中断用户操作
- 题库 JSON 解析容错：解析失败返回空数组，单个文件损坏不影响其他模块或等级的正常使用
- 题目结构校验：校验 questionId 存在且为字符串、options 为长度≥2 的数组、correctIndex 合法、explanation 为字符串；校验不通过的题目被过滤
- 等级页与答题页容错：题库为空时等级页显示"题库异常，暂不可用"，答题页显示"题库加载异常，请检查本地资源"
- 进度一致性检查：训练 Tab `aboutToAppear` 异步触发 `ProgressValidator`，移除已完成 ID 和收藏列表中已不在题库中的无效条目并写回 Preferences
- 金句数据校验：缺失必填字段（id/category/content/source/thoughtPrompt/extendedReading）的记录整条丢弃，单条损坏不影响整体加载
- 金句加载容错：`snippets.json` 加载失败或返回空数组时，指南页金句模块整体隐藏

## 开发约定

- 页面返回统一使用 `this.getUIContext().getRouter().back()`，通过恢复上级页面实例触发 `onPageShow` 刷新
- Tab 子页组件（TrainingTab/ProgressTab/ManualTab/ProfileTab）无 `onPageShow`，通过 `@Prop refreshTick + @Watch` 由 RootTabsPage.onPageShow 驱动刷新
- 训练子页面（ModuleLevelPage/LevelPage/QuizPage）使用 `this.getUIContext().getRouter()` 进行路由跳转与参数读取
- 首页（TrainingTab）`aboutToAppear` 异步触发进度一致性检查（`ProgressValidator`）与成就检查，不阻塞 UI 渲染
- 答题页内容区使用 `Scroll` 容器并设置 `.align(Alignment.Top)`，确保长题干场景下仍可完整看到全部选项
- 统计数据优先基于单次进度快照生成，避免不同读取时机造成口径不一致
- rawfile 读取统一使用 `RawFileUtil.readRawFileAsString()` 公共方法，避免重复实现
- Tab 图标命名规范：`tab_xx_touched.png`（选中态）/ `tab_xx_untouched.svg`（未选中态）
- 资源文件名仅使用 `[a-zA-Z0-9_]` 字符，不使用中文命名
- 背景图页面统一约定：背景图 `Image($rawfile(...))` + width/height 100% + objectFit(Cover) + opacity 0.35 置于 Stack 底层；卡片半透明一律用背景色 alpha 通道实现（80% 不透明→`#CC` 前缀、85%→`#D9` 前缀），禁止对卡片整体使用 `.opacity()` 导致文字变淡
