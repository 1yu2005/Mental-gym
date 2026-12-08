import { Context } from '@kit.AbilityKit';
import { ResultDialog } from '../components/ResultDialog';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { ColorReactionQuestion, ReactionMode, ReactionStats, ReactionRecord } from '../model/ColorReactionTypes';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { ColorReactionViewModel } from '../viewmodel/ColorReactionViewModel';

const OPTION_LABELS: string[] = ['A', 'B', 'C'];

@Entry
@Component
struct ColorReactionGamePage {
  private readonly viewModel: ColorReactionViewModel = new ColorReactionViewModel();
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();
  private countdownTimerId: number = -1;
  private feedbackTimerId: number = -1;
  private savedHighScore: number = 0;
  private savedTotalPlays: number = 0;
  private savedRecords: ReactionRecord[] = [];
  private trainingStartMs: number = 0;
  private trainingSettled: boolean = false;

  @State score: number = 0;
  @State timeLeft: number = 60;
  @State isGameOver: boolean = false;
  @State isStarted: boolean = false;
  @State isAnswering: boolean = false;
  @State hasQuestion: boolean = false;
  @State question: ColorReactionQuestion = new ColorReactionQuestion();
  @State selectedIndex: number = -1;
  @State selectedCorrect: boolean = false;
  @State showResult: boolean = false;
  @State resultHighScore: number = 0;

  aboutToAppear(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getReactionStats(context)
      .then((stats) => {
      this.savedHighScore = stats.highScore;
      this.savedTotalPlays = stats.totalPlays;
      this.savedRecords = stats.recentRecords;
    })
    .catch(() => {
      this.savedHighScore = 0;
      this.savedTotalPlays = 0;
      this.savedRecords = [];
      });
  }

  aboutToDisappear(): void {
    if (this.countdownTimerId !== -1) {
      clearInterval(this.countdownTimerId);
      this.countdownTimerId = -1;
    }
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
    }
    this.settleTrainingSeconds();
  }

  onBackPress(): boolean {
    this.handleBack();
    return true;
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
    this.trainingStartMs = Date.now();
    this.trainingSettled = false;
    this.isStarted = true;
    this.question = this.viewModel.generateQuestion();
    this.hasQuestion = true;
    this.startTimer();
  }

  private startTimer(): void {
    this.countdownTimerId = setInterval(() => {
      if (this.isGameOver) {
        return;
      }
      if (this.timeLeft > 0) {
        this.timeLeft -= 1;
      }
      if (this.timeLeft <= 0) {
        this.endGame();
      }
    }, 1000);
  }

  private endGame(): void {
    if (this.isGameOver) {
      return;
    }
    if (this.countdownTimerId !== -1) {
      clearInterval(this.countdownTimerId);
      this.countdownTimerId = -1;
    }
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
    }
    this.isGameOver = true;
    this.isAnswering = false;
    const newHigh: number = this.score > this.savedHighScore ? this.score : this.savedHighScore;
    this.resultHighScore = newHigh;
    this.savedHighScore = newHigh;
    const newPlays: number = this.savedTotalPlays + 1;
    this.savedTotalPlays = newPlays;
    const now: Date = new Date();
    const year: number = now.getFullYear();
    const month: number = now.getMonth() + 1;
    const day: number = now.getDate();
    const dateStr: string = `${year}-${month < 10 ? `0${month}` : `${month}`}-${day < 10 ? `0${day}` : `${day}`}`;
    const newRecord: ReactionRecord = new ReactionRecord(Date.now(), dateStr, this.score, 0);
    const records: ReactionRecord[] = this.savedRecords.slice();
    records.unshift(newRecord);
    if (records.length > 5) {
      records.length = 5;
    }
    this.savedRecords = records;
    const stats: ReactionStats = new ReactionStats(newHigh, newPlays, records);
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.saveReactionStats(context, stats).catch(() => {
      return;
    });
    this.settleTrainingSeconds();
    this.showResult = true;
  }

  private handleSelect(optionName: string, index: number): void {
    if (this.isAnswering || this.isGameOver || !this.hasQuestion) {
      return;
    }
    this.isAnswering = true;
    this.selectedIndex = index;
    const correct: boolean = this.viewModel.checkAnswer(this.question, optionName);
    this.selectedCorrect = correct;
    if (correct) {
      this.score += 1;
    }
    this.feedbackTimerId = setTimeout(() => {
      this.nextQuestion();
    }, 300);
  }

  private nextQuestion(): void {
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
    }
    if (this.isGameOver) {
      return;
    }
    this.isAnswering = false;
    this.selectedIndex = -1;
    this.selectedCorrect = false;
    this.question = this.viewModel.generateQuestion();
    this.hasQuestion = true;
  }

  private resetGame(): void {
    this.score = 0;
    this.timeLeft = 60;
    this.isGameOver = false;
    this.showResult = false;
    this.selectedIndex = -1;
    this.selectedCorrect = false;
    this.isAnswering = false;
    this.trainingStartMs = Date.now();
    this.trainingSettled = false;
    this.question = this.viewModel.generateQuestion();
    this.hasQuestion = true;
    this.startTimer();
  }

  private handleBack(): void {
    if (this.countdownTimerId !== -1) {
      clearInterval(this.countdownTimerId);
      this.countdownTimerId = -1;
    }
    if (this.feedbackTimerId !== -1) {
      clearTimeout(this.feedbackTimerId);
      this.feedbackTimerId = -1;
    }
    this.settleTrainingSeconds();
    this.getUIContext().getRouter().back();
  }

  private isBackgroundColorMode(): boolean {
    return this.hasQuestion &&
      this.question.mode === ReactionMode.BACKGROUND_COLOR &&
      this.question.backgroundColor.length > 0;
  }

  private getOptionBorderColor(index: number): string {
    if (this.selectedIndex === index) {
      return this.selectedCorrect ? '#4D9B7C' : '#D14343';
    }
    return '#6B6560';
  }

  private getOptionShadowColor(optionName: string): string {
    const baseColor: string = this.viewModel.getColorValueByName(optionName);
    return `#1A${baseColor.substring(1)}`;
  }

  @Builder
  QuestionContentBuilder() {
    Column({ space: 14 }) {
      Text(this.hasQuestion ? this.question.word : '')
        .fontSize(FontSizeTokens.GAME_WORD)
        .fontWeight(FontWeightTokens.BOLD)
        .fontFamily(FontTokens.ROUNDED_FONT)
        .fontColor(this.hasQuestion ? this.question.displayColor : '#333333')
        .lineHeight(LineHeightTokens.GAME_WORD)

      if (this.hasQuestion) {
        Text(this.viewModel.getModeText(this.question.mode))
          .fontSize(FontSizeTokens.CAPTION)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .fontColor('#333333')
          .lineHeight(LineHeightTokens.CAPTION)
      }
    }
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#FFF6E9', 0.0], ['#FFEFD9', 1.0]]
        })

      Image($rawfile('background_picture/secaifanying.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Circle()
        .width(120)
        .height(120)
        .fill('#40FFD9A8')
        .position({ x: -20, y: 80 })

      Circle()
        .width(90)
        .height(90)
        .fill('#40B8E0FF')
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
            Text(`${this.timeLeft}`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.STAT_FONT)
              .fontColor(this.timeLeft <= 10 ? '#D14343' : '#333333')
          }
          .width(44)
          .height(44)
          .borderRadius(22)
          .backgroundColor('#FFFFFF')
          .border({ width: 3, color: this.timeLeft <= 10 ? '#D14343' : '#F2789F' })
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 24, bottom: 12 })
        .alignItems(VerticalAlign.Center)
        .justifyContent(FlexAlign.SpaceBetween)

        if (!this.isStarted) {
          Column({ space: 24 }) {
            Column({ space: 10 }) {
              Text('色彩反应')
                .fontSize(FontSizeTokens.HERO_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#F2789F')
                .lineHeight(LineHeightTokens.HERO_TITLE)

              Text('60秒限时挑战')
                .fontSize(FontSizeTokens.BODY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#000000')
                .lineHeight(LineHeightTokens.BODY)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)

            if (this.savedHighScore > 0) {
              Text(`最高分：${this.savedHighScore}`)
                .fontSize(FontSizeTokens.BODY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#F2789F')
                .lineHeight(LineHeightTokens.BODY)
            }

            Button('▶ 开始')
              .type(ButtonType.Capsule)
              .width(180)
              .height(56)
              .fontSize(FontSizeTokens.SECTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontColor('#FFFFFF')
              .backgroundColor('#F2789F')
              .borderRadius(28)
              .shadow({
                radius: 16,
                color: '#1FF2789F',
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
            Column() {
              if (this.isBackgroundColorMode()) {
                Column() {
                  this.QuestionContentBuilder()
                }
                .width(220)
                .height(220)
                .borderRadius(110)
                .backgroundColor(this.question.backgroundColor)
                .border({ width: 1.2, color: '#1F1F1F' })
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
              } else {
                Column() {
                  this.QuestionContentBuilder()
                }
                .width(220)
                .height(220)
                .borderRadius(110)
                .linearGradient({
                  direction: GradientDirection.Bottom,
                  colors: [['#BFE3FF', 0.0], ['#E3F4FF', 1.0]]
                })
                .border({ width: 1.2, color: '#1F1F1F' })
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
              }
            }
            .width('100%')
            .layoutWeight(1)
            .justifyContent(FlexAlign.Center)
            .alignItems(HorizontalAlign.Center)

            Row() {
              ForEach(
                this.hasQuestion ? this.question.options : [],
                (optionName: string, index: number) => {
                  Button() {
                    Stack() {
                      if (this.selectedIndex === index) {
                        Column()
                          .width('100%')
                          .height('100%')
                          .borderRadius(46)
                          .backgroundColor(this.selectedCorrect ? '#80B7E4C7' : '#80F4C7C3')
                      }

                      Text(OPTION_LABELS[index] ?? '')
                        .fontSize(20)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor('#333333')
                        .backgroundColor('#CCFFFFFF')
                        .borderRadius(8)
                        .padding({ left: 6, right: 6, top: 2, bottom: 2 })
                    }
                    .width('100%')
                    .height('100%')
                  }
                  .type(ButtonType.Normal)
                  .width(92)
                  .height(92)
                  .backgroundColor(this.viewModel.getColorValueByName(optionName))
                  .borderRadius(46)
                  .border({ width: 1, color: this.getOptionBorderColor(index) })
                  .shadow({
                    radius: 10,
                    color: this.getOptionShadowColor(optionName),
                    offsetX: 0,
                    offsetY: 4
                  })
                  .enabled(!this.isAnswering && !this.isGameOver)
                  .onClick(() => {
                    this.handleSelect(optionName, index);
                  })
                },
                (optionName: string, index: number) => `${optionName}-${index}`
              )
            }
            .width('100%')
            .justifyContent(FlexAlign.SpaceEvenly)
            .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, bottom: 56 })
          }
          .width('100%')
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')

      ResultDialog({
        visible: this.showResult,
        isCorrect: true,
        title: '时间到！',
        content: `本局得分：${this.score}\n最高分：${this.resultHighScore}`,
        accentColor: '#F2789F',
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
