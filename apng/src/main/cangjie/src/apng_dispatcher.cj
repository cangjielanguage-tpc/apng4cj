/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

internal import std.collection.{ArrayList, HashMap}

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
            if (Apng().instance.getEnableCache()) {
                // 先从缓存获取数据
                let key = DefaultEngineKey.generateMemoryKey(request.imageSrc)
                let value: ?ApngRequest = Apng().instance.loadFromMemoryCache(key)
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
        let tempRequest = ApngRequest(request.requestId, ApngRequestState.PROGRESS, request.context, request.apngWidth,
            request.apngHeight, Option<String>.None)

        let fut1: Future<Float64> = spawn {
            parsingLength(request.apngWidth, request.context)
        }
        tempRequest.apngWidth = fut1.get()
        let fut2: Future<Float64> = spawn {
            parsingLength(request.apngHeight, request.context)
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

        Apng().instance.setExecutingJobMap(tempRequest);
        Emitter.emit(tempRequest.requestId, data: eventData);
    }

          func executeJob(request: ApngRequest) {
            spawn {
            	 if (!this.executingJobMap.contains(request.requestId)) {
              this.executingJobMap.put(request.requestId, request)
            }
            let imageSrc = request.imageSrc
            if (imageSrc.isSome() && imageSrc().startsWith("http")) {

                let p = HashMap<String, EventDataType>()
                p.put("requestId", STRING(""))
                let eventData = EventData(p)

              if (request.requestState == ApngRequestState.DESTROY) {
                Apng().instance.setExecutingJobMap(request)
                Emitter.emit(request.requestId, data: eventData)
                this.dispatchNextJob()
                return
              }

//              taskpool.execute(loadData, imageSrc).then(async (data) => {
//                if (!data) {
//                  request.timeTaken = errText;
//                  Apng.getInstance().setExecutingJobMap(request);
//                  emitter.emit(request.requestId, eventData);
//                } else {
//                  let apng = data as APNG;
//                  if (apng) {
//                    await this.getImageArr(apng, request);
//                  }
//                }
//                this.dispatchNextJob();
//                return;
//              }).catch((e: string) => {
//                Apng.getInstance().setExecutingJobMap(request);
//                emitter.emit(request.requestId, eventData);
//                this.dispatchNextJob();
//                return;
//              })
            } else {
              var apngManager = APngManager()
//              if (imageSrc instanceof Uint8Array) {
//                this.executeTask(request, imageSrc, false);
//              } else

                 let fut: Future<Unit> = spawn {
                        apngManager.getAPNGInstanceFormSandbox(imageSrc)
                    }
                    fut.get()

                let buffer = await apngManager.getAPNGInstanceFormSandbox(imageSrc)

                this.executeTask(request, buffer, false)
            }

          }
    //
    //  executeTask(request: ApngRequest, buffer: Uint8Array, isResource: boolean) {
    //    let apng: APNG = new APNG();
    //    let eventData: emitter.EventData = { data: { "requestId": '' } }
    //    if (request.requestState === ApngRequestState.DESTROY || !buffer || buffer.length === 0) {
    //      Apng.getInstance().setExecutingJobMap(request);
    //      emitter.emit(request.requestId, eventData);
    //      this.dispatchNextJob();
    //      return;
    //    }
    //    let copieArray = buffer;
    //    if (isResource) {
    //      copieArray = buffer.slice()
    //      buffer = new Uint8Array();
    //    }
    //    taskpool.execute(getAPNGInstance, copieArray).then(async (data) => {
    //      if (!data) {
    //        emitter.emit(request.requestId, eventData);
    //      } else {
    //        apng = data as APNG;
    //        await this.getImageArr(apng, request);
    //      }
    //      this.dispatchNextJob();
    //    }).catch((e: string) => {
    //      console.error('taskpool execute task error :' + e);
    //    })
    //  }
    //
    //  dispatchNextJob() {
    //    while (true) {
    //      let request = this.jobQueue.pop();
    //      if (request === undefined) {
    //        break;
    //      } else if (request.requestState === ApngRequestState.PROGRESS) {
    //        this.executeJob(request);
    //        break;
    //      }
    //    }
    //  }
    //
    //  async getImageArr(apng: APNG, request: ApngRequest): Promise<void> {
    //    if (apng.frames.length) {
    //      let imagePixelArr: Array<string> = [];
    //      request.styleInfo = apng.frames;
    //      request.apngWidth = await parsingLength(request.apngWidth, request.context);
    //      request.apngHeight = await parsingLength(request.apngHeight, request.context);
    //      apng.frames.forEach((item) => {
    //        if (request.apngWidth != 0 || request.apngHeight != 0) {
    //          request.maxWidth = request.maxWidth > item.width ? request.maxWidth : item.width;
    //          request.maxHeight = request.maxHeight > item.height ? request.maxHeight : item.height;
    //        }
    //        const bufferArr = item.imageBuffer;
    //        const buffer = bufferArr.reduce((rst, item) => {
    //          return typedArrayConcat(rst, item)
    //        }, new ArrayBuffer(0))
    //        try {
    //          const b = bufferUtil.from(buffer);
    //          const pbase64 = `data:image/png;base64,${b.toString('base64')}`;
    //          imagePixelArr.push(pbase64);
    //        } catch (error) {
    //          console.log('FG error ' + JSON.stringify(error));
    //        }
    //        item.imageBuffer = [];
    //
    //        if (imagePixelArr.length === apng.frames.length) {
    //          request.imageArr = imagePixelArr;
    //          imagePixelArr = [];
    //        }
    //      })
    //    } else {
    //      request.timeTaken = errText;
    //    }
    //
    //    let eventData: emitter.EventData = {
    //      data: {
    //        "requestId": request.requestId
    //      }
    //    }
    //    if (Apng.getInstance().getEnableCache()) {
    //      this.saveDataToCache(request);
    //    }
    //    Apng.getInstance().setExecutingJobMap(request);
    //    emitter.emit(request.requestId, eventData);
    //  }
    //
    //  private saveDataToCache(request: ApngRequest) {
    //    let tempRequest =
    //      new ApngRequest(request.requestId, ApngRequestState.PROGRESS, request.context, request.apngWidth,
    //        request.apngHeight)
    //    tempRequest.apngWidth = request.apngWidth;
    //    tempRequest.apngHeight = request.apngHeight;
    //    tempRequest.styleInfo = request.styleInfo;
    //    tempRequest.timeTaken = request.timeTaken;
    //    tempRequest.imageArr = request.imageArr;
    //    tempRequest.maxWidth = request.maxWidth;
    //    tempRequest.maxHeight = request.maxHeight;
    //    if (!Apng.getInstance().existMemoryCache(request.key)) {
    //      Apng.getInstance().saveMemoryCache(request.key, tempRequest);
    //    }
    //  }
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
