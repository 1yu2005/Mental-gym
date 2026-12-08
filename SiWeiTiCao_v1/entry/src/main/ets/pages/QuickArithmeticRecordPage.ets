import { Context } from '@kit.AbilityKit';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { QuickArithmeticStats, ArithmeticRecord } from '../model/QuickArithmeticTypes';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';

const MODULE_ACCENT: string = '#3FAF96';
const RECORD_TEXT_PRIMARY: string = '#3A3234';
const RECORD_TEXT_SECONDARY: string = '#6B5D5F';
const RECORD_TEXT_TERTIARY: string = '#8F8284';

@Entry
@Component
struct QuickArithmeticRecordPage {
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();
  @State highScore: number = 0;
  @State totalPlays: number = 0;
  @State recentRecords: ArithmeticRecord[] = [];

  aboutToAppear(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getQuickArithmeticStats(context)
      .then((stats: QuickArithmeticStats) => {
        this.highScore = stats.highScore;
        this.totalPlays = stats.totalPlays;
        this.recentRecords = stats.recentRecords;
      })
      .catch(() => {
        this.highScore = 0;
        this.totalPlays = 0;
        this.recentRecords = [];
      });
  }

  private handleBack(): void {
    this.getUIContext().getRouter().back();
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [['#F9F8F2', 0.0], ['#E8F2EC', 1.0]]
        })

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
            .fontColor(RECORD_TEXT_PRIMARY)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(LayoutTokens.BACK_BUTTON_RADIUS)
            .backgroundColor('#FFFFFF')
            .border({ width: 1, color: '#1F1F1F' })
            .onClick(() => {
              this.handleBack();
            })

          Text('训练记录')
            .fontSize(FontSizeTokens.PAGE_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(RECORD_TEXT_PRIMARY)
            .lineHeight(LineHeightTokens.PAGE_TITLE)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Text('')
            .width(36)
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 24, bottom: 12 })

        Column({ space: 8 }) {
          Text('快速计算 · 速算挑战')
            .fontSize(FontSizeTokens.BODY)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(MODULE_ACCENT)
            .lineHeight(LineHeightTokens.BODY)

          Text('只保留这个项目最核心的数据，方便你快速查看训练结果。')
            .fontSize(FontSizeTokens.CAPTION)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(RECORD_TEXT_SECONDARY)
            .lineHeight(LineHeightTokens.CAPTION)
        }
        .width('100%')
        .padding(18)
        .backgroundColor('#FFFDFF')
        .borderRadius(LayoutTokens.CARD_RADIUS)
        .border({ width: 1, color: '#1F1F1F' })
        .margin({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, bottom: 12 })

        Row({ space: 12 }) {
          Column({ space: 4 }) {
            Row() {
              Text(this.highScore > 0 ? `${this.highScore}` : '--')
                .fontSize(44)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(MODULE_ACCENT)
                .lineHeight(48)

              Text(' 题')
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(RECORD_TEXT_SECONDARY)
                .lineHeight(LineHeightTokens.CAPTION)
            }
            .justifyContent(FlexAlign.Center)

            Text('最高答对')
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.CAPTION)

            Text('60 秒内答对题数越多，心算速度和稳定性越好')
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_TERTIARY)
              .lineHeight(LineHeightTokens.CAPTION_SMALL)
              .width('100%')
              .textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
          .height(152)
          .padding(18)
          .backgroundColor('#FFFDFF')
          .borderRadius(LayoutTokens.CARD_RADIUS)
          .border({ width: 1, color: '#1F1F1F' })

          Column({ space: 4 }) {
            Row() {
              Text(`${this.totalPlays}`)
                .fontSize(44)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#2B2B2B')
                .lineHeight(48)

              Text(' 局')
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(RECORD_TEXT_SECONDARY)
                .lineHeight(LineHeightTokens.CAPTION)
            }
            .justifyContent(FlexAlign.Center)

            Text('累计训练')
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.CAPTION)

            Text('该项目累计训练总次数')
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_TERTIARY)
              .lineHeight(LineHeightTokens.CAPTION_SMALL)
              .width('100%')
              .textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
          .height(152)
          .padding(18)
          .backgroundColor('#FFFDFF')
          .borderRadius(LayoutTokens.CARD_RADIUS)
          .border({ width: 1, color: '#1F1F1F' })
        }
        .width('100%')
        .margin({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, bottom: 12 })

        Text('最近 5 次记录')
          .fontSize(FontSizeTokens.SECTION_TITLE)
          .fontWeight(FontWeightTokens.BOLD)
          .fontFamily(FontTokens.ROUNDED_FONT)
          .fontColor(RECORD_TEXT_PRIMARY)
          .lineHeight(LineHeightTokens.SECTION_TITLE)
          .width('100%')
          .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, bottom: 8 })

        if (this.recentRecords.length === 0) {
          Column({ space: 12 }) {
            Text('还没有训练记录')
              .fontSize(FontSizeTokens.BODY)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor('#2B2B2B')
              .lineHeight(LineHeightTokens.BODY)
              .textAlign(TextAlign.Center)

            Text('完成首局后，这里会显示最近 5 次训练结果。')
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.CAPTION)
              .textAlign(TextAlign.Center)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
          .alignItems(HorizontalAlign.Center)
          .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING })
        } else {
          Scroll() {
            Column({ space: 10 }) {
              ForEach(this.recentRecords, (record: ArithmeticRecord) => {
                Row() {
                  Text(record.date)
                    .fontSize(FontSizeTokens.CAPTION)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(RECORD_TEXT_SECONDARY)
                    .lineHeight(LineHeightTokens.CAPTION)

                  Blank()

                  Text(`答对 `)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(RECORD_TEXT_TERTIARY)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)

                  Text(`${record.correct}`)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(MODULE_ACCENT)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)

                  Text(` 题 · 答错 `)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(RECORD_TEXT_TERTIARY)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)

                  Text(`${record.wrong}`)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor('#D14343')
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)

                  Text(` 题`)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(RECORD_TEXT_TERTIARY)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#FFFDFF')
                .borderRadius(16)
                .border({ width: 1, color: '#1F1F1F' })
                .alignItems(VerticalAlign.Center)
              }, (record: ArithmeticRecord) => `rec-${record.id}`)
            }
            .width('100%')
            .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 4, bottom: 24 })
          }
          .scrollBar(BarState.Off)
          .layoutWeight(1)
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
