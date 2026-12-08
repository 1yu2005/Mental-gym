import { Context } from '@kit.AbilityKit';
import { ResultDialog } from '../components/ResultDialog';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { VisualMemoryRound, VisualMemoryLevel, VisualMemoryStats, VisualMemoryRecord } from '../model/VisualMemoryTypes';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { VisualMemoryViewModel } from '../viewmodel/VisualMemoryViewModel';

const MODULE_ACCENT: string = '#6E9BF5';
const COLOR_CELL_DEFAULT: string = '#EDEBF2';
const COLOR_CELL_DEFAULT_MEMORIZE: string = '#EEECF2';
const COLOR_CELL_TARGET_MEMORIZE: string = '#6090EF';
const COLOR_CELL_CORRECT: string = '#5B8DEF';
const COLOR_CELL_WRONG: string = '#F4C7C3';
const COLOR_BORDER_WRONG: string = '#D14343';
const COLOR_BORDER_CORRECT: string = '#4D9B7C';
const COLOR_BORDER_DEFAULT: string = '#6B6560';

@Entry
@Component
struct VisualMemoryGamePage {
  private readonly viewModel: VisualMemoryViewModel = new VisualMemoryViewModel();
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();
  private memorizeTimerId: number = -1;
  private feedbackTimerId: number = -1;
  private countdownTimerId: number = -1;
  private savedHighScore: number = 0;
  private savedBestRound: number = 0;
  private savedTotalPlays: number = 0;
  private savedRecords: VisualMemoryRecord[] = [];
  private trainingStartMs: number = 0;
  private trainingSettled: boolean = false;

  @State level: VisualMemoryLevel = VisualMemoryLevel.NORMAL;
  @State phase: number = 0;
  @State round: VisualMemoryRound = new VisualMemoryRound();
  @State score: number = 0;
  @State remainMs: number = 0;
  @State selectedCells: number[] = [];
  @State wrongCell: number = -1;
  @State showResult: boolean = false;
  @State resultHighScore: number = 0;
  @State resultBestRound: number = 0;
  @State showPause: boolean = false;
  private pauseRemainMs: number = 0;
  private pauseFeedbackPending: boolean = false;

  aboutToAppear(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getVisualMemoryStats(context)
      .then((stats: VisualMemoryStats) => {
        this.savedHighScore = stats.highScore;
        this.savedBestRound = stats.bestRound;
        this.savedTotalPlays = stats.totalPlays;
        this.savedRecords = stats.recentRecords;
      })
      .catch(() => {
        this.savedHighScore = 0;
        this.savedBestRound = 0;
        this.savedTotalPlays = 0;
        this.savedRecords = [];
      });

    const params: Object | null = this.getUIContext().getRouter().getParams();
    if (params !== null) {
      const paramObj: Record<string, Object> = params as Record<string, Object>;
      const diffValue: Object | undefined = paramObj['difficulty'];
      if (diffValue !== undefined) {
        const difficulty: string = diffValue as string;
        if (difficulty.length > 0) {
          this.level = this.viewModel.parseDifficulty(difficulty);
        }
      }
    }
  }

  aboutToDisappear(): void {
    this.clearAllTimers();
    this.settleTrainingSeconds();
  }

  onBackPress(): boolean {
    if (this.showPause) {
      this.resumeGame();
      return true;
    }
    this.handleBack();
    return true;
  }

  private clearAllTimers(): void {
    if (this.memorizeTimerId !== -1) {
      clearTimeout(this.memorizeTimerId);
      this.memorizeTimerId = -1;
    }
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
    }
    if (this.countdownTimerId !== -1) {
      clearInterval(this.countdownTimerId);
      this.countdownTimerId = -1;
    }
  }

  private settleTrainingSeconds(): void {
    if (this.trainingSettled || this.trainingStartMs <= 0) {
      return;
    }
    this.trainingSettled = true;
    const elapsed: number = Math.floor((Date.now() - this.trainingStartMs) / 1000);
    if (elapsed <= 0) {
      return;
    }
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.addTrainingSeconds(context, elapsed).catch(() => {
      return;
    });
  }

  private clearCountdown(): void {
    if (this.countdownTimerId !== -1) {
      clearInterval(this.countdownTimerId);
      this.countdownTimerId = -1;
    }
  }

  private startGame(): void {
    this.trainingStartMs = Date.now();
    this.trainingSettled = false;
    this.score = 0;
    this.selectedCells = [];
    this.wrongCell = -1;
    this.remainMs = 0;
    this.phase = 1;
    this.round = this.viewModel.generateRound(this.level, 1);
    this.startMemorizeTimer();
  }

  private startMemorizeTimer(): void {
    this.remainMs = this.round.showDurationMs;
    const duration: number = this.round.showDurationMs;
    this.memorizeTimerId = setTimeout(() => {
      this.phase = 2;
      this.clearCountdown();
    }, duration);
    this.countdownTimerId = setInterval(() => {
      this.remainMs = Math.max(0, this.remainMs - 200);
    }, 200);
  }

  private handleCellClick(index: number): void {
    if (this.phase !== 2) {
      return;
    }
    if (this.selectedCells.includes(index)) {
      return;
    }
    if (this.selectedCells.length === this.round.targetCells.length) {
      return;
    }

    if (this.viewModel.isTarget(this.round, index)) {
      this.selectedCells.push(index);
      this.score += 1;
      if (this.selectedCells.length === this.round.targetCells.length) {
        this.feedbackTimerId = setTimeout(() => {
          this.nextRound();
        }, 600);
      }
    } else {
      this.wrongCell = index;
      this.phase = 3;
      this.clearAllTimers();
      this.endGame();
    }
  }

  private nextRound(): void {
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
    }
    this.selectedCells = [];
    this.wrongCell = -1;
    this.round = this.viewModel.generateRound(this.level, this.round.roundIndex + 1);
    this.phase = 1;
    this.startMemorizeTimer();
  }

  private endGame(): void {
    this.clearAllTimers();
    const completedRounds: number = this.round.roundIndex - 1;
    const newHigh: number = this.score > this.savedHighScore ? this.score : this.savedHighScore;
    const newBest: number = completedRounds > this.savedBestRound ? completedRounds : this.savedBestRound;
    this.resultHighScore = newHigh;
    this.resultBestRound = newBest;
    this.savedHighScore = newHigh;
    this.savedBestRound = newBest;
    const newPlays: number = this.savedTotalPlays + 1;
    this.savedTotalPlays = newPlays;
    const now: Date = new Date();
    const year: number = now.getFullYear();
    const month: number = now.getMonth() + 1;
    const day: number = now.getDate();
    const dateStr: string = `${year}-${month < 10 ? `0${month}` : `${month}`}-${day < 10 ? `0${day}` : `${day}`}`;
    const newRecord: VisualMemoryRecord = new VisualMemoryRecord(Date.now(), dateStr, this.score, completedRounds);
    const records: VisualMemoryRecord[] = this.savedRecords.slice();
    records.unshift(newRecord);
    if (records.length > 5) {
      records.length = 5;
    }
    this.savedRecords = records;
    const stats: VisualMemoryStats = new VisualMemoryStats(newHigh, newBest, newPlays, records);
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.saveVisualMemoryStats(context, stats).catch(() => {
      return;
    });
    this.settleTrainingSeconds();
    this.showResult = true;
  }

  private resetGame(): void {
    this.score = 0;
    this.selectedCells = [];
    this.wrongCell = -1;
    this.remainMs = 0;
    this.showResult = false;
    this.resultHighScore = 0;
    this.resultBestRound = 0;
    this.showPause = false;
    this.startGame();
  }

  private pauseGame(): void {
    if (this.phase !== 1 && this.phase !== 2) {
      return;
    }
    this.pauseRemainMs = this.remainMs;
    this.pauseFeedbackPending = this.feedbackTimerId !== -1;
    this.clearAllTimers();
    this.showPause = true;
  }

  private resumeGame(): void {
    this.showPause = false;
    if (this.phase === 1) {
      this.remainMs = this.pauseRemainMs;
      this.memorizeTimerId = setTimeout(() => {
        this.phase = 2;
        this.clearCountdown();
      }, Math.max(200, this.pauseRemainMs));
      this.countdownTimerId = setInterval(() => {
        this.remainMs = Math.max(0, this.remainMs - 200);
      }, 200);
    } else if (this.phase === 2 && this.pauseFeedbackPending) {
      this.feedbackTimerId = setTimeout(() => {
        this.nextRound();
      }, 600);
    }
  }

  private finishAndSave(): void {
    this.showPause = false;
    this.phase = 3;
    this.endGame();
  }

  private abandonGame(): void {
    this.showPause = false;
    this.clearAllTimers();
    this.settleTrainingSeconds();
    this.getUIContext().getRouter().back();
  }

  private handleBack(): void {
    this.clearAllTimers();
    this.settleTrainingSeconds();
    this.getUIContext().getRouter().back();
  }

  private getCellColor(index: number): string {
    if (this.wrongCell === index) {
      return COLOR_CELL_WRONG;
    }
    if (this.selectedCells.includes(index)) {
      return COLOR_CELL_CORRECT;
    }
    if (this.phase === 1 && this.round.targetCells.includes(index)) {
      return COLOR_CELL_TARGET_MEMORIZE;
    }
    if (this.phase === 1) {
      return COLOR_CELL_DEFAULT_MEMORIZE;
    }
    return COLOR_CELL_DEFAULT;
  }

  private getCellBorder(index: number): string {
    if (this.wrongCell === index) {
      return COLOR_BORDER_WRONG;
    }
    if (this.selectedCells.includes(index)) {
      return COLOR_BORDER_CORRECT;
    }
    return COLOR_BORDER_DEFAULT;
  }

  private getCellOpacity(index: number): number {
    return 0.95;
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#FBF8F2', 0.0], ['#EFEDF8', 1.0]]
        })

      Image($rawfile('background_picture/shijuejiyi.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Circle()
        .width(120)
        .height(120)
        .fill('#4DBFE3FF')
        .position({ x: -20, y: 80 })

      Circle()
        .width(90)
        .height(90)
        .fill('#4DE3D6FF')
        .position({ x: '78%', y: '70%' })

      Column() {
        Row() {
          Button() {
            Text('<')
              .fontSize(22)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor('#333333')
          }
          .type(ButtonType.Normal)
          .width(40)
          .height(40)
          .backgroundColor('#FFFFFF')
          .borderRadius(20)
          .border({ width: 1.2, color: '#1F1F1F' })
          .onClick(() => {
            this.handleBack();
          })

          Text(`得分 ${this.score}`)
            .fontSize(FontSizeTokens.BODY)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor('#333333')
            .backgroundColor('#FFFFFF')
            .borderRadius(20)
            .border({ width: 1.2, color: '#1F1F1F' })
            .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Stack({ alignContent: Alignment.Center }) {
            Text(`${this.round.roundIndex}`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.STAT_FONT)
              .fontColor('#333333')
          }
          .width(44)
          .height(44)
          .borderRadius(22)
          .backgroundColor('#FFFFFF')
          .border({ width: 2, color: MODULE_ACCENT })

          if (this.phase === 1 || this.phase === 2) {
            Button() {
              Text('⏸')
                .fontSize(18)
                .fontColor('#333333')
            }
            .type(ButtonType.Normal)
            .width(40)
            .height(40)
            .backgroundColor('#FFFFFF')
            .borderRadius(20)
            .border({ width: 1.2, color: '#1F1F1F' })
            .onClick(() => {
              this.pauseGame();
            })
          }
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 24, bottom: 12 })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        if (this.phase === 1 || this.phase === 2) {
          Text(this.phase === 1 ? '记住高亮方块！' : '点击刚才高亮的方块')
            .fontSize(FontSizeTokens.BODY)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor('#333333')
            .lineHeight(LineHeightTokens.BODY)
            .width('100%')
            .textAlign(TextAlign.Center)
            .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, bottom: 8 })
        }

        if (this.phase === 0) {
          Column({ space: 24 }) {
            Column({ space: 10 }) {
              Text('视觉记忆')
                .fontSize(FontSizeTokens.HERO_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(MODULE_ACCENT)
                .lineHeight(LineHeightTokens.HERO_TITLE)

              Text('短时记忆挑战 · 记住高亮方块的位置')
                .fontSize(FontSizeTokens.BODY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#000000')
                .lineHeight(LineHeightTokens.BODY)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)

            Text(this.viewModel.getDifficultyLabel(this.level))
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(MODULE_ACCENT)
              .backgroundColor('#FFFFFF')
              .borderRadius(20)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 16, right: 16, top: 6, bottom: 6 })

            if (this.savedHighScore > 0) {
              Text(`最高分：${this.savedHighScore} · 连过 ${this.savedBestRound} 轮`)
                .fontSize(FontSizeTokens.BODY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(MODULE_ACCENT)
                .lineHeight(LineHeightTokens.BODY)
            }

            Button('▶ 开始')
              .type(ButtonType.Capsule)
              .width(180)
              .height(56)
              .fontSize(FontSizeTokens.SECTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontColor('#FFFFFF')
              .backgroundColor(MODULE_ACCENT)
              .borderRadius(28)
              .shadow({
                radius: 16,
                color: '#1F6E9BF5',
                offsetX: 0,
                offsetY: 6
              })
              .onClick(() => {
                this.startGame();
              })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          Column() {
            if (this.phase === 1) {
              Stack({ alignContent: Alignment.Center }) {
                Text(`${(this.remainMs / 1000).toFixed(1)}s`)
                  .fontSize(FontSizeTokens.CAPTION_SMALL)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontFamily(FontTokens.STAT_FONT)
                  .fontColor('#333333')
              }
              .width(44)
              .height(44)
              .borderRadius(22)
              .backgroundColor('#FFFFFF')
              .border({ width: 3, color: this.remainMs <= 1000 ? '#D14343' : MODULE_ACCENT })
              .margin({ bottom: 12 })
            }

            Column({ space: this.round.gridGap }) {
              ForEach(this.viewModel.createIndexArray(this.round.gridSize), (rowIdx: number) => {
                Row({ space: this.round.gridGap }) {
                  ForEach(this.viewModel.createIndexArray(this.round.gridSize), (colIdx: number) => {
                    Button()
                      .type(ButtonType.Normal)
                      .layoutWeight(1)
                      .aspectRatio(1)
                      .backgroundColor(this.getCellColor(rowIdx * this.round.gridSize + colIdx))
                      .opacity(this.getCellOpacity(rowIdx * this.round.gridSize + colIdx))
                      .borderRadius(12)
                      .border({ width: 1, color: this.getCellBorder(rowIdx * this.round.gridSize + colIdx) })
                      .onClick(() => {
                        this.handleCellClick(rowIdx * this.round.gridSize + colIdx);
                      })
                  }, (colIdx: number) => `cell-${rowIdx * this.round.gridSize + colIdx}`)
                }
                .width('100%')
                .justifyContent(FlexAlign.SpaceEvenly)
              }, (rowIdx: number) => `row-${rowIdx}`)
            }
            .width('100%')
            .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        }
      }
      .width('100%')
      .height('100%')

      if (this.showPause) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#66000000')
          .justifyContent(FlexAlign.Center)

        Column({ space: 16 }) {
          Text('训练已暂停')
            .fontSize(FontSizeTokens.SECTION_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor('#333333')
            .textAlign(TextAlign.Center)

          Button('保存并退出')
            .type(ButtonType.Capsule)
            .width('100%')
            .height(48)
            .fontSize(FontSizeTokens.BODY)
            .fontWeight(FontWeightTokens.BOLD)
            .fontColor(MODULE_ACCENT)
            .backgroundColor('#FFFFFF')
            .borderRadius(24)
            .border({ width: 1, color: MODULE_ACCENT })
            .onClick(() => {
              this.finishAndSave();
            })

          Button('继续训练')
            .type(ButtonType.Capsule)
            .width('100%')
            .height(48)
            .fontSize(FontSizeTokens.BODY)
            .fontWeight(FontWeightTokens.BOLD)
            .fontColor('#FFFFFF')
            .backgroundColor(MODULE_ACCENT)
            .borderRadius(24)
            .onClick(() => {
              this.resumeGame();
            })

          Button('放弃本局')
            .type(ButtonType.Capsule)
            .width('100%')
            .height(48)
            .fontSize(FontSizeTokens.BODY)
            .fontWeight(FontWeightTokens.BOLD)
            .fontColor('#D14343')
            .backgroundColor('#FFFFFF')
            .borderRadius(24)
            .border({ width: 1.2, color: '#1F1F1F' })
            .onClick(() => {
              this.abandonGame();
            })
        }
        .width(300)
        .padding(24)
        .backgroundColor('#FFFFFF')
        .borderRadius(24)
        .border({ width: 1.2, color: '#1F1F1F' })
        .alignItems(HorizontalAlign.Center)
      }

      ResultDialog({
        visible: this.showResult,
        isCorrect: true,
        title: '挑战结束',
        content: `本局得分：${this.score}\n连过 ${this.round.roundIndex - 1} 轮`,
        accentColor: MODULE_ACCENT,
        primaryButtonText: '再玩一次',
        secondaryButtonText: '返回',
        onPrimaryAction: () => {
          this.showResult = false;
          this.resetGame();
        },
        onClose: () => {
          this.showResult = false;
          this.handleBack();
        }
      })
    }
    .width('100%')
    .height('100%')
  }
}
