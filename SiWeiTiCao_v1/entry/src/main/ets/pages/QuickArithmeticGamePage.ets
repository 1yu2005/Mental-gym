import { Context } from '@kit.AbilityKit';
import { ResultDialog } from '../components/ResultDialog';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { ArithmeticDifficulty, ArithmeticQuestion, ArithmeticRecord, QuickArithmeticStats } from '../model/QuickArithmeticTypes';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { QuickArithmeticViewModel } from '../viewmodel/QuickArithmeticViewModel';

const MODULE_ACCENT: string = '#4DB6A0';

@Entry
@Component
struct QuickArithmeticGamePage {
  private readonly viewModel: QuickArithmeticViewModel = new QuickArithmeticViewModel();
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();
  private countdownTimerId: number = -1;
  private feedbackTimerId: number = -1;
  private savedHighScore: number = 0;
  private savedTotalPlays: number = 0;
  private savedRecords: ArithmeticRecord[] = [];
  private pauseRemainSec: number = 0;
  private pauseFeedbackPending: boolean = false;
  private trainingStartMs: number = 0;
  private trainingSettled: boolean = false;

  @State level: ArithmeticDifficulty = ArithmeticDifficulty.NORMAL;
  @State phase: number = 0;
  @State question: ArithmeticQuestion = new ArithmeticQuestion();
  @State inputText: string = '';
  @State correctCount: number = 0;
  @State wrongCount: number = 0;
  @State remainSec: number = 60;
  @State questionIndex: number = 1;
  @State isAnswering: boolean = false;
  @State showFeedback: boolean = false;
  @State feedbackCorrect: boolean = false;
  @State showResult: boolean = false;
  @State showPause: boolean = false;
  @State resultHighScore: number = 0;

  aboutToAppear(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getQuickArithmeticStats(context)
      .then((stats: QuickArithmeticStats) => {
        this.savedHighScore = stats.highScore;
        this.savedTotalPlays = stats.totalPlays;
        this.savedRecords = stats.recentRecords;
      })
      .catch(() => {
        this.savedHighScore = 0;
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
    this.handleNavBack();
    return true;
  }

  private clearAllTimers(): void {
    if (this.countdownTimerId !== -1) {
      clearInterval(this.countdownTimerId);
      this.countdownTimerId = -1;
    }
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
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

  private startGame(): void {
    this.correctCount = 0;
    this.wrongCount = 0;
    this.remainSec = 60;
    this.questionIndex = 1;
    this.inputText = '';
    this.isAnswering = false;
    this.showFeedback = false;
    this.phase = 1;
    this.trainingStartMs = Date.now();
    this.trainingSettled = false;
    this.question = this.viewModel.generateQuestion(this.level);
    this.startCountdown();
  }

  private startCountdown(): void {
    this.countdownTimerId = setInterval(() => {
      this.remainSec -= 1;
      if (this.remainSec <= 0) {
        this.endGame();
      }
    }, 1000);
  }

  private handleKey(key: string): void {
    if (this.phase !== 1 || this.isAnswering) {
      return;
    }
    if (key === 'del') {
      this.inputText = '';
      return;
    }
    if (key === 'back') {
      if (this.inputText.length > 0) {
        this.inputText = this.inputText.substring(0, this.inputText.length - 1);
      }
      return;
    }
    if (this.viewModel.isDigitKey(key) && this.inputText.length < this.viewModel.getKeyPadMaxLength(this.level)) {
      this.inputText += key;
    }
  }

  private submitAnswer(): void {
    if (this.phase !== 1 || this.isAnswering) {
      return;
    }
    if (this.inputText.trim().length === 0) {
      return;
    }
    const correct: boolean = this.viewModel.checkAnswer(this.question, this.inputText);
    if (correct) {
      this.correctCount += 1;
    } else {
      this.wrongCount += 1;
    }
    this.isAnswering = true;
    this.showFeedback = true;
    this.feedbackCorrect = correct;
    this.feedbackTimerId = setTimeout(() => {
      this.nextQuestion();
    }, 500);
  }

  private nextQuestion(): void {
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
    }
    if (this.phase !== 1) {
      return;
    }
    this.isAnswering = false;
    this.showFeedback = false;
    this.inputText = '';
    this.questionIndex += 1;
    this.question = this.viewModel.generateQuestion(this.level);
  }

  private endGame(): void {
    this.clearAllTimers();
    this.phase = 2;
    const newHigh: number = this.correctCount > this.savedHighScore ? this.correctCount : this.savedHighScore;
    const newPlays: number = this.savedTotalPlays + 1;
    const now: Date = new Date();
    const year: number = now.getFullYear();
    const month: number = now.getMonth() + 1;
    const day: number = now.getDate();
    const dateStr: string = `${year}-${month < 10 ? `0${month}` : `${month}`}-${day < 10 ? `0${day}` : `${day}`}`;
    const newRecord: ArithmeticRecord = new ArithmeticRecord(Date.now(), dateStr, this.correctCount, this.wrongCount);
    const records: ArithmeticRecord[] = this.savedRecords.slice();
    records.unshift(newRecord);
    if (records.length > 5) {
      records.length = 5;
    }
    const stats: QuickArithmeticStats = new QuickArithmeticStats(newHigh, newPlays, records);
    this.resultHighScore = newHigh;
    this.savedHighScore = newHigh;
    this.savedTotalPlays = newPlays;
    this.savedRecords = records;
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.saveQuickArithmeticStats(context, stats).catch(() => {
      return;
    });
    this.settleTrainingSeconds();
    this.showResult = true;
  }

  private resetGame(): void {
    this.correctCount = 0;
    this.wrongCount = 0;
    this.inputText = '';
    this.isAnswering = false;
    this.showFeedback = false;
    this.showResult = false;
    this.resultHighScore = 0;
    this.startGame();
  }

  private pauseGame(): void {
    if (this.phase !== 1) {
      return;
    }
    this.pauseRemainSec = this.remainSec;
    this.pauseFeedbackPending = this.feedbackTimerId !== -1;
    this.clearAllTimers();
    this.showPause = true;
  }

  private resumeGame(): void {
    this.showPause = false;
    this.remainSec = this.pauseRemainSec;
    this.startCountdown();
    if (this.pauseFeedbackPending) {
      this.feedbackTimerId = setTimeout(() => {
        this.nextQuestion();
      }, 500);
    }
  }

  private finishAndSave(): void {
    this.showPause = false;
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

  private handleNavBack(): void {
    if (this.showPause) {
      this.resumeGame();
      return;
    }
    this.handleBack();
  }

  private getInputBorderColor(): string {
    if (this.showFeedback) {
      return this.feedbackCorrect ? '#8BCB7A' : '#F4C7C3';
    }
    return '#6B6560';
  }

  private getInputBorderWidth(): number {
    if (this.showFeedback) {
      return 2;
    }
    return 1;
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

      Image($rawfile('background_picture/susuantiaozhan.png'))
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
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
          }
          .type(ButtonType.Normal)
          .width(40)
          .height(40)
          .backgroundColor(SemanticColorTokens.WHITE)
          .borderRadius(20)
          .border({ width: 1.2, color: '#1F1F1F' })
          .onClick(() => {
            this.handleNavBack();
          })

          Row() {
            Text('剩余 ')
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)

            Text(`${this.remainSec}`)
              .fontSize(FontSizeTokens.BODY)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(this.remainSec <= 10 ? SemanticColorTokens.WRONG_ROSY : SemanticColorTokens.TEXT_PRIMARY)

            Text(' 秒')
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
          }
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .backgroundColor(SemanticColorTokens.WHITE)
          .borderRadius(22)
          .border({ width: 1.2, color: '#1F1F1F' })
          .padding({ left: 16, right: 16, top: 8, bottom: 8 })

          Stack({ alignContent: Alignment.Center }) {
            Text(`${this.questionIndex}`)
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

          if (this.phase === 1) {
            Button() {
              Text('⏸')
                .fontSize(18)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
            }
            .type(ButtonType.Normal)
            .width(40)
            .height(40)
            .backgroundColor(SemanticColorTokens.WHITE)
            .borderRadius(20)
            .border({ width: 1.2, color: '#1F1F1F' })
            .onClick(() => {
              this.pauseGame();
            })
          }
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 24, bottom: 8 })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        if (this.phase === 1 || this.phase === 2) {
          Row({ space: 8 }) {
            Text(`答对 ${this.correctCount} 题`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .backgroundColor(SemanticColorTokens.WHITE)
              .borderRadius(20)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })

            Text(`答错 ${this.wrongCount} 题`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .backgroundColor(SemanticColorTokens.WHITE)
              .borderRadius(20)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })

            Text(`${this.viewModel.getModeText(this.level)}`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .backgroundColor(SemanticColorTokens.WHITE)
              .borderRadius(20)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })

            Text(`第 ${this.questionIndex} 题`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .backgroundColor(SemanticColorTokens.WHITE)
              .borderRadius(20)
              .border({ width: 1.2, color: '#1F1F1F' })
              .padding({ left: 12, right: 12, top: 6, bottom: 6 })
          }
          .width('100%')
          .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, bottom: 8 })
        }

        if (this.phase === 0) {
          Column({ space: 24 }) {
            Column({ space: 10 }) {
              Text('速算挑战')
                .fontSize(FontSizeTokens.HERO_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(MODULE_ACCENT)
                .lineHeight(LineHeightTokens.HERO_TITLE)
                .width('100%')
                .textAlign(TextAlign.Center)

              Text('60秒速算挑战 · 心算速度与准确率')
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
              Text(`最高答对：${this.savedHighScore} 题`)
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
                color: '#1F4DB6A0',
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
            Column({ space: 16 }) {
              Text(this.question.expression)
                .fontSize(44)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                .lineHeight(60)
                .width('100%')
                .textAlign(TextAlign.Center)

              Column() {
                Text(this.inputText.length > 0 ? this.inputText : '输入答案')
                  .fontSize(32)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor(this.inputText.length > 0 ? SemanticColorTokens.TEXT_PRIMARY : SemanticColorTokens.TEXT_TERTIARY)
                  .width('100%')
                  .textAlign(TextAlign.Center)
              }
              .width('100%')
              .padding({ left: 16, right: 16, top: 12, bottom: 12 })
              .backgroundColor(SemanticColorTokens.WHITE)
              .borderRadius(20)
              .border({ width: this.getInputBorderWidth(), color: this.getInputBorderColor() })

              if (this.showFeedback) {
                Row({ space: 8 }) {
                  Text(this.feedbackCorrect ? '✓ 回答正确' : '✗ 回答错误')
                    .fontSize(FontSizeTokens.BODY)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(this.feedbackCorrect ? SemanticColorTokens.SOFT_GREEN : SemanticColorTokens.SOFT_RED)
                    .lineHeight(LineHeightTokens.BODY)

                  if (!this.feedbackCorrect) {
                    Text(`正确答案：${this.question.answer}`)
                      .fontSize(FontSizeTokens.CAPTION)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                      .lineHeight(LineHeightTokens.CAPTION)
                  }
                }
                .width('100%')
                .justifyContent(FlexAlign.Center)
              }
            }
            .width('100%')
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)
            .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING })

            Column({ space: 8 }) {
              Row({ space: 8 }) {
                ForEach(['1', '2', '3'], (key: string) => {
                  Column() {
                    Text(key)
                      .fontSize(22)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                  }
                  .height(44)
                  .layoutWeight(1)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .backgroundColor(SemanticColorTokens.WHITE)
                  .borderRadius(12)
                  .border({ width: 1.2, color: '#1F1F1F' })
                  .enabled(!this.isAnswering && this.phase === 1)
                  .onClick(() => {
                    this.handleKey(key);
                  })
                }, (key: string) => `k-${key}`)
              }
              .width('100%')

              Row({ space: 8 }) {
                ForEach(['4', '5', '6'], (key: string) => {
                  Column() {
                    Text(key)
                      .fontSize(22)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                  }
                  .height(44)
                  .layoutWeight(1)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .backgroundColor(SemanticColorTokens.WHITE)
                  .borderRadius(12)
                  .border({ width: 1.2, color: '#1F1F1F' })
                  .enabled(!this.isAnswering && this.phase === 1)
                  .onClick(() => {
                    this.handleKey(key);
                  })
                }, (key: string) => `k-${key}`)
              }
              .width('100%')

              Row({ space: 8 }) {
                ForEach(['7', '8', '9'], (key: string) => {
                  Column() {
                    Text(key)
                      .fontSize(22)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                  }
                  .height(44)
                  .layoutWeight(1)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .backgroundColor(SemanticColorTokens.WHITE)
                  .borderRadius(12)
                  .border({ width: 1.2, color: '#1F1F1F' })
                  .enabled(!this.isAnswering && this.phase === 1)
                  .onClick(() => {
                    this.handleKey(key);
                  })
                }, (key: string) => `k-${key}`)
              }
              .width('100%')

              Row({ space: 8 }) {
                Column() {
                  Image($r('app.media.ic_trash'))
                    .width(20)
                    .height(20)
                    .fillColor(SemanticColorTokens.TEXT_TERTIARY)
                    .objectFit(ImageFit.Contain)
                }
                .height(44)
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .backgroundColor(SemanticColorTokens.WHITE)
                .borderRadius(12)
                .border({ width: 1.2, color: '#1F1F1F' })
                .enabled(!this.isAnswering && this.phase === 1)
                .onClick(() => {
                  this.handleKey('del');
                })

                Column() {
                  Text('0')
                    .fontSize(22)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                }
                .height(44)
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .backgroundColor(SemanticColorTokens.WHITE)
                .borderRadius(12)
                .border({ width: 1.2, color: '#1F1F1F' })
                .enabled(!this.isAnswering && this.phase === 1)
                .onClick(() => {
                  this.handleKey('0');
                })

                Column() {
                  Text('⌫')
                    .fontSize(22)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                }
                .height(44)
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .backgroundColor(SemanticColorTokens.WHITE)
                .borderRadius(12)
                .border({ width: 1.2, color: '#1F1F1F' })
                .enabled(!this.isAnswering && this.phase === 1)
                .onClick(() => {
                  this.handleKey('back');
                })
              }
              .width('100%')

              Button() {
                Text('✓ 确认答案')
                  .fontSize(FontSizeTokens.BODY_LARGE)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontColor(this.inputText.trim().length > 0 && !this.isAnswering ? SemanticColorTokens.WHITE : SemanticColorTokens.TEXT_TERTIARY)
              }
              .type(ButtonType.Normal)
              .width('100%')
              .height(56)
              .backgroundColor(this.inputText.trim().length > 0 && !this.isAnswering ? MODULE_ACCENT : SemanticColorTokens.WHITE_ALPHA)
              .borderRadius(LayoutTokens.BUTTON_RADIUS)
              .border({ width: 1, color: this.inputText.trim().length > 0 && !this.isAnswering ? MODULE_ACCENT : '#1F1F1F' })
              .shadow({
                radius: 14,
                color: this.inputText.trim().length > 0 && !this.isAnswering ? '1F4DB6A0' : '0D000000',
                offsetX: 0,
                offsetY: 6
              })
              .margin({ top: 8, bottom: 40 })
              .onClick(() => {
                this.submitAnswer();
              })
          }
          .width('100%')
          .layoutWeight(1)
        }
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
          Text('⏸')
            .fontSize(40)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .width('100%')
            .textAlign(TextAlign.Center)

          Text('训练已暂停')
            .fontSize(FontSizeTokens.SECTION_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor('#333333')
            .textAlign(TextAlign.Center)

          Text('你可以继续当前进度，也可以保存后退出。')
            .fontSize(FontSizeTokens.CAPTION)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(SemanticColorTokens.TEXT_SECONDARY)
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
        title: '时间到！',
        content: `本局答对：${this.correctCount} 题\n本局答错：${this.wrongCount} 题\n最高答对：${this.resultHighScore} 题`,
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
