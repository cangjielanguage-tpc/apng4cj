package ohos_app_cangjie_entry

import kit.PerformanceAnalysisKit.Hilog
import ohos.ability.Want
import ohos.ability.UIAbility
import ohos.ability.LaunchParam
import ohos.ability.LaunchReason
import ohos.window.WindowStage

public var globalAbilityContext: ?AbilityContext = None

class MainAbility <: UIAbility {
    public init() {
        super()
        registerSelf()
    }

    public override func onCreate(want: Want, launchParam: LaunchParam): Unit {
        globalAbilityContext = context
        GlobalContext.getContext().setAbilityContext(globalAbilityContext.getOrThrow())
        Hilog.info(1, "Cangjie", "MainAbility OnCreated.${want.abilityName}")
        match (launchParam.launchReason) {
            case LaunchReason.START_ABILITY => Hilog.info(1, "Cangjie", "START_ABILITY")
            case _ => ()
        }
    }

    public override func onWindowStageCreate(windowStage: WindowStage): Unit {
        Hilog.info(1, "Cangjie", "MainAbility onWindowStageCreate.")
        windowStage.loadContent("EntryView")
    }
}

func createAbility(): MainAbility {
    MainAbility()
}

public func getGlobalAbilityContext(): AbilityContext {
    globalAbilityContext.getOrThrow()
}