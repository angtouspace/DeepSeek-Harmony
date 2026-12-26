import { AbilityConstant, UIAbility, Want } from '@kit.AbilityKit';
import { hilog } from '@kit.PerformanceAnalysisKit';
import { window } from '@kit.ArkUI';
import { webview } from '@kit.ArkWeb';

export default class EntryAbility extends UIAbility {
  onCreate(want: Want, launchParam: AbilityConstant.LaunchParam): void {
    try {
      webview.WebviewController.initializeWebEngine();
      webview.WebviewController.setWebDebuggingAccess(true);
    } catch (e) {
      hilog.error(0x0000, 'DeepSeekHM', 'init web engine failed: %{public}s', JSON.stringify(e));
    }
    hilog.info(0x0000, 'DeepSeekHM', '%{public}s', 'Ability onCreate');
  }

  onDestroy(): void {
    hilog.info(0x0000, 'DeepSeekHM', '%{public}s', 'Ability onDestroy');
  }

  onWindowStageCreate(windowStage: window.WindowStage): void {
    try {
      let mainWindow = windowStage.getMainWindowSync();
      AppStorage.setOrCreate('mainWindow', mainWindow);
      mainWindow.setWindowLayoutFullScreen(true);
      mainWindow.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        statusBarContentColor: '#000000',
        navigationBarContentColor: '#000000'
      });
    } catch (e) {
      hilog.error(0x0000, 'DeepSeekHM', 'set system bar failed: %{public}s', JSON.stringify(e));
    }

    windowStage.loadContent('pages/Index', (err) => {
      if (err.code) {
        hilog.error(0x0000, 'DeepSeekHM', 'Failed to load content: %{public}s', JSON.stringify(err));
        return;
      }
      hilog.info(0x0000, 'DeepSeekHM', 'Succeeded in loading content.');
    });
  }

  onWindowStageDestroy(): void {
    hilog.info(0x0000, 'DeepSeekHM', '%{public}s', 'Ability onWindowStageDestroy');
  }

  onForeground(): void {
    hilog.info(0x0000, 'DeepSeekHM', '%{public}s', 'Ability onForeground');
  }

  onBackground(): void {
    hilog.info(0x0000, 'DeepSeekHM', '%{public}s', 'Ability onBackground');
  }
}
