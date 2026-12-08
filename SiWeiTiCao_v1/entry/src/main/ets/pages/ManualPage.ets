import { Context } from '@kit.AbilityKit';
import { pasteboard } from '@kit.BasicServicesKit';
import { getHomeTheme, getModuleTheme } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { ModuleType } from '../model/ModuleType';
import { Snippet } from '../model/Snippet';
import { SnippetRepository } from '../repository/SnippetRepository';
import { ProgressRepository } from '../repository/ProgressRepository';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { LayoutTokens } from '../constants/LayoutTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';

class ModuleManualData {
  moduleType: ModuleType = ModuleType.NUMBER;
  emoji: string = '';
  name: string = '';
  methodTitle: string = '';
  methodContent: string = '';
  methodHighlight: string = '';
  dailyTitle: string = '';
  dailyContent: string = '';

  constructor(
    moduleType: ModuleType = ModuleType.NUMBER,
    emoji: string = '',
    name: string = '',
    methodTitle: string = '',
    methodContent: string = '',
    methodHighlight: string = '',
    dailyTitle: string = '',
    dailyContent: string = ''
  ) {
    this.moduleType = moduleType;
    this.emoji = emoji;
    this.name = name;
    this.methodTitle = methodTitle;
    this.methodContent = methodContent;
    this.methodHighlight = methodHighlight;
    this.dailyTitle = dailyTitle;
    this.dailyContent = dailyContent;
  }
}

class CategoryDisplayInfo {
  label: string = '';

  constructor(label: string = '') {
    this.label = label;
  }
}

function getCategoryDisplay(category: string): CategoryDisplayInfo {
  switch (category) {
    case 'logic':
      return new CategoryDisplayInfo('逻辑思维');
    case 'poem':
      return new CategoryDisplayInfo('诗意哲思');
    case 'creativity':
      return new CategoryDisplayInfo('创意火花');
    case 'wisdom':
      return new CategoryDisplayInfo('人文智慧');
    default:
      return new CategoryDisplayInfo('逻辑思维');
  }
}

function getCategoryAccentColor(category: string): string {
  switch (category) {
    case 'logic':
      return '#4D9B7C';
    case 'poem':
      return '#9B72E9';
    case 'creativity':
      return '#E18A52';
    case 'wisdom':
      return '#6F8FEA';
    default:
      return '#6F8FEA';
  }
}

const MANUAL_DATA: ModuleManualData[] = [
  new ModuleManualData(
    ModuleType.NUMBER,
    'ic_number',
    '数字侦探',
    '解题心法',
    '面对一串数字，不要急于寻找"答案公式"。请先扮演好"侦探"的角色，观察现场的每一个细节：是递增还是递减？差值在变化吗？是否涉及奇偶、质数、平方或拆分？\n\n核心技巧：寻找"序"的规律，而非"数"本身。尝试"做差法"（看相邻两项的差），这是发现隐藏规律最常用的基本工具。',
    '核心技巧',
    '日常精进',
    '不要只在App里找规律。出门看车牌，购物看账单，甚至观察地铁到站时间的间隔，尝试在心中推导它们背后的模式。你会发现，数学不是课本上的公式，而是世界的底层语言。这种能力在预算规划、日程安排、数据分析中是无价之宝。'
  ),
  new ModuleManualData(
    ModuleType.POEM,
    'ic_poem',
    '诗画对韵',
    '解题心法',
    '这并非考察背诵，而是考验"通感"。请忽略具体的字词，去感受题面描绘的"画面"与"氛围"：是孤寂的寒江，还是热闹的春景？是边塞的铁马冰河，还是田园的细雨微风？\n\n核心技巧：化身"造境师"，在脑海中生成一幅画，再去找寻能为这幅画题词的诗句。正确选项往往是描绘了最匹配"意境"的那一句。',
    '核心技巧',
    '日常精进',
    '看到落日晚霞时，除了"好美"，能否想起"落霞与孤鹜齐飞"？遇到挫折时，除了沮丧，能否体会"一蓑烟雨任平生"的豁达？尝试用诗句或精确的意象描述你当下的感受，这是提升语言表达能力、增强共情与审美素养的捷径。在日常生活中，它能让你成为一个更细腻、更具魅力的沟通者。'
  ),
  new ModuleManualData(
    ModuleType.LOGIC,
    'ic_logic',
    '逻辑谜题',
    '解题心法',
    '无论题目看起来多么错综复杂，其核心都像是一道"数学方程式"的变体。请先理清元素与属性，然后将文字条件转化为清晰的"是"与"否"的约束。\n\n核心技巧：善用"排除法"和"假设法"。一张草稿纸，画个简单的表格，将信息可视化，是破解复杂关系最有力的武器。当推理陷入僵局，大胆假设一个条件成立，看它是否会引发矛盾，这是逻辑学中最经典的"反证法"思维。',
    '核心技巧',
    '日常精进',
    '逻辑是避免被忽悠的铠甲。在网络信息洪流中，试着去拆解热点事件的来龙去脉，分辨哪些是事实，哪些是观点，哪些是未经证实的推论。逻辑能力能让你在决策判断、职场沟通、甚至阅读网络新闻时，都保持一份难得的清醒与理智。'
  ),
  new ModuleManualData(
    ModuleType.RIDDLE,
    'ic_riddle',
    '脑筋急转弯',
    '解题心法',
    '请暂时放下你所有的"常识"。这是一个让大脑进行"思维侧空翻"的模块。它的乐趣在于，答案往往藏在题目的"字缝"里，而非"字面"上。\n\n核心技巧：关注语言本身，而非现实逻辑。思考谐音、双关、重新断句，或者最简单的"如果我不是人/动物/物体，那答案会是什么？"',
    '核心技巧',
    '日常精进',
    '这是一种"解构"的智慧，能帮你打破僵化的思维定式。在生活中遇到难题时，试着用"脑筋急转弯"的方式重新定义问题。这种幽默感和转换视角的能力，是缓解压力、激发创意、打造破冰话题的绝佳武器。它让你成为一个更有趣、更具创造力的人。'
  )
];

@Component
export struct ManualTab {
  @Prop @Watch('onRefreshTickChange') refreshTick: number = 0;
  @State expandedModules: boolean[] = [false, false, false, false];
  @State snippetsLoaded: boolean = false;
  @State currentSnippet: Snippet | null = null;
  @State readIds: string[] = [];
  @State isSnippetExpanded: boolean = false;
  @State isTransitioning: boolean = false;
  @State snippetOpacity: number = 1;

  private snippetRepository: SnippetRepository = new SnippetRepository();
  private progressRepository: ProgressRepository = new ProgressRepositoryImpl();
  private allSnippets: Snippet[] = [];
  private readTimerId: number = -1;
  private snippetReadMarked: boolean = false;

  onRefreshTickChange(): void {
    this.refreshReadIds();
  }

  private toggleExpand(index: number): void {
    const newList: boolean[] = [...this.expandedModules];
    newList[index] = !newList[index];
    this.expandedModules = newList;
  }

  aboutToAppear(): void {
    this.loadSnippets();
  }

  aboutToDisappear(): void {
    this.clearReadTimer();
  }

  private async loadSnippets(): Promise<void> {
    try {
      const context: Context = this.getUIContext().getHostContext() as Context;
      this.allSnippets = await this.snippetRepository.getSnippets(context);
      this.readIds = await this.progressRepository.getReadSnippetIds(context);
      if (this.allSnippets.length > 0) {
        this.pickRandomSnippet();
      }
      this.snippetsLoaded = true;
    } catch (error) {
      console.warn(`[ManualTab] 加载金句失败: ${(error as Error).message ?? '未知错误'}`);
      this.snippetsLoaded = true;
    }
  }

  private async refreshReadIds(): Promise<void> {
    try {
      const context: Context = this.getUIContext().getHostContext() as Context;
      this.readIds = await this.progressRepository.getReadSnippetIds(context);
    } catch (error) {
      console.warn(`[ManualTab] 刷新已读列表失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  private pickRandomSnippet(): void {
    if (this.allSnippets.length === 0) {
      return;
    }

    const unreadSnippets: Snippet[] = this.allSnippets.filter((s: Snippet) => !this.readIds.includes(s.id));
    const pool: Snippet[] = unreadSnippets.length > 0 ? unreadSnippets : this.allSnippets;

    if (pool.length === 1) {
      this.currentSnippet = pool[0];
      this.resetReadTimer();
      return;
    }

    let candidate: Snippet;
    do {
      const randomIndex: number = Math.floor(Math.random() * pool.length);
      candidate = pool[randomIndex];
    } while (this.currentSnippet !== null && candidate.id === this.currentSnippet.id);

    this.currentSnippet = candidate;
    this.resetReadTimer();
  }

  private switchSnippet(): void {
    if (this.isTransitioning) {
      return;
    }

    this.clearReadTimer();
    this.markCurrentSnippetRead();

    this.isTransitioning = true;
    this.isSnippetExpanded = false;

    this.getUIContext().animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
      this.snippetOpacity = 0;
    });

    setTimeout(() => {
      this.pickRandomSnippet();
      this.snippetReadMarked = false;
      this.getUIContext().animateTo({ duration: 300, curve: Curve.EaseInOut }, () => {
        this.snippetOpacity = 1;
      });
      setTimeout(() => {
        this.isTransitioning = false;
      }, 300);
    }, 300);
  }

  private resetReadTimer(): void {
    this.clearReadTimer();
    this.snippetReadMarked = false;
    this.readTimerId = setTimeout(() => {
      this.markCurrentSnippetRead();
    }, 3000);
  }

  private clearReadTimer(): void {
    if (this.readTimerId !== -1) {
      clearTimeout(this.readTimerId);
      this.readTimerId = -1;
    }
  }

  private async markCurrentSnippetRead(): Promise<void> {
    if (this.snippetReadMarked || this.currentSnippet === null) {
      return;
    }
    this.snippetReadMarked = true;
    try {
      const context: Context = this.getUIContext().getHostContext() as Context;
      await this.progressRepository.markSnippetRead(context, this.currentSnippet.id);
      this.readIds = await this.progressRepository.getReadSnippetIds(context);
    } catch (error) {
      console.warn(`[ManualTab] 标记已读失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  private getReadProgressText(): string {
    const total: number = this.allSnippets.length;
    if (total === 0) {
      return '';
    }
    if (this.readIds.length >= total) {
      return '已全部读完';
    }
    return `已读 ${this.readIds.length} / ${total} 条`;
  }

  private handleSnippetCardClick(): void {
    this.getUIContext().animateTo({ duration: 250, curve: Curve.EaseInOut }, () => {
      this.isSnippetExpanded = !this.isSnippetExpanded;
    });
  }

  private handleCopySnippet(): void {
    if (this.currentSnippet === null) {
      return;
    }
    const copyText: string = `${this.currentSnippet.content} —— ${this.currentSnippet.source}`;
    try {
      const pasteData: pasteboard.PasteData = pasteboard.createData(pasteboard.MIMETYPE_TEXT_PLAIN, copyText);
      pasteboard.getSystemPasteboard().setData(pasteData);
      this.getUIContext().getPromptAction().showToast({
        message: '已复制到剪贴板',
        duration: 1500
      });
    } catch (error) {
      console.warn(`[ManualTab] 复制失败: ${(error as Error).message ?? '未知错误'}`);
    }
  }

  @Builder
  HighlightTextBuilder(fullText: string, highlight: string, accentColor: string) {
    Text() {
      Span(fullText.substring(0, fullText.indexOf(highlight)))
        .fontSize(FontSizeTokens.CAPTION)
        .fontColor(SemanticColorTokens.TEXT_PRIMARY)
      Span(highlight)
        .fontSize(FontSizeTokens.CAPTION)
        .fontColor(accentColor)
        .fontWeight(FontWeightTokens.BOLD)
      Span(fullText.substring(fullText.indexOf(highlight) + highlight.length))
        .fontSize(FontSizeTokens.CAPTION)
        .fontColor(SemanticColorTokens.TEXT_PRIMARY)
    }
    .fontFamily(FontTokens.ROUNDED_FONT)
    .lineHeight(LineHeightTokens.CAPTION)
    .width('100%')
    .textAlign(TextAlign.Start)
  }

  @Builder
  ModuleCardBuilder(data: ModuleManualData, index: number) {
    Column() {
      Row({ space: 12 }) {
        Text(data.name)
          .fontSize(FontSizeTokens.FUNCTION_TITLE)
          .fontWeight(FontWeightTokens.BOLD)
          .fontColor(SemanticColorTokens.TEXT_PRIMARY)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .lineHeight(LineHeightTokens.FUNCTION_TITLE)
          .layoutWeight(1)

        Text(this.expandedModules[index] ? '▼' : '▶')
          .fontSize(FontSizeTokens.CAPTION)
          .fontColor(SemanticColorTokens.TEXT_SECONDARY)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .lineHeight(LineHeightTokens.CAPTION)
      }
      .width('100%')
      .padding(LayoutTokens.CARD_PADDING)
      .onClick(() => {
        this.toggleExpand(index);
      })

      if (this.expandedModules[index]) {
        Column({ space: 18 }) {
          Column({ space: 10 }) {
            Text(data.methodTitle)
              .fontSize(FontSizeTokens.BODY)
              .fontWeight(FontWeightTokens.BOLD)
              .fontColor(getModuleTheme(data.moduleType).accentColor)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.BODY)
              .width('100%')
              .textAlign(TextAlign.Start)

            this.HighlightTextBuilder(data.methodContent, data.methodHighlight, getModuleTheme(data.moduleType).accentColor)
          }
          .width('100%')

          Column({ space: 10 }) {
            Text(data.dailyTitle)
              .fontSize(FontSizeTokens.BODY)
              .fontWeight(FontWeightTokens.BOLD)
              .fontColor(getModuleTheme(data.moduleType).accentColor)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.BODY)
              .width('100%')
              .textAlign(TextAlign.Start)

            Text(data.dailyContent)
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .lineHeight(LineHeightTokens.CAPTION)
              .width('100%')
              .textAlign(TextAlign.Start)
          }
          .width('100%')
        }
        .width('100%')
        .padding({ left: 22, right: 22, bottom: 22 })
      }
    }
    .width('100%')
    .linearGradient({
      direction: GradientDirection.Bottom,
      colors: this.expandedModules[index]
        ? [[getModuleTheme(data.moduleType).softAccentBackgroundColor, 0.0], [getModuleTheme(data.moduleType).cardBackgroundColor, 1.0]]
        : [[getModuleTheme(data.moduleType).cardBackgroundColor, 0.0], [getModuleTheme(data.moduleType).cardBackgroundColor, 1.0]]
    })
    .borderRadius(LayoutTokens.CARD_RADIUS)
    .border({
      width: 1.2,
      color: getModuleTheme(data.moduleType).cardBorderColor,
      radius: LayoutTokens.CARD_RADIUS
    })
    .shadow({
      radius: LayoutTokens.CARD_SHADOW_RADIUS,
      color: getModuleTheme(data.moduleType).cardShadowColor,
      offsetX: 0,
      offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
    })
    .clip(true)
  }

  @Builder
  SnippetCardBuilder() {
    if (this.currentSnippet !== null) {
      Column() {
        Row({ space: 8 }) {
          Text(getCategoryDisplay(this.currentSnippet.category).label)
            .fontSize(FontSizeTokens.CAPTION)
            .fontColor(getCategoryAccentColor(this.currentSnippet.category))
            .fontWeight(FontWeightTokens.MEDIUM)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .lineHeight(LineHeightTokens.CAPTION)
        }
        .width('100%')

        Text(this.currentSnippet.content)
          .fontSize(FontSizeTokens.BODY_LARGE)
          .fontWeight(FontWeightTokens.MEDIUM)
          .fontFamily(FontTokens.POETIC_FONT)
          .fontColor(SemanticColorTokens.TEXT_PRIMARY)
          .lineHeight(LineHeightTokens.BODY_LARGE)
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ top: 14 })

        Text(`—— ${this.currentSnippet.source}`)
          .fontSize(FontSizeTokens.CAPTION)
          .fontFamily(FontTokens.POETIC_FONT)
          .fontColor(SemanticColorTokens.TEXT_SECONDARY)
          .lineHeight(LineHeightTokens.CAPTION)
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ top: 8 })

        Text(this.currentSnippet.thoughtPrompt)
          .fontSize(FontSizeTokens.BODY_SMALL)
          .fontFamily(FontTokens.POETIC_FONT)
          .fontColor(getCategoryAccentColor(this.currentSnippet.category))
          .lineHeight(LineHeightTokens.BODY_SMALL)
          .width('100%')
          .textAlign(TextAlign.Start)
          .margin({ top: 12 })

        if (this.isSnippetExpanded) {
          Column({ space: 12 }) {
            Divider()
              .color('#E5E7EB')

            Text(this.currentSnippet.extendedReading.summary)
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.POETIC_FONT)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.BODY)
              .width('100%')
              .textAlign(TextAlign.Start)

            Text(this.currentSnippet.extendedReading.keyInsight)
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.POETIC_FONT)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.BODY)
              .width('100%')
              .textAlign(TextAlign.Start)

            if (this.currentSnippet.extendedReading.reflectionQuestion.length > 0) {
              Divider()
                .color('#E5E7EB')

              Text(this.currentSnippet.extendedReading.reflectionQuestion)
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.POETIC_FONT)
                .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                .fontStyle(FontStyle.Italic)
                .lineHeight(LineHeightTokens.CAPTION)
                .width('100%')
                .textAlign(TextAlign.Start)
            }
          }
          .width('100%')
          .margin({ top: 12 })
          .transition(TransitionEffect.OPACITY)
        }

        Row() {
          Text(this.getReadProgressText())
            .fontSize(FontSizeTokens.CAPTION_SMALL)
            .fontColor(SemanticColorTokens.TEXT_TERTIARY)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .lineHeight(LineHeightTokens.CAPTION_SMALL)

          Blank()

          Button('换一句')
            .type(ButtonType.Normal)
            .height(32)
            .fontSize(FontSizeTokens.BODY)
            .fontColor('#FFFFFF')
            .backgroundColor(getCategoryAccentColor(this.currentSnippet.category))
            .borderRadius(LayoutTokens.BUTTON_RADIUS)
            .padding({ left: 16, right: 16 })
            .enabled(!this.isTransitioning)
            .onClick(() => {
              this.switchSnippet();
            })
        }
        .width('100%')
        .margin({ top: 16 })
      }
      .width('100%')
      .padding(LayoutTokens.CARD_PADDING)
      .backgroundColor(SemanticColorTokens.WHITE_ALPHA)
      .borderRadius(LayoutTokens.CARD_RADIUS)
      .border({
        width: 1.2,
        color: '#1F1F1F',
        radius: LayoutTokens.CARD_RADIUS
      })
      .shadow({
        radius: LayoutTokens.CARD_SHADOW_RADIUS,
        color: '#1F293720',
        offsetX: 0,
        offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
      })
      .opacity(this.snippetOpacity)
      .onClick(() => {
        this.handleSnippetCardClick();
      })
      .gesture(
        LongPressGesture({ repeat: false, duration: 500 })
          .onAction(() => {
            this.handleCopySnippet();
          })
      )
    } else if (this.snippetsLoaded && this.currentSnippet === null) {
      Column() {
        Text('今日金句加载中…')
          .fontSize(FontSizeTokens.BODY)
          .fontColor(SemanticColorTokens.TEXT_TERTIARY)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .lineHeight(LineHeightTokens.BODY)
      }
      .width('100%')
      .padding(LayoutTokens.CARD_PADDING)
      .backgroundColor(SemanticColorTokens.WHITE_ALPHA)
      .borderRadius(LayoutTokens.CARD_RADIUS)
      .border({
        width: 1.2,
        color: '#1F1F1F',
        radius: LayoutTokens.CARD_RADIUS
      })
      .shadow({
        radius: LayoutTokens.CARD_SHADOW_RADIUS,
        color: '#1F293720',
        offsetX: 0,
        offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
      })
    }
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000000')

      Image($rawfile('background_picture/all.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Column() {
        Scroll() {
          Column({ space: 20 }) {
            Column({ space: 10 }) {
              Text('脑力使用说明书')
                .fontSize(FontSizeTokens.PAGE_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                .lineHeight(LineHeightTokens.PAGE_TITLE)
                .width('100%')
                .textAlign(TextAlign.Center)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
            .padding({ left: 24, right: 24, top: 14, bottom: 14 })
            .backgroundColor('#EAF4E0')
            .borderRadius(24)
            .shadow({
              radius: 10,
              color: '#1F293718',
              offsetX: 0,
              offsetY: 4
            })
            Column({ space: 14 }) {
              Row({ space: 14 }) {
                Text('大脑和肌肉一样，用进废退。随时可以开始一场无需器械、不占大块时间的"大脑普拉提"。')
                  .fontSize(FontSizeTokens.BODY)
                  .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .lineHeight(LineHeightTokens.BODY)
                  .layoutWeight(1)
              }
              .width('100%')
              .alignItems(VerticalAlign.Top)
            }
            .width('100%')
            .padding(LayoutTokens.CARD_PADDING)
            .backgroundColor(getHomeTheme().heroBackgroundColor)
            .borderRadius(LayoutTokens.CARD_RADIUS)
            .border({
              width: 1.2,
              color: '#1F1F1F',
              radius: LayoutTokens.CARD_RADIUS
            })
            .shadow({
              radius: LayoutTokens.CARD_SHADOW_RADIUS,
              color: '#1F29371A',
              offsetX: 0,
              offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
            })

            if (this.snippetsLoaded && this.allSnippets.length > 0) {
              this.SnippetCardBuilder()
            }

            ForEach(MANUAL_DATA, (data: ModuleManualData, index: number) => {
              this.ModuleCardBuilder(data, index as number)
            }, (data: ModuleManualData, index: number) => `${data.moduleType}-${index}`)

            Text('纯本地 · 无联网 · 所有数据仅存于本机')
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontColor(SemanticColorTokens.TEXT_TERTIARY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.CAPTION_SMALL)
              .width('100%')
              .textAlign(TextAlign.Center)
              .margin({ top: 8, bottom: 16 })
          }
          .width('100%')
          .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 28, bottom: 20 })
        }
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
