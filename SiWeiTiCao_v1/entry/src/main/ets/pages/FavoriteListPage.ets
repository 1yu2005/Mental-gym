import { Context } from '@kit.AbilityKit';
import { getHomeTheme, getModuleMetaByType } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { ModuleType } from '../model/ModuleType';
import { Level, getLevelLabel } from '../model/enums/Level';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { parseLevel } from '../utils/RouteParamUtil';

class FavoriteItem {
  questionId: string = '';
  moduleType: ModuleType = ModuleType.NUMBER;
  level: Level = Level.LEVEL_1;
  displayText: string = '';
  isValid: boolean = true;

  constructor(
    questionId: string = '',
    moduleType: ModuleType = ModuleType.NUMBER,
    level: Level = Level.LEVEL_1,
    displayText: string = '',
    isValid: boolean = true
  ) {
    this.questionId = questionId;
    this.moduleType = moduleType;
    this.level = level;
    this.displayText = displayText;
    this.isValid = isValid;
  }
}

function parseQuestionIdPrefix(questionId: string): FavoriteItem {
  const parts: string[] = questionId.split('-');
  if (parts.length < 3) {
    return new FavoriteItem(questionId, ModuleType.NUMBER, Level.LEVEL_1, questionId, false);
  }
  const prefix: string = parts[0];
  const levelNum: number = parseInt(parts[1], 10);
  const order: number = parseInt(parts[2], 10);
  let moduleType: ModuleType = ModuleType.NUMBER;
  switch (prefix) {
    case 'N':
      moduleType = ModuleType.NUMBER;
      break;
    case 'P':
      moduleType = ModuleType.POEM;
      break;
    case 'L':
      moduleType = ModuleType.LOGIC;
      break;
    case 'R':
      moduleType = ModuleType.RIDDLE;
      break;
    default:
      break;
  }
  const level: Level = parseLevel(levelNum);
  const moduleTitle: string = getModuleMetaByType(moduleType).title;
  const levelLabel: string = getLevelLabel(level);
  const displayText: string = `${moduleTitle} ${levelLabel}-${order}`;
  return new FavoriteItem(questionId, moduleType, level, displayText, true);
}

@Entry
@Component
struct FavoriteListPage {
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();

  @State favoriteItems: FavoriteItem[] = [];
  @State loading: boolean = true;
  @StorageProp('progressRefreshTick') @Watch('onGlobalRefresh') globalRefreshTick: number = 0;

  onPageShow(): void {
    this.loadFavorites();
  }

  private onGlobalRefresh(): void {
    this.loadFavorites();
  }

  private loadFavorites(): void {
    this.loading = true;
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getFavorites(context)
      .then((favoriteIds: string[]) => {
        const items: FavoriteItem[] = [];
        for (const id of favoriteIds) {
          const item: FavoriteItem = parseQuestionIdPrefix(id);
          items.push(item);
        }
        this.favoriteItems = items;
        this.loading = false;
      })
      .catch(() => {
        this.favoriteItems = [];
        this.loading = false;
      });
  }

  private handleItemClick(item: FavoriteItem): void {
    if (!item.isValid) {
      return;
    }
    this.getUIContext().getRouter().pushUrl({
      url: 'pages/QuizPage',
      params: {
        questionId: item.questionId,
        moduleType: item.moduleType,
        level: item.level as number,
        fromFavorite: true
      }
    }).catch(() => {
      return;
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
        .backgroundColor(getHomeTheme().pageBackgroundColor)

      Image($rawfile('background_picture/all.png'))
        .width('100%')
        .height('100%')
        .objectFit(ImageFit.Cover)
        .opacity(0.35)

      Column() {
        Row() {
          Text('<')
            .fontSize(FontSizeTokens.CAPTION)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(SemanticColorTokens.TEXT_PRIMARY)
            .lineHeight(LineHeightTokens.CAPTION)
            .width(36)
            .height(36)
            .textAlign(TextAlign.Center)
            .borderRadius(LayoutTokens.BACK_BUTTON_RADIUS)
            .backgroundColor('#FFFFFF')
            .shadow({
              radius: LayoutTokens.CARD_SHADOW_RADIUS,
              color: getHomeTheme().heroShadowColor,
              offsetX: 0,
              offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
            })
            .onClick(() => {
              this.handleBack();
            })

          Text('收藏题目')
            .fontSize(FontSizeTokens.PAGE_TITLE)
            .fontWeight(FontWeightTokens.BOLD)
            .fontFamily(FontTokens.ROUNDED_FONT)
            .fontColor(SemanticColorTokens.TEXT_PRIMARY)
            .lineHeight(LineHeightTokens.PAGE_TITLE)
            .layoutWeight(1)
            .textAlign(TextAlign.Center)

          Text('')
            .width(56)
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 24, bottom: 8 })
        .linearGradient({
          direction: GradientDirection.Bottom,
          colors: [
            [getHomeTheme().heroBackgroundColor, 0.0],
            ['#FFFFFF', 1.0]
          ]
        })

        if (this.loading) {
          Column() {
            LoadingProgress()
              .width(36)
              .height(36)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else if (this.favoriteItems.length === 0) {
          Column() {
            Text('暂无收藏记录~')
              .fontSize(FontSizeTokens.BODY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(SemanticColorTokens.TEXT_TERTIARY)
              .lineHeight(LineHeightTokens.BODY)
          }
          .width('100%')
          .layoutWeight(1)
          .justifyContent(FlexAlign.Center)
        } else {
          List({ space: 0 }) {
            ForEach(this.favoriteItems, (item: FavoriteItem) => {
              ListItem() {
                 Row({ space: 12 }) {
                   Image($r('app.media.like'))
                     .width(20)
                     .height(20)
                     .objectFit(ImageFit.Contain)
                     .fillColor('#FF8A3D')

                    Text(item.isValid ? item.displayText : '题目已失效')
                      .fontSize(FontSizeTokens.BODY)
                      .fontFamily(FontTokens.ROUNDED_FONT)
                      .fontColor(item.isValid ? SemanticColorTokens.TEXT_PRIMARY : SemanticColorTokens.TEXT_TERTIARY)
                      .lineHeight(LineHeightTokens.BODY)
                    .layoutWeight(1)

                   Text('→')
                     .fontSize(FontSizeTokens.BODY_SMALL)
                     .fontFamily(FontTokens.ROUNDED_FONT)
                     .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                     .lineHeight(LineHeightTokens.BODY_SMALL)
                }
                .width('100%')
                .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: LayoutTokens.CARD_PADDING, bottom: LayoutTokens.CARD_PADDING })
                .onClick(() => {
                  this.handleItemClick(item);
                })
              }
            }, (item: FavoriteItem) => item.questionId)
          }
          .width('100%')
          .layoutWeight(1)
          .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 8, bottom: 24 })
          .divider({ strokeWidth: 1, color: '#F0EDE6' })
          .scrollBar(BarState.Auto)
        }
      }
      .width('100%')
      .height('100%')
    }
    .width('100%')
    .height('100%')
  }
}
