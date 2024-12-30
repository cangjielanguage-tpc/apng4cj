/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng
import serialization.serialization.*
import encoding.json.*

public class MemoryLruCache <: IMemoryCache {
    var maxMemory: Int64 = 0
    var currentMemory: Int64 = 0
    var maxSize: Int64 = 0
    private var lruCache = HashMap<String, ApngRequest>()
    public static let defaultMaxSize: Int64 = 256
    public static let defaultSize: Int64 = 128
    public static let defaultMaxMemorySize: Int64 = 256 * 1024 * 1024
    public static let defaultMemorySize: Int64 = 128 * 1024 * 1024

    public init(size: Int64, memory: Int64) {
        var mSize = size
        if (mSize <= 0 || mSize > MemoryLruCache.defaultMaxSize) {
            mSize = MemoryLruCache.defaultSize
        }
        var mMemory = memory
        if (mMemory <= 0 || mMemory > MemoryLruCache.defaultMaxMemorySize) {
            mMemory = MemoryLruCache.defaultMemorySize
        }

        this.lruCache = HashMap<String, ApngRequest>(mSize)
        this.maxMemory = mMemory
        this.maxSize = mSize
        this.currentMemory = 0
    }

    // 添加缓存键值对
    public func put(key: String, value: ApngRequest): Unit {
        // 如果size满了的话，需要按照LRU的方式删除第一个
        if (this.lruCache.size == this.maxSize && !this.lruCache.contains(key)) {
            this.remove(this.lruCache.keys().toArray()[0])
        } else if (this.lruCache.contains(key)) {
            this.remove(key)
        }

        let pre: ApngRequest = this.lruCache.put(key, value)()
        this.addMemorySize(value)
        this.trimToSize()
    }

    public func get(key: String): ?ApngRequest {
        return None
        //    return this.lruCache.get(key)
    }

    // 移除键为key的缓存
    public func remove(key: String): ?ApngRequest {
        //    if (key == null) {
        //      throw new Error('key is null,checking the parameter');
        //    }

        //    let remove: ?ApngRequest = this.lruCache.remove(key)
        //    if (remove !== undefined) {
        //      this.removeMemorySize(remove)
        //    }
        return None
    }

    public func removeAll(): Unit {
        //    this.lruCache.clear()
        this.currentMemory = 0
    }

    public func size(): Int64 {
        return this.lruCache.size
    }

    // 移除较少使用的缓存数据
    public func trimToSize(): Unit {
        var lrukeyArr = this.lruCache.keys().toArray()
        var index = 0
        while (true) {
            if (this.currentMemory <= this.maxMemory || this.lruCache.size == 0) {
                break
            }
            let delkey = lrukeyArr[0]
            let data: ?ApngRequest = this.lruCache.get(delkey)
            if (!data.isNone()) {
                this.removeMemorySize(data.getOrThrow())
            }
            this.lruCache.remove(delkey)
            index += 1
        }
    }

    private func removeMemorySize(value: ApngRequest): Unit {
        var dm : DataModel = value.serialize()
        this.currentMemory -= dm.toJson().asObject().toJsonString().size
    }

    private func addMemorySize(value: ApngRequest): Unit {
        var dm : DataModel = value.serialize()
        this.currentMemory -= dm.toJson().asObject().toJsonString().size
    }
}
