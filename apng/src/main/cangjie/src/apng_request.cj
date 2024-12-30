/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng
import serialization.serialization.*
import encoding.json.*
public class ApngRequest {
    public var requestId: String = ""
    public var imageSrc: ?CJResource = None
    public var requestState: ApngRequestState = ApngRequestState.PROGRESS
    public var apngWidth: Float64 = 0.0
    public var apngHeight: Float64 = 0.0
    public var styleInfo: ArrayList<Frame> = ArrayList<Frame>()
    public var context: ?AbilityContext
    public var maxWidth: Float64 = 0.0
    public var maxHeight: Float64 = 0.0
    public var timeTaken: String = "加载中..."
    public var imageArr: ArrayList<String> = ArrayList<String>()
    public var key: String = ""

    public init(){
        requestId = ""
        imageSrc = None
        requestState = ApngRequestState.PROGRESS
        apngWidth = 0.0
        apngHeight = 0.0
        styleInfo = ArrayList<Frame>()
        context = Option<AbilityContext>.None
        maxWidth = 0.0
        maxHeight = 0.0
        timeTaken = "加载中..."
        imageArr = ArrayList<String>()
        key = ""
    }

    public init(requestId: String, requestState: ApngRequestState, context: AbilityContext, apngWidth: Float64,
        apngHeight: Float64, imageSrc: ?CJResource) {
        this.requestId = requestId
        this.requestState = requestState
        this.context = context
        this.apngWidth = apngWidth
        this.apngHeight = apngHeight
        this.imageSrc = imageSrc
    }

    public func serialize(): DataModel {
        return DataModelStruct()
        .add(field<String>("requestId", requestId))
//        .add(field<?CJResource>("imageSrc", imageSrc))
        // .add(field<ApngRequestState>("requestState", requestState))
        .add(field<Float64>("apngWidth", apngWidth))
        .add(field<Float64>("apngHeight", apngHeight))
        // .add(field<AbilityContext>("context", context))
        // .add(field<ArrayList<Frame>>("styleInfo", styleInfo))
        .add(field<Float64>("maxWidth", maxWidth))
        .add(field<String>("timeTaken", timeTaken))
        .add(field<Float64>("maxHeight", maxHeight))
        .add(field<ArrayList<String>>("imageArr", imageArr))
        .add(field<String>("key", key))
    }

    public static func deserialize(dm: DataModel): ApngRequest {
        var dms = match (dm) {
            case data: DataModelStruct => data
            case _ => throw Exception("this data is not DataModelStruct")
        }
        var result = ApngRequest()
        // result.country = String.deserialize(dms.get("country"))
        // result.province = String.deserialize(dms.get("province"))
        return result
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
