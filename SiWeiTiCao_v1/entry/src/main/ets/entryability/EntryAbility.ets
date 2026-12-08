import { AbilityConstant, ConfigurationConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { FontTokens } from '../constants/FontTokens';

const DOMAIN = 0x0000;

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    AppStorage.setOrCreate<number>('progressRefreshTick', 0);
    try {
      this.context.getApplicationContext().setColorMode(ConfigurationConstant.ColorMode.COLOR_MODE_NOT_SET);
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to set colorMode. Cause: %{public}s', JSON.stringify(err));
    }
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageCreate');

    windowStage.loadContent('pages/RootTabsPage', (err) => {
      if (err.code) {
        hilog.error(DOMAIN, 'testTag', 'Failed to load the content. Cause: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(DOMAIN, 'testTag', 'Succeeded in loading the content.');
      this.registerFonts(windowStage);
    });
  }

  private registerFonts(windowStage: window.WindowStage): void {
    try {
      const uiContext = windowStage.getMainWindowSync().getUIContext();
      const fontObj = uiContext.getFont();
      fontObj.registerFont({
        familyName: FontTokens.ROUNDED_FONT,
        familySrc: $rawfile('fonts/rounded.ttf')
      });
      fontObj.registerFont({
        familyName: FontTokens.BODY_FONT,
        familySrc: $rawfile('fonts/simhei.ttf')
      });
      fontObj.registerFont({
        familyName: FontTokens.TITLE_FONT,
        familySrc: $rawfile('fonts/STXINGKA.ttf')
      });
      fontObj.registerFont({
        familyName: FontTokens.MONO_FONT,
        familySrc: $rawfile('fonts/consola.ttf')
      });
      fontObj.registerFont({
        familyName: FontTokens.POETIC_FONT,
        familySrc: $rawfile('fonts/STKAITI.ttf')
      });
      fontObj.registerFont({
        familyName: FontTokens.STAT_FONT,
        familySrc: $rawfile('fonts/arial.ttf')
      });
      hilog.info(DOMAIN, 'testTag', 'All fonts registered successfully');
    } catch (err) {
      hilog.error(DOMAIN, 'testTag', 'Failed to register fonts. Cause: %{public}s', JSON.stringify(err));
    }
  }

  onWindowStageDestroy(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(DOMAIN, 'testTag', '%{public}s', 'Ability onBackground');
  }
}
