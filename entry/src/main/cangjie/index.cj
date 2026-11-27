package ohos_app_cangjie_entry

import ohos.base.LengthProp
import ohos.component.Column
import ohos.component.Row
import ohos.component.Text
import ohos.component.CustomView
import ohos.component.CJEntry
import ohos.component.loadNativeView
import ohos.component.FontWeight
import ohos.state_manage.SubscriberManager
import ohos.state_manage.ObservedProperty
import ohos.state_manage.LocalStorage
import ohos.state_macro_manage.Entry
import ohos.state_macro_manage.Component
import ohos.state_macro_manage.State
import ohos.component.Button
import ohos.router.*
@Entry
@Component
class EntryView {
    @State
    var message: String = "Hello World"

    func build() {
        Row {
            Column {
                Button("SingleApngV1").fontSize(14).onClick {
                    => Router.push(url: "SingleApngV1")
                }
            }.width(100.percent)
        }.height(100.percent)
    }
}
