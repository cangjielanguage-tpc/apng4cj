/**
 * Created on 2024/12/12
 */
package apng

internal import std.fs.*
internal import std.io.*

public class APngManager {
    public init() {
    }

    public static func getMainContext(): ?AbilityContext {
        return GlobalContext().instance.getObject("MainContext") as AbilityContext
    }

    public func getResource(resource: OhosResource, context: ?AbilityContext): Array<UInt8> {
        var fut = spawn {
            var resourceManager: ResourceManager
            if (let Some(v) <- context) {
                resourceManager = ResourceManager.getResourceManager(getStageContext(v))
            } else {
                resourceManager = ResourceManager.getResourceManager(getStageContext(getMainContext()()))
            }
            return resourceManager.getMediaContent(resource, 0)
        }
        return fut.get()
    }

    public static func getCurContext(context: ?AbilityContext): AbilityContext {
        if (let Some(v) <- context) {
            return v
        }
        return getMainContext()()
    }

    public func getStringResource(resource: OhosResource, context: ?AbilityContext): String {
        var fut = spawn {
            var resourceManager: ResourceManager
            if (let Some(v) <- context) {
                resourceManager = ResourceManager.getResourceManager(getStageContext(v))
            } else {
                resourceManager = ResourceManager.getResourceManager(getStageContext(getMainContext()()))
            }
            return resourceManager.getString(resource)
        }
        return fut.get()
    }

    public func open(url: String): File {
        var fut: Future<File> = spawn {
            var file: File = File(Path(url), OpenOption.Create(true))
            return file
        }
        return fut.get()
    }

    public func getAPNGInstanceFormSandbox(filePath: String): Array<UInt8> {
        var fut = spawn {
            //            var file = File(filePath, OpenOption.Open(true, false))
            //            let allBytes: Array<UInt8> = readToEnd(file)

            let allBytes: Array<UInt8> = File.readFrom(filePath)

            return allBytes
        }
        return fut.get()
    }

    public func loadData(src: String): ?APNG {
        return None
    }
}
