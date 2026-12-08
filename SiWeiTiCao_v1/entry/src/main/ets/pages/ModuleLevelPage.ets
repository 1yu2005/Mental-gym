import { Context } from '@kit.AbilityKit';
import { getModuleTheme, ModuleThemePalette } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { ModuleType } from '../model/ModuleType';
import { Level } from '../model/enums/Level';
import { parseModuleType } from '../utils/RouteParamUtil';
import { LevelSectionModel, ModulePageModel, ModuleRouteParams, ModuleViewModel } from '../viewmodel/ModuleViewModel';

@Entry
@Component
struct ModuleLevelPage {
  private readonly viewModel: ModuleViewModel = new ModuleViewModel();
  private currentModuleType: ModuleType = ModuleType.NUMBER;

  @State pageModel: ModulePageModel = new ModulePageModel();
  @State loading: boolean = true;
  @State errorMessage: string = '';
  @StorageProp('progressRefreshTick') @Watch('onGlobalRefresh') globalRefreshTick: number = 0;

  onPageShow(): void {
    this.loadData();
  }

  private onGlobalRefresh(): void {
    this.loadData();
  }

  private loadData(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    const moduleType: ModuleType = this.resolveModuleType();
    this.currentModuleType = moduleType;

    this.loading = true;
    this.errorMessage = '';

    this.viewModel.load(context, moduleType)
      .then((data: ModulePageModel) => {
        this.pageModel = data;
        this.loading = false;
      })
      .catch((error: Error) => {
        this.errorMessage = `模块数据加载失败：${error.message}`;
        this.loading = false;
      });
  }

  private resolveModuleType(): ModuleType {
    let moduleType: ModuleType = this.currentModuleType;

    try {
      const params: ModuleRouteParams = this.getUIContext().getRouter().getParams() as ModuleRouteParams;
      if (params?.moduleType) {
        moduleType = parseModuleType(params.moduleType as string);
      }
    } catch (_error) {
      return moduleType;
    }

    return moduleType;
  }

  private openLevelPage(level: Level): void {
    this.getUIContext().getRouter().pushUrl({
       url: 'pages/LevelPage',
      params: {
        moduleType: this.pageModel.moduleType,
        level: level
      }
    }).catch(() => {
      return;
    });
  }

  private back(): void {
    this.getUIContext().getRouter().back();
  }

  private getLevelCardStatus(section: LevelSectionModel): string {
    if (section.completedCount >= section.totalQuestions && section.totalQuestions > 0) {
      return '已完成';
    }

    return '进入等级';
  }

  private getTheme(): ModuleThemePalette {
    return getModuleTheme(this.pageModel.moduleType);
  }

  private getBackgroundImagePath(): string {
    switch (this.pageModel.moduleType) {
      case ModuleType.POEM:
        return 'picture_gushi/3.png';
      case ModuleType.NUMBER:
        return 'background_picture/shuzizhengtan.png';
      case ModuleType.LOGIC:
        return 'background_picture/luojimiti.png';
      case ModuleType.RIDDLE:
        return 'background_picture/naojingzizhuanwan.png';
      default:
        return '';
    }
  }

  build() {
    Stack() {
      Column()
        .width('100%')
        .height('100%')
        .backgroundColor(this.getTheme().pageBackgroundColor)

      if (this.getBackgroundImagePath().length > 0) {
        Image($rawfile(this.getBackgroundImagePath()))
          .width('100%')
          .height('100%')
          .objectFit(ImageFit.Cover)
          .opacity(0.3)
      }

      Column() {
      if (this.loading) {
        Column({ space: 12 }) {
          LoadingProgress()
            .width(36)
            .height(36)

          Text('正在加载模块数据...')
            .fontSize(FontSizeTokens.BODY_LARGE)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(SemanticColorTokens.TEXT_SECONDARY)
            .lineHeight(LineHeightTokens.BODY_LARGE)
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
      } else if (this.errorMessage.length > 0) {
        Column({ space: 16 }) {
          Text(this.errorMessage)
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
          Column({ space: 18 }) {
            Row() {
              Button('返回')
                .type(ButtonType.Normal)
                .fontColor('#FFFFFF')
                .backgroundColor(this.getTheme().accentColor)
                .borderRadius(16)
                .padding({ left: 10, right: 10, top: 6, bottom: 6 })
                .shadow({
                  radius: 12,
                  color: this.getTheme().cardShadowColor,
                  offsetX: 0,
                  offsetY: 6
                })
                .onClick(() => {
                  this.back();
                })

              Blank()
            }
            .width('100%')

            Column({ space: 10 }) {
              Text(this.pageModel.title)
                .fontSize(FontSizeTokens.HERO_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                .lineHeight(LineHeightTokens.HERO_TITLE)
                .width('100%')
                .textAlign(TextAlign.Start)

              Text(`${this.pageModel.subtitle} · 已完成 ${this.pageModel.totalCompleted}/${this.pageModel.totalQuestions}`)
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontFamily(FontTokens.STAT_FONT)
                .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                .lineHeight(LineHeightTokens.BODY_LARGE)
                .width('100%')
                .textAlign(TextAlign.Start)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            ForEach(this.pageModel.sections, (section: LevelSectionModel) => {
              Button() {
                Column({ space: 16 }) {
                  Row() {
                    Text(section.title)
                      .fontSize(FontSizeTokens.PAGE_TITLE)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                      .lineHeight(LineHeightTokens.PAGE_TITLE)

                    Blank()

                    Text(this.getLevelCardStatus(section))
                      .fontSize(FontSizeTokens.BODY)
                      .fontWeight(FontWeightTokens.MEDIUM)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(this.pageModel.accentColor)
                      .lineHeight(LineHeightTokens.BODY)
                      .backgroundColor(this.getTheme().softAccentBackgroundColor)
                      .borderRadius(24)
                      .padding({ left: 12, right: 12, top: 7, bottom: 7 })
                      .border({
                        width: 1.2,
                        color: this.getTheme().softAccentBorderColor
                      })
                  }
                  .width('100%')

                  Column({ space: 10 }) {
                    Text(`已完成 ${section.completedCount}/${section.totalQuestions} 关`)
                      .fontSize(FontSizeTokens.BODY_LARGE)
                      .fontFamily(FontTokens.STAT_FONT)
                      .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                      .lineHeight(LineHeightTokens.BODY_LARGE)
                      .width('100%')
                      .textAlign(TextAlign.Start)

                    Progress({
                      value: section.completedCount,
                      total: section.totalQuestions,
                      type: ProgressType.Linear
                    })
                      .width('100%')
                      .height(6)
                      .color(this.pageModel.accentColor)
                      .backgroundColor(this.getTheme().progressTrackColor)
                  }
                    .width('100%')
                  .alignItems(HorizontalAlign.Start)
                }
                .width('100%')
                .alignItems(HorizontalAlign.Start)
                .padding(20)
              }
              .type(ButtonType.Normal)
              .width('100%')
              .backgroundColor(this.getTheme().cardBackgroundColor)
              .borderRadius(24)
              .border({
                width: 1.2,
                color: this.getTheme().cardBorderColor,
                radius: 24
              })
              .shadow({
                radius: 10,
                color: this.getTheme().cardShadowColor,
                offsetX: 0,
                offsetY: 4
              })
              .onClick(() => {
                this.openLevelPage(section.level);
              })
            }, (section: LevelSectionModel) => `${section.level}`)
          }
          .width('100%')
          .padding({ left: 18, right: 18, top: 28, bottom: 28 })
        }
        .scrollBar(BarState.Off)
      }
    }
      .width('100%')
      .height('100%')
    .width('100%')
    .height('100%')
    }
  }
}
