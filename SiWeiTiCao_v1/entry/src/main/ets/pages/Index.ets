import { Context } from '@kit.AbilityKit';
import { ModuleCard } from '../components/ModuleCard';
import { ModuleGridCard } from '../components/ModuleGridCard';
import { AppConstants, getModuleImageResource, getModuleBadgeText, getModuleTheme } from '../constants/AppConstants';
import { ModuleType } from '../model/ModuleType';
import { HomeModuleCardModel, IndexViewModel } from '../viewmodel/IndexViewModel';
import { ProgressValidator } from '../utils/ProgressValidator';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { ReactionStats } from '../model/ColorReactionTypes';
import { VisualMemoryStats } from '../model/VisualMemoryTypes';
import { ReverseInstructionStats } from '../model/ReverseInstructionTypes';
import { QuickArithmeticStats } from '../model/QuickArithmeticTypes';

class ReactionGridCardModel {
  id: string = '';
  title: string = '';
  badge: string = '';
  badgeColor: string = '#2E7D4F';
  badgeBgColor: string = '#E4F5E8';
  imageRes: Resource = $r('app.media.module_color');
  onCardClick: () => void = () => {};

  constructor(
    id: string = '',
    title: string = '',
    badge: string = '',
    badgeColor: string = '#2E7D4F',
    badgeBgColor: string = '#E4F5E8',
    imageRes: Resource = $r('app.media.module_color'),
    onCardClick: () => void = () => {}
  ) {
    this.id = id;
    this.title = title;
    this.badge = badge;
    this.badgeColor = badgeColor;
    this.badgeBgColor = badgeBgColor;
    this.imageRes = imageRes;
    this.onCardClick = onCardClick;
  }
}

@Component
export struct TrainingTab {
  private readonly viewModel: IndexViewModel = new IndexViewModel();
  private readonly progressValidator: ProgressValidator = new ProgressValidator();
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();

  @Prop @Watch('onRefreshTickChanged') refreshTick: number = 0;
  @State modules: HomeModuleCardModel[] = [];
  @State reactionHighScore: number = 0;
  @State visualMemoryHighScore: number = 0;
  @State visualMemoryBestRound: number = 0;
  @State reverseBestScore: number = 0;
  @State reverseMinErrors: number = -1;
  @State quickArithmeticHighScore: number = 0;
  @State reactionCards: ReactionGridCardModel[] = [];

  aboutToAppear(): void {
    this.loadHomeData();
    this.runProgressValidation();
    this.reactionCards = this.buildReactionCards();
  }

  private onRefreshTickChanged(): void {
    this.loadHomeData();
  }

  private buildReactionCards(): ReactionGridCardModel[] {
    return [
      new ReactionGridCardModel('color', '色彩反应', '反应训练', '#F2789F', '#FCEAF1', $r('app.media.module_color'), () => this.openReactionPage()),
      new ReactionGridCardModel('math', '速算挑战', '心算训练', '#4DB6A0', '#E4F3EE', $r('app.media.module_math'), () => this.openQuickArithmeticPage()),
      new ReactionGridCardModel('memory', '视觉记忆', '记忆训练', '#6E9BF5', '#EAF0FC', $r('app.media.module_memory'), () => this.openVisualMemoryPage()),
      new ReactionGridCardModel('reverse', '指令反着来', '反应训练', '#F2C14E', '#FBF1DA', $r('app.media.module_reverse'), () => this.openReverseInstructionPage())
    ];
  }

  private loadHomeData(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    const baseCards: HomeModuleCardModel[] = this.viewModel.getModuleCards();
    this.viewModel.loadModuleProgress(context, baseCards)
      .then((cards: HomeModuleCardModel[]) => {
        this.modules = cards;
      })
      .catch(() => {
        this.modules = baseCards;
      });
    this.progressRepository.getReactionStats(context)
      .then((s: ReactionStats) => {
        this.reactionHighScore = s.highScore;
        this.reactionCards = this.buildReactionCards();
      })
      .catch(() => {
        this.reactionHighScore = 0;
      });
    this.progressRepository.getVisualMemoryStats(context)
      .then((s: VisualMemoryStats) => {
        this.visualMemoryHighScore = s.highScore;
        this.visualMemoryBestRound = s.bestRound;
        this.reactionCards = this.buildReactionCards();
      })
      .catch(() => {
        this.visualMemoryHighScore = 0;
        this.visualMemoryBestRound = 0;
      });
    this.progressRepository.getReverseInstructionStats(context)
      .then((s: ReverseInstructionStats) => {
        this.reverseBestScore = s.bestScore;
        this.reverseMinErrors = s.minErrors;
        this.reactionCards = this.buildReactionCards();
      })
      .catch(() => {
        this.reverseBestScore = 0;
        this.reverseMinErrors = -1;
      });
    this.progressRepository.getQuickArithmeticStats(context)
      .then((s: QuickArithmeticStats) => {
        this.quickArithmeticHighScore = s.highScore;
        this.reactionCards = this.buildReactionCards();
      })
      .catch(() => {
        this.quickArithmeticHighScore = 0;
      });
  }

  private runProgressValidation(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressValidator.validateAndClean(context).catch(() => {
      return;
    });
    this.progressRepository.checkAndUpdateAchievements(context).catch(() => {
      return;
    });
  }

  private openModulePage(moduleType: ModuleType): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ModuleLevelPage',
      params: {
        moduleType: moduleType
      }
    }).catch(() => {
      return;
    });
  }

  private openWhimsyPage(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/WhimsyMainPage'
    }).catch(() => {
      return;
    });
  }

  private openReactionPage(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ColorReactionTutorialPage'
    }).catch(() => {
      return;
    });
  }

  private openVisualMemoryPage(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/VisualMemoryTutorialPage'
    }).catch(() => {
      return;
    });
  }

  private openReverseInstructionPage(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ReverseInstructionTutorialPage'
    }).catch(() => {
      return;
    });
  }

  private openQuickArithmeticPage(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/QuickArithmeticTutorialPage'
    }).catch(() => {
      return;
    });
  }

  private getGreeting(): string {
    const hour: number = new Date().getHours();
    if (hour < 6) {
      return '夜深了';
    } else if (hour < 12) {
      return '早上好';
    } else if (hour < 18) {
      return '下午好';
    } else {
      return '晚上好';
    }
  }

  private getTodayLabel(): string {
    const now: Date = new Date();
    const weekNames: string[] = ['周日', '周一', '周二', '周三', '周四', '周五', '周六'];
    return `${now.getMonth() + 1}月${now.getDate()}日 · ${weekNames[now.getDay()]}`;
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

      Scroll() {
        Column({ space: 20 }) {
          Row() {
            Column({ space: 14 }) {
              Row({ space: 8 }) {
                Text(this.getGreeting())
                  .fontSize(FontSizeTokens.BODY_SMALL)
                  .fontWeight(FontWeightTokens.MEDIUM)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor('#2E7D4F')
                  .backgroundColor('#2E7D4F1A')
                  .borderRadius(16)
                  .padding({ left: 12, right: 12, top: 6, bottom: 6 })

                Text(this.getTodayLabel())
                  .fontSize(FontSizeTokens.CAPTION)
                  .fontWeight(FontWeightTokens.REGULAR)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor('#2E7D4F')
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)

              Text(AppConstants.APP_NAME)
                .fontSize(FontSizeTokens.HERO_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#2E7D4F')
                .lineHeight(LineHeightTokens.HERO_TITLE)
                .width('100%')
                .textAlign(TextAlign.Start)

              Text(AppConstants.APP_SUBTITLE)
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontWeight(FontWeightTokens.REGULAR)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#2E7D4F')
                .lineHeight(LineHeightTokens.BODY_LARGE)
                .width('100%')
                .textAlign(TextAlign.Start)
            }
            .layoutWeight(1)
            .alignItems(HorizontalAlign.Start)

            Video({
              src: $rawfile('brain_spin.mp4')
            })
              .width(90)
              .height(90)
              .autoPlay(true)
              .loop(true)
              .muted(true)
              .controls(false)
              .objectFit(ImageFit.Cover)
              .borderRadius(16)
              .margin({ left: 12 })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)
          .padding(24)
          .borderRadius(32)
          .backgroundColor('#D0EDDF')
          .border({ width: 1.2, color: '#1F1F1F', radius: 32 })
          .shadow({
            radius: 16,
            color: '#1A3FAF96',
            offsetX: 0,
            offsetY: 8
          })
          .margin({ top: 6, bottom: 4 })

          Row({ space: 10 }) {
            Text('智慧探险')
              .fontSize(FontSizeTokens.SECTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .layoutWeight(1)

            Stack() {
              Text('›')
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#9E9E9E')
            }
            .width(30)
            .height(30)
            .borderRadius(15)
            .border({ width: 1.2, color: '#9E9E9E' })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          Grid() {
            ForEach(this.modules, (item: HomeModuleCardModel) => {
              GridItem() {
                ModuleGridCard({
                  title: item.title,
                  badge: getModuleBadgeText(item.type),
                  badgeColor: getModuleTheme(item.type).accentColor,
                  badgeBgColor: getModuleTheme(item.type).softAccentBackgroundColor,
                  imageRes: getModuleImageResource(item.type),
                  onCardClick: () => this.openModulePage(item.type)
                })
              }
            }, (item: HomeModuleCardModel) => item.type)
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(LayoutTokens.GRID_CARD_COLUMNS_GAP)
          .rowsGap(LayoutTokens.GRID_CARD_ROWS_GAP)
          .width('100%')

          Row({ space: 10 }) {
            Text('反应挑战')
              .fontSize(FontSizeTokens.SECTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .layoutWeight(1)

            Stack() {
              Text('›')
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#9E9E9E')
            }
            .width(30)
            .height(30)
            .borderRadius(15)
            .border({ width: 1.2, color: '#9E9E9E' })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          Grid() {
            ForEach(this.reactionCards, (item: ReactionGridCardModel) => {
              GridItem() {
                ModuleGridCard({
                  title: item.title,
                  badge: item.badge,
                  badgeColor: item.badgeColor,
                  badgeBgColor: item.badgeBgColor,
                  imageRes: item.imageRes,
                  onCardClick: item.onCardClick
                })
              }
            }, (item: ReactionGridCardModel) => item.id)
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(LayoutTokens.GRID_CARD_COLUMNS_GAP)
          .rowsGap(LayoutTokens.GRID_CARD_ROWS_GAP)
          .width('100%')

          Row({ space: 10 }) {
            Text('创意工坊')
              .fontSize(FontSizeTokens.SECTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .layoutWeight(1)

            Stack() {
              Text('›')
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#9E9E9E')
            }
            .width(30)
            .height(30)
            .borderRadius(15)
            .border({ width: 1.2, color: '#9E9E9E' })
          }
          .width('100%')
          .alignItems(VerticalAlign.Center)

          ModuleCard({
            moduleType: ModuleType.WHIMSY,
            title: '奇思妙想铺',
            subtitle: '脑洞补给 · 随点随看 · 不作为训练记录',
            totalQuestions: 0,
            completedCount: 0,
            showTrainButton: false,
            onCardClick: () => this.openWhimsyPage()
          })

        }
        .width('100%')
        .padding({ left: 18, right: 18, top: 28, bottom: 28 })
      }
      .scrollBar(BarState.Off)
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
