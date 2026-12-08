import { Context } from '@kit.AbilityKit';
import { AppConstants, getHomeTheme } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { LayoutTokens } from '../constants/LayoutTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { Achievement, ACHIEVEMENT_LIST, TOTAL_ACHIEVEMENTS } from '../model/Achievement';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';
import { ModuleType } from '../model/ModuleType';
import { ModuleProgress } from '../model/UserProgress';

class AchievementDisplayItem {
  achievement: Achievement = new Achievement();
  isUnlocked: boolean = false;

  constructor(achievement: Achievement = new Achievement(), isUnlocked: boolean = false) {
    this.achievement = achievement;
    this.isUnlocked = isUnlocked;
  }
}

function getAchievementImageResource(resourceName: string, isUnlocked: boolean): Resource {
  if (isUnlocked) {
    switch (resourceName) {
      case 'achievement_apprentice_unlocked':
        return $r('app.media.achievement_apprentice_unlocked');
      case 'achievement_hardened_unlocked':
        return $r('app.media.achievement_hardened_unlocked');
      case 'achievement_detective_unlocked':
        return $r('app.media.achievement_detective_unlocked');
      case 'achievement_poet_unlocked':
        return $r('app.media.achievement_poet_unlocked');
      case 'achievement_logician_unlocked':
        return $r('app.media.achievement_logician_unlocked');
      case 'achievement_riddler_unlocked':
        return $r('app.media.achievement_riddler_unlocked');
      case 'achievement_champion_unlocked':
        return $r('app.media.achievement_champion_unlocked');
      case 'achievement_persistent_unlocked':
        return $r('app.media.achievement_persistent_unlocked');
      default:
        return $r('app.media.achievement_apprentice_unlocked');
    }
  } else {
    switch (resourceName) {
      case 'achievement_apprentice_locked':
        return $r('app.media.achievement_apprentice_locked');
      case 'achievement_hardened_locked':
        return $r('app.media.achievement_hardened_locked');
      case 'achievement_detective_locked':
        return $r('app.media.achievement_detective_locked');
      case 'achievement_poet_locked':
        return $r('app.media.achievement_poet_locked');
      case 'achievement_logician_locked':
        return $r('app.media.achievement_logician_locked');
      case 'achievement_riddler_locked':
        return $r('app.media.achievement_riddler_locked');
      case 'achievement_champion_locked':
        return $r('app.media.achievement_champion_locked');
      case 'achievement_persistent_locked':
        return $r('app.media.achievement_persistent_locked');
      default:
        return $r('app.media.achievement_apprentice_locked');
    }
  }
}

@Component
struct AchievementCard {
  @Prop item: AchievementDisplayItem = new AchievementDisplayItem();
  onSelect: () => void = () => {};

  build() {
    Column({ space: 10 }) {
      Image(getAchievementImageResource(
        this.item.isUnlocked ? this.item.achievement.iconUnlocked : this.item.achievement.iconLocked,
        this.item.isUnlocked
      ))
        .width(100)
        .height(100)
        .objectFit(ImageFit.Contain)

      Text(this.item.achievement.name)
        .fontSize(FontSizeTokens.CAPTION)
        .fontWeight(FontWeightTokens.MEDIUM)
        .fontFamily(FontTokens.ROUNDED_FONT)
        .fontColor(this.item.isUnlocked ? SemanticColorTokens.TEXT_PRIMARY : SemanticColorTokens.TEXT_TERTIARY)
        .lineHeight(LineHeightTokens.CAPTION)
        .maxLines(1)
        .textOverflow({ overflow: TextOverflow.Ellipsis })
    }
    .width('100%')
    .padding(LayoutTokens.CARD_PADDING)
    .alignItems(HorizontalAlign.Center)
    .backgroundColor(SemanticColorTokens.WHITE)
    .borderRadius(LayoutTokens.CARD_RADIUS)
    .border({
      width: 1.2,
      color: this.item.isUnlocked ? getHomeTheme().statsBorderColor : SemanticColorTokens.DIVIDER
    })
    .shadow({
      radius: this.item.isUnlocked ? LayoutTokens.CARD_SHADOW_RADIUS : 0,
      color: getHomeTheme().heroShadowColor,
      offsetX: 0,
      offsetY: this.item.isUnlocked ? LayoutTokens.CARD_SHADOW_OFFSET_Y : 0
    })
    .onClick(() => {
      this.onSelect();
    })
  }
}

@Entry
@Component
struct AchievementPage {
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();

  @State displayItems: AchievementDisplayItem[] = [];
  @State unlockedCount: number = 0;
  @State dialogVisible: boolean = false;
  @State dialogAchievementName: string = '';
  @State dialogAchievementDescription: string = '';
  @State dialogConditionDescription: string = '';
  @State dialogProgressText: string = '';
  @State dialogIsUnlocked: boolean = false;
  @State numberCompleted: number = 0;
  @State poemCompleted: number = 0;
  @State logicCompleted: number = 0;
  @State riddleCompleted: number = 0;
  @State trainingMinutes: number = 0;
  @StorageProp('progressRefreshTick') @Watch('onGlobalRefresh') globalRefreshTick: number = 0;

  onPageShow(): void {
    this.refreshAndLoad();
  }

  private onGlobalRefresh(): void {
    this.refreshAndLoad();
  }

  private refreshAndLoad(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.checkAndUpdateAchievements(context)
      .then(() => {
        this.loadProgressAndAchievements(context);
      })
      .catch(() => {
        this.loadProgressAndAchievements(context);
      });
  }

  private loadProgressAndAchievements(context: Context): void {
    this.progressRepository.getAllModuleProgress(context)
      .then((progressList: ModuleProgress[]) => {
        for (const mp of progressList) {
          switch (mp.moduleType) {
            case ModuleType.NUMBER:
              this.numberCompleted = mp.completedCount;
              break;
            case ModuleType.POEM:
              this.poemCompleted = mp.completedCount;
              break;
            case ModuleType.LOGIC:
              this.logicCompleted = mp.completedCount;
              break;
            case ModuleType.RIDDLE:
              this.riddleCompleted = mp.completedCount;
              break;
            default:
              break;
          }
        }
      })
      .catch(() => {
        this.numberCompleted = 0;
        this.poemCompleted = 0;
        this.logicCompleted = 0;
        this.riddleCompleted = 0;
      });
    this.progressRepository.getAppStats(context)
      .then((stats) => {
        this.trainingMinutes = stats.totalTrainingMinutes;
      })
      .catch(() => {
        this.trainingMinutes = 0;
      });
    this.progressRepository.getUnlockedAchievementIds(context)
      .then((unlockedIds: string[]) => {
        const items: AchievementDisplayItem[] = [];
        for (const achievement of ACHIEVEMENT_LIST) {
          const isUnlocked: boolean = unlockedIds.includes(achievement.id);
          items.push(new AchievementDisplayItem(achievement, isUnlocked));
        }
        this.displayItems = items;
        this.unlockedCount = unlockedIds.length;
      })
      .catch(() => {
        const items: AchievementDisplayItem[] = [];
        for (const achievement of ACHIEVEMENT_LIST) {
          items.push(new AchievementDisplayItem(achievement, false));
        }
        this.displayItems = items;
        this.unlockedCount = 0;
      });
  }

  private getProgressText(achievementId: string): string {
    const totalPerModule: number = AppConstants.TOTAL_QUESTIONS_PER_MODULE;
    switch (achievementId) {
      case 'apprentice':
        return `当前累计时长：${this.trainingMinutes}/10分钟`;
      case 'hardened':
        return `当前累计时长：${this.trainingMinutes}/60分钟`;
      case 'detective':
        return `数字侦探通关：${this.numberCompleted}/${totalPerModule}`;
      case 'poet':
        return `诗画对韵通关：${this.poemCompleted}/${totalPerModule}`;
      case 'logician':
        return `逻辑谜题通关：${this.logicCompleted}/${totalPerModule}`;
      case 'riddler':
        return `脑筋急转弯通关：${this.riddleCompleted}/${totalPerModule}`;
      case 'champion':
        return `当前累计时长：${this.trainingMinutes}/300分钟`;
      case 'persistent':
        return `当前累计时长：${this.trainingMinutes}/600分钟`;
      default:
        return '';
    }
  }

  private showAchievementDetail(item: AchievementDisplayItem): void {
    this.dialogAchievementName = item.achievement.name;
    this.dialogAchievementDescription = item.achievement.description;
    this.dialogConditionDescription = item.achievement.conditionDescription;
    this.dialogProgressText = this.getProgressText(item.achievement.id);
    this.dialogIsUnlocked = item.isUnlocked;
    this.dialogVisible = true;
  }

  private dismissDialog(): void {
    this.dialogVisible = false;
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
            .backgroundColor(SemanticColorTokens.WHITE)
            .shadow({
              radius: LayoutTokens.CARD_SHADOW_RADIUS,
              color: getHomeTheme().heroShadowColor,
              offsetX: 0,
              offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y
            })
            .onClick(() => {
              this.handleBack();
            })

          Text('我的成就')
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

        Row() {
          Text(`已解锁 ${this.unlockedCount}/${TOTAL_ACHIEVEMENTS}`)
            .fontSize(FontSizeTokens.BODY)
            .fontFamily(FontTokens.STAT_FONT)
            .fontColor(SemanticColorTokens.TEXT_SECONDARY)
            .fontWeight(FontWeightTokens.MEDIUM)
            .lineHeight(LineHeightTokens.BODY)

          Blank()

          Progress({
            value: this.unlockedCount,
            total: TOTAL_ACHIEVEMENTS,
            type: ProgressType.Linear
          })
            .width(120)
            .height(6)
            .color('#7BA5E8')
            .backgroundColor(SemanticColorTokens.DIVIDER)
        }
        .width('100%')
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 8, bottom: 16 })

        Scroll() {
          Grid() {
            ForEach(this.displayItems, (item: AchievementDisplayItem) => {
              GridItem() {
                AchievementCard({
                  item: item,
                  onSelect: () => {
                    this.showAchievementDetail(item);
                  }
                })
              }
            }, (item: AchievementDisplayItem) => item.achievement.id)
          }
          .columnsTemplate('1fr 1fr')
          .columnsGap(16)
          .rowsGap(16)
          .width('100%')
        }
        .width('100%')
        .layoutWeight(1)
        .padding({ left: LayoutTokens.PAGE_PADDING, right: LayoutTokens.PAGE_PADDING, top: 0, bottom: 24 })
        .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')

      if (this.dialogVisible) {
        Column() {
          Column({ space: 16 }) {
            Text(this.dialogAchievementName)
              .fontSize(FontSizeTokens.FUNCTION_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .fontColor(this.dialogIsUnlocked ? '#5E35B1' : SemanticColorTokens.TEXT_TERTIARY)
              .lineHeight(LineHeightTokens.FUNCTION_TITLE)
              .width('100%')
              .textAlign(TextAlign.Center)

            if (this.dialogIsUnlocked) {
              Text(this.dialogAchievementDescription)
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                .lineHeight(LineHeightTokens.CAPTION)
                .width('100%')
                .textAlign(TextAlign.Center)
            } else {
              Text(`解锁条件：${this.dialogConditionDescription}`)
                .fontSize(FontSizeTokens.CAPTION)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                .lineHeight(LineHeightTokens.CAPTION)
                .width('100%')
                .textAlign(TextAlign.Center)
            }

            if (!this.dialogIsUnlocked && this.dialogProgressText.length > 0) {
              Text(this.dialogProgressText)
                .fontSize(FontSizeTokens.CAPTION_SMALL)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                .lineHeight(LineHeightTokens.CAPTION_SMALL)
                .width('100%')
                .textAlign(TextAlign.Center)
            }

            Button('知道了')
              .type(ButtonType.Normal)
              .width('100%')
              .height(44)
              .fontSize(FontSizeTokens.BODY)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
              .backgroundColor('#F4F1F9')
              .borderRadius(LayoutTokens.BUTTON_RADIUS)
              .onClick(() => {
                this.dismissDialog();
              })
          }
          .width('85%')
          .padding(LayoutTokens.CARD_PADDING)
          .backgroundColor(SemanticColorTokens.WHITE)
          .borderRadius(LayoutTokens.DIALOG_RADIUS)
          .shadow({ radius: LayoutTokens.CARD_SHADOW_RADIUS, color: SemanticColorTokens.OVERLAY, offsetX: 0, offsetY: LayoutTokens.CARD_SHADOW_OFFSET_Y })
        }
        .width('100%')
        .height('100%')
        .backgroundColor(SemanticColorTokens.OVERLAY)
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }
}
