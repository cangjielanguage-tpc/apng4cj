/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2024-2024. All rights resvered.
 */
package apng

import ohos.base.*
import ohos.component.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.concurrency.*

@Component
public class ApngComponent {
    static let defaultSpeed = 1
    @State
    var appearState: Bool = false
    @Consume
    @Watch[resetSrc]
    var src: ?String = Option<String>.None
    var resourceSrc: ?OhosResource = Option<OhosResource>.None
    var speedRate: Int64 = defaultSpeed
    var apngWidth: Float64 = 0.0
    var apngHeight: Float64 = 0.0

    @Consume
    @Watch[onImageArrChange]
    var imageArr: ArrayList<String> = ArrayList<String>()

    @State
    var currentImage: String = ""
    @State
    var styleInfo: ArrayList<Frame> = ArrayList<Frame>()
    @State
    var _numPlays: Int64 = 0

    var scroller: Scroller = Scroller()
    @State
    var count: Int64 = 0
    @State
    var frameTime: Int64 = 100 / this.speedRate
    @State
    var timeTaken: String = "加载中..."
    private var settings: RenderingContextSettings = RenderingContextSettings(antialias: true)
    private var canvasContext: CanvasRenderingContext2D = CanvasRenderingContext2D(this.settings)
    //    private var prevFrameData: ?ImageData = None
    private var prevFrame: Frame = Frame()
    @State
    var canvasWidth: Float64 = 0.0
    @State
    var canvasHeight: Float64 = 0.0
    @State
    var timer: ?Timer = Option<Timer>.None
    //    var context: ?Context = None
    private var maxWidth: Float64 = 0.0
    private var maxHeight: Float64 = 0.0
    private var xRatio: Int64 = 1
    private var yRatio: Int64 = 1
    private var request: ?ApngRequest = None
    private var imageMap: HashMap<Int64, ImageBitmap> = HashMap<Int64, ImageBitmap>()
    @State
    var controller: ?ApngController = Option<ApngController>.None

    private let apng_instance: Apng = Apng()

    func resetSrc() {
        this.initData()
    }

    func onImageArrChange() {
    }
    protected override func aboutToAppear() {
        this.appearState = true
        this.initData()
    }

    protected override func aboutToDisappear() {
        this.appearState = false
        //        this.destroy()
    }
    func build() {
    }
    func initData() {
        //    this.clear()

        if (this.request.isSome()) {
            this.request().requestState = ApngRequestState.DESTROY
            this.request = None
        }

        if (let Some(resource) <- this.src) {
            let requestId = ""
            //            Apng().instance.execute(this.getRequest(requestId))

            // 开启一次监听
            Emitter.once(
                requestId,
                EventCallback(
                    "callback",
                    {
                        data: EventData =>
                        let request: ?ApngRequest = apng_instance.instance.getExecutingJobMap().get(requestId);
                        if (request.isNone()) {
                            apng_instance.instance.getExecutingJobMap().remove(requestId)
                            return
                        }
                        this.apngWidth = request().apngWidth
                        this.apngHeight = request().apngHeight
                        this.styleInfo = request().styleInfo
                        this.maxWidth = request().maxWidth
                        this.maxHeight = request().maxHeight
                        this.timeTaken = request().timeTaken
                        this.imageArr = request().imageArr
                        apng_instance.instance.getExecutingJobMap().remove(requestId)
                    }
                )
            )
        }
    }
}
