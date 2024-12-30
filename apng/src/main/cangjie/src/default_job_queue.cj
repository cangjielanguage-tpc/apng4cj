/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

public class DefaultJobQueue <: IJobQueue {
    var normalQueue: BlockingQueue<ApngRequest> = BlockingQueue()

    public func getQueueLength(): Int64 {
        return this.normalQueue.size
    }

    public func add(request: ApngRequest): Unit {
        this.normalQueue.enqueue(request)
    }

    public func pop(): ?ApngRequest {
        if (this.normalQueue.size > 0) {
            return this.normalQueue.dequeue()
        } else {
            return None
        }
    }
}
