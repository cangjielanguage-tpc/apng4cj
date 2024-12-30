/*
 * Created on 2024/12/13
 */
package apng
//
//public class GlobalContext {
//    private var _instance: ?GlobalContext = None
//    private var _objects: HashMap<String, Any> = HashMap<String, Any>()
//
//    public prop instance: GlobalContext {
//        get() {
//            _instance ?? {
//                =>
//                let v = GlobalContext()
//                _instance = v
//                v
//            }()
//        }
//    }
//
//    public func getObject(value: String): ?Any {
//        return this._objects.get(value)
//    }
//
//    public func setObject(key: String, objectClass: Any): Unit {
//        this._objects.put(key, objectClass)
//    }
//}

/**
 * 上下文
 */
public class GlobalContext {
    private static var instance: ?GlobalContext = Option<GlobalContext>.None
    private var _objects = HashMap<String, AbilityContext>()

    private init() {}

    /**
     * 单列获取对象
     */
    public static func getContext(): GlobalContext {
        if (let Some(instance) <- GlobalContext.instance) {
        } else {
            GlobalContext.instance = GlobalContext()
        }
        return GlobalContext.instance()
    }

    /**
     * 获取上下文对象
     */
    public func getAbilityContext(): ?AbilityContext {
        return this._objects.get("context")
    }

    /**
     * 设置上下文对象
     */
    public func setAbilityContext(objectClass: AbilityContext): Unit {
        this._objects.put("context", objectClass)
    }
}