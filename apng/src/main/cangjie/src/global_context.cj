/**
 * Created on 2024/12/13
 */
package apng

public class GlobalContext {
    private var _instance: ?GlobalContext = None
    private var _objects: HashMap<String, Any> = HashMap<String, Any>()

    public prop instance: GlobalContext {
        get() {
            _instance ?? {
                =>
                let v = GlobalContext()
                _instance = v
                v
            }()
        }
    }

    public func getObject(value: String): ?Any {
        return this._objects.get(value)
    }

    public func setObject(key: String, objectClass: Any): Unit {
        this._objects.put(key, objectClass)
    }
}
