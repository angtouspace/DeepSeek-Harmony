import { webview } from '@kit.ArkWeb';
import { common } from '@kit.AbilityKit';
import { window } from '@kit.ArkUI';
import { hilog } from '@kit.PerformanceAnalysisKit';

const HOME_URL: string = 'https://chat.deepseek.com';
const MOBILE_UA: string =
  'Mozilla/5.0 (Phone; OpenHarmony 6.0; HUAWEI Pura 80) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Mobile Safari/537.36 ArkWeb/4.1.6.1';

const PAGE_CSS: string =
  ':root,html{' +
  '--ds-transition-duration:0.32s!important;' +
  '--ds-transition-duration-fast:0.22s!important;' +
  '--ds-transition-duration-slow:0.45s!important;' +
  '--ds-ease-in-out:cubic-bezier(0.22,1,0.36,1)!important;}' +
  'html{background-color:#ffffff!important;}' +
  'html:has(body[data-ds-dark-theme]){background-color:#151517!important;}' +
  'body{background-color:var(--dsw-alias-bg-base,#ffffff)!important;padding-top:0!important;margin-top:0!important;}' +
  '.c994dda2{padding-top:40px!important;padding-bottom:0px!important;box-sizing:border-box!important;}' +
  '.cb86951c{padding-top:40px!important;box-sizing:border-box!important;}' +
  '.dc04ec1d{top:0!important;}' +
  '._4cbcd96{top:0!important;}' +
  '.b8812f16{padding-top:46px!important;box-sizing:border-box!important;}' +
  '._9a2f8e4{margin-top:auto!important;margin-bottom:12px!important;padding:0 12px 26px!important;}' +
  '._5758a85{position:fixed!important;left:0!important;right:0!important;top:47%!important;' +
  'transform:translateY(-50%)!important;pointer-events:none!important;z-index:5!important;}' +
  '._5758a85 ._6c7e7df{margin-bottom:0!important;flex-direction:column!important;align-items:center!important;}' +
  '._5758a85 .ce41ed1b{width:64px!important;height:47px!important;transform:none!important;' +
  'margin:0 auto 18px auto!important;padding:0!important;}' +
  '.ds-toggle-button.f79352dc{padding:0 10px!important;width:auto!important;min-width:0!important;' +
  'border-radius:18px!important;gap:5px!important;height:34px!important;font-size:13px!important;' +
  'font-weight:500!important;flex-shrink:0!important;}' +
  '.ds-toggle-button span._6dbc175{display:inline-block!important;white-space:nowrap!important;line-height:20px!important;}' +
  '._2bd7b35{margin-bottom:0px!important;}' +
  '._9579690,.ad8d4bfc{display:none!important;}' +
  '.ca6d4be1{transition:opacity 0.35s ease-out,transform 0.45s cubic-bezier(0.22,1,0.36,1)!important;}';

const EARLY_UA_SCRIPT: string =
  '(function(){' +
  'var ua=' + JSON.stringify(MOBILE_UA) + ';' +
  'try{Object.defineProperty(Navigator.prototype,"userAgent",{get:function(){return ua;},configurable:true});}catch(e){}' +
  'try{Object.defineProperty(navigator,"userAgent",{get:function(){return ua;},configurable:true});}catch(e){}' +
  'try{Object.defineProperty(Navigator.prototype,"platform",{get:function(){return "Linux armv8l";},configurable:true});}catch(e){}' +
  'try{Object.defineProperty(Navigator.prototype,"maxTouchPoints",{get:function(){return 5;},configurable:true});}catch(e){}' +
  'var css=' + JSON.stringify(PAGE_CSS) + ';' +
  'var add=function(){' +
  'var s=document.getElementById("__hm_tuning__");' +
  'if(!s){s=document.createElement("style");s.id="__hm_tuning__";s.textContent=css;}' +
  'var h=document.head||document.documentElement;' +
  'if(h&&s.parentNode!==h){h.appendChild(s);}' +
  '};' +
  'add();' +
  'try{new MutationObserver(function(){add();}).observe(document.documentElement,{childList:true,subtree:true});}catch(e){}' +
  'var lastDark=null;' +
  'var syncDark=function(){' +
  'var d=!!(document.body&&document.body.hasAttribute("data-ds-dark-theme"));' +
  'if(d!==lastDark){lastDark=d;if(window.HmNative&&window.HmNative.setDark){try{window.HmNative.setDark(d?"1":"0");}catch(e){}}}' +
  '};' +
  'var watchBody=function(){' +
  'if(document.body){' +
  'try{new MutationObserver(function(){syncDark();}).observe(document.body,{attributes:true,attributeFilter:["data-ds-dark-theme","class"]});}catch(e){}' +
  'syncDark();}' +
  '};' +
  'watchBody();' +
  'document.addEventListener("DOMContentLoaded",function(){watchBody();syncDark();});' +
  'setInterval(syncDark,1500);' +
  'setInterval(function(){var dl=document.querySelectorAll("._9579690,.ad8d4bfc");for(var j=0;j<dl.length;j++){dl[j].style.setProperty("display","none","important");}},800);' +
  '})()';

class HmBridge {
  private cb: (dark: boolean) => void;
  debugInfo: string = 'init';

  constructor(cb: (dark: boolean) => void) {
    this.cb = cb;
  }

  setDark(flag: string): void {
    this.cb(flag === '1');
  }

  getDebug(): string {
    return this.debugInfo;
  }
}

@Entry
@Component
struct Index {
  controller: webview.WebviewController = new webview.WebviewController();
  @State failed: boolean = false;
  @State isDark: boolean = false;
  @State pageBg: string = '#FFFFFF';
  private bridge: HmBridge = new HmBridge((dark: boolean) => {
    this.handleDarkChange(dark);
  });

  handleDarkChange(dark: boolean): void {
    this.isDark = dark;
    this.pageBg = dark ? '#151517' : '#FFFFFF';
    try {
      let win = AppStorage.get<window.Window>('mainWindow');
      if (!win) {
        let ctx = getContext(this) as common.UIAbilityContext;
        win = ctx.windowStage.getMainWindowSync();
      }
      this.bridge.debugInfo = 'calling win ok dark=' + JSON.stringify(dark);
      win.setWindowSystemBarProperties({
        statusBarColor: '#00000000',
        navigationBarColor: '#00000000',
        isStatusBarLightIcon: dark,
        isNavigationBarLightIcon: dark,
        statusBarContentColor: dark ? '#E5FFFFFF' : '#000000',
        navigationBarContentColor: dark ? '#E5FFFFFF' : '#000000',
        enableStatusBarAnimation: true,
        enableNavigationBarAnimation: true
      }).then(() => {
        this.bridge.debugInfo = 'resolved dark=' + JSON.stringify(dark);
      }).catch((e: Error) => {
        this.bridge.debugInfo = 'rejected ' + JSON.stringify(e) + ' msg=' + (e ? e.message : '');
      });
    } catch (e) {
      let err = e as Error;
      this.bridge.debugInfo = 'threw ' + JSON.stringify(e) + ' msg=' + (err ? err.message : '');
    }
  }

  applyPageTuning(): void {
    try {
      let js: string = '(function(){' +
        'var s=document.getElementById("__hm_tuning__");' +
        'if(!s){s=document.createElement("style");s.id="__hm_tuning__";}' +
        's.textContent=' + JSON.stringify(PAGE_CSS) + ';' +
        'var h=document.head||document.documentElement;' +
        'if(s.parentNode!==h){h.appendChild(s);}' +
        'return (document.body&&document.body.hasAttribute("data-ds-dark-theme"))?"DARK1":"DARK0";' +
        '})()';
      this.controller.runJavaScript(js).then((res: string) => {
        if (res.indexOf('DARK1') >= 0) {
          this.handleDarkChange(true);
        } else if (res.indexOf('DARK0') >= 0) {
          this.handleDarkChange(false);
        }
      }).catch(() => {
      });
    } catch (e) {
      hilog.error(0x0000, 'DeepSeekHM', 'tuning err %{public}s', JSON.stringify(e));
    }
  }

  onBackPress(): boolean | void {
    try {
      if (this.controller.accessBackward()) {
        this.controller.backward();
        return true;
      }
    } catch (e) {
      return false;
    }
    return false;
  }

  reload(): void {
    this.failed = false;
    try {
      this.controller.refresh();
    } catch (e) {
      this.failed = true;
    }
  }

  build() {
    Stack() {
      Column() {
        Web({ src: HOME_URL, controller: this.controller, renderMode: RenderMode.ASYNC_RENDER })
          .userAgent(MOBILE_UA)
          .javaScriptOnDocumentStart([
            { script: EARLY_UA_SCRIPT, scriptRules: ['*'] }
          ])
          .javaScriptProxy({
            object: this.bridge,
            name: 'HmNative',
            methodList: ['setDark', 'getDebug'],
            controller: this.controller
          })
          .darkMode(WebDarkMode.Auto)
          .javaScriptAccess(true)
          .domStorageAccess(true)
          .databaseAccess(true)
          .fileAccess(true)
          .mixedMode(MixedMode.All)
          .zoomAccess(false)
          .cacheMode(CacheMode.Default)
          .onPageEnd(() => {
            this.applyPageTuning();
          })
          .onPageBegin(() => {
            setTimeout(() => {
              this.applyPageTuning();
            }, 500);
          })
          .width('100%')
          .height('100%')
      }
      .width('100%')
      .height('100%')

      if (this.failed) {
        Column() {
          Text('加载失败，请检查网络')
            .fontSize(16)
            .fontColor(this.isDark ? '#FFFFFF' : '#333333')
            .margin({ bottom: 16 })
          Button('重新加载')
            .onClick(() => this.reload())
        }
        .width('100%')
        .height('100%')
        .justifyContent(FlexAlign.Center)
        .backgroundColor(this.pageBg)
      }
    }
    .width('100%')
    .height('100%')
    .backgroundColor(this.pageBg)
    .expandSafeArea([SafeAreaType.SYSTEM], [SafeAreaEdge.TOP, SafeAreaEdge.BOTTOM])
  }
}
