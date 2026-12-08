import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';

const TUTORIAL_TEXT_PRIMARY: string = '#3A3234';
const TUTORIAL_TEXT_SECONDARY: string = '#6B5D5F';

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
  new TutorialStep('01', '选择题目对应的颜色', '屏幕上会出现带颜色的文字，你需要根据提示选择正确的颜色——而不是被文字内容迷惑！'),
  new TutorialStep('02', '忽略字面干扰', '有时要求你选"文字显示的颜色"，有时选"文字含义对应的颜色"，还有时选"背景颜色"——注意区分！'),
  new TutorialStep('03', '60秒内尽量多答', '答对加分，答错不扣分。在倒计时结束前答对越多，得分越高！')
];

@Entry
@Component
struct ColorReactionTutorialPage {
  private handleBack(): void {
    this.getUIContext().getRouter().back();
  }

  private startChallenge(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ColorReactionGamePage'
    }).catch(() => {
      return;
    });
  }

  private openRecords(): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/ColorReactionRecordPage'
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
          colors: [['#FFF0F5', 0.0], ['#F0F6FF', 1.0]]
        })

      Image($rawfile('background_picture/secaifanying.png'))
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
          Text('色彩反应')
            .fontSize(FontSizeTokens.HERO_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor('#F2789F')
            .lineHeight(LineHeightTokens.HERO_TITLE)
            .width('100%')
            .textAlign(TextAlign.Center)

          Text('提升视觉注意力和反应速度的关键训练')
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
                    .backgroundColor('#F2789F')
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
          }
          .width('100%')
          .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 4, bottom: 16 })
        }
        .scrollBar(BarState.Off)
        .layoutWeight(1)

        Column({ space: 12 }) {
          Button('开始挑战')
            .type(ButtonType.Capsule)
            .width('100%')
            .height(52)
            .fontSize(FontSizeTokens.BODY_LARGE)
            .fontWeight(FontWeightTokens.MEDIUM)
            .fontColor('#FFFFFF')
            .backgroundColor('#F2789F')
            .borderRadius(24)
            .shadow({
              radius: 16,
              color: '#1FF2789F',
              offsetX: 0,
              offsetY: 6
            })
            .onClick(() => {
              this.startChallenge();
            })

          Text('∠ 训练记录')
            .fontSize(FontSizeTokens.BODY_SMALL)
            .fontWeight(FontWeightTokens.MEDIUM)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor('#F2789F')
            .lineHeight(LineHeightTokens.BODY_SMALL)
            .onClick(() => {
              this.openRecords();
            })
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 8, bottom: 28 })
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
