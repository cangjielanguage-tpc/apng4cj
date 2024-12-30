/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*
import apng.*

@Entry
@Component
class SingleApngV1 {
    var scroller: Scroller = Scroller()
//    var controller: ApngController = ApngController();
//    var controllerMap: Record<String, ApngController> = {
//        "playerA": ApngController(),
//        "playerB": ApngController(),
//        "playerC": ApngController(),
//        "playerD": ApngController(),
//    }
    protected override func aboutToAppear() {
    }

    protected override func aboutToDisappear() {
    }

    func build() {
        Flex(FlexParams(direction: FlexDirection.Column)) {
            Flex(FlexParams(justifyContent: FlexAlign.SpaceBetween)) {
                Button("back").onClick({
                    _ => Router.back()
                })
            }.margin(20)

            Column() {
                Scroll() {
                    Column() {
                        Text("资源文件图片")
                        Row() {
                          ApngComponent(
                                apngWidth : 100.0,
                                apngHeight : 100.0,
                                src: @r(app.media.stack),
                                speedRate: 1,
                                controller: ApngController(),
                          )
                        }
                        .width(100.percent)
                        .height(30.percent)
                        .justifyContent(FlexAlign.Center)
                    }
                }
            }.margin(left: 16, right: 16)
        }
    }
}
