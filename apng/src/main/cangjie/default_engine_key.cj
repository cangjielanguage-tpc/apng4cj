package apng

import ohos.resource_manager.AppResource

public class DefaultEngineKey {
    // 生成内存缓存key
    public static func generateMemoryKey(resource: AppResource): String {
        let key = "loadSrc=" + resource.id.toString() + ";"
        return key;
    }

    // 生成内存缓存key
    public static func generateMemoryKey(src: ?String): String {
        var key = ""
        if (let Some(s) <- src) {
            key = s
        }
        return "loadSrc=" + key + ";"
    }
}
