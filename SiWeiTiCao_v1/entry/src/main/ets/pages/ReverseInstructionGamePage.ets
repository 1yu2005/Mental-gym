import { Context } from '@kit.AbilityKit';
import { ResultDialog } from '../components/ResultDialog';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { ReverseBlock, ReverseInstructionLevel, ReverseInstructionRecord, ReverseInstructionSnapshot,
  ReverseInstructionStats, ReverseQuestion, ReverseRecordStatus, REVERSE_BLOCK_COLORS, buildBlocks,
  getDifficultyByLevel } from '../model/ReverseInstructionTypes';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { ReverseInstructionViewModel } from '../viewmodel/ReverseInstructionViewModel';

const MODULE_ACCENT: string = '#F2C14E';
const COLOR_BORDER_WRONG: string = '#D14343';
const COLOR_BORDER_CORRECT: string = '#FFFFFF';
const COLOR_BORDER_DEFAULT: string = '#6B6560';

@Entry
@Component
struct ReverseInstructionGamePage {
  private readonly viewModel: ReverseInstructionViewModel = new ReverseInstructionViewModel();
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();
  private recordId: number = 0;
  private totalTimerId: number = -1;
  private responseTimerId: number = -1;
  private feedbackTimerId: number = -1;
  private questionRound: number = 0;
  private feedbackActive: boolean = false;
  private savedBestScore: number = 0;
  private savedMinErrors: number = -1;
  private savedTotalPlays: number = 0;
  private stats: ReverseInstructionStats = new ReverseInstructionStats();
  private trainingElapsedMs: number = 0;
  private trainingLastTickMs: number = 0;
  private trainingSettled: boolean = false;

  @State level: ReverseInstructionLevel = ReverseInstructionLevel.NORMAL;
  @State question: ReverseQuestion = new ReverseQuestion();
  @State blocks: ReverseBlock[] = buildBlocks();
  @State remainMs: number = 90000;
  @State correct: number = 0;
  @State wrong: number = 0;
  @State streak: number = 0;
  @State score: number = 0;
  @State phase: number = 0;
  @State showResult: boolean = false;
  @State resultBestScore: number = 0;

  @State showPause: boolean = false;
  @State correctBlock: number = -1;
  @State wrongBlock: number = -1;

  aboutToAppear(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getReverseInstructionStats(context)
      .then((stats: ReverseInstructionStats) => {
        this.stats = stats;
        this.savedBestScore = stats.bestScore;
        this.savedMinErrors = stats.minErrors;
        this.savedTotalPlays = stats.totalPlays;
      })
      .catch(() => {
        this.stats = new ReverseInstructionStats();
        this.savedBestScore = 0;
        this.savedMinErrors = -1;
        this.savedTotalPlays = 0;
      });

    const params: Object | null = this.getUIContext().getRouter().getParams();
    let resume: boolean = false;
    if (params !== null) {
      const paramObj: Record<string, Object> = params as Record<string, Object>;
      const diffValue: Object | undefined = paramObj['difficulty'];
      if (diffValue !== undefined) {
        const difficulty: string = diffValue as string;
        if (difficulty.length > 0) {
          this.level = this.parseDifficulty(difficulty);
        }
      }
      const resumeValue: Object | undefined = paramObj['resume'];
      if (resumeValue !== undefined) {
        resume = resumeValue === true;
      }
    }

    if (resume) {
      this.progressRepository.getReverseInstructionSnapshot(context)
        .then((snap: ReverseInstructionSnapshot | null) => {
          if (snap !== null) {
            this.level = snap.level;
            this.remainMs = snap.remainMs;
            this.score = snap.score;
            this.correct = snap.correct;
            this.wrong = snap.wrong;
            this.streak = snap.streak;
            this.recordId = snap.recordId;
            this.phase = 1;
            this.trainingElapsedMs = 0;
            this.trainingLastTickMs = Date.now();
            this.trainingSettled = false;
            this.showNextQuestion(snap.questionIndex);
            this.startTotalTimer();
            this.startResponseTimer();
          }
        })
        .catch(() => {
          return;
        });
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
    if (this.phase === 1) {
      this.confirmExit();
      return true;
    }
    this.doBack();
    return true;
  }

  private settleTrainingSeconds(): void {
    if (this.trainingSettled) {
      return;
    }
    if (this.trainingLastTickMs > 0) {
      this.trainingElapsedMs += (Date.now() - this.trainingLastTickMs);
      this.trainingLastTickMs = 0;
    }
    this.trainingSettled = true;
    const elapsed: number = Math.floor(this.trainingElapsedMs / 1000);
    if (elapsed <= 0) {
      return;
    }
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.addTrainingSeconds(context, elapsed).catch(() => {
      return;
    });
  }

  private pauseTrainingTick(): void {
    if (this.trainingLastTickMs > 0) {
      this.trainingElapsedMs += (Date.now() - this.trainingLastTickMs);
      this.trainingLastTickMs = 0;
    }
  }

  private resumeTrainingTick(): void {
    this.trainingLastTickMs = Date.now();
  }

  private parseDifficulty(value: string): ReverseInstructionLevel {
    if (value === ReverseInstructionLevel.EASY) {
      return ReverseInstructionLevel.EASY;
    }
    if (value === ReverseInstructionLevel.HARD) {
      return ReverseInstructionLevel.HARD;
    }
    return ReverseInstructionLevel.NORMAL;
  }

  private getLevelLabel(level: ReverseInstructionLevel): string {
    if (level === ReverseInstructionLevel.EASY) {
      return '简单';
    }
    if (level === ReverseInstructionLevel.HARD) {
      return '困难';
    }
    return '普通';
  }

  private clearTotalTimer(): void {
    if (this.totalTimerId !== -1) {
      clearInterval(this.totalTimerId);
      this.totalTimerId = -1;
    }
  }

  private clearResponseTimer(): void {
    if (this.responseTimerId !== -1) {
      clearTimeout(this.responseTimerId);
      this.responseTimerId = -1;
    }
  }

  private clearFeedbackTimer(): void {
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
    }
  }

  private clearAllTimers(): void {
    this.clearTotalTimer();
    this.clearResponseTimer();
    this.clearFeedbackTimer();
  }

  private startGame(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.saveReverseInstructionSnapshot(context, null).catch(() => {
      return;
    });
    this.recordId = Date.now();
    this.remainMs = getDifficultyByLevel(this.level).totalSeconds * 1000;
    this.correct = 0;
    this.wrong = 0;
    this.streak = 0;
    this.score = 0;
    this.correctBlock = -1;
    this.wrongBlock = -1;
    this.phase = 1;
    this.trainingElapsedMs = 0;
    this.trainingLastTickMs = Date.now();
    this.trainingSettled = false;
    this.savedTotalPlays += 1;
    this.stats.totalPlays = this.savedTotalPlays;
    this.progressRepository.saveReverseInstructionStats(context, this.stats).catch(() => {
      return;
    });
    this.showNextQuestion(1);
    this.startTotalTimer();
  }

  private startTotalTimer(): void {
    this.clearTotalTimer();
    this.totalTimerId = setInterval(() => {
      if (this.phase !== 1) {
        return;
      }
      this.remainMs = Math.max(0, this.remainMs - 1000);
      if (this.remainMs <= 0) {
        this.endGame(false);
      }
    }, 1000);
  }

  private startResponseTimer(): void {
    this.clearResponseTimer();
    this.responseTimerId = setTimeout(() => {
      this.onTimeout();
    }, getDifficultyByLevel(this.level).responseMs);
  }

  private showNextQuestion(idx: number): void {
    this.clearResponseTimer();
    this.questionRound++;
    this.feedbackActive = false;
    this.correctBlock = -1;
    this.wrongBlock = -1;
    this.question = this.viewModel.generateQuestion(this.level, idx);
    this.startResponseTimer();
  }

  private onTimeout(): void {
    if (this.phase !== 1) {
      return;
    }
    this.clearResponseTimer();
    this.wrong++;
    this.score = Math.max(0, this.score + this.viewModel.WRONG_POINT);
    this.streak++;
    if (this.streak >= this.viewModel.MAX_STREAK) {
      this.endGame(false);
      return;
    }
    this.showNextQuestion(this.question.index + 1);
  }

  private handleBlockClick(index: number): void {
    if (this.phase !== 1) {
      return;
    }
    if (this.feedbackActive) {
      return;
    }
    const roundAtClick: number = this.questionRound;
    this.clearResponseTimer();
    const hit: boolean = this.viewModel.judge(this.question, this.blocks, index);
    if (hit) {
      this.correct++;
      this.score += this.viewModel.CORRECT_POINT;
      this.streak = 0;
      this.correctBlock = index;
    } else {
      this.wrong++;
      this.score = Math.max(0, this.score + this.viewModel.WRONG_POINT);
      this.streak++;
      this.wrongBlock = index;
      if (this.streak >= this.viewModel.MAX_STREAK) {
        this.scheduleNext(roundAtClick, true);
        return;
      }
    }
    this.scheduleNext(roundAtClick, false);
  }

  private scheduleNext(roundAtClick: number, forceEnd: boolean): void {
    this.clearFeedbackTimer();
    this.feedbackActive = true;
    this.feedbackTimerId = setTimeout(() => {
      this.feedbackActive = false;
      if (roundAtClick !== this.questionRound) {
        return;
      }
      this.correctBlock = -1;
      this.wrongBlock = -1;
      if (forceEnd) {
        this.endGame(false);
        return;
      }
      this.showNextQuestion(this.question.index + 1);
    }, 300);
  }

  private endGame(isGiveup: boolean): void {
    if (this.phase === 3) {
      return;
    }
    this.clearAllTimers();
    this.correctBlock = -1;
    this.wrongBlock = -1;
    this.phase = 3;
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.saveReverseInstructionSnapshot(context, null).catch(() => {
      return;
    });
    this.appendRecord(ReverseRecordStatus.DONE);
    this.settleTrainingSeconds();
    this.resultBestScore = this.stats.bestScore;
    this.showResult = true;
  }

  private appendRecord(status: ReverseRecordStatus): void {
    const date: string = this.formatDate(new Date());
    const record: ReverseInstructionRecord = new ReverseInstructionRecord(
      this.recordId, date, this.level, this.wrong, this.score, status, false
    );
    const records: ReverseInstructionRecord[] = this.stats.records;
    let exists: boolean = false;
    for (let i = 0; i < records.length; i++) {
      if (records[i].id === this.recordId) {
        records[i] = record;
        exists = true;
        break;
      }
    }
    if (!exists) {
      records.unshift(record);
    }
    if (records.length > 10) {
      records.splice(10);
    }
    if (this.score > this.stats.bestScore) {
      this.stats.bestScore = this.score;
    }
    for (let i = 0; i < this.stats.records.length; i++) {
      const r: ReverseInstructionRecord = this.stats.records[i];
      r.isBest = r.score > 0 && r.score === this.stats.bestScore;
    }
    if (status === ReverseRecordStatus.DONE) {
      if (this.stats.minErrors < 0 || this.wrong < this.stats.minErrors) {
        this.stats.minErrors = this.wrong;
      }
    }
    this.savedBestScore = this.stats.bestScore;
    this.savedMinErrors = this.stats.minErrors;
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.saveReverseInstructionStats(context, this.stats).catch(() => {
      return;
    });
  }

  private pauseGame(): void {
    if (this.phase !== 1) {
      return;
    }
    this.pauseTrainingTick();
    this.clearAllTimers();
    this.phase = 2;
    this.showPause = true;
  }

  private resumeGame(): void {
    this.showPause = false;
    if (this.phase === 2) {
      this.phase = 1;
      this.resumeTrainingTick();
      this.startTotalTimer();
      this.startResponseTimer();
    }
  }

  private saveAndExit(): void {
    this.clearAllTimers();
    this.phase = 2;
    const context: Context = this.getUIContext().getHostContext() as Context;
    const snap: ReverseInstructionSnapshot = new ReverseInstructionSnapshot(
      this.recordId, this.level, this.remainMs, this.score, this.correct, this.wrong, this.streak, this.question.index
    );
    this.progressRepository.saveReverseInstructionSnapshot(context, snap).catch(() => {
      return;
    });
    this.appendRecord(ReverseRecordStatus.MIDWAY);
    this.settleTrainingSeconds();
    this.showPause = false;
    this.getUIContext().getRouter().back();
  }

  private giveUp(): void {
    this.clearAllTimers();
    this.phase = 2;
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.saveReverseInstructionSnapshot(context, null).catch(() => {
      return;
    });
    this.appendRecord(ReverseRecordStatus.GIVEUP);
    this.settleTrainingSeconds();
    this.showPause = false;
    this.getUIContext().getRouter().back();
  }

  private resetGame(): void {
    this.showResult = false;
    this.showPause = false;
    this.correctBlock = -1;
    this.wrongBlock = -1;
    this.startGame();
  }

  private confirmExit(): void {
    this.getUIContext().showAlertDialog({
      title: '提示',
      message: '对局未保存，确定退出吗？',
      autoCancel: true,
      alignment: DialogAlignment.Center,
      primaryButton: {
        value: '继续训练',
        action: () => {
        }
      },
      secondaryButton: {
        value: '退出',
        fontColor: '#D14343',
        action: () => {
          this.doBack();
        }
      }
    });
  }

  private doBack(): void {
    this.clearAllTimers();
    this.settleTrainingSeconds();
    this.getUIContext().getRouter().back();
  }

  private handleBack(): void {
    if (this.phase === 1) {
      this.confirmExit();
      return;
    }
    this.doBack();
  }

  private formatDate(date: Date): string {
    const month: number = date.getMonth() + 1;
    const day: number = date.getDate();
    return `${month}月${day}日`;
  }

  private getBlockBorder(index: number): string {
    if (this.wrongBlock === index) {
      return COLOR_BORDER_WRONG;
    }
    if (this.correctBlock === index) {
      return COLOR_BORDER_CORRECT;
    }
    return COLOR_BORDER_DEFAULT;
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#FFF6E0', 0.0], ['#FFEFD0', 1.0]]
        })

      Image($rawfile('background_picture/zhilingfanzhelai.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Circle()
        .width(120)
        .height(120)
        .fill('#30FFE9B8')
        .position({ x: -20, y: 80 })

      Circle()
        .width(90)
        .height(90)
        .fill('#30FFD8A8')
        .position({ x: '78%', y: '72%' })

      Circle()
        .width(70)
        .height(70)
        .fill('#20FFE9B8')
        .position({ x: '55%', y: -20 })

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

          Row({ space: 8 }) {
            Text(`剩余 ${Math.ceil(this.remainMs / 1000)}s`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })

            Text(`正确 ${this.correct}`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.MEDIUM)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })

            Text(`错误 ${this.wrong}`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.MEDIUM)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })

            Text(`连错 ${this.streak}/3`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.MEDIUM)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor('#333333')
              .backgroundColor('#FFFFFF')
              .borderRadius(12)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 8, right: 8, top: 4, bottom: 4 })
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .visibility(this.phase !== 0 ? Visibility.Visible : Visibility.None)

          if (this.phase === 1) {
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
          } else {
            Text('')
              .width(40)
              .height(40)
          }
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 24, bottom: 12 })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        if (this.phase === 0) {
          Column({ space: 24 }) {
            Column({ space: 10 }) {
              Text('指令反着来')
                .fontSize(FontSizeTokens.HERO_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                .lineHeight(LineHeightTokens.HERO_TITLE)

              Text('反向执行指令 · 考验反应力')
                .fontSize(FontSizeTokens.BODY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#000000')
                .lineHeight(LineHeightTokens.BODY)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)

            Text(this.getLevelLabel(this.level))
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(MODULE_ACCENT)
              .backgroundColor('#FFFFFF')
              .borderRadius(20)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 16, right: 16, top: 6, bottom: 6 })

            Button('▶ 开始')
              .type(ButtonType.Capsule)
              .width(180)
              .height(56)
              .fontSize(FontSizeTokens.SECTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontColor('#5B3A00')
              .backgroundColor(MODULE_ACCENT)
              .borderRadius(28)
              .border({ width: 1.2, color: '#1F1F1F' })
              .shadow({
                radius: 16,
                color: '#26F2C14E',
                offsetX: 0,
                offsetY: 6
              })
              .onClick(() => {
                this.startGame();
              })

            if (this.savedBestScore > 0) {
              Text(`最高分：${this.savedBestScore}`)
                .fontSize(FontSizeTokens.BODY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#5B3A00')
                .lineHeight(LineHeightTokens.BODY)
                .backgroundColor('#FFF8E0')
                .borderRadius(12)
                .border({ width: 1.2, color: '#1F1F1F' })
                .padding({ left: 16, right: 16, top: 8, bottom: 8 })
            }
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
        } else {
          Column({ space: 18 }) {
            Column({ space: 8 }) {
              Text(this.question.text)
                .fontSize(FontSizeTokens.GAME_WORD)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(this.question.displayColor)
                .lineHeight(LineHeightTokens.GAME_WORD)
                .textAlign(TextAlign.Center)
                .width('100%')

              Text('接下来，请根据提示反向操作')
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#333333')
                .lineHeight(LineHeightTokens.CAPTION)
                .textAlign(TextAlign.Center)
                .width('100%')
            }
            .width('92%')
            .backgroundColor('#99FFFFFF')
            .borderRadius(16)
            .border({ width: 1.2, color: '#1F1F1F', radius: 16 })
            .padding({ left: 16, right: 16, top: 12, bottom: 12 })
            .shadow({
              radius: 8,
              color: '#1F293712',
              offsetX: 0,
              offsetY: 4
            })

            Grid() {
              ForEach(this.blocks, (block: ReverseBlock, index: number) => {
                GridItem() {
                  Stack({ alignContent: Alignment.Center }) {
                    Column()
                      .width('100%')
                      .height('100%')
                      .borderRadius(24)
                      .backgroundColor(REVERSE_BLOCK_COLORS[block.colorIndex])
                      .border({ width: 2, color: this.getBlockBorder(index) })
                      .shadow({
                        radius: 10,
                        color: '#26000000',
                        offsetX: 0,
                        offsetY: 4
                      })

                    Text(block.label)
                      .fontSize(FontSizeTokens.SECTION_TITLE)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor('#FFFFFF')
                  }
                  .width('100%')
                  .height('100%')
                  .onClick(() => {
                    this.handleBlockClick(index);
                  })
                }
              }, (block: ReverseBlock, index: number) => `block-${index}`)
            }
            .columnsTemplate('1fr 1fr')
            .rowsTemplate('1fr 1fr')
            .columnsGap(16)
            .rowsGap(16)
            .width('100%')
            .height(320)
            .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING })
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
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
              this.saveAndExit();
            })

          Button('放弃本局')
            .type(ButtonType.Capsule)
            .width('100%')
            .height(48)
            .fontSize(FontSizeTokens.BODY)
            .fontWeight(FontWeightTokens.BOLD)
            .fontColor('#D14343')
            .backgroundColor('#F4C7C3')
            .borderRadius(24)
            .onClick(() => {
              this.giveUp();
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
        title: '训练结束',
        content: `得分：${this.score}\n正确：${this.correct} · 错误：${this.wrong}\n最高分：${this.resultBestScore}`,
        accentColor: '#E0A82E',
        primaryButtonText: '再玩一次',
        secondaryButtonText: '返回',
        onPrimaryAction: () => {
          this.resetGame();
        },
        onClose: () => {
          this.showResult = false;
          this.doBack();
        }
      })
    }
    .width('100%')
    .height('100%')
  }
}
