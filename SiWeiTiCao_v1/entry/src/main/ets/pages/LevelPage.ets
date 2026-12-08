import { Context } from '@kit.AbilityKit';
import { getModuleAccentColorName, getModuleTheme, ModuleThemePalette } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { LevelQuestionItem } from '../model/LevelQuestionItem';
import { ModuleType } from '../model/ModuleType';
import { Level } from '../model/enums/Level';
import { parseLevel, parseModuleType } from '../utils/RouteParamUtil';
import { LevelPageModel, LevelPageRouteParams, LevelPageViewModel } from '../viewmodel/LevelPageViewModel';

@Entry
@Component
struct LevelPage {
  private readonly viewModel: LevelPageViewModel = new LevelPageViewModel();
  private currentModuleType: ModuleType = ModuleType.NUMBER;
  private currentLevel: Level = Level.LEVEL_1;

  @State pageModel: LevelPageModel = new LevelPageModel();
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
    const routeParams: LevelPageRouteParams = this.resolveRouteParams();
    this.currentModuleType = routeParams.moduleType;
    this.currentLevel = routeParams.level;

    this.loading = true;
    this.errorMessage = '';

    this.viewModel.load(context, routeParams)
      .then((data: LevelPageModel) => {
        this.pageModel = data;
        this.loading = false;
      })
      .catch((error: Error) => {
        this.errorMessage = `等级数据加载失败：${error.message}`;
        this.loading = false;
      });
  }

  private resolveRouteParams(): LevelPageRouteParams {
    const routeParams: LevelPageRouteParams = new LevelPageRouteParams();
    routeParams.moduleType = this.currentModuleType;
    routeParams.level = this.currentLevel;

    try {
      const params: LevelPageRouteParams = this.getUIContext().getRouter().getParams() as LevelPageRouteParams;
      if (params?.moduleType) {
        routeParams.moduleType = parseModuleType(params.moduleType as string);
      }
      if (params?.level) {
        routeParams.level = parseLevel(params.level as number);
      }
    } catch (_error) {
      return routeParams;
    }

    return routeParams;
  }
  private openQuestion(item: LevelQuestionItem): void {
    if (!item.unlocked && !item.completed) {
      return;
    }

    this.getUIContext().getRouter().pushUrl({
      url: 'pages/QuizPage',
      params: {
        moduleType: this.pageModel.moduleType,
        level: this.pageModel.level,
        questionId: item.questionId
      }
    }).catch(() => {
      return;
    });
  }

  private back(): void {
    this.getUIContext().getRouter().back();
  }

  private getQuestionBackground(item: LevelQuestionItem): string {
    if (item.completed) {
      return this.getTheme().completedBackgroundColor;
    }

    if (item.unlocked) {
      return this.getTheme().unlockedBackgroundColor;
    }

    return '#FFFFFF';
  }

  private getQuestionTextColor(item: LevelQuestionItem): string {
    if (item.completed) {
      return '#4D9B7C';
    }

    if (item.unlocked) {
      return this.pageModel.accentColor;
    }

    return '#4A4A4A';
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

  private getChallengeColorLabel(): string {
    return `${getModuleAccentColorName(this.pageModel.moduleType)}为可挑战`;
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

          Text('正在加载等级关卡...')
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

          Button('返回模块页')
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
          Column({ space: 20 }) {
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
              Text(`${this.pageModel.moduleTitle} ${this.pageModel.levelLabel}`)
                .fontSize(FontSizeTokens.HERO_TITLE)
                .fontWeight(FontWeightTokens.BOLD)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                .lineHeight(LineHeightTokens.HERO_TITLE)
                .width('100%')
                .textAlign(TextAlign.Start)

              Text(`${this.pageModel.subtitle} · 已完成 ${this.pageModel.completedCount}/${this.pageModel.totalQuestions}`)
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontFamily(FontTokens.STAT_FONT)
                .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                .lineHeight(LineHeightTokens.BODY_LARGE)
                .width('100%')
                .textAlign(TextAlign.Start)
            }
            .width('100%')
            .alignItems(HorizontalAlign.Start)

            if (this.pageModel.unavailable) {
              Column({ space: 12 }) {
                Text('题库异常，暂不可用')
                  .fontSize(FontSizeTokens.FUNCTION_TITLE)
                  .fontWeight(FontWeightTokens.MEDIUM)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor('#D14343')
                  .lineHeight(LineHeightTokens.FUNCTION_TITLE)
                  .width('100%')
                  .textAlign(TextAlign.Center)

                Text('当前等级题库数据异常，请检查本地资源')
                  .fontSize(FontSizeTokens.BODY_SMALL)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                  .lineHeight(LineHeightTokens.BODY_SMALL)
                  .width('100%')
                  .textAlign(TextAlign.Center)
              }
              .width('100%')
              .padding(24)
              .backgroundColor('#FFF5F5')
              .borderRadius(20)
              .border({ width: 1.2, color: '#1F1F1F' })
            } else {
              Row({ space: 12 }) {
                Text('绿色为已通关')
                  .fontSize(FontSizeTokens.CAPTION)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor('#4D9B7C')
                  .lineHeight(LineHeightTokens.CAPTION)

                Text(this.getChallengeColorLabel())
                  .fontSize(FontSizeTokens.CAPTION)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor(this.pageModel.accentColor)
                  .lineHeight(LineHeightTokens.CAPTION)

                Text('灰色为未解锁')
                  .fontSize(FontSizeTokens.CAPTION)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .fontColor('#6E6E6E')
                  .lineHeight(LineHeightTokens.CAPTION)
              }
              .width('100%')

              Flex({
                direction: FlexDirection.Row,
                wrap: FlexWrap.Wrap,
                justifyContent: FlexAlign.Start,
                alignItems: ItemAlign.Start
              }) {
                ForEach(this.pageModel.items, (item: LevelQuestionItem) => {
                  Button() {
                    Text(`${item.order}`)
                      .fontSize(FontSizeTokens.FUNCTION_TITLE)
                      .fontWeight(FontWeightTokens.BOLD)
                      .fontFamily(FontTokens.STAT_FONT)
                      .fontColor(this.getQuestionTextColor(item))
                      .lineHeight(LineHeightTokens.FUNCTION_TITLE)
                  }
                  .type(ButtonType.Normal)
                  .width(64)
                  .height(64)
                  .enabled(!this.pageModel.unavailable)
                  .opacity(item.unlocked || item.completed ? 1 : 0.75)
                  .backgroundColor(this.getQuestionBackground(item))
                  .borderRadius(20)
                  .margin({ right: 10, bottom: 10 })
                  .border({
                    width: 1.2,
                    color: item.unlocked || item.completed ? this.getTheme().cardBorderColor : '#1F1F1F',
                    radius: 20
                  })
                  .shadow({
                    radius: 6,
                    color: item.unlocked || item.completed ? this.getTheme().cardShadowColor : '#0F7D8AA0',
                    offsetX: 0,
                    offsetY: 3
                  })
                  .onClick(() => {
                    this.openQuestion(item);
                  })
                }, (item: LevelQuestionItem) => `${this.pageModel.level}-${item.questionId}`)
              }
              .width(296)
              .alignSelf(ItemAlign.Center)
            }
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
