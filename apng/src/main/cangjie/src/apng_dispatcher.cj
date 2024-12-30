/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

internal import std.collection.{ArrayList, HashMap}
import encoding.base64.toBase64String

const errText = "网络错误"

public class ApngDispatcher {
    // 最大并发
    private var maxRequests: Int64 = 4
    // 排队队列
    private var jobQueue: IJobQueue = DefaultJobQueue()
    // 执行中的请求
    public var executingJobMap: HashMap<String, ApngRequest> = HashMap<String, ApngRequest>()

    public func enqueue(request: ApngRequest): Unit {
        spawn {
            if (Apng.getInstance().getEnableCache()) {
                // 先从缓存获取数据
                let key = DefaultEngineKey.generateMemoryKey(request.imageSrc.getOrThrow())
                let value: ?ApngRequest = Apng.getInstance().loadFromMemoryCache(key)
                if (let Some(v) <- value) {
                    let fut: Future<Unit> = spawn {
                        this.getCacheRequest(v, request)
                    }
                    fut.get()
                    return
                }
                request.key = key
            }
            // 判断是否要排队
            if (this.executingJobMap.size > this.maxRequests) {
                this.jobQueue.add(request)
                return
            }
            this.executeJob(request)
        }
    }

    func getCacheRequest(value: ApngRequest, request: ApngRequest) {
        let tempRequest = ApngRequest(request.requestId, ApngRequestState.PROGRESS, request.context.getOrThrow(), request.apngWidth,
            request.apngHeight, Option<CJResource>.None)

        let fut1: Future<Float64> = spawn {
            parsingLength(request.apngWidth, request.context.getOrThrow())
        }
        tempRequest.apngWidth = fut1.get()
        let fut2: Future<Float64> = spawn {
            parsingLength(request.apngHeight, request.context.getOrThrow())
        }
        tempRequest.apngHeight = fut2.get()

        tempRequest.styleInfo = value.styleInfo
        tempRequest.timeTaken = value.timeTaken
        tempRequest.imageArr = value.imageArr
        tempRequest.requestId = request.requestId
        if (tempRequest.apngWidth != 0.0 || tempRequest.apngHeight != 0.0) {
            for (item in tempRequest.styleInfo) {
                if (tempRequest.maxWidth <= item.width) {
                    tempRequest.maxWidth = item.width
                }
                if (tempRequest.maxHeight <= item.height) {
                    tempRequest.maxHeight = item.height
                }
            }
        }

        let p = HashMap<String, EventDataType>()
        p.put("requestId", STRING(tempRequest.requestId))
        let eventData = EventData(p)

        Apng.getInstance().setExecutingJobMap(tempRequest);
        Emitter.emit(tempRequest.requestId, data: eventData);
    }

    public func executeJob(request: ApngRequest) {
        spawn {
            if (!this.executingJobMap.contains(request.requestId)) {
                this.executingJobMap.put(request.requestId, request)
            }
            var apngManager = APngManager();
            let imageSrc : CJResource = request.imageSrc.getOrThrow()
            let buffer = apngManager.getResource(imageSrc, request.context);
            this.executeTask(request, buffer, true);
//            if (imageSrc.isSome() && imageSrc().startsWith("http")) {
//                let p = HashMap<String, EventDataType>()
//                p.put("requestId", STRING(""))
//                let eventData = EventData(p)
//
//                if (request.requestState == ApngRequestState.DESTROY) {
//                    Apng().instance.setExecutingJobMap(request)
//                    Emitter.emit(request.requestId, data: eventData)
//                    this.dispatchNextJob()
//                    return
//                }
//
//                let fut = spawn {
//                    =>
//                    var apngManager = APngManager()
//                    let data = apngManager.loadData(imageSrc.getOrThrow())
//                    try {
//                        if (data.isNone()) {
//                            request.timeTaken = errText
//                            Apng().instance.setExecutingJobMap(request)
//                            Emitter.emit(request.requestId, data: eventData)
//                        } else {
//                            let apng = data.getOrThrow()
//                            this.getImageArr(apng, request)
//                        }
//                        this.dispatchNextJob();
//                        return
//                    } catch (_) {
//                        Apng().instance.setExecutingJobMap(request)
//                        Emitter.emit(request.requestId, data: eventData)
//                        this.dispatchNextJob();
//                        return
//                    }
//                }
//                fut.get()
//            } else {
//                if (let Some(v) <- imageSrc) {
//                    var fut = spawn {
//                        var apngManager = APngManager()
//                        return apngManager.getAPNGInstanceFormSandbox(v)
//                    }
//                    fut.get()
//                    this.executeTask(request, fut.get(), false)
//                }
//            }
        }
    }

    public func executeTask(request: ApngRequest, bufferArray: Array<UInt8>, isResource: Bool) {
        let apng: APNG = APNG()

        let p = HashMap<String, EventDataType>()
        p.put("requestId", STRING(""))
        let eventData = EventData(p)

        if (request.requestState == ApngRequestState.DESTROY || bufferArray.size == 0) {
            Apng.getInstance().setExecutingJobMap(request)
            Emitter.emit(request.requestId, data: eventData)
            this.dispatchNextJob()
            return
        }
        var copieArray = bufferArray
        if (isResource) {
            copieArray = bufferArray.clone()
        }


        let parseArray = copieArray
        let fut = spawn {
            =>
            let data = Parser().parseAPNG(parseArray)
            try {
//                if (data.isNone()) {
//                    Emitter.emit(request.requestId, data: eventData)
//                } else {
                    let apng = data
                    this.getImageArr(apng, request);
//                }
            } catch (e: Exception) {
                println('execute task error :')
                println(e)
            }
        }
        fut.get()
    }

    public func dispatchNextJob(): Unit {
        let request = this.jobQueue.pop()
        if (let Some(v) <- request) {
            if (v.requestState == ApngRequestState.PROGRESS) {
                this.executeJob(v)
            }
        }
    }

    public func getImageArr(apng: APNG, request: ApngRequest): Unit {
        spawn {
            if (apng.frames.size > 0) {
                var imagePixelArr: ArrayList<String> = ArrayList<String>()
                request.styleInfo = apng.frames
                request.apngWidth = parsingLength(request.apngWidth, request.context.getOrThrow())
                request.apngHeight = parsingLength(request.apngHeight, request.context.getOrThrow())

                for (item in apng.frames) {
                    if (request.apngWidth != 0.0 || request.apngHeight != 0.0) {
                        request.maxWidth = max(request.maxWidth, item.width)
                        request.maxHeight = max(request.maxHeight, item.height)
                    }
                    var bufferArr = item.imageBuffer
                    // 需要手动构造
                    var buffer = reduce(bufferArr, typedArrayConcat)
                    // cangjie没有
                    try {
                        var pbase64 = "data:image/png;base64,${toBase64String(buffer)}";
                        imagePixelArr.append(pbase64);
                    } catch (e: Exception) {
                        println('FG error ')
                        println(e);
                    }
                    item.imageBuffer = ArrayList<Array<UInt8>>()

                    if (imagePixelArr.size == apng.frames.size) {
                        request.imageArr = imagePixelArr
                        imagePixelArr = ArrayList<String>()
                    }
                }
            } else {
                request.timeTaken = errText
            }

            let p = HashMap<String, EventDataType>()
            p.put("requestId", STRING(request.requestId))
            let eventData = EventData(p)

            if (Apng.getInstance().getEnableCache()) {
                this.saveDataToCache(request)
            }
            Apng.getInstance().setExecutingJobMap(request)
            Emitter.emit(request.requestId, data: eventData)
        }
    }
    private func saveDataToCache(request: ApngRequest) {
        let tempRequest = ApngRequest(request.requestId, ApngRequestState.PROGRESS, request.context.getOrThrow(), request.apngWidth,
            request.apngHeight, Option<CJResource>.None)
        tempRequest.apngWidth = request.apngWidth
        tempRequest.apngHeight = request.apngHeight
        tempRequest.styleInfo = request.styleInfo
        tempRequest.timeTaken = request.timeTaken
        tempRequest.imageArr = request.imageArr
        tempRequest.maxWidth = request.maxWidth
        tempRequest.maxHeight = request.maxHeight
        if (!Apng.getInstance().existMemoryCache(request.key)) {
            Apng.getInstance().saveMemoryCache(request.key, tempRequest)
        }
    }
}

public func parsingLength(value: Float64, context: AbilityContext): Float64 {
    return value
}

public func parsingStringLength(value: String, context: AbilityContext): Float64 {
    return parseString(value)
}

public func parseString(str: String): Float64 {
    if (str.endsWith("vp")) {
        return Float64.parse(str[0..str.indexOf("vp")()])
    } else if (str.endsWith("px")) {
        return pxToVp(Float64.parse(str[0..str.indexOf("px")()]))
    } else {
        return Float64.parse(str)
    }
    return 0.0
}

public func typedArrayConcat(buffer1: Array<UInt8>, buffer2: Array<UInt8>): Array<UInt8> {
    let a = ArrayList<UInt8>()
    a.appendAll(buffer1)
    a.appendAll(buffer2)
    return a.toArray()
}

public func reduce(bufferArr: ArrayList<Array<UInt8>>, callback: (Array<UInt8>, Array<UInt8>) -> Array<UInt8>): Array<UInt8> {
    var start = Array<UInt8>()
    for (buffer in bufferArr) {
        var b = callback(start, buffer)
        start = b
    }
    return start
}
