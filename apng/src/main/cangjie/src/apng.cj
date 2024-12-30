/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng
internal import ohos.resource_manager.Resource as ohosResource
public class Apng {
//    private var _instance: ?Apng = None
//    private var dispatcher: ApngDispatcher = ApngDispatcher()
    // 内存缓存
    private var memoryCache: IMemoryCache = MemoryLruCache(128, 128 * 1024 * 1024)
    private var enableCache: Bool = false;

    private static var instance: ?Apng = Option<Apng>.None
    private var dispatcher: ApngDispatcher = ApngDispatcher()

    private init() {}
//    public prop instance: Apng {
//        get() {
//            _instance ?? {
//                =>
//                let v = Apng()
//                _instance = v
//                v
//            }()
//        }
//    }
    public static func getInstance(): Apng {
        if (let Some(instance) <- Apng.instance) {
        } else {
            Apng.instance = Apng()
        }
        return Apng.instance()
    }
    func execute(request: ApngRequest): Unit {
        spawn {
            this.dispatcher.enqueue(request)
        }
    }

    public func getExecutingJobMap(): HashMap<String, ApngRequest> {
        return this.dispatcher.executingJobMap;
    }

    public func setExecutingJobMap(request: ApngRequest): Unit {
        this.dispatcher.executingJobMap.put(request.requestId, request);
    }

    func getEnableCache(): Bool {
        return this.enableCache
    }

    func setEnableCache(enableCache: Bool): Unit {
        this.enableCache = enableCache
    }

    /**
     * 设置自定义的内存缓存
     * @param newMemoryCache 自定义内存缓存
     */
    func initMemoryCache(newMemoryCache: IMemoryCache): Unit {
        //    if (newMemoryCache) {
        this.memoryCache = newMemoryCache
        //    }
    }

    /**
     * 清除所有内存缓存
     */
    func removeAllMemoryCache(): Unit {
        this.memoryCache.removeAll()
    }

    /*
     * 清除指定内存缓存
     * */
    func removeMemoryCacheResource(src: CJResource) {
        let key = DefaultEngineKey.generateMemoryKey(src)
        this.memoryCache.remove(key)
    }

    /*
     * 清除指定内存缓存
     * */
    func removeMemoryCacheArray(src: Array<UInt8>) {
        let key = DefaultEngineKey.generateMemoryKey(src.toString())
        this.memoryCache.remove(key)
    }

    func loadFromMemoryCache(key: String): ?ApngRequest {
        if (key != "") {
            return this.memoryCache.get(key)
        }
        return None
    }

    func saveMemoryCache(key: String, data: ApngRequest): Unit {
        if (key != "") {
            this.memoryCache.put(key, data)
        }
    }

    func existMemoryCache(key: String): Bool {
        if (key != "") {
          if (this.memoryCache.get(key).isNone()) {
            return true
          } else {
            return false
          }
        }
        return false
    }
}
