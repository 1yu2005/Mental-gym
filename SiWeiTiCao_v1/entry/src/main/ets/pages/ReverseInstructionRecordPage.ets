import { Context } from '@kit.AbilityKit';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { ReverseInstructionLevel, ReverseInstructionRecord, ReverseInstructionStats, ReverseRecordStatus } from '../model/ReverseInstructionTypes';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';

const MODULE_ACCENT: string = '#F2C14E';
const RECORD_TEXT_PRIMARY: string = '#3A3234';
const RECORD_TEXT_SECONDARY: string = '#6B5D5F';
const RECORD_TEXT_TERTIARY: string = '#8F8284';
const COLOR_STATUS_DONE: string = '#8BCB7A';
const COLOR_STATUS_MIDWAY: string = '#F2C14E';
const COLOR_STATUS_GIVEUP: string = '#9E9E9E';
const COLOR_BEST_BADGE: string = '#F5A25D';

@Entry
@Component
struct ReverseInstructionRecordPage {
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();
  @State stats: ReverseInstructionStats = new ReverseInstructionStats();

  aboutToAppear(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getReverseInstructionStats(context)
      .then((stats: ReverseInstructionStats) => {
        this.stats = stats;
      })
      .catch(() => {
        this.stats = new ReverseInstructionStats();
      });
  }

  private handleBack(): void {
    this.getUIContext().getRouter().back();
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

  private getStatusLabel(status: ReverseRecordStatus): string {
    if (status === ReverseRecordStatus.MIDWAY) {
      return '中途返回';
    }
    if (status === ReverseRecordStatus.GIVEUP) {
      return '放弃';
    }
    return '完成';
  }

  private getStatusColor(status: ReverseRecordStatus): string {
    if (status === ReverseRecordStatus.MIDWAY) {
      return COLOR_STATUS_MIDWAY;
    }
    if (status === ReverseRecordStatus.GIVEUP) {
      return COLOR_STATUS_GIVEUP;
    }
    return COLOR_STATUS_DONE;
  }

  private getMinErrorsText(): string {
    return this.stats.minErrors >= 0 ? `${this.stats.minErrors} 次` : '--';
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

        Row() {
          Column({ space: 4 }) {
            Text(this.getMinErrorsText())
              .fontSize(FontSizeTokens.MODULE_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(MODULE_ACCENT)
              .lineHeight(LineHeightTokens.MODULE_TITLE)

            Text('最少错误')
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.CAPTION)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)

          Column({ space: 4 }) {
            Text(`${this.stats.totalPlays}`)
              .fontSize(FontSizeTokens.MODULE_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(MODULE_ACCENT)
              .lineHeight(LineHeightTokens.MODULE_TITLE)

            Text('累计训练')
              .fontSize(FontSizeTokens.CAPTION)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.CAPTION)
          }
          .layoutWeight(1)
          .alignItems(HorizontalAlign.Center)
        }
        .width('100%')
        .padding({ left: 20, right: 20, top: 18, bottom: 18 })
        .backgroundColor('#FFFDFF')
        .borderRadius(LayoutTokens.CARD_RADIUS)
        .border({ width: 1, color: '#1F1F1F' })
        .shadow({
          radius: LayoutTokens.CARD_SHADOW_RADIUS,
          color: '#1F293712',
          offsetX: 0,
          offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
        })
        .margin({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, bottom: 12 })

        if (this.stats.records.length === 0) {
          Column({ space: 12 }) {
            Stack() {
              Image($r('app.media.ic_strength'))
                .width(34)
                .height(34)
                .fillColor('#C9B074')
                .objectFit(ImageFit.Contain)
            }
            .width(64)
            .height(64)
            .borderRadius(22)
            .backgroundColor('#F7F1E3')

            Text('暂无训练记录，快去挑战一局吧')
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(RECORD_TEXT_TERTIARY)
              .lineHeight(LineHeightTokens.BODY)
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
              ForEach(this.stats.records.slice(0, 5), (record: ReverseInstructionRecord) => {
                Column({ space: 8 }) {
                  Row() {
                    Text(record.date)
                      .fontSize(FontSizeTokens.BODY)
                      .fontWeight(FontWeightTokens.MEDIUM)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(RECORD_TEXT_PRIMARY)
                      .lineHeight(LineHeightTokens.BODY)

                    Blank()

                    Text(this.getStatusLabel(record.status))
                      .fontSize(FontSizeTokens.CAPTION_SMALL)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor('#FFFFFF')
                      .backgroundColor(this.getStatusColor(record.status))
                      .borderRadius(10)
                      .padding({ left: 8, right: 8, top: 3, bottom: 3 })

                    if (record.isBest) {
                      Text('最佳')
                        .fontSize(FontSizeTokens.CAPTION_SMALL)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor('#FFFFFF')
                        .backgroundColor(COLOR_BEST_BADGE)
                        .borderRadius(10)
                        .padding({ left: 8, right: 8, top: 3, bottom: 3 })
                    }
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)

                  Row() {
                    Text(this.getLevelLabel(record.difficulty))
                      .fontSize(FontSizeTokens.CAPTION_SMALL)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(MODULE_ACCENT)
                      .backgroundColor('#FFF6E0')
                      .borderRadius(10)
                      .border({ width: 1, color: '#F2C14E' })
                      .padding({ left: 8, right: 8, top: 3, bottom: 3 })

                    Text(`错误 ${record.errors} 次`)
                      .fontSize(FontSizeTokens.CAPTION_SMALL)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(RECORD_TEXT_SECONDARY)
                      .lineHeight(LineHeightTokens.CAPTION_SMALL)

                    Blank()

                    Text(`得分 ${record.score}`)
                      .fontSize(FontSizeTokens.BODY)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(RECORD_TEXT_PRIMARY)
                      .lineHeight(LineHeightTokens.BODY)
                  }
                  .width('100%')
                  .alignItems(VerticalAlign.Center)
                }
                .width('100%')
                .padding(16)
                .backgroundColor('#FFFDFF')
                .borderRadius(16)
                .border({ width: 1, color: '#1F1F1F' })
                .shadow({
                  radius: LayoutTokens.CARD_SHADOW_RADIUS,
                  color: '#1F293712',
                  offsetX: 0,
                  offsetY: 4
                })
              }, (record: ReverseInstructionRecord) => `${record.id}`)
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
