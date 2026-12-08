import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';

const MODULE_ACCENT: string = '#6E9BF5';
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
  new TutorialStep('01', '观察方块', '一些方块会短暂变亮，先记住它们的位置。'),
  new TutorialStep('02', '保持记忆', '方块恢复后，目标位置会隐藏起来。'),
  new TutorialStep('03', '点击位置', '根据记忆点回刚才出现的方块，点错即结束。')
];

@Entry
@Component
struct VisualMemoryTutorialPage {
  private handleBack(): void {
    this.getUIContext().getRouter().back();
  }

  private openRecords(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/VisualMemoryRecordPage'
    }).catch(() => {
      return;
    });
  }

  private startWithDifficulty(difficulty: string): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/VisualMemoryGamePage',
      params: { difficulty: difficulty }
    }).catch(() => {
      return;
    });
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
          Text('视觉记忆')
            .fontSize(FontSizeTokens.HERO_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(MODULE_ACCENT)
            .lineHeight(LineHeightTokens.HERO_TITLE)
            .width('100%')
            .textAlign(TextAlign.Center)

          Text('短时记忆挑战 · 记住高亮方块的位置')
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
              Column({ space: 10 }) {
                Row() {
                  Text(`STEP ${step.stepNumber}`)
                    .fontSize(FontSizeTokens.CAPTION)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor('#FFFFFF')
                    .backgroundColor(MODULE_ACCENT)
                    .borderRadius(12)
                    .padding({ left: 10, right: 10, top: 4, bottom: 4 })

                  Blank()

                  Text(step.title)
                    .fontSize(FontSizeTokens.SECTION_TITLE)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(TUTORIAL_TEXT_PRIMARY)
                    .lineHeight(LineHeightTokens.SECTION_TITLE)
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
              .border({ width: 1, color: '#1F1F1F' })
              .shadow({
                radius: LayoutTokens.CARD_SHADOW_RADIUS,
                color: '#1F293712',
                offsetX: 0,
                offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
              })
            }, (step: TutorialStep, index: number) => `${step.stepNumber}-${index}`)

            Column() {
              Text('选择难度开始挑战')
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(TUTORIAL_TEXT_TERTIARY)
                .lineHeight(LineHeightTokens.CAPTION)
                .width('100%')
                .textAlign(TextAlign.Center)
                .margin({ bottom: 12 })

              Row({ space: 8 }) {
                Column({ space: 4 }) {
                  Text('🍃')
                    .fontSize(16)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor('#4D9B7C')
                    .width(34)
                    .height(34)
                    .textAlign(TextAlign.Center)
                    .borderRadius(17)
                    .backgroundColor('#E6F6ED')

                  Text('简单')
                    .fontSize(FontSizeTokens.SECTION_TITLE)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(TUTORIAL_TEXT_PRIMARY)
                    .lineHeight(LineHeightTokens.SECTION_TITLE)

                  Text('4×4\n4~5方块 · 3.5s')
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(TUTORIAL_TEXT_TERTIARY)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)
                    .textAlign(TextAlign.Center)
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .constraintSize({ minHeight: 90 })
                .padding({ left: 6, right: 6, top: 12, bottom: 12 })
                .backgroundColor('#D9FFFDFF')
                .borderRadius(20)
                .border({ width: 1.2, color: '#1F1F1F' })
                .shadow({
                  radius: 8,
                  color: '#1A6E9BF5',
                  offsetX: 0,
                  offsetY: 4
                })
                .onClick(() => {
                  this.startWithDifficulty('easy');
                })

                Column({ space: 4 }) {
                  Text('⭐')
                    .fontSize(16)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor('#5B8DEF')
                    .width(34)
                    .height(34)
                    .textAlign(TextAlign.Center)
                    .borderRadius(17)
                    .backgroundColor('#EFEDF8')

                  Text('普通')
                    .fontSize(FontSizeTokens.SECTION_TITLE)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(TUTORIAL_TEXT_PRIMARY)
                    .lineHeight(LineHeightTokens.SECTION_TITLE)

                  Text('5×5/6×6\n5~9方块 · 3s')
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(TUTORIAL_TEXT_TERTIARY)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)
                    .textAlign(TextAlign.Center)
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .constraintSize({ minHeight: 90 })
                .padding({ left: 6, right: 6, top: 12, bottom: 12 })
                .backgroundColor('#D9FFFDFF')
                .borderRadius(20)
                .border({ width: 2, color: MODULE_ACCENT })
                .shadow({
                  radius: 8,
                  color: '#1A6E9BF5',
                  offsetX: 0,
                  offsetY: 4
                })
                .onClick(() => {
                  this.startWithDifficulty('normal');
                })

                Column({ space: 4 }) {
                  Text('🔥')
                    .fontSize(16)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor('#EC6D80')
                    .width(34)
                    .height(34)
                    .textAlign(TextAlign.Center)
                    .borderRadius(17)
                    .backgroundColor('#FFF0F2')

                  Text('困难')
                    .fontSize(FontSizeTokens.SECTION_TITLE)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(TUTORIAL_TEXT_PRIMARY)
                    .lineHeight(LineHeightTokens.SECTION_TITLE)

                  Text('7×7/8×8\n7~12方块 · 2.2s')
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(TUTORIAL_TEXT_TERTIARY)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)
                    .textAlign(TextAlign.Center)
                }
                .layoutWeight(1)
                .justifyContent(FlexAlign.Center)
                .alignItems(HorizontalAlign.Center)
                .constraintSize({ minHeight: 90 })
                .padding({ left: 6, right: 6, top: 12, bottom: 12 })
                .backgroundColor('#D9FFFDFF')
                .borderRadius(20)
                .border({ width: 1.2, color: '#1F1F1F' })
                .shadow({
                  radius: 8,
                  color: '#1A6E9BF5',
                  offsetX: 0,
                  offsetY: 4
                })
                .onClick(() => {
                  this.startWithDifficulty('hard');
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding({ top: 8, bottom: 8 })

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
