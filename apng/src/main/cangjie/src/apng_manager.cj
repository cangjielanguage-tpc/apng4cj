/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

import ohos.net.http.*
internal import std.fs.*
internal import std.io.*

public class APngManager {
    public init() {
    }

    public static func getMainContext(): AbilityContext {
//        return GlobalContext().instance.getObject("MainContext") as AbilityContext
        return GlobalContext.getContext().getAbilityContext().getOrThrow()
    }

    public func getResource(resource: CJResource, context: ?AbilityContext): Array<UInt8> {

        var fut = spawn {
            var resourceManager: ResourceManager
            if (let Some(v) <- context) {
                resourceManager = ResourceManager.getResourceManager(getStageContext(v))
            } else {
                resourceManager = ResourceManager.getResourceManager(getStageContext(getMainContext()))
            }
            return resourceManager.getMediaContent(Int32(resource.id), 0)
        }
        return fut.get()
    }

    public static func getCurContext(context: ?AbilityContext): AbilityContext {
        if (let Some(v) <- context) {
            return v
        }
        return getMainContext()
    }

    public func getStringResource(resource: OhosResource, context: ?AbilityContext): String {
        var fut = spawn {
            var resourceManager: ResourceManager
            if (let Some(v) <- context) {
                resourceManager = ResourceManager.getResourceManager(getStageContext(v))
            } else {
                resourceManager = ResourceManager.getResourceManager(getStageContext(getMainContext()))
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
        let apng: ?APNG = APNG()
        try {
            let httpRequest = createHttp()
            let arrayBuffers = ArrayList<Array<Byte>>()
            httpRequest.onDataReceive(
                {
                    data =>
                    AppLog.info("data receive: ${data}")
                    arrayBuffers.append(data)
                }
            )
            let http_option = HttpRequestOptions(expectDataType: HttpDataType.ARRAY_BUFFER, usingCache: false)
            let result: ArrayList<APNG> = ArrayList<APNG>()


            httpRequest.requestInStream(
                src,
                {
                    err, code =>
                    if (let Some(e) <- err) {
                        Hilog.error(0, "test", "apng>> HttpDownloadClient has error,http code =: ${e.message}")
                    }
                    if (let Some(respCode) <- code) {
                        if (respCode == 200) {
                            var totalByteLength = 0;
                            for (arrayBuffer in arrayBuffers) {
                                totalByteLength += arrayBuffer.size
                            }
                            // 创建一个新的ArrayBuffer
                            let combinedArrayBuffer = ArrayList<Byte>(totalByteLength);
                            // 创建一个新的Uint8Array来操作新的ArrayBuffer
                            let combinedUint8Buffer = ArrayList<UInt8>(combinedArrayBuffer);

                            for (attayBuffer in arrayBuffers) {
                                var sourceUint8Buffer = ArrayList<UInt8>(attayBuffer);
                                combinedUint8Buffer.appendAll(sourceUint8Buffer);
                            }
                            let parse_apng = Parser().parseAPNG(Array<UInt8>(combinedArrayBuffer));
                            result.append(parse_apng)
                        } else {
                            println("error respCode")
                        }
                    } else {
                        println("error respCode")
                    }
                },
                options: http_option
            )
            if (result.size == 1) {
                return result[0]
            } else {
                return apng
            }
        } finally {
            return apng
        }

    }
}
