/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

public class ApngRequest {
    var requestId: String = ""
    var imageSrc: String
    var requestState: ApngRequestState = ApngRequestState.PROGRESS
    var apngWidth: Float64 = 0.0
    var apngHeight: Float64 = 0.0
    var styleInfo: Array<Frame> = []
    //  var context: Context
    var maxWidth: Float64 = 0.0
    var maxHeight: Float64 = 0.0
    var timeTaken: String = "加载中..."
    var imageArr: Array<String> = []
    var key: String = ""

    public init(requestId: String, requestState: ApngRequestState, apngWidth: Float64, apngHeight: Float64,
        imageSrc: String) {
        this.requestId = requestId
        this.requestState = requestState
        //    this.context = context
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
}

public class Frame {
    var left = 0.0
    var top = 0.0
    var width = 0.0
    var height = 0.0
    var delay = 0.0
    var disposeOp = 0.0
    var blendOp = 0.0
    var dataParts: Array<UInt8> = []
    var imageBuffer: Array<UInt8> = []
}
