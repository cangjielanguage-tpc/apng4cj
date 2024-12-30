/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

internal import ohos.resource_manager.Resource as ohosResource

public class DefaultEngineKey {
    // 生成内存缓存key
    public static func generateMemoryKey(resource: CJResource): String {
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
