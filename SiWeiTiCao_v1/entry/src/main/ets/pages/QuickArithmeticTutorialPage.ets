import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { ArithmeticDifficulty, ArithmeticDifficultyInfo, ARITHMETIC_DIFFICULTIES } from '../model/QuickArithmeticTypes';
import { QuickArithmeticViewModel } from '../viewmodel/QuickArithmeticViewModel';

const MODULE_ACCENT: string = '#3FAF96';
const ACCENT_SOFT: string = '#E4F3EE';
const SECONDARY_TEXT_COLOR: string = '#6B5D5F';
const TUTORIAL_TEXT_PRIMARY: string = '#3A3234';
const TUTORIAL_TEXT_SECONDARY: string = '#6B5D5F';
const TUTORIAL_TEXT_TERTIARY: string = '#8F8284';

class TutorialStep {
  stepNumber: string = '';
  title: string = '';
  description: string = '';

  constructor(stepNumber: string = '', title: string = '', description: string = '') {
    this.stepNumber = stepNumber;
    this.title = title;
    this.description = description;
  }
}

const TUTORIAL_STEPS: TutorialStep[] = [
  new TutorialStep('01', '看清完整算式', '确认数字和运算符。'),
  new TutorialStep('02', '输入计算结果', '使用数字键盘填写答案。'),
  new TutorialStep('03', '确认后继续答题', '查看对错，进入下一题。')
];

@Entry
@Component
struct QuickArithmeticTutorialPage {
  private readonly viewModel: QuickArithmeticViewModel = new QuickArithmeticViewModel();
  @State selectedLevel: ArithmeticDifficulty = ArithmeticDifficulty.NORMAL;
  @State showRules: boolean = false;
  @State btnScale: number = 1;

  private handleBack(): void {
    this.getUIContext().getRouter().back();
  }

  private selectLevel(level: ArithmeticDifficulty): void {
    this.selectedLevel = level;
  }

  private startGame(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/QuickArithmeticGamePage',
      params: { difficulty: this.selectedLevel }
    }).catch(() => {
      return;
    });
  }

  private openRecords(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/QuickArithmeticRecordPage'
    }).catch(() => {
      return;
    });
  }

  private isLevelSelected(level: ArithmeticDifficulty): boolean {
    return level === this.selectedLevel;
  }

  private getLevelBgColor(level: ArithmeticDifficulty): string {
    return this.isLevelSelected(level) ? ACCENT_SOFT : SemanticColorTokens.WHITE_ALPHA;
  }

  private getLevelBorderColor(level: ArithmeticDifficulty): string {
    return this.isLevelSelected(level) ? MODULE_ACCENT : '#6B6560';
  }

  private getLevelBorderWidth(level: ArithmeticDifficulty): number {
    return this.isLevelSelected(level) ? 2 : 1;
  }

  private getLevelTitleWeight(level: ArithmeticDifficulty): number {
    return this.isLevelSelected(level) ? FontWeightTokens.BOLD : FontWeightTokens.MEDIUM;
  }

  private getLevelEmoji(level: ArithmeticDifficulty): string {
    if (level === ArithmeticDifficulty.EASY) {
      return '🍃';
    }
    if (level === ArithmeticDifficulty.HARD) {
      return '🔥';
    }
    return '⭐';
  }

  private getLevelBadgeColor(level: ArithmeticDifficulty): string {
    if (level === ArithmeticDifficulty.EASY) {
      return '#4D9B7C';
    }
    if (level === ArithmeticDifficulty.HARD) {
      return '#EC6D80';
    }
    return '#E18A52';
  }

  private getLevelBadgeBg(level: ArithmeticDifficulty): string {
    if (level === ArithmeticDifficulty.EASY) {
      return '#E6F6ED';
    }
    if (level === ArithmeticDifficulty.HARD) {
      return '#FCE8EB';
    }
    return '#FCF0E4';
  }

  private getLevelTitle(level: ArithmeticDifficulty): string {
    if (level === ArithmeticDifficulty.EASY) {
      return '简单';
    }
    if (level === ArithmeticDifficulty.HARD) {
      return '困难';
    }
    return '普通';
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#FCF8F3')

      Image($rawfile('background_picture/susuantiaozhan.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Circle()
        .width(120)
        .height(120)
        .fill('#30BFE8C8')
        .position({ x: -20, y: 80 })

      Circle()
        .width(90)
        .height(90)
        .fill('#30D6F0DA')
        .position({ x: '78%', y: '70%' })

      Column() {
        Row() {
          Text('<')
            .fontSize(28)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(TUTORIAL_TEXT_PRIMARY)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(LayoutTokens.BACK_BUTTON_RADIUS)
            .backgroundColor(SemanticColorTokens.WHITE)
            .border({ width: 1, color: '#1F1F1F', radius: LayoutTokens.BACK_BUTTON_RADIUS })
            .onClick(() => {
              this.handleBack();
            })

          Text('玩法介绍')
            .fontSize(FontSizeTokens.PAGE_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(TUTORIAL_TEXT_PRIMARY)
            .lineHeight(LineHeightTokens.PAGE_TITLE)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Text('')
            .width(36)
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 24, bottom: 12 })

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
            .fontColor(SECONDARY_TEXT_COLOR)
            .lineHeight(LineHeightTokens.BODY)
            .width('100%')
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 16, bottom: 16 })

        Scroll() {
          Column({ space: 16 }) {
            Column({ space: 12 }) {
              Row() {
                Text('玩法介绍')
                  .fontSize(FontSizeTokens.SECTION_TITLE)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor(TUTORIAL_TEXT_PRIMARY)
                  .lineHeight(LineHeightTokens.SECTION_TITLE)

                Blank()

                Text('详细规则 >')
                  .fontSize(FontSizeTokens.CAPTION)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor(MODULE_ACCENT)
                  .lineHeight(LineHeightTokens.CAPTION)
                  .onClick(() => {
                    this.showRules = true;
                  })
              }
              .width('100%')
              .alignItems(VerticalAlign.Center)

              ForEach(TUTORIAL_STEPS, (step: TutorialStep, index: number) => {
                Row({ space: 10 }) {
                   Column({ space: 4 }) {
                     Row({ space: 8 }) {
                       Text(`STEP ${step.stepNumber}`)
                        .fontSize(FontSizeTokens.CAPTION_SMALL)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(SemanticColorTokens.WHITE)
                        .backgroundColor(MODULE_ACCENT)
                        .borderRadius(12)
                        .padding({ left: 8, right: 8, top: 3, bottom: 3 })

                      Text(step.title)
                        .fontSize(FontSizeTokens.BODY)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(TUTORIAL_TEXT_PRIMARY)
                        .lineHeight(LineHeightTokens.BODY)
                    }
                    .width('100%')
                    .alignItems(VerticalAlign.Center)

                    Text(step.description)
                      .fontSize(FontSizeTokens.CAPTION)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(SECONDARY_TEXT_COLOR)
                      .lineHeight(19)
                      .width('100%')
                      .padding({ left: 2 })
                  }
                  .layoutWeight(1)
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .alignItems(VerticalAlign.Top)
                .padding({ top: 4, bottom: 4 })
              }, (step: TutorialStep, index: number) => `${step.stepNumber}-${index}`)
            }
            .width('100%')
            .padding(LayoutTokens.CARD_PADDING)
            .backgroundColor('#D9FFF9F2')
            .borderRadius(LayoutTokens.CARD_RADIUS)
            .border({ width: 1.2, color: '#1F1F1F', radius: LayoutTokens.CARD_RADIUS })

            Column() {
              Text('难度选择')
                .fontSize(FontSizeTokens.SECTION_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(TUTORIAL_TEXT_PRIMARY)
                .lineHeight(LineHeightTokens.SECTION_TITLE)
                .width('100%')
                .textAlign(TextAlign.Start)
                .margin({ bottom: 12 })

              Row({ space: 10 }) {
                ForEach(ARITHMETIC_DIFFICULTIES, (d: ArithmeticDifficultyInfo) => {
                  Column({ space: 8 }) {
                    Text(this.getLevelEmoji(this.viewModel.parseDifficulty(d.value)))
                      .fontSize(16)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(this.getLevelBadgeColor(this.viewModel.parseDifficulty(d.value)))
                      .width(36)
                      .height(36)
                      .textAlign(TextAlign.Center)
                      .borderRadius(18)
                      .backgroundColor(this.getLevelBadgeBg(this.viewModel.parseDifficulty(d.value)))

                    Text(this.getLevelTitle(this.viewModel.parseDifficulty(d.value)))
                      .fontSize(FontSizeTokens.BODY)
                      .fontWeight(this.getLevelTitleWeight(this.viewModel.parseDifficulty(d.value)))
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(TUTORIAL_TEXT_PRIMARY)
                      .lineHeight(LineHeightTokens.BODY)

                    Text(d.desc)
                      .fontSize(FontSizeTokens.CAPTION_SMALL)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(TUTORIAL_TEXT_TERTIARY)
                      .lineHeight(LineHeightTokens.CAPTION_SMALL)
                      .textAlign(TextAlign.Center)
                      .maxLines(2)
                      .textOverflow({ overflow: TextOverflow.Clip })
                  }
                  .layoutWeight(1)
                  .justifyContent(FlexAlign.Center)
                  .alignItems(HorizontalAlign.Center)
                  .constraintSize({ minHeight: 80 })
                  .padding({ left: 8, right: 8, top: 14, bottom: 14 })
                  .backgroundColor(this.getLevelBgColor(this.viewModel.parseDifficulty(d.value)))
                  .borderRadius(20)
                  .border({ width: this.getLevelBorderWidth(this.viewModel.parseDifficulty(d.value)), color: this.getLevelBorderColor(this.viewModel.parseDifficulty(d.value)), radius: 20 })
                  .onClick(() => {
                    this.selectLevel(this.viewModel.parseDifficulty(d.value));
                  })
                }, (d: ArithmeticDifficultyInfo) => d.value)
              }
              .width('100%')
            }
            .width('100%')
            .padding(LayoutTokens.CARD_PADDING)
            .backgroundColor('#D9FFF9F2')
            .borderRadius(LayoutTokens.CARD_RADIUS)
            .border({ width: 1.2, color: '#1F1F1F', radius: LayoutTokens.CARD_RADIUS })

            Column({ space: 12 }) {
              Button('开始游戏 →')
                .type(ButtonType.Capsule)
                .width(200)
                .height(52)
                .fontSize(FontSizeTokens.SECTION_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.WHITE)
                .backgroundColor(MODULE_ACCENT)
                .borderRadius(26)
                .border({ width: 1.2, color: '#1F1F1F', radius: 26 })
                .shadow({
                  radius: 16,
                  color: '#1F4DB6A0',
                  offsetX: 0,
                  offsetY: 6
                })
                .scale({ x: this.btnScale, y: this.btnScale })
                .gesture(
                  LongPressGesture({ repeat: false })
                    .onAction(() => {
                      this.btnScale = 0.97;
                    })
                )
                .onClick(() => {
                  this.btnScale = 0.97;
                  setTimeout(() => {
                    this.btnScale = 1;
                  }, 100);
                  this.startGame();
                })

              Text('∠ 训练记录')
                .fontSize(FontSizeTokens.BODY_SMALL)
                .fontWeight(FontWeightTokens.MEDIUM)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(MODULE_ACCENT)
                .lineHeight(LineHeightTokens.BODY_SMALL)
                .onClick(() => {
                  this.openRecords();
                })
            }
            .width('100%')
            .alignItems(HorizontalAlign.Center)
            .padding({ top: 4, bottom: 44 })
          }
          .width('100%')
          .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 4, bottom: 0 })
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')

      if (this.showRules) {
        Column()
          .width('100%')
          .height('100%')
          .backgroundColor('#66000000')

        Column({ space: 16 }) {
          Row() {
            Blank()

            Text('×')
              .fontSize(24)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(TUTORIAL_TEXT_PRIMARY)
              .width(36)
              .height(36)
              .textAlign(TextAlign.Center)
              .borderRadius(18)
              .backgroundColor(SemanticColorTokens.WHITE_ALPHA)
              .border({ width: 1.2, color: '#1F1F1F', radius: 18 })
              .onClick(() => {
                this.showRules = false;
              })
          }
          .width('100%')

          Column({ space: 8 }) {
            Text('详细规则')
              .fontSize(FontSizeTokens.SECTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(TUTORIAL_TEXT_PRIMARY)
              .lineHeight(LineHeightTokens.SECTION_TITLE)
              .width('100%')
              .textAlign(TextAlign.Center)

            Text('快速计算 · 速算挑战')
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(MODULE_ACCENT)
              .lineHeight(LineHeightTokens.CAPTION)
              .width('100%')
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .alignItems(HorizontalAlign.Center)

          Text('在 60 秒内连续完成心算。每题不限时，使用数字键盘输入答案并确认，系统给出对错反馈后立即进入下一题。简单模式为基础加减法；普通模式加入乘法和整除；困难模式加入更大数字与两步混合运算。最终统计答题题数和答错题数。')
            .fontSize(FontSizeTokens.BODY)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(TUTORIAL_TEXT_SECONDARY)
            .lineHeight(LineHeightTokens.BODY)
            .width('100%')
            .textAlign(TextAlign.Start)
        }
        .width(300)
        .padding(24)
        .backgroundColor(SemanticColorTokens.WHITE)
        .borderRadius(LayoutTokens.DIALOG_RADIUS)
        .border({ width: 1.2, color: '#1F1F1F', radius: LayoutTokens.DIALOG_RADIUS })
        .alignItems(HorizontalAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }
}
