import { Context } from '@kit.AbilityKit';
import { AppConstants, getModuleMetaByType } from '../constants/AppConstants';
import { FontTokens, FontSizeTokens, FontWeightTokens, LineHeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { RecentActivityRecord } from '../model/RecentActivityRecord';
import { ModuleType } from '../model/ModuleType';
import { TOTAL_ACHIEVEMENTS } from '../model/Achievement';
import { TodayStats } from '../repository/ProgressRepository';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';

@Component
export struct ProfileTab {
  private readonly progressRepository: ProgressRepositoryImpl = new ProgressRepositoryImpl();

  @Prop @Watch('onRefreshTickChanged') refreshTick: number = 0;
  @State showResetConfirm: boolean = false;
  @State resetting: boolean = false;
  @State resetSuccess: boolean = false;
  @State activityRecords: RecentActivityRecord[] = [];
  @State todayCount: number = 0;
  @State todayCorrectCount: number = 0;
  @State todayAccuracy: number = 0;
  @State activityExpanded: boolean = false;
  @State activityLoaded: boolean = false;
  @State unlockedAchievementCount: number = 0;
  @State favoriteCount: number = 0;

  private onRefreshTickChanged(): void {
    this.loadActivityRecords();
  }

  aboutToAppear(): void {
    this.loadActivityRecords();
  }

  private loadActivityRecords(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepository.getActivityRecords(context)
      .then((records: RecentActivityRecord[]) => {
        this.activityRecords = records;
        this.activityLoaded = true;
      })
      .catch(() => {
        this.activityRecords = [];
        this.activityLoaded = true;
      });
    this.activityExpanded = false;

    this.progressRepository.getTodayStats(context)
      .then((stats: TodayStats) => {
        this.todayCount = stats.totalCount;
        this.todayCorrectCount = stats.correctCount;
        if (stats.totalCount > 0) {
          this.todayAccuracy = Math.round(stats.correctCount / stats.totalCount * 100);
        } else {
          this.todayAccuracy = 0;
        }
      })
      .catch(() => {
        this.todayCount = 0;
        this.todayCorrectCount = 0;
        this.todayAccuracy = 0;
      });

    this.progressRepository.getUnlockedAchievementIds(context)
      .then((ids: string[]) => {
        this.unlockedAchievementCount = ids.length;
      })
      .catch(() => {
        this.unlockedAchievementCount = 0;
      });

    this.progressRepository.getFavorites(context)
      .then((ids: string[]) => {
        this.favoriteCount = ids.length;
      })
      .catch(() => {
        this.favoriteCount = 0;
      });
  }

  private toggleActivityExpanded(): void {
    this.activityExpanded = !this.activityExpanded;
  }

  private requestReset(): void {
    this.showResetConfirm = true;
  }

  private cancelReset(): void {
    this.showResetConfirm = false;
  }

  private confirmReset(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.resetting = true;
    this.progressRepository.resetAllProgress(context)
      .then(() => {
        this.resetting = false;
        this.showResetConfirm = false;
        this.resetSuccess = true;
        this.activityRecords = [];
        this.todayCount = 0;
        this.todayCorrectCount = 0;
        this.todayAccuracy = 0;
        this.unlockedAchievementCount = 0;
        this.favoriteCount = 0;
        const currentTick: number = AppStorage.get<number>('progressRefreshTick') ?? 0;
        AppStorage.set<number>('progressRefreshTick', currentTick + 1);
      })
      .catch(() => {
        this.resetting = false;
        this.showResetConfirm = false;
      });
  }

  private dismissSuccess(): void {
    this.resetSuccess = false;
  }

  private formatRelativeTime(timestamp: number): string {
    const now: Date = new Date();
    const date: Date = new Date(timestamp);
    const todayStart: number = new Date(now.getFullYear(), now.getMonth(), now.getDate()).getTime();

    if (timestamp >= todayStart) {
      const hours: number = date.getHours();
      const minutes: number = date.getMinutes();
      const hoursStr: string = hours < 10 ? `0${hours}` : `${hours}`;
      const minutesStr: string = minutes < 10 ? `0${minutes}` : `${minutes}`;
      return `${hoursStr}:${minutesStr}`;
    }

    const weekStart: number = todayStart - now.getDay() * 86400000;
    if (timestamp >= weekStart) {
      const dayNames: string[] = ['星期日', '星期一', '星期二', '星期三', '星期四', '星期五', '星期六'];
      return dayNames[date.getDay()];
    }

    const month: number = date.getMonth() + 1;
    const day: number = date.getDate();
    return `${month}月${day}日`;
  }

  private getModuleTitle(moduleType: ModuleType): string {
    return getModuleMetaByType(moduleType).title;
  }

  private getQuestionOrder(questionId: string): number {
    const parts: string[] = questionId.split('-');
    if (parts.length >= 3) {
      const order: number = parseInt(parts[2], 10);
      if (!isNaN(order)) {
        return order;
      }
    }
    return 0;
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
        Scroll() {
          Column({ space: 20 }) {
            Column({ space: 10 }) {
              Text('我的')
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
            .backgroundColor('#F9EDE1')
            .borderRadius(28)
            .shadow({
              radius: 22,
              color: '#2EE8B26E',
              offsetX: 0,
              offsetY: 10
            })
             Column({ space: 16 }) {
               Column({ space: 14 }) {
                 Text('清空全部训练数据')
                   .fontSize(FontSizeTokens.SECTION_TITLE)
                   .fontWeight(FontWeightTokens.BOLD)
                   .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                   .fontFamily(FontTokens.ROUNDED_FONT)
                   .lineHeight(LineHeightTokens.SECTION_TITLE)
                   .width('100%')
                   .textAlign(TextAlign.Start)

                  Text('重置所有关卡进度、累计训练时长、已获得的成就为初始状态，此操作不可撤销')
                   .fontSize(FontSizeTokens.CAPTION)
                   .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                   .fontFamily(FontTokens.ROUNDED_FONT)
                   .lineHeight(LineHeightTokens.CAPTION)
                   .width('100%')
                   .textAlign(TextAlign.Start)

                 Button('清空数据')
                   .type(ButtonType.Normal)
                   .width('100%')
                   .height(48)
                   .fontSize(FontSizeTokens.BODY_LARGE)
                   .fontWeight(FontWeightTokens.BOLD)
                   .fontColor('#8A5A2B')
                   .backgroundColor('#FFF1E0')
                   .borderRadius(24)
                   .enabled(!this.resetting)
                   .onClick(() => {
                     this.requestReset();
                   })
               }
               .width('100%')
               .padding(22)
                .backgroundColor('#CCFFFFFF')
               .borderRadius(24)
                .border({ width: 1, color: '#1F1F1F', radius: 24 })
                .shadow({ radius: 8, color: '#1F293718', offsetX: 0, offsetY: 4 })
              }
              .width('100%')

              Column({ space: 12 }) {
               Row() {
                 Text('最近训练')
                   .fontSize(FontSizeTokens.SECTION_TITLE)
                   .fontWeight(FontWeightTokens.BOLD)
                   .fontFamily(FontTokens.ROUNDED_FONT)
                   .lineHeight(LineHeightTokens.SECTION_TITLE)
                   .fontColor(SemanticColorTokens.TEXT_PRIMARY)

                 Blank()

                 if (this.activityRecords.length > 0) {
                   Row({ space: 8 }) {
                     Text(`今日 ${this.todayCount} 次`)
                       .fontSize(FontSizeTokens.CAPTION)
                       .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                       .fontFamily(FontTokens.ROUNDED_FONT)
                       .lineHeight(LineHeightTokens.CAPTION)
                       .backgroundColor('#F3F4F6')
                       .borderRadius(12)
                       .padding({ left: 8, right: 8, top: 3, bottom: 3 })

                     Button() {
                       Text(this.activityExpanded ? '▲' : '▼')
                         .fontSize(FontSizeTokens.CAPTION_SMALL)
                         .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                         .fontFamily(FontTokens.ROUNDED_FONT)
                     }
                     .type(ButtonType.Circle)
                     .width(28)
                     .height(28)
                     .backgroundColor('#F3F4F6')
                     .onClick(() => {
                       this.toggleActivityExpanded();
                     })
                   }
                 }
               }
               .width('100%')

               if (this.activityRecords.length === 0) {
                 Text('暂无训练记录，开始你的第一题吧！')
                   .fontSize(FontSizeTokens.BODY_SMALL)
                   .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                   .fontFamily(FontTokens.ROUNDED_FONT)
                   .lineHeight(LineHeightTokens.BODY_SMALL)
                   .width('100%')
                   .textAlign(TextAlign.Center)
                   .padding({ top: 4, bottom: 4 })
               } else {
                 Row({ space: 16 }) {
                   Column({ space: 4 }) {
                     Text('今日正确率')
                       .fontSize(FontSizeTokens.BODY_SMALL)
                       .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                       .fontFamily(FontTokens.ROUNDED_FONT)
                       .lineHeight(LineHeightTokens.BODY_SMALL)
                       .width('100%')
                       .textAlign(TextAlign.Start)

                      Text(`${this.todayAccuracy}%`)
                        .fontSize(FontSizeTokens.STAT_NUMBER)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.STAT_FONT)
                        .lineHeight(LineHeightTokens.STAT_NUMBER)
                        .fontColor(this.todayAccuracy >= 60 ? '#4D9B7C' : '#D14343')
                       .width('100%')
                       .textAlign(TextAlign.Start)
                   }
                   .layoutWeight(1)
                   .padding(12)
                   .backgroundColor('#CCFFFFFF')
                   .borderRadius(20)
                   .border({ width: 1, color: '#1F1F1F', radius: 20 })

                   Column({ space: 4 }) {
                     Text('今日训练次数')
                       .fontSize(FontSizeTokens.BODY_SMALL)
                       .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                       .fontFamily(FontTokens.ROUNDED_FONT)
                       .lineHeight(LineHeightTokens.BODY_SMALL)
                       .width('100%')
                       .textAlign(TextAlign.Start)

                      Text(`${this.todayCount}`)
                        .fontSize(FontSizeTokens.STAT_NUMBER)
                        .fontWeight(FontWeightTokens.BOLD)
                        .fontFamily(FontTokens.STAT_FONT)
                        .lineHeight(LineHeightTokens.STAT_NUMBER)
                        .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                       .width('100%')
                       .textAlign(TextAlign.Start)
                   }
                   .layoutWeight(1)
                   .padding(12)
                   .backgroundColor('#CCFFFFFF')
                   .borderRadius(20)
                   .border({ width: 1, color: '#1F1F1F', radius: 20 })
                 }
                 .width('100%')

                 if (this.activityExpanded) {
                   Scroll() {
                     Column() {
                       ForEach(this.activityRecords, (record: RecentActivityRecord) => {
                         Row({ space: 12 }) {
                           Text(record.isCorrect ? '✓' : '✗')
                             .fontSize(FontSizeTokens.BODY_LARGE)
                             .fontWeight(FontWeightTokens.BOLD)
                             .fontColor(record.isCorrect ? '#4D9B7C' : '#D14343')
                             .fontFamily(FontTokens.ROUNDED_FONT)
                             .lineHeight(LineHeightTokens.BODY_LARGE)
                             .width(20)
                             .textAlign(TextAlign.Center)

                           Text(`${this.getModuleTitle(record.moduleType)} Lv.${record.level}-${this.getQuestionOrder(record.questionId)}`)
                             .fontSize(FontSizeTokens.BODY_SMALL)
                             .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                             .fontFamily(FontTokens.ROUNDED_FONT)
                             .lineHeight(LineHeightTokens.BODY_SMALL)
                             .layoutWeight(1)

                           Text(this.formatRelativeTime(record.timestamp))
                             .fontSize(FontSizeTokens.CAPTION)
                             .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                             .fontFamily(FontTokens.ROUNDED_FONT)
                             .lineHeight(LineHeightTokens.CAPTION)
                         }
                         .width('100%')
                         .padding({ top: 8, bottom: 8 })

                         Divider()
                           .color('#F3F4F6')
                       }, (record: RecentActivityRecord, index: number) => `${record.timestamp}-${index}`)
                     }
                     .width('100%')
                   }
                   .width('100%')
                   .constraintSize({ maxHeight: 360 })
                   .scrollBar(BarState.Auto)
                 }
               }
             }
             .width('100%')
             .padding(18)
             .backgroundColor('#CCFFFFFF')
             .borderRadius(24)
            .border({ width: 1, color: '#1F1F1F', radius: 24 })
             .shadow({
               radius: 10,
               color: '#1F29371A',
               offsetX: 0,
               offsetY: 4
             })

             Row() {
               Column({ space: 4 }) {
                 Text('我的成就')
                  .fontSize(FontSizeTokens.FUNCTION_TITLE)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .lineHeight(LineHeightTokens.FUNCTION_TITLE)
                  .fontColor(SemanticColorTokens.TEXT_PRIMARY)

                Text('查看你的成就解锁进度')
                  .fontSize(FontSizeTokens.CAPTION)
                  .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .lineHeight(LineHeightTokens.CAPTION)
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Text(`已解锁 ${this.unlockedAchievementCount}/${TOTAL_ACHIEVEMENTS}`)
                .fontSize(FontSizeTokens.BODY_SMALL)
                .fontFamily(FontTokens.STAT_FONT)
                .lineHeight(LineHeightTokens.BODY_SMALL)
                .fontColor('#6F8FEA')
                .margin({ right: 8 })

              Text('→')
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .lineHeight(LineHeightTokens.BODY_LARGE)
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#CCFFFFFF')
            .borderRadius(24)
            .border({ width: 1, color: '#1F1F1F', radius: 24 })
             .shadow({
               radius: 18,
               color: '#1F29371A',
               offsetX: 0,
               offsetY: 8
             })
             .onClick(() => {
               this.getUIContext().getRouter().pushUrl({
                 url: 'pages/AchievementPage'
              }).catch(() => {
                return;
              });
            })

            Row() {
              Column({ space: 4 }) {
                Text('收藏题目')
                  .fontSize(FontSizeTokens.FUNCTION_TITLE)
                  .fontWeight(FontWeightTokens.BOLD)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .lineHeight(LineHeightTokens.FUNCTION_TITLE)
                  .fontColor(SemanticColorTokens.TEXT_PRIMARY)

                Text('查看你收藏的题目')
                  .fontSize(FontSizeTokens.CAPTION)
                  .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                  .fontFamily(FontTokens.ROUNDED_FONT)
                  .lineHeight(LineHeightTokens.CAPTION)
              }
              .alignItems(HorizontalAlign.Start)

              Blank()

              Text(`已收藏 ${this.favoriteCount} 题`)
                .fontSize(FontSizeTokens.BODY_SMALL)
                .fontFamily(FontTokens.STAT_FONT)
                .lineHeight(LineHeightTokens.BODY_SMALL)
                .fontColor('#FF8A3D')
                .margin({ right: 8 })

              Text('→')
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontColor(SemanticColorTokens.TEXT_TERTIARY)
                .fontFamily(FontTokens.ROUNDED_FONT)
                .lineHeight(LineHeightTokens.BODY_LARGE)
            }
            .width('100%')
            .padding(20)
            .backgroundColor('#CCFFFFFF')
            .borderRadius(24)
            .border({ width: 1, color: '#1F1F1F', radius: 24 })
             .shadow({
               radius: 10,
               color: '#1F29371A',
               offsetX: 0,
               offsetY: 4
             })
             .onClick(() => {
               this.getUIContext().getRouter().pushUrl({
                 url: 'pages/FavoriteListPage'
              }).catch(() => {
                return;
              });
            })

             Column({ space: 16 }) {
               Column({ space: 14 }) {
                 Row() {
                   Text('App版本')
                     .fontSize(FontSizeTokens.BODY_LARGE)
                     .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                     .fontFamily(FontTokens.ROUNDED_FONT)
                     .lineHeight(LineHeightTokens.BODY_LARGE)

                   Blank()

                   Text(AppConstants.APP_VERSION)
                     .fontSize(FontSizeTokens.BODY_LARGE)
                     .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                     .fontFamily(FontTokens.ROUNDED_FONT)
                     .lineHeight(LineHeightTokens.BODY_LARGE)
                 }
                 .width('100%')

                 Divider()
                   .color('#F3F4F6')

                 Text('隐私说明')
                   .fontSize(FontSizeTokens.BODY_LARGE)
                   .fontWeight(FontWeightTokens.MEDIUM)
                   .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                   .fontFamily(FontTokens.ROUNDED_FONT)
                   .lineHeight(LineHeightTokens.BODY_LARGE)
                   .width('100%')
                   .textAlign(TextAlign.Start)

                 Text('所有数据仅存储在本地设备，不上传云端，不收集任何个人信息。')
                   .fontSize(FontSizeTokens.BODY_SMALL)
                   .fontColor(SemanticColorTokens.TEXT_SECONDARY)
                   .fontFamily(FontTokens.ROUNDED_FONT)
                   .lineHeight(LineHeightTokens.BODY_SMALL)
                   .width('100%')
                   .textAlign(TextAlign.Start)
               }
               .width('100%')
               .padding(22)
               .backgroundColor('#CCFFFFFF')
               .borderRadius(24)
               .border({ width: 1, color: '#1F1F1F', radius: 24 })
               .shadow({
                 radius: 10,
                 color: '#1F29371A',
                 offsetX: 0,
                  offsetY: 4
                })
              }
              .width('100%')
            }
            .width('100%')
            .padding({ left: 18, right: 18, top: 28, bottom: 28 })
          }
          .scrollBar(BarState.Off)
      }
      .width('100%')
      .height('100%')

      if (this.showResetConfirm) {
        Column() {
          Column({ space: 20 }) {
            Text('确认清空')
              .fontSize(FontSizeTokens.PAGE_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontColor(SemanticColorTokens.TEXT_PRIMARY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.PAGE_TITLE)
              .width('100%')
              .textAlign(TextAlign.Center)

            Text('此操作将清空所有训练进度、累计时长、所获成就，且不可撤销。确定要继续吗？')
              .fontSize(FontSizeTokens.BODY)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.BODY)
              .width('100%')
              .textAlign(TextAlign.Center)

            Row({ space: 12 }) {
              Button('取消')
                .type(ButtonType.Normal)
                .layoutWeight(1)
                .height(44)
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontColor(SemanticColorTokens.TEXT_PRIMARY)
                .backgroundColor('#F3F4F6')
                .borderRadius(20)
                .enabled(!this.resetting)
                .onClick(() => {
                  this.cancelReset();
                })

              Button('确认清空')
                .type(ButtonType.Normal)
                .layoutWeight(1)
                .height(44)
                .fontSize(FontSizeTokens.BODY_LARGE)
                .fontColor('#FFFFFF')
                .backgroundColor('#D14343')
                .borderRadius(20)
                .enabled(!this.resetting)
                .onClick(() => {
                  this.confirmReset();
                })
            }
            .width('100%')
          }
          .width('85%')
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(28)
          .shadow({ radius: 30, color: '#1F293720', offsetX: 0, offsetY: 10 })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#1F293766')
        .justifyContent(FlexAlign.Center)
      }

      if (this.resetSuccess) {
        Column() {
          Column({ space: 20 }) {
            Text('已清空')
              .fontSize(FontSizeTokens.PAGE_TITLE)
              .fontWeight(FontWeightTokens.BOLD)
              .fontColor('#1F9D72')
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.PAGE_TITLE)
              .width('100%')
              .textAlign(TextAlign.Center)

            Text('所有训练数据已恢复为初始状态')
              .fontSize(FontSizeTokens.BODY)
              .fontColor(SemanticColorTokens.TEXT_SECONDARY)
              .fontFamily(FontTokens.ROUNDED_FONT)
              .lineHeight(LineHeightTokens.BODY)
              .width('100%')
              .textAlign(TextAlign.Center)

            Button('知道了')
              .type(ButtonType.Normal)
              .width('100%')
              .height(44)
              .fontSize(FontSizeTokens.BODY_LARGE)
              .fontColor('#FFFFFF')
              .backgroundColor(SemanticColorTokens.TEXT_PRIMARY)
              .borderRadius(20)
              .onClick(() => {
                this.dismissSuccess();
              })
          }
          .width('85%')
          .padding(24)
          .backgroundColor('#FFFFFF')
          .borderRadius(28)
          .shadow({ radius: 30, color: '#1F293720', offsetX: 0, offsetY: 10 })
        }
        .width('100%')
        .height('100%')
        .backgroundColor('#1F293766')
        .justifyContent(FlexAlign.Center)
      }
    }
    .width('100%')
    .height('100%')
  }
}
