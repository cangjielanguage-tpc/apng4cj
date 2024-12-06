/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng.utils

public class DefaultJobQueue <: IJobQueue {
    var normalQueue: ArrayList<ApngRequest> = ArrayList()

    public func getQueueLength(): Int64 {
        return this.normalQueue.size
    }

    public func add(request: ApngRequest): Unit {
        this.normalQueue.append(request)
    }

    public func pop(): ?ApngRequest {
        if (this.normalQueue.size > 0) {
            return this.normalQueue.remove(this.normalQueue.size - 1)
        } else {
            return None
        }
    }
}
