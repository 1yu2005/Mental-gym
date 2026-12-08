import { Context } from '@kit.AbilityKit';
import { getModuleTheme, ModuleThemePalette } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { ModuleType } from '../model/ModuleType';
import {
  ProgressLevelMatrixItemModel,
  ProgressModuleCardModel,
  ProgressPageModel,
  ProgressViewModel
} from '../viewmodel/ProgressViewModel';

@Component
export struct ProgressTab {
  private readonly viewModel: ProgressViewModel = new ProgressViewModel();

  @Prop @Watch('onRefreshTickChanged') refreshTick: number = 0;
  @State pageModel: ProgressPageModel = new ProgressPageModel();
  @State loading: boolean = true;
  @State errorMessage: string = '';
  private hasLoaded: boolean = false;

  aboutToAppear(): void {
    this.loadData();
  }

  private onRefreshTickChanged(): void {
    if (this.hasLoaded) {
      this.loadData();
    }
  }

  private loadData(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.loading = true;
    this.errorMessage = '';

    this.viewModel.load(context)
      .then((data: ProgressPageModel) => {
        this.pageModel = data;
        this.loading = false;
        this.hasLoaded = true;
      })
      .catch((error: Error) => {
        this.errorMessage = `全局进度加载失败：${error.message}`;
        this.loading = false;
      });
  }

  private formatDuration(totalSeconds: number): string {
    const hours: number = Math.floor(totalSeconds / 3600);
    const minutes: number = Math.floor((totalSeconds % 3600) / 60);
    const seconds: number = totalSeconds % 60;
    const pad = (n: number): string => n < 10 ? `0${n}` : `${n}`;
    return `${hours}:${pad(minutes)}:${pad(seconds)}`;
  }

  private getMatrixCellBackground(moduleType: ModuleType, item: ProgressLevelMatrixItemModel): string {
    const theme: ModuleThemePalette = getModuleTheme(moduleType);
    if (item.completedCount >= item.totalQuestions && item.totalQuestions > 0) {
      return theme.completedBackgroundColor;
    }
    if (item.completedCount > 0) {
      return theme.softAccentBackgroundColor;
    }
    return '#F7FAFC';
  }

  private getMatrixCellTextColor(moduleType: ModuleType, item: ProgressLevelMatrixItemModel): string {
    if (item.completedCount <= 0) {
      return SemanticColorTokens.TEXT_SECONDARY;
    }
    return getModuleTheme(moduleType).accentColor;
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor('#00000000')

      Image($rawfile('background_picture/all.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Column() {
        if (this.loading) {
          Column({ space: 12 }) {
            LoadingProgress()
              .width(36)
              .height(36)

            Text('正在加载全局进度...')
              .fontSize(FontSizeTokens.BODY_LARGE)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.BODY_LARGE)
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
        } else if (this.errorMessage.length > 0) {
          Column({ space: 16 }) {
            Text(this.errorMessage)
              .fontSize(FontSizeTokens.BODY_LARGE)
              .fontColor('#D14343')
              .textAlign(TextAlign.Center)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.BODY_LARGE)
          }
          .width('100%')
          .height('100%')
          .justifyContent(FlexAlign.Center)
          .padding(24)
        } else {
          Scroll() {
            Column({ space: 20 }) {
              Column({ space: 10 }) {
                Text('全局进度')
                  .fontSize(FontSizeTokens.PAGE_TITLE)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .lineHeight(LineHeightTokens.PAGE_TITLE)
                  .width('100%')
                  .textAlign(TextAlign.Center)
              }
              .width('100%')
              .alignItems(HorizontalAlign.Center)
              .padding({ left: 24, right: 24, top: 14, bottom: 14 })
              .backgroundColor('#FBE4E1')
              .borderRadius(28)
              .shadow({
                radius: 22,
                color: '#2EF0A6A0',
                offsetX: 0,
                offsetY: 10
              })

              Column({ space: 12 }) {
                Text('训练总览')
                  .fontSize(FontSizeTokens.FUNCTION_TITLE)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .lineHeight(LineHeightTokens.FUNCTION_TITLE)
                  .width('100%')
                  .textAlign(TextAlign.Start)

                Row({ space: 12 }) {
                  Column({ space: 8 }) {
                    Text('今日训练时长')
                      .fontSize(FontSizeTokens.BODY_SMALL)
                      .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .lineHeight(LineHeightTokens.BODY_SMALL)
                      .width('100%')
                      .textAlign(TextAlign.Start)

                    Text(this.formatDuration(this.pageModel.todayTrainingSeconds))
                      .fontSize(FontSizeTokens.STAT_NUMBER)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.STAT_FONT)
                      .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                      .width('100%')
                      .textAlign(TextAlign.Start)
                  }
                  .layoutWeight(1)
                  .padding(14)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(24)
                  .border({ width: 1, color: '#1F1F1F', radius: 24 })
                  .shadow({
                    radius: 10,
                    color: '#1F293718',
                    offsetX: 0,
                    offsetY: 5
                  })

                  Column({ space: 8 }) {
                    Text('累计训练时长')
                      .fontSize(FontSizeTokens.BODY_SMALL)
                      .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .lineHeight(LineHeightTokens.BODY_SMALL)
                      .width('100%')
                      .textAlign(TextAlign.Start)

                    Text(this.formatDuration(this.pageModel.totalTrainingSeconds))
                      .fontSize(FontSizeTokens.STAT_NUMBER)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.STAT_FONT)
                      .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                      .width('100%')
                      .textAlign(TextAlign.Start)
                  }
                  .layoutWeight(1)
                  .padding(14)
                  .backgroundColor('#FFFFFF')
                  .borderRadius(24)
                  .border({ width: 1, color: '#1F1F1F', radius: 24 })
                  .shadow({
                    radius: 10,
                    color: '#1F293718',
                    offsetX: 0,
                    offsetY: 5
                  })
                }
                .width('100%')
              }
              .width('100%')
              .padding(16)
              .backgroundColor('#FFFDFA')
              .borderRadius(28)
              .border({
                width: 1.2,
                color: '#1F1F1F',
                radius: 28
              })
              .shadow({
                radius: 20,
                color: '#1F29371A',
                offsetX: 0,
                offsetY: 10
              })

              Column({ space: 16 }) {
                Text('等级完成度矩阵')
                  .fontSize(FontSizeTokens.PAGE_TITLE)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .lineHeight(LineHeightTokens.PAGE_TITLE)
                  .width('100%')
                  .textAlign(TextAlign.Start)

                Column({ space: 14 }) {
                  ForEach(this.pageModel.modules, (module: ProgressModuleCardModel) => {
                    Column({ space: 12 }) {
                      Row() {
                        Text(module.title)
                          .fontSize(FontSizeTokens.FUNCTION_TITLE)
                          .fontWeight(FontWeightTokens.BOLD)
                          .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                          .fontFamily(FontTokens.ROUNDED_FONT)
                          .lineHeight(LineHeightTokens.FUNCTION_TITLE)

                        Blank()

                        Text(`${module.completedCount}/${module.totalQuestions}`)
                          .fontSize(FontSizeTokens.BODY_SMALL)
                          .fontFamily(FontTokens.STAT_FONT)
                          .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                          .lineHeight(LineHeightTokens.BODY_SMALL)
                      }
                      .width('100%')

                      Row({ space: 8 }) {
                        ForEach(module.levelItems, (item: ProgressLevelMatrixItemModel) => {
                          Column({ space: 8 }) {
                            Text(item.levelLabel)
                              .fontSize(FontSizeTokens.BODY_SMALL)
                              .fontWeight(FontWeightTokens.MEDIUM)
                              .fontColor(this.getMatrixCellTextColor(module.moduleType, item))
                              .fontFamily(FontTokens.ROUNDED_FONT)
                              .lineHeight(LineHeightTokens.BODY_SMALL)

                            Text(`${item.completedCount}/${item.totalQuestions}`)
                              .fontSize(FontSizeTokens.CAPTION)
                              .fontWeight(FontWeightTokens.BOLD)
                              .fontFamily(FontTokens.STAT_FONT)
                              .fontColor(this.getMatrixCellTextColor(module.moduleType, item))
                              .lineHeight(LineHeightTokens.CAPTION)

                            Progress({
                              value: item.completedCount,
                              total: item.totalQuestions,
                              type: ProgressType.Linear
                            })
                              .width('100%')
                              .height(5)
                              .color(getModuleTheme(module.moduleType).accentColor)
                              .backgroundColor(getModuleTheme(module.moduleType).progressTrackColor)
                          }
                          .width('23%')
                          .padding(14)
                          .backgroundColor(this.getMatrixCellBackground(module.moduleType, item))
                          .borderRadius(20)
                          .border({ width: 1, color: '#1F1F1F', radius: 20 })
                          .alignItems(HorizontalAlign.Start)
                        }, (item: ProgressLevelMatrixItemModel) => `${module.moduleType}-${item.level}`)
                      }
                      .width('100%')
                    }
                    .width('100%')
                  }, (module: ProgressModuleCardModel) => `matrix-${module.moduleType}`)
                }
                .width('100%')
                .padding(22)
                .backgroundColor('#FFFFFF')
                .borderRadius(28)
                .border({
                  width: 1.2,
                  color: '#1F1F1F',
                  radius: 28
                })
                .shadow({
                  radius: 18,
                  color: '#1F29371A',
                  offsetX: 0,
                  offsetY: 8
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding({ left: 18, right: 18, top: 28, bottom: 28 })
          }
          .scrollBar(BarState.Off)
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
