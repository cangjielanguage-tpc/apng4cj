/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package apng.utils

internal import apng.ApngRequest
internal import ohos.component.*
internal import ohos.base.*
internal import ohos.device_info.*
internal import ohos.animator.*
internal import std.collection.{ArrayList, HashMap}
internal import std.math.*
internal import std.format.*
internal import std.time.*
internal import ohos.resource_manager.Resource as OhosResource

extend<T> Option<T> {
    operator func ()(): T {
        this.getOrThrow()
    }
}
