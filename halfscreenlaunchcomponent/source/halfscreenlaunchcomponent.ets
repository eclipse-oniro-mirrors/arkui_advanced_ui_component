/*
 * Copyright (c) 2025 Huawei Device Co., Ltd.
 * Licensed under the Apache License, Version 2.0 (the "License");
 * you may not use this file except in compliance with the License.
 * You may obtain a copy of the License at
 *
 *     http://www.apache.org/licenses/LICENSE-2.0
 *
 * Unless required by applicable law or agreed to in writing, software
 * distributed under the License is distributed on an "AS IS" BASIS,
 * WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
 * See the License for the specific language governing permissions and
 * limitations under the License.
 */
import hilog from '@ohos.hilog';
import abilityManager from '@ohos.app.ability.abilityManager';
import common from '@ohos.app.ability.common';
import { ErrorCallback, Callback, BusinessError } from '@ohos.base';
import AtomicServiceOptions from '@ohos.app.ability.AtomicServiceOptions';
import commonEventManager from '@ohos.commonEventManager';
import Base from '@ohos.base';
import { bundleManager } from '@kit.AbilityKit';
import window from '@ohos.window';

const EMBEDDED_HALF_MODE = 2;
const atomicServiceDataTag: string = 'ohos.atomicService.window';
const LOG_TAG: string = 'HalfScreenLaunchComponent';
const ERR_CODE_NOT_OPEN: number = 16000012;
const COLOR_HEX_MAX: number = 0xffffffff;
const SET_STATUS_BAR_COLOR: string = 'setStatusBarColor';
const RECEIVE_FUNCTION: string = 'ohos.atomicService.window.function';
const RECEIVE_PARAM_COLOR_NUMERIC: string = 'ohos.atomicService.window.param.color.numeric';

@Component
export struct HalfScreenLaunchComponent {
  @BuilderParam content: Callback<void> = this.doNothingBuilder;
  context: common.UIAbilityContext = getContext(this) as common.UIAbilityContext;
  appId: string = '';
  options?: AtomicServiceOptions;
  @State private isShow: boolean = false;
  private subscriber: commonEventManager.CommonEventSubscriber | null = null;
  private isDestroyed: boolean = false;
  onError?: ErrorCallback;
  onTerminated?: Callback<TerminationInfo>;
  onReceive?: Callback<Record<string, Object>>;
  private isSystemApp: boolean = false;
  private hostType: bundleManager.BundleType | string = '';
  private hostAppId: string = '';
  private checkAbilityBusy: boolean = false;

  aboutToAppear(): void {
    const bundleFlags = bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_APPLICATION |
    bundleManager.BundleFlag.GET_BUNDLE_INFO_WITH_SIGNATURE_INFO;
    try {
      const selfBundleInfo = bundleManager.getBundleInfoForSelfSync(bundleFlags);
      this.isSystemApp = selfBundleInfo?.appInfo?.systemApp ?? false;
      this.hostType = selfBundleInfo?.appInfo?.bundleType ?? '';
      this.hostAppId = selfBundleInfo?.signatureInfo?.appIdentifier ?? '';
    } catch (err) {
      let message = (err as BusinessError)?.message ?? '';
      hilog.error(0x3900, LOG_TAG, 'aboutToAppear getBundleInfoForSelfSync fail, cause: %{public}s.', message);
    }
    let subscribeInfo: commonEventManager.CommonEventSubscribeInfo = {
      events: [commonEventManager.Support.COMMON_EVENT_DISTRIBUTED_ACCOUNT_LOGOUT],
    };

    commonEventManager.createSubscriber(subscribeInfo,
      (err: Base.BusinessError, data: commonEventManager.CommonEventSubscriber) => {
        if (err) {
          hilog.error(0x3900, LOG_TAG,
            'Failed to create subscriber, err code: %{public}d, message: %{public}s.', err.code, err.message);
          return;
        }

        if (data === null || data === undefined) {
          hilog.error(0x3900, LOG_TAG, 'Failed to create subscriber, data is null.');
          return;
        }

        // 组件已销毁时自清新到手的订阅者，避免订阅永久残留
        if (this.isDestroyed) {
          this.unsubscribeEvent(data);
          return;
        }
        this.subscriber = data;
        commonEventManager.subscribe(this.subscriber,
          (err: Base.BusinessError, data: commonEventManager.CommonEventData) => {
            if (err) {
              hilog.error(0x3900, LOG_TAG,
                'Failed to subscribe common event, err code: %{public}d, message: %{public}s.', err.code, err.message);
              return;
            }
            this.updateShow(false);
          })
      })
  }

  unsubscribeEvent(subscriber: commonEventManager.CommonEventSubscriber | null): void {
    if (subscriber === null) {
      return;
    }
    commonEventManager.unsubscribe(subscriber, (err) => {
      if (err) {
        hilog.error(0x3900, LOG_TAG, 'UnsubscribeCallBack, err code: %{public}d, message: %{public}s.', err.code, err.message);
      }
    });
  }

  aboutToDisappear(): void {
    this.isDestroyed = true;
    this.unsubscribeEvent(this.subscriber);
    this.subscriber = null;
  }

  // isShow 唯一受守卫写入口，组件销毁后丢弃全部状态写入
  private updateShow(value: boolean): void {
    if (this.isDestroyed) {
      return;
    }
    this.isShow = value;
  }

  @Builder
  doNothingBuilder() {
  };

  resetOptions(): void {
    if (this.options?.parameters) {
      this.options.parameters['ohos.extra.param.key.showMode'] = EMBEDDED_HALF_MODE;
      this.options.parameters['ability.want.params.IsNotifyOccupiedAreaChange'] = true;
      this.options.parameters['ability.want.params.IsModal'] = true;
      this.options.parameters['com.atomicservice.params.key.launchType'] = 'EMBED_HALF';
      this.options.parameters['com.atomicservice.params.key.isSystemApp'] = this.isSystemApp;
      this.options.parameters['com.atomicservice.params.key.hostType'] = this.hostType;
      this.options.parameters['com.atomicservice.params.key.hostAppId'] = this.hostAppId;
    } else {
      this.options = {
        parameters: {
          'ohos.extra.param.key.showMode': EMBEDDED_HALF_MODE,
          'ability.want.params.IsNotifyOccupiedAreaChange': true,
          'ability.want.params.IsModal': true,
          'com.atomicservice.params.key.launchType': 'EMBED_HALF',
          'com.atomicservice.params.key.isSystemApp': this.isSystemApp,
          'com.atomicservice.params.key.hostType': this.hostType,
          'com.atomicservice.params.key.hostAppId': this.hostAppId
        }
      }
    }
  }

  async checkAbility(): Promise<void> {
    if (this.isShow) {
      hilog.error(0x3900, LOG_TAG, 'EmbeddedAbility already shows');
      this.updateShow(false);
      return;
    }
    if (this.checkAbilityBusy) {
      hilog.info(0x3900, LOG_TAG, 'checkAbility is busy, skip duplicate click.');
      return;
    }
    this.checkAbilityBusy = true;
    try {
      this.resetOptions();
      const data: abilityManager.AtomicServiceStartupRule =
        await abilityManager.queryAtomicServiceStartupRule(this.context, this.appId);
      if (!data.isOpenAllowed) {
        hilog.error(0x3900, LOG_TAG, 'is not allowed open!');
        this.pullUpError(ERR_CODE_NOT_OPEN, 'atomic_service_open_fail', 'is not allowed open!');
        return;
      }
      if (data.isEmbeddedAllowed) {
        this.updateShow(true);
        hilog.info(0x3900, LOG_TAG, 'EmbeddedOpen is Allowed!');
        return;
      }
      this.popUp();
    } catch (err) {
      const e = err as BusinessError;
      hilog.error(0x3900, LOG_TAG, 'checkAbility failed, code is %{public}d, message is %{public}s', e.code, e.message);
      this.popUp();
    } finally {
      this.checkAbilityBusy = false;
    }
  }

  popUp(): void {
    this.updateShow(false);
    try {
      this.context.openAtomicService(this.appId, this.options)
        .then((ability) => {
          hilog.info(0x3900, LOG_TAG, 'open service success!');
        })
        .catch((e) => {
          hilog.error(0x3900, LOG_TAG, '%{public}s open service error!', e.message);
          this.pullUpError(e.code, 'open_atomic_service_fail', e.message);
        });
    } catch (e) {
      const err = e as BusinessError;
      hilog.error(0x3900, LOG_TAG, '%{public}s open service sync error!', err.message);
      this.pullUpError(err.code, 'open_atomic_service_sync_fail', err.message);
    }
  }

  private handleOnReceiveEvent(data: object): void {
    if (!data) {
      return;
    }
    if (data[RECEIVE_FUNCTION] === SET_STATUS_BAR_COLOR) {
      this.updateStatusBarContentColor(data[RECEIVE_PARAM_COLOR_NUMERIC]);
    }
    if (this.onReceive) {
      const sourceKeys = Object.keys(data);
      let atomicServiceData: Record<string, Object> = {};
      for (let i = 0; i < sourceKeys.length; i++) {
        if (this.isOnReceiveCallback(sourceKeys[i], data[sourceKeys[i]])) {
          atomicServiceData[sourceKeys[i]] = data[sourceKeys[i]];
        }
      }
      if (Object.keys(atomicServiceData).length > 0) {
        this.invokeSafely('onReceive', this.onReceive, atomicServiceData);
      }
    }
  }

  private handleOnErrorEvent(err: BusinessError): void {
    this.updateShow(false);
    hilog.error(0x3900, LOG_TAG, 'call up UIExtension error!%{public}s', err.message);
    this.invokeSafely('onError', this.onError, err);
  }

  private handleOnTerminated(info: TerminationInfo): void {
    this.updateShow(false);
    this.invokeSafely('onTerminated', this.onTerminated, info);
  }

  // 开发者回调统一受控出口，回调抛异常时吞掉并打日志，避免异常沿事件链传播
  private invokeSafely<T>(name: string, callback: Callback<T> | undefined, arg: T): void {
    if (callback === undefined) {
      return;
    }
    try {
      callback.call(this, arg);
    } catch (err) {
      hilog.error(0x3900, LOG_TAG, '%{public}s callback error! %{public}s', name, err?.message ?? String(err));
    }
  }

  pullUpError(code: number, name: string, message: string): void {
    if (!this.onError) {
      return;
    }
    let error: BusinessError = {
      code: code,
      name: name,
      message: message
    };
    this.invokeSafely('onError', this.onError, error);
  }

  build() {
    Row() {
      this.content();
    }.justifyContent(FlexAlign.Center)
    .onClick(
      () => {
        hilog.info(0x3900, LOG_TAG, 'on start atomicservice');
        this.checkAbility();
      }
    ).bindContentCover($$this.isShow, this.uiExtensionBuilder(),
      {
        modalTransition: ModalTransition.NONE,
        enableSafeArea: true,
        onWillDisappear: () => {
          this.resetStatusBarContentColor();
        }
      });
  }

  @Builder
  uiExtensionBuilder() {
    Column() {
      UIExtensionComponent({
        bundleName: `com.atomicservice.${this.appId}`,
        flags: this.options?.flags,
        parameters: this.options?.parameters
      },
        {
          windowModeFollowStrategy: WindowModeFollowStrategy.FOLLOW_HOST_WINDOW_MODE
        })
        .height('100%')
        .width('100%')
        .accessibilityUseSamePage(AccessibilitySamePageMode.SEMI_SILENT)
        .backgroundColor(Color.Transparent)
        .onError(err => {
          this.handleOnErrorEvent(err);
        })
        .onTerminated(info => {
          this.handleOnTerminated(info);
        })
        .onReceive(data => {
          this.handleOnReceiveEvent(data);
        })
    }
    .height(LayoutPolicy.matchParent)
    .width(LayoutPolicy.matchParent)
    .ignoreLayoutSafeArea([LayoutSafeAreaType.SYSTEM], [LayoutSafeAreaEdge.TOP, LayoutSafeAreaEdge.BOTTOM])
  }

  /**
   * 接收提供方onReceive通知，更新宿主的状态栏文字颜色
   */
  private updateStatusBarContentColor(receivedColor: number): void {
    if (typeof receivedColor !== 'number' || receivedColor < 0 || receivedColor > COLOR_HEX_MAX) {
      hilog.error(0x3900, LOG_TAG, `updateStatusBarContentColor fail, receivedColor is invalid`);
      return;
    }
    try {
      hilog.info(0x3900, LOG_TAG, `updateStatusBarContentColor receivedColor=${receivedColor}`);
      let mainWindow: window.Window = this.context.windowStage.getMainWindowSync();
      let mainWindowId: number = mainWindow?.getWindowProperties()?.id;
      if (typeof mainWindowId !== 'number') {
        hilog.error(0x3900, LOG_TAG, `updateStatusBarContentColor fail, mainWindowId is undefined`);
        return;
      }
      WindowManager.setStatusBarColor(mainWindowId, receivedColor);
    } catch (err) {
      hilog.error(0x3900, LOG_TAG, `updateStatusBarContentColor error, message: ${err.message}`);
    }
  }

  /**
   * 恢复宿主的状态栏文字颜色
   */
  private resetStatusBarContentColor(): void {
    try {
      let mainWindow: window.Window = this.context.windowStage.getMainWindowSync();
      let mainWindowId: number = mainWindow?.getWindowProperties()?.id;
      if (typeof mainWindowId !== 'number') {
        hilog.error(0x3900, LOG_TAG, `resetStatusBarContentColor fail, mainWindowId is undefined`);
        return;
      }
      WindowManager.clearStatusBarColor(mainWindowId);
    } catch (err) {
      hilog.error(0x3900, LOG_TAG, `resetStatusBarContentColor error, message: ${err.message}`);
    }
  }

  /**
   * onReceive()是否回调给开发者
   */
  private isOnReceiveCallback(key: string, value: Object): boolean {
    return !!key && key.includes(atomicServiceDataTag) &&
      !(key === RECEIVE_PARAM_COLOR_NUMERIC ||
        (key === RECEIVE_FUNCTION && value === SET_STATUS_BAR_COLOR));
  }
}

class WindowManager {
  static setStatusBarColor(windowId: number, color: number): void {
  }

  static clearStatusBarColor(windowId: number): void {
  }
}
