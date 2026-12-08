import { Context } from '@kit.AbilityKit';
import { TrainingTab } from './Index';
import { ProgressTab } from './ProgressPage';
import { ManualTab } from './ManualPage';
import { ProfileTab } from './ProfilePage';
import { FontTokens, FontWeightTokens } from '../constants/FontTokens';
import { SemanticColorTokens } from '../constants/SemanticColorTokens';
import { BeginnerGuideDialog } from '../components/BeginnerGuideDialog';
import { ProgressRepositoryImpl } from '../repository/impl/ProgressRepositoryImpl';

@Entry
@Component
struct RootTabsPage {
  private tabsController: TabsController = new TabsController();
  @State currentIndex: number = 0;
  @StorageLink('progressRefreshTick') refreshTick: number = 0;
  @State shouldShowGuide: boolean = false;
  private progressRepo: ProgressRepositoryImpl = new ProgressRepositoryImpl();

  private guideDialogController: CustomDialogController = new CustomDialogController({
    builder: BeginnerGuideDialog({
      onStartTraining: () => {
        this.shouldShowGuide = false;
      },
      onDismissPermanently: () => {
        this.shouldShowGuide = false;
        const context: Context = this.getUIContext().getHostContext() as Context;
        this.progressRepo.setGuideDismissed(context, true).catch((err: Error) => {
          console.warn(`[RootTabsPage] 持久化指南关闭状态失败: ${err.message ?? '未知错误'}`);
        });
      }
    }),
    autoCancel: false,
    customStyle: true,
    alignment: DialogAlignment.Center
  });

  aboutToAppear(): void {
    const context: Context = this.getUIContext().getHostContext() as Context;
    this.progressRepo.isGuideDismissed(context).then((dismissed: boolean) => {
      if (!dismissed) {
        this.shouldShowGuide = true;
        try {
          this.guideDialogController.open();
        } catch (error) {
          console.warn(`[RootTabsPage] 新手指南弹窗打开失败: ${(error as Error).message ?? '未知错误'}`);
        }
      }
    }).catch((err: Error) => {
      console.warn(`[RootTabsPage] 读取指南关闭状态失败: ${err.message ?? '未知错误'}`);
    });
  }

  onPageShow(): void {
    this.refreshTick++;
  }

  @Builder
  TabBarItemBuilder(title: string, activeIcon: Resource, inactiveIcon: Resource, index: number) {
    Column({ space: 4 }) {
      Image(this.currentIndex === index ? activeIcon : inactiveIcon)
        .width(24)
        .height(24)
        .objectFit(ImageFit.Contain)
        .fillColor(this.currentIndex === index ? SemanticColorTokens.TEXT_PRIMARY : SemanticColorTokens.TEXT_SECONDARY)

      Text(title)
        .fontSize(12)
        .fontWeight(this.currentIndex === index ? FontWeightTokens.MEDIUM : FontWeightTokens.REGULAR)
        .fontFamily(FontTokens.ROUNDED_FONT)
        .fontColor(this.currentIndex === index ? SemanticColorTokens.BRAND_PRIMARY : SemanticColorTokens.TEXT_SECONDARY)
    }
    .width('100%')
    .height('100%')
    .justifyContent(FlexAlign.Center)
    .alignItems(HorizontalAlign.Center)
  }

  build() {
    Column() {
      Divider()
        .height(1)
        .width('100%')
        .color('#E8E2D8')

      Tabs({ barPosition: BarPosition.End, controller: this.tabsController }) {
        TabContent() {
          TrainingTab({ refreshTick: this.refreshTick })
        }
        .tabBar(this.TabBarItemBuilder('训练', $r('app.media.tab_train_touched'), $r('app.media.tab_train_untouched'), 0))

        TabContent() {
          ProgressTab({ refreshTick: this.refreshTick })
        }
        .tabBar(this.TabBarItemBuilder('进度', $r('app.media.tab_progress_touched'), $r('app.media.tab_progress_untouched'), 1))

        TabContent() {
          ManualTab({ refreshTick: this.refreshTick })
        }
        .tabBar(this.TabBarItemBuilder('指南', $r('app.media.tab_manual_touched'), $r('app.media.tab_manual_untouched'), 2))

        TabContent() {
          ProfileTab({ refreshTick: this.refreshTick })
        }
        .tabBar(this.TabBarItemBuilder('我的', $r('app.media.tab_profile_touched'), $r('app.media.tab_profile_untouched'), 3))
      }
      .vertical(false)
      .scrollable(false)
      .barHeight(60)
      .barBackgroundColor(SemanticColorTokens.WHITE_ALPHA)
      .onChange((index: number) => {
        this.currentIndex = index;
      })
      .width('100%')
      .layoutWeight(1)
    }
    .width('100%')
    .height('100%')
    .backgroundColor('#F9F7F2')
  }
}
