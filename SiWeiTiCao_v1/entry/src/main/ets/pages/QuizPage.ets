import { Context } from '@kit.AbilityKit';
import { OptionButtons } from '../components/OptionButtons';
import { QuestionArea } from '../components/QuestionArea';
import { ResultDialog } from '../components/ResultDialog';
import { getModuleTheme, ModuleThemePalette } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { Question } from '../model/Question';
import { ModuleType } from '../model/ModuleType';
import { Level } from '../model/enums/Level';
import { RecentActivityRecord } from '../model/RecentActivityRecord';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { parseLevel, parseModuleType } from '../utils/RouteParamUtil';
import { QuizAnswerResult, QuizRouteParams, QuizViewModel } from '../viewmodel/QuizViewModel';

@Entry
@Component
struct QuizPage {
  private readonly viewModel: QuizViewModel = new QuizViewModel();
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();
  private questionStartTimestamp: number = 0;
  private currentModuleType: ModuleType = ModuleType.NUMBER;
  private currentLevel: Level = Level.LEVEL_1;
  private fromFavorite: boolean = false;
  private lastLevelQuestionAnswered: boolean = false;
  @State poemPageBgIndex: number = 0;
  private readonly poemPageBgImages: Resource[] = [
    $rawfile('picture_gushi/1.png'),
    $rawfile('picture_gushi/2.png'),
    $rawfile('picture_gushi/3.png'),
    $rawfile('picture_gushi/4.png'),
    $rawfile('picture_gushi/5.png'),
    $rawfile('picture_gushi/6.png')
  ];

  @State moduleTitle: string = '';
  @State levelLabel: string = '';
  @State currentQuestion: Question = new Question();
  @State currentIndex: number = 1;
  @State totalQuestions: number = 0;
  @State loading: boolean = true;
  @State errorMessage: string = '';
  @State dialogVisible: boolean = false;
  @State dialogIsCorrect: boolean = false;
  @State dialogTitle: string = '';
  @State dialogContent: string = '';
  @State dialogPrimaryText: string = '关闭';
  @State isFavorite: boolean = false;
  @State isPoemModule: boolean = false;
  @State isNumberModule: boolean = false;
  @State isLogicModule: boolean = false;
  @State isRiddleModule: boolean = false;

  aboutToAppear(): void {
    this.loadQuestions();
  }

  aboutToDisappear(): void {
    this.questionStartTimestamp = 0;
  }

  private buildRouteParams(): QuizRouteParams {
    const params: QuizRouteParams = this.getUIContext().getRouter().getParams() as QuizRouteParams;
    const routeParams: QuizRouteParams = new QuizRouteParams();
    routeParams.moduleType = parseModuleType(params?.moduleType as string);
    routeParams.level = parseLevel(params?.level as number);
    routeParams.questionId = params?.questionId ?? '';
    routeParams.fromFavorite = params?.fromFavorite === true;
    return routeParams;
  }

  private loadQuestions(): void {
    this.loading = true;
    this.errorMessage = '';

    const context: Context = this.getUIContext().getHostContext() as Context;
    const routeParams: QuizRouteParams = this.buildRouteParams();
    this.currentModuleType = routeParams.moduleType;
    this.currentLevel = routeParams.level;
    this.fromFavorite = routeParams.fromFavorite;
    if (this.currentModuleType === ModuleType.POEM) {
      this.poemPageBgIndex = Math.floor(Math.random() * 6);
      this.isPoemModule = true;
    }
    if (this.currentModuleType === ModuleType.NUMBER) {
      this.isNumberModule = true;
    }
    if (this.currentModuleType === ModuleType.LOGIC) {
      this.isLogicModule = true;
    }
    if (this.currentModuleType === ModuleType.RIDDLE) {
      this.isRiddleModule = true;
    }

    this.viewModel.initialize(context, routeParams)
      .then(() => {
        if (this.viewModel.isUnavailable()) {
          this.errorMessage = '题库加载异常，请检查本地资源';
          this.loading = false;
          return;
        }
        this.syncFromViewModel();
        this.startQuestionTiming();
        this.loading = false;
        this.checkFavoriteStatus();
      })
      .catch((error: Error) => {
        this.errorMessage = `题库加载失败：${error.message}`;
        this.loading = false;
      });
  }

  private syncFromViewModel(): void {
    this.moduleTitle = this.viewModel.getModuleTitle();
    this.levelLabel = this.viewModel.getLevelLabel();
    this.currentQuestion = this.viewModel.getCurrentQuestion();
    this.currentIndex = this.viewModel.getCurrentIndex();
    this.totalQuestions = this.viewModel.getTotalQuestions();
  }

  private checkFavoriteStatus(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.isFavorite(context, this.currentQuestion.id)
      .then((isFav: boolean) => {
        this.isFavorite = isFav;
      })
      .catch(() => {
        this.isFavorite = false;
      });
  }

  private handleFavoriteToggle(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    if (this.isFavorite) {
      this.progressRepository.removeFavorite(context, this.currentQuestion.id)
        .then(() => {
          this.isFavorite = false;
          this.getUIContext().getPromptAction().showToast({
            message: '已取消收藏',
            duration: 1500
          });
          this.notifyGlobalRefresh();
        })
        .catch(() => {
          return;
        });
    } else {
      this.progressRepository.addFavorite(context, this.currentQuestion.id)
        .then(() => {
          this.isFavorite = true;
          this.getUIContext().getPromptAction().showToast({
            message: '已收藏',
            duration: 1500
          });
          this.notifyGlobalRefresh();
        })
        .catch(() => {
          return;
        });
    }
  }

  private handleOptionSelect(optionKey: string): void {
    const answeredDuration: number = this.consumeAnsweredDuration();
    this.saveAnsweredDuration(answeredDuration);

    this.viewModel.submitAnswer(optionKey)
      .then((result: QuizAnswerResult) => {
        if (result.isCorrect) {
          const isLastQuestion: boolean = this.viewModel.isLastQuestion();
          this.lastLevelQuestionAnswered = isLastQuestion;
          if (isLastQuestion && !this.fromFavorite) {
            this.currentIndex = this.totalQuestions;
          }
          this.triggerAchievementCheck();
          this.notifyGlobalRefresh();
        }
        this.dialogVisible = true;
        this.dialogIsCorrect = result.isCorrect;
        this.dialogTitle = result.title;
        this.dialogContent = result.content;
        if (this.fromFavorite) {
          this.dialogPrimaryText = result.isCorrect ? '返回收藏页' : '关闭';
        } else if (result.isCorrect && this.lastLevelQuestionAnswered) {
          this.dialogPrimaryText = '返回等级页';
        } else {
          this.dialogPrimaryText = result.isCorrect ? '下一关' : '关闭';
        }
        this.saveActivityRecord(result.isCorrect);
      })
      .catch((error: Error) => {
        this.dialogVisible = true;
        this.dialogIsCorrect = false;
        this.dialogTitle = '提交失败';
        this.dialogContent = `保存答题结果失败：${error.message}`;
        this.dialogPrimaryText = '关闭';
      });
  }

  private handlePrimaryAction(): void {
    if (!this.dialogIsCorrect) {
      this.dialogVisible = false;
      this.startQuestionTiming();
      return;
    }

    if (this.fromFavorite) {
      this.dialogVisible = false;
      this.handleBack().catch(() => {
        return;
      });
      return;
    }

    if (this.lastLevelQuestionAnswered) {
      this.dialogVisible = false;
      this.handleBack().catch(() => {
        return;
      });
      return;
    }

    const hasNext: boolean = this.viewModel.moveToNextQuestion();
    this.dialogVisible = false;

    if (hasNext) {
      if (this.isPoemModule) {
        this.poemPageBgIndex = Math.floor(Math.random() * 6);
      }
      this.syncFromViewModel();
      this.startQuestionTiming();
      this.checkFavoriteStatus();
      return;
    }

    this.dialogVisible = true;
    this.dialogIsCorrect = true;
    this.dialogTitle = '当前等级完成';
    this.dialogContent = '这一等级的题目已经全部完成，现在可以返回当前等级页查看全部关卡状态。';
    this.dialogPrimaryText = '返回等级页';
  }

  private handleDialogClose(): void {
    this.dialogVisible = false;
    if (!this.dialogIsCorrect) {
      this.startQuestionTiming();
    }
  }

  private async handleBack(): Promise<void> {
    this.questionStartTimestamp = 0;
    this.getUIContext().getRouter().back();
  }

  private startQuestionTiming(): void {
    this.questionStartTimestamp = Date.now();
  }

  private consumeAnsweredDuration(): number {
    if (this.questionStartTimestamp <= 0) {
      return 0;
    }

    const durationSeconds: number = Math.floor((Date.now() - this.questionStartTimestamp) / 1000);
    this.questionStartTimestamp = 0;
    return durationSeconds;
  }

  private saveAnsweredDuration(durationSeconds: number): void {
    if (durationSeconds <= 0) {
      return;
    }

    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.addTrainingSeconds(context, durationSeconds).catch(() => {
      return;
    });
  }

  private saveActivityRecord(isCorrect: boolean): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    const record: RecentActivityRecord = new RecentActivityRecord(
      this.currentModuleType,
      this.currentLevel as number,
      this.currentQuestion.id,
      isCorrect,
      Date.now()
    );
    this.progressRepository.saveActivityRecord(context, record).catch(() => {
      return;
    });
  }

  private triggerAchievementCheck(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.checkAndUpdateAchievements(context).catch(() => {
      return;
    });
  }

  private notifyGlobalRefresh(): void {
    const currentTick: number = AppStorage.get<number>('progressRefreshTick') ?? 0;
    AppStorage.set<number>('progressRefreshTick', currentTick + 1);
  }

  private getTheme(): ModuleThemePalette {
    return getModuleTheme(this.currentModuleType);
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(this.getTheme().pageBackgroundColor)

      if (this.isPoemModule) {
        Image(this.poemPageBgImages[this.poemPageBgIndex])
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .opacity(0.3)
      }

      if (this.isNumberModule) {
        Image($rawfile('background_picture/shuzizhengtan.png'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .opacity(0.3)
      }

      if (this.isLogicModule) {
        Image($rawfile('background_picture/luojimiti.png'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .opacity(0.3)
      }

      if (this.isRiddleModule) {
        Image($rawfile('background_picture/naojingzizhuanwan.png'))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .opacity(0.3)
      }

      Column() {
        if (this.loading) {
          Column({ space: 12 }) {
            LoadingProgress()
              .width(36)
              .height(36)

            Text('正在加载题目...')
              .fontSize(FontSizeTokens.BODY_LARGE)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.BODY_LARGE)
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        } else if (this.errorMessage.length > 0) {
          Column({ space: 16 }) {
            Text(this.errorMessage)
              .fontSize(FontSizeTokens.BODY_LARGE)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor('#D14343')
              .textAlign(TextAlign.Center)
              .lineHeight(LineHeightTokens.BODY_LARGE)

            Button(this.fromFavorite ? '返回收藏页' : '返回等级页')
              .type(ButtonType.Capsule)
              .fontColor('#FFFFFF')
              .backgroundColor(this.getTheme().accentColor)
              .onClick(() => {
                this.handleBack().catch(() => {
                  return;
                });
              })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .padding(24)
        } else {
          Column({ space: 5 }) {
            Row() {
              Button('返回')
                .type(ButtonType.Normal)
                .fontColor('#FFFFFF')
                .backgroundColor(this.getTheme().accentColor)
                .borderRadius(20)
                .padding({ left: 14, right: 14, top: 8, bottom: 8 })
                .shadow({
                  radius: 8,
                  color: this.getTheme().cardShadowColor,
                  offsetX: 0,
                  offsetY: 4
                })
                .onClick(() => {
                  this.handleBack().catch(() => {
                    return;
                  });
                })

              Blank()

              Button() {
                Image(this.isFavorite ? $r('app.media.like') : $r('app.media.unlike'))
                  .width(24)
                  .height(24)
                  .objectFit(ImageFit.Contain)
                  .fillColor(this.isFavorite ? '#FF8A3D' : '#9CA3AF')
              }
              .type(ButtonType.Normal)
              .width(44)
              .height(44)
              .backgroundColor(Color.Transparent)
              .onClick(() => {
                this.handleFavoriteToggle();
              })
            }
            .width('100%')

            if (this.fromFavorite) {
              Text(`${this.moduleTitle} ${this.levelLabel}`)
                .fontSize(FontSizeTokens.SECTION_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                .lineHeight(LineHeightTokens.SECTION_TITLE)
                .width('100%')
                .textAlign(TextAlign.Start)
            } else {
              Text(`${this.moduleTitle} ${this.levelLabel}-${this.currentIndex}/${this.totalQuestions}`)
                .fontSize(FontSizeTokens.SECTION_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                .lineHeight(LineHeightTokens.SECTION_TITLE)
                .width('100%')
                .textAlign(TextAlign.End)
            }

            if (!this.fromFavorite) {
              Progress({
                value: this.currentIndex,
                total: this.totalQuestions,
                type: ProgressType.Linear
              })
                .width('100%')
                .height(8)
                .color(this.getTheme().accentColor)
                .backgroundColor(this.getTheme().progressTrackColor)
            }

            Scroll() {
              Column({ space: 20 }) {
                QuestionArea({
                  moduleType: this.currentModuleType,
                  question: this.currentQuestion,
                  poemMode: this.isPoemModule
                })

                OptionButtons({
                  moduleType: this.currentModuleType,
                  questionId: this.currentQuestion.id,
                  options: this.currentQuestion.options,
                  disabled: this.dialogVisible,
                  onSelect: (optionKey: string) => {
                    this.handleOptionSelect(optionKey);
                  }
                })
              }
              .width('100%')
              .padding({ bottom: 8 })
              .alignItems(HorizontalAlign.Start)
            }
            .width('100%')
            .layoutWeight(1)
            .scrollBar(BarState.Off)
            .align(Alignment.Top)
          }
          .width('100%')
          .height('100%')
          .padding({ left: 18, right: 18, top: 28, bottom: 28 })
        }
      }
      .width('100%')
      .height('100%')

      ResultDialog({
        visible: this.dialogVisible,
        isCorrect: this.dialogIsCorrect,
        title: this.dialogTitle,
        content: this.dialogContent,
        accentColor: this.getTheme().accentColor,
        primaryButtonText: this.dialogPrimaryText,
        onPrimaryAction: () => {
          if (this.dialogPrimaryText === '返回等级页' || this.dialogPrimaryText === '返回收藏页') {
            this.handleBack().catch(() => {
              return;
            });
            return;
          }

          this.handlePrimaryAction();
        },
        onClose: () => {
          this.handleDialogClose();
        }
      })
    }
    .width('100%')
    .height('100%')
  }
}
