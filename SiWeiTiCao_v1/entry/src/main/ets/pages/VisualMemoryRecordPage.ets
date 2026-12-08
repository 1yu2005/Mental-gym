import { Context } from '@kit.AbilityKit';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { VisualMemoryStats, VisualMemoryRecord } from '../model/VisualMemoryTypes';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';

const MODULE_ACCENT: string = '#6E9BF5';
const RECORD_TEXT_PRIMARY: string = '#3A3234';
const RECORD_TEXT_SECONDARY: string = '#6B5D5F';
const RECORD_TEXT_TERTIARY: string = '#8F8284';

@Entry
@Component
struct VisualMemoryRecordPage {
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();
  @State highScore: number = 0;
  @State bestRound: number = 0;
  @State totalPlays: number = 0;
  @State recentRecords: VisualMemoryRecord[] = [];

  aboutToAppear(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getVisualMemoryStats(context)
      .then((stats: VisualMemoryStats) => {
        this.highScore = stats.highScore;
        this.bestRound = stats.bestRound;
        this.totalPlays = stats.totalPlays;
        this.recentRecords = stats.recentRecords;
      })
      .catch(() => {
        this.highScore = 0;
        this.bestRound = 0;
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
        .fill('#306E9BF5')
        .position({ x: -20, y: 80 })

      Circle()
        .width(90)
        .height(90)
        .fill('#3088B8F5')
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
          Text('视觉记忆 · 短时记忆挑战')
            .fontSize(FontSizeTokens.BODY)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(MODULE_ACCENT)
            .lineHeight(LineHeightTokens.BODY)

          Text('记住高亮方块位置，锻炼短时记忆广度')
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

              Text(' 分')
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(RECORD_TEXT_SECONDARY)
                .lineHeight(LineHeightTokens.CAPTION)
            }
            .justifyContent(FlexAlign.Center)

            Text('最高得分')
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.CAPTION)

            Text('得分越高，短时记忆越强')
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_TERTIARY)
              .lineHeight(LineHeightTokens.CAPTION_SMALL)
              .width('100%')
              .textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
          .padding(18)
          .backgroundColor('#FFFDFF')
          .borderRadius(LayoutTokens.CARD_RADIUS)
          .border({ width: 1, color: '#1F1F1F' })

          Column({ space: 4 }) {
            Row() {
              Text(this.bestRound > 0 ? `${this.bestRound}` : '--')
                .fontSize(44)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor('#2B2B2B')
                .lineHeight(48)

              Text(' 轮')
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(RECORD_TEXT_SECONDARY)
                .lineHeight(LineHeightTokens.CAPTION)
            }
            .justifyContent(FlexAlign.Center)

            Text('最长轮次')
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.CAPTION)

            Text(`累计 ${this.totalPlays} 局训练`)
              .fontSize(FontSizeTokens.CAPTION_SMALL)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_TERTIARY)
              .lineHeight(LineHeightTokens.CAPTION_SMALL)
              .width('100%')
              .textAlign(TextAlign.Center)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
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
              ForEach(this.recentRecords, (record: VisualMemoryRecord) => {
                Row() {
                  Text(record.date)
                    .fontSize(FontSizeTokens.CAPTION)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(RECORD_TEXT_SECONDARY)
                    .lineHeight(LineHeightTokens.CAPTION)

                  Blank()

                  Text(`得分 `)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(RECORD_TEXT_TERTIARY)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)

                  Text(`${record.score}`)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(MODULE_ACCENT)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)

                  Text(` · 坚持 `)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor(RECORD_TEXT_TERTIARY)
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)

                  Text(`${record.rounds}`)
                    .fontSize(FontSizeTokens.CAPTION_SMALL)
                    .fontWeight(FontWeightTokens.BOLD)
                    .fontFamily(FontTokens.ROUNDED_FONT)
                    .fontColor('#2B2B2B')
                    .lineHeight(LineHeightTokens.CAPTION_SMALL)

                  Text(` 轮`)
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
              }, (record: VisualMemoryRecord) => `rec-${record.id}`)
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
