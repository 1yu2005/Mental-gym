import { Context } from '@kit.AbilityKit';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { WhimsyItem } from '../model/WhimsyItem';
import { WhimsyDetailPageModel, WhimsyViewModel } from '../viewmodel/WhimsyViewModel';

@Entry
@Component
struct WhimsyDetailPage {
  private readonly viewModel: WhimsyViewModel = new WhimsyViewModel();
  private groupId: number = 1;

  @State pageModel: WhimsyDetailPageModel = new WhimsyDetailPageModel();
  @State readIds: number[] = [];
  @State expandedId: number = -1;

  aboutToAppear(): void {
    this.resolveParams();
    this.loadData();
  }

  private resolveParams(): void {
    try {
      const params: Record<string, Object> = this.getUIContext().getRouter().getParams() as Record<string, Object>;
      const id: number = params?.['groupId'] as number;
      if (typeof id === 'number' && id >= 1 && id <= 6) {
        this.groupId = id;
      }
    } catch (_error) {
      return;
    }
  }

  private loadData(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.viewModel.loadDetailPage(context, this.groupId)
      .then((model: WhimsyDetailPageModel) => {
        this.pageModel = model;
        this.readIds = model.readIds.slice();
      })
      .catch(() => {
        this.pageModel.loading = false;
        this.pageModel.errorMessage = '数据加载失败';
      });
  }

  private handleCardClick(item: WhimsyItem): void {
    if (this.expandedId === item.id) {
      this.expandedId = -1;
      return;
    }

    this.expandedId = item.id;

    if (!this.readIds.includes(item.id)) {
      this.readIds = [...this.readIds, item.id];
      const context: Context = this.getUIContext().getHostContext() as Context;
      this.viewModel.markItemRead(context, item.id).catch(() => {
        return;
      });
    }
  }

  private isRead(itemId: number): boolean {
    return this.readIds.includes(itemId);
  }

  private isExpanded(itemId: number): boolean {
    return this.expandedId === itemId;
  }

  private getBorderColor(itemId: number): string {
    if (this.isRead(itemId)) {
      return '#EE9638';
    }
    return '#1F1F1F';
  }

  private back(): void {
    this.getUIContext().getRouter().back();
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [
            ['#FFF0E5', 0.0],
            ['#FFF8E1', 1.0]
          ]
        })

      Image($rawfile('background_picture/qisimiaoxiangpu.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Column() {
        if (this.pageModel.loading) {
          Column({ space: 12 }) {
            LoadingProgress()
              .width(36)
              .height(36)

            Text('正在加载...')
              .fontSize(FontSizeTokens.BODY_LARGE)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
              .lineHeight(LineHeightTokens.BODY_LARGE)
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        } else if (this.pageModel.errorMessage.length > 0) {
          Column({ space: 16 }) {
            Text(this.pageModel.errorMessage)
              .fontSize(FontSizeTokens.BODY_LARGE)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor('#D14343')
              .textAlign(TextAlign.Center)
              .lineHeight(LineHeightTokens.BODY_LARGE)

            Button('返回')
              .onClick(() => {
                this.back();
              })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .padding(24)
        } else {
          Column({ space: 5 }) {
            Row() {
              Button('返回')
                .type(ButtonType.Normal)
                .fontColor('#FFFFFF')
                .backgroundColor('#EE9638')
                .borderRadius(LayoutTokens.BUTTON_RADIUS)
                .padding({ left: 14, right: 14, top: 6, bottom: 6 })
                .shadow({
                  radius: 10,
                  color: '#14000000',
                  offsetX: 0,
                  offsetY: 4
                })
                .onClick(() => {
                  this.back();
                })

              Blank()

              Image($r('app.media.module_whimsy'))
                .width(32)
                .height(32)
                .objectFit(ImageFit.Contain)
            }
            .width('100%')

            Text(this.pageModel.groupName)
              .fontSize(FontSizeTokens.PAGE_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .lineHeight(LineHeightTokens.PAGE_TITLE)
              .width('100%')
              .textAlign(TextAlign.Center)

            Scroll() {
              Column({ space: 10 }) {
                ForEach(this.pageModel.items, (item: WhimsyItem) => {
                  Column({ space: 0 }) {
                    Row() {
                      Text(item.question)
                        .fontSize(FontSizeTokens.BODY)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                        .lineHeight(LineHeightTokens.BODY)
                        .layoutWeight(1)
                        .textAlign(TextAlign.Start)

                      Text(this.isExpanded(item.id) ? '▲' : '▼')
                        .fontSize(FontSizeTokens.CAPTION_SMALL)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                        .lineHeight(LineHeightTokens.CAPTION_SMALL)
                        .margin({ left: 8 })
                    }
                    .width('100%')

                    if (this.isExpanded(item.id)) {
                      Row() {
                        Text(item.answer)
                          .fontSize(FontSizeTokens.BODY_SMALL)
                          .fontFamily(FontTokens.ROUNDED_FONT)
                          .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                          .lineHeight(LineHeightTokens.BODY_SMALL)
                          .fontStyle(FontStyle.Italic)
                          .layoutWeight(1)
                          .textAlign(TextAlign.Start)
                      }
                      .width('100%')
                      .margin({ top: 8 })
                    }
                  }
                  .width('100%')
                  .padding({ left: 16, right: 16, top: 14, bottom: 14 })
                  .backgroundColor(this.isRead(item.id) ? '#D9FFFDF5' : '#D9FFFFFF')
                  .borderRadius(14)
                  .border({
                    width: 1.2,
                    color: this.getBorderColor(item.id)
                  })
                  .onClick(() => {
                    this.handleCardClick(item);
                  })
                }, (item: WhimsyItem) => `${item.id}`)
              }
              .width('100%')
            }
            .scrollBar(BarState.Auto)
            .width('100%')
            .layoutWeight(1)
          }
          .width('100%')
          .height('100%')
          .padding({ left: 18, right: 18, top: 28, bottom: 28 })
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
