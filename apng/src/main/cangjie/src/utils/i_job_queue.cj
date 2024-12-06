/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng.utils

public interface IJobQueue {

    /**
     * 获取队列长度
     * @returns
     */
    func getQueueLength(): Int64

    /**
     * 往队列中添加元素
     * @returns
     */
    func add(request: ApngRequest): Unit

    /**
     * 移除并返回队列头部的元素
     * @returns
     */
    func pop(): ?ApngRequest
}
