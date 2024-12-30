/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights reserved.
 */
package apng

public class APNG {
    public var isAPNG = true
    public var width : Float64
    public var height : Float64
    public var numPlays : Float64
    public var playTime : Float64
    public var frames: ArrayList<Frame> = ArrayList<Frame>()
    var left : Float64
    var top : Float64
    var delay : Float64
    var disposeOp : Float64
    var blendOp : Float64
    var dataParts : ArrayList<UInt8>
    var imageBuffer : ArrayList<UInt8>

    public init(dataParts!: ArrayList<UInt8> = ArrayList<UInt8>(), imageBuffer!: ArrayList<UInt8> = ArrayList<UInt8>(),
        left!: Float64 = 0.0, top!: Float64 = 0.0, width!: Float64 = 0.0, height!: Float64 = 0.0,
        delay!: Float64 = 0.0, disposeOp!: Float64 = 0.0,
        blendOp!: Float64 = 0.0, numPLays!: Float64 = 0.0,
        playTime!: Float64 = 0.0) {
        this.left = left
        this.top = top
        this.width = width
        this.height = height
        this.delay = delay
        this.disposeOp = disposeOp
        this.blendOp = blendOp
        this.dataParts = dataParts
        this.imageBuffer = imageBuffer
        this.numPlays = numPLays
        this.playTime = playTime
    }
}

public enum PlayStatus {
    | STOP
    | PAUSE
    | PLAY

    public operator func ==(b: PlayStatus): Bool {
        match ((this, b)) {
            case (STOP, STOP) => true
            case (PAUSE, PAUSE) => true
            case (PLAY, PLAY) => true
            case _ => false
        }
    }

    public operator func !=(b: PlayStatus): Bool {
        return !(this == b)
    }
}

public class ApngController {
    var status = PlayStatus.PLAY //0, stop; 1, pause; 2, play;
    var uuid = ""
    private let logUtils: LogUtils = LogUtils()

    public func emit(event: String, callback: EventCallback) {
        Emitter.on(this.uuid + event, callback)
    }

    public func play() {
        logUtils.instance.debug("play")
        this.status = PlayStatus.PLAY

        let p = HashMap<String, EventDataType>()
        p.put("playStatus", STRING("PLAY"))
        let eventData = EventData(p)
        Emitter.emit(this.uuid + "play", data: eventData)
    }

    public func pause() {
        logUtils.instance.debug("pause")
        if (this.status == PlayStatus.PLAY) {
            this.status = PlayStatus.PAUSE

            let p = HashMap<String, EventDataType>()
            p.put("playStatus", STRING("PAUSE"))
            let eventData = EventData(p)
            Emitter.emit(this.uuid + "PAUSE", data: eventData)
        }
    }
    public func stop() {
        logUtils.instance.debug("stop")
        this.status = PlayStatus.STOP

        let p = HashMap<String, EventDataType>()
        p.put("playStatus", STRING("STOP"))
        let eventData = EventData(p)
        Emitter.emit(this.uuid + "stop", data: eventData)
    }

    public func playStatus(): PlayStatus {
        return this.status
    }
}

public class Frame {
    public var left = 0.0
    public var top = 0.0
    public var width = 0.0
    public var height = 0.0
    public var delay = 0.0
    public var disposeOp = 0.0
    public var blendOp = 0.0
    public var dataParts: ArrayList<Array<UInt8>> = ArrayList<Array<UInt8>>()
    public var imageBuffer: ArrayList<Array<UInt8>> = ArrayList<Array<UInt8>>()

    public init() {
    }
    public init(left: Float64, top: Float64, width: Float64, height: Float64, delay: Float64, disposeOp: Float64,
        blendOp: Float64, dataParts: ArrayList<Array<UInt8>>, imageBuffer: ArrayList<Array<UInt8>>) {
        this.left = left
        this.top = top
        this.width = width
        this.height = height
        this.delay = delay
        this.disposeOp = disposeOp
        this.blendOp = blendOp
        this.dataParts = dataParts
        this.imageBuffer = imageBuffer
    }
}