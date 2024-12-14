/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package apng

internal import ohos.base.*
internal import ohos.device_info.*
internal import ohos.animator.*
internal import std.math.*
internal import ohos.resource_manager.Resource as OhosResource
internal import ohos.resource_manager.ResourceManager
internal import ohos.component.*
internal import ohos.state_manage.*
import ohos.state_macro_manage.*
internal import ohos.ability.Ability
internal import ohos.ability.Want
internal import ohos.ability.LaunchParam
internal import ohos.window.WindowStage
internal import ohos.ability.AbilityStage
internal import ohos.ability.LaunchReason
internal import ohos.prompt_action.*
internal import std.collection.*
internal import std.random.*
internal import std.convert.*
internal import std.sync.*
internal import std.fs.*
internal import std.io.*
internal import std.time.*
internal import ohos.hilog.*
internal import std.format.*
internal import ohos.concurrency.*
internal import std.collection.concurrent.*
internal import ohos.emitter.*
internal import ohos.ability.*

extend<T> Option<T> {
    operator func ()(): T {
        this.getOrThrow()
    }
}

func pxToVp(pxFloat64: Float64): Float64 {
    return px2vp(pxFloat64.px)().value
}
