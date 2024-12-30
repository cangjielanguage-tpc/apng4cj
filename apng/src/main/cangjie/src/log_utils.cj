/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

public class LogUtils {
    private var mLogOpen: Bool = false
    public static var TAG: String = "ohos-apng"
    private var _instance: ?LogUtils = None
    public static var DOMAIN: UInt32 = 0x0001

    public prop instance: LogUtils {
        get() {
            _instance ?? {
                =>
                let v = LogUtils()
                _instance = v
                v
            }()
        }
    }

    public func setLogSwitch(logOpen: Bool) {
        this.mLogOpen = logOpen
    }

    public func LOGI(message: String) {
        Hilog.info(LogUtils.DOMAIN, LogUtils.TAG, message)
    }

    public func debug(message: String) {
        Hilog.debug(LogUtils.DOMAIN, LogUtils.TAG, message)
    }

    public func info(message: String) {
        Hilog.info(LogUtils.DOMAIN, LogUtils.TAG, message)
    }

    public func warn(message: String) {
        Hilog.warn(LogUtils.DOMAIN, LogUtils.TAG, message)
    }

    public func error(message: String) {
        Hilog.error(LogUtils.DOMAIN, LogUtils.TAG, message)
    }
}
