/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package ohos_app_cangjie_entry.pages

import ohos.state_macro_manage.*

@Entry
@Component
class SingleApngV1 {
    var scroller: Scroller = Scroller()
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
                        //                                    Row() {
                        //                                      ApngComponent(
                        //                                        resourceSrc: @r(app.media.stack),
                        //                                        speedRate: this.speedRate,
                        //                                        controller: this.controllerMap.playerA
                        //                                      )
                        //                                    }
                        //                                    .width('100%')
                        //                                    .height('30%')
                        //                                    .justifyContent(FlexAlign.Center)
                    }
                }
            }.margin(left: 16, right: 16)
        }
    }
}
