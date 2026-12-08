import { Context } from '@kit.AbilityKit';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { WhimsyGroup, WhimsyMainPageModel, WhimsyViewModel } from '../viewmodel/WhimsyViewModel';

@Entry
@Component
struct WhimsyMainPage {
  private readonly viewModel: WhimsyViewModel = new WhimsyViewModel();

  @State pageModel: WhimsyMainPageModel = new WhimsyMainPageModel();

  aboutToAppear(): void {
    this.loadData();
  }

  onPageShow(): void {
    this.loadData();
  }

  private loadData(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.viewModel.loadMainPage(context)
      .then((model: WhimsyMainPageModel) => {
        this.pageModel = model;
      })
      .catch(() => {
        this.pageModel.loading = false;
        this.pageModel.errorMessage = '数据加载失败';
      });
  }

  private openDetailPage(groupId: number): void {
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/WhimsyDetailPage',
      params: { 'groupId': groupId }
    }).catch(() => {
      return;
    });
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
            ['#FFFBF0', 1.0]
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

            Button('返回首页')
              .onClick(() => {
                this.back();
              })
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .padding(24)
        } else {
          Scroll() {
            Column({ space: 12 }) {
              Row() {
                Button('返回')
                  .type(ButtonType.Normal)
                  .fontColor('#FFFFFF')
                  .backgroundColor('#F59E0B')
                  .borderRadius(16)
                  .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                  .shadow({
                    radius: 12,
                    color: '#0FF59E0B',
                    offsetX: 0,
                    offsetY: 6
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

              ForEach(this.pageModel.groups, (group: WhimsyGroup) => {
                Button() {
                  Row() {
                    Column({ space: 4 }) {
                      Text(group.name)
                        .fontSize(FontSizeTokens.FUNCTION_TITLE)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                        .lineHeight(LineHeightTokens.FUNCTION_TITLE)
                        .width('100%')
                        .textAlign(TextAlign.Start)

                      Text(group.subtitle)
                        .fontSize(FontSizeTokens.CAPTION)
                        .fontFamily(FontTokens.ROUNDED_FONT)
                        .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                        .lineHeight(LineHeightTokens.CAPTION)
                        .width('100%')
                        .textAlign(TextAlign.Start)
                    }
                    .layoutWeight(1)
                    .alignItems(HorizontalAlign.Start)

                    Text(`已看 ${group.readCount}/${group.totalCount}`)
                      .fontSize(FontSizeTokens.CAPTION_SMALL)
                      .fontFamily(FontTokens.STAT_FONT)
                      .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                      .lineHeight(LineHeightTokens.CAPTION_SMALL)
                  }
                  .width('100%')
                }
                .type(ButtonType.Normal)
                .width('100%')
                .backgroundColor('#CCFFFDF5')
                .borderRadius(24)
                .border({ width: 1.2, color: '#1F1F1F', radius: 24 })
                .shadow({
                  radius: 10,
                  color: '#14000000',
                  offsetX: 0,
                  offsetY: 4
                })
                .padding(18)
                .onClick(() => {
                  this.openDetailPage(group.groupId);
                })
              }, (group: WhimsyGroup) => `${group.groupId}`)
            }
            .width('100%')
            .padding({ left: 18, right: 18, top: 20, bottom: 28 })
          }
          .scrollBar(BarState.Off)
          .width('100%')
          .layoutWeight(1)
          .align(Alignment.TopStart)
          .edgeEffect(EdgeEffect.Spring)
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
