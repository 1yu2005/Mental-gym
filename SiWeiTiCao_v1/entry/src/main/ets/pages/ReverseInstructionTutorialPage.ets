import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { ReverseInstructionLevel } from '../model/ReverseInstructionTypes';

const MODULE_ACCENT: string = '#F2C14E';
const COLOR_START_BUTTON: string = '#8BCB7A';
const COLOR_START_TEXT: string = '#2D5016';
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
  new TutorialStep('01', '读懂指令', '看懂当前指令，颜色 / 方位 / 动作。'),
  new TutorialStep('02', '相反判断', '忽略颜色干扰，做出相反操作。'),
  new TutorialStep('03', '点击目标', '倒计时内点击正确目标，连错 3 次结束。')
];

@Entry
@Component
struct ReverseInstructionTutorialPage {
  @State selectedLevel: ReverseInstructionLevel = ReverseInstructionLevel.NORMAL;

  private handleBack(): void {
    this.getUIContext().getRouter().back();
  }

  private selectLevel(level: ReverseInstructionLevel): void {
    this.selectedLevel = level;
  }

  private startGame(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ReverseInstructionGamePage',
      params: { difficulty: this.selectedLevel }
    }).catch(() => {
      return;
    });
  }

  private openRecords(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ReverseInstructionRecordPage'
    }).catch(() => {
      return;
    });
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

  private getLevelSubtitle(level: ReverseInstructionLevel): string {
    if (level === ReverseInstructionLevel.EASY) {
      return '4s · 无干扰 · 120秒';
    }
    if (level === ReverseInstructionLevel.HARD) {
      return '2.5s · 强干扰 · 75秒';
    }
    return '3s · 轻度干扰 · 90秒';
  }

  private getLevelEmoji(level: ReverseInstructionLevel): string {
    if (level === ReverseInstructionLevel.EASY) {
      return '🍃';
    }
    if (level === ReverseInstructionLevel.HARD) {
      return '🔥';
    }
    return '⭐';
  }

  private getLevelBadgeColor(level: ReverseInstructionLevel): string {
    if (level === ReverseInstructionLevel.EASY) {
      return '#4D9B7C';
    }
    if (level === ReverseInstructionLevel.HARD) {
      return '#EC6D80';
    }
    return '#E18A52';
  }

  private getLevelBadgeBg(level: ReverseInstructionLevel): string {
    if (level === ReverseInstructionLevel.EASY) {
      return '#E6F6ED';
    }
    if (level === ReverseInstructionLevel.HARD) {
      return '#FCE8EB';
    }
    return '#FCF0E4';
  }

  private isLevelSelected(level: ReverseInstructionLevel): boolean {
    return level === this.selectedLevel;
  }

  private getLevelBorderWidth(level: ReverseInstructionLevel): number {
    return this.isLevelSelected(level) ? 2 : 1;
  }

  private getLevelBorderColor(level: ReverseInstructionLevel): string {
    return this.isLevelSelected(level) ? MODULE_ACCENT : '#6B6560';
  }

  private getLevelShadowColor(level: ReverseInstructionLevel): string {
    return this.isLevelSelected(level) ? '#26F2C14E' : '#1A000000';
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
            .backgroundColor('#FFFFFF')
            .border({ width: 1, color: '#1F1F1F' })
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
          Text('指令反着来')
            .fontSize(FontSizeTokens.HERO_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(TUTORIAL_TEXT_PRIMARY)
            .lineHeight(LineHeightTokens.HERO_TITLE)
            .width('100%')
            .textAlign(TextAlign.Center)

          Text('反向操作 · 考验反应力')
            .fontSize(FontSizeTokens.BODY)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(TUTORIAL_TEXT_SECONDARY)
            .lineHeight(LineHeightTokens.BODY)
            .width('100%')
            .textAlign(TextAlign.Center)
        }
        .width('100%')
        .padding({ left: 24, right: 24, top: 16, bottom: 16 })

        Scroll() {
          Column({ space: 16 }) {
            ForEach(TUTORIAL_STEPS, (step: TutorialStep, index: number) => {
              Column({ space: 12 }) {
                Row({ space: 10 }) {
                   Text(`STEP ${step.stepNumber}`)
                    .fontSize(FontSizeTokens.CAPTION)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor('#FFFFFF')
                    .backgroundColor(MODULE_ACCENT)
                    .borderRadius(12)
                    .border({ width: 1.2, color: '#1F1F1F' })
                    .padding({ left: 10, right: 10, top: 4, bottom: 4 })

                  Text(step.title)
                    .fontSize(FontSizeTokens.SECTION_TITLE)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(TUTORIAL_TEXT_PRIMARY)
                    .lineHeight(LineHeightTokens.SECTION_TITLE)

                  Blank()
                }
                .width('100%')
                .alignItems(VerticalAlign.Center)

                Text(step.description)
                  .fontSize(FontSizeTokens.BODY)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor(TUTORIAL_TEXT_SECONDARY)
                  .lineHeight(LineHeightTokens.BODY)
                  .width('100%')
                  .textAlign(TextAlign.Start)
              }
              .width('100%')
              .padding(20)
              .backgroundColor('#D9FFFDFF')
              .borderRadius(LayoutTokens.CARD_RADIUS)
              .border({ width: 1.2, color: '#1F1F1F' })
              .shadow({
                radius: LayoutTokens.CARD_SHADOW_RADIUS,
                color: '#1F293712',
                offsetX: 0,
                offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
              })
            }, (step: TutorialStep, index: number) => `${step.stepNumber}-${index}`)

            Column({ space: 8 }) {
              Text('规则说明')
                .fontSize(FontSizeTokens.SECTION_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(TUTORIAL_TEXT_PRIMARY)
                .lineHeight(LineHeightTokens.SECTION_TITLE)
                .width('100%')
                .textAlign(TextAlign.Start)

              Text('反向规则执行指令：看到「点击红色」不要点红；看到「不要点击红色」反而要点红。方位如「右上方块」按相反方向操作。后段增加颜色干扰，连续失误 3 次提前结束。')
                .fontSize(FontSizeTokens.BODY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(TUTORIAL_TEXT_SECONDARY)
                .lineHeight(LineHeightTokens.BODY)
                .width('100%')
                .textAlign(TextAlign.Start)
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#D9FFFDFF')
            .borderRadius(LayoutTokens.CARD_RADIUS)
            .border({ width: 1.2, color: '#1F1F1F' })
            .shadow({
              radius: LayoutTokens.CARD_SHADOW_RADIUS,
              color: '#1F293712',
              offsetX: 0,
              offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
            })

            Column() {
              Text('选择难度开始挑战')
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(TUTORIAL_TEXT_TERTIARY)
                .lineHeight(LineHeightTokens.CAPTION)
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ bottom: 12 })

              Row({ space: 12 }) {
                ForEach([ReverseInstructionLevel.EASY, ReverseInstructionLevel.NORMAL, ReverseInstructionLevel.HARD],
                  (level: ReverseInstructionLevel) => {
                    Column({ space: 8 }) {
                      Text(this.getLevelEmoji(level))
                        .fontSize(16)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(this.getLevelBadgeColor(level))
                        .width(38)
                        .height(38)
                        .textAlign(TextAlign.Center)
                        .borderRadius(19)
                        .backgroundColor(this.getLevelBadgeBg(level))

                      Text(this.getLevelLabel(level))
                        .fontSize(FontSizeTokens.SECTION_TITLE)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(TUTORIAL_TEXT_PRIMARY)
                        .lineHeight(LineHeightTokens.SECTION_TITLE)

                      Text(this.getLevelSubtitle(level))
                        .fontSize(FontSizeTokens.CAPTION_SMALL)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(TUTORIAL_TEXT_TERTIARY)
                        .lineHeight(LineHeightTokens.CAPTION_SMALL)
                        .textAlign(TextAlign.Center)
                    }
                    .layoutWeight(1)
                    .justifyContent(FlexAlign.Center)
                    .alignItems(HorizontalAlign.Center)
                    .constraintSize({ minHeight: 112 })
                    .padding({ left: 6, right: 6, top: 12, bottom: 12 })
                    .backgroundColor(this.isLevelSelected(level) ? '#D9FFF8E0' : '#D9FFFDFF')
                    .borderRadius(20)
                    .border({ width: this.getLevelBorderWidth(level), color: this.getLevelBorderColor(level) })
                    .shadow({
                      radius: 8,
                      color: this.getLevelShadowColor(level),
                      offsetX: 0,
                      offsetY: 4
                    })
                    .onClick(() => {
                      this.selectLevel(level);
                    })
                  }, (level: ReverseInstructionLevel) => `${level}`)
              }
              .width('100%')
            }
            .width('100%')
            .padding({ top: 8 })

            Column({ space: 12 }) {
              Button('开始游戏')
                .type(ButtonType.Capsule)
                .width(200)
                .height(56)
                .fontSize(FontSizeTokens.SECTION_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontColor(COLOR_START_TEXT)
                .backgroundColor(COLOR_START_BUTTON)
                .borderRadius(28)
                .border({ width: 1.2, color: '#1F1F1F' })
                .shadow({
                  radius: 16,
                  color: '#268BCB7A',
                  offsetX: 0,
                  offsetY: 6
                })
                .onClick(() => {
                  this.startGame();
                })

              Text('∠ 训练记录')
                .fontSize(FontSizeTokens.BODY_SMALL)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#C9971F')
                .lineHeight(LineHeightTokens.BODY_SMALL)
                .onClick(() => {
                  this.openRecords();
                })
            }
            .width('100%')
            .padding({ top: 8, bottom: 28 })
          }
          .width('100%')
          .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 4, bottom: 0 })
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
