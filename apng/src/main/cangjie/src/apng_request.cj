/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

public class ApngRequest {
    public var requestId: String = ""
    public var imageSrc: ?String = None
    public var requestState: ApngRequestState = ApngRequestState.PROGRESS
    public var apngWidth: Float64 = 0.0
    public var apngHeight: Float64 = 0.0
    public var styleInfo: ArrayList<Frame> = ArrayList<Frame>()
    public var context: AbilityContext
    public var maxWidth: Float64 = 0.0
    public var maxHeight: Float64 = 0.0
    public var timeTaken: String = "加载中..."
    public var imageArr: ArrayList<String> = ArrayList<String>()
    public var key: String = ""

    public init(requestId: String, requestState: ApngRequestState, context: AbilityContext, apngWidth: Float64,
        apngHeight: Float64, imageSrc: ?String) {
        this.requestId = requestId
        this.requestState = requestState
        this.context = context
        this.apngWidth = apngWidth
        this.apngHeight = apngHeight
        this.imageSrc = imageSrc
    }
}

public enum ApngRequestState {
    | PROGRESS
    | COMPLETE
    | ERROR
    | DESTROY

    public operator func ==(b: ApngRequestState): Bool {
        match ((this, b)) {
            case (PROGRESS, PROGRESS) => true
            case (COMPLETE, COMPLETE) => true
            case (ERROR, ERROR) => true
            case (DESTROY, DESTROY) => true
            case _ => false
        }
    }

    public operator func !=(b: ApngRequestState): Bool {
        return !(this == b)
    }
}
