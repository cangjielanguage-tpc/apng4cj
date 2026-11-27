

package apng

import ohos.base.*
import ohos.component.*
import ohos.concurrency.*
import ohos.state_manage.*
import ohos.state_macro_manage.*
import ohos.base.LengthProp
import ohos.animator.*
import std.sync.*
import ohos.image.PixelMap
import ohos.resource_manager.AppResource

let defaultSpeed = 1

@Component
public class ApngComponent {
    @State
    var appearState: Bool = false
    @State
    @Watch[resetSrc]
//    var src: ?String = Option<String>.None
    var src: ?AppResource = Option<AppResource>.None
    var speedRateFunc: (val: Int64) -> Unit = {val: Int64 =>};
    var speedRate: Int64 = defaultSpeed
    var apngWidth: Float64 = 0.0
    var apngHeight: Float64 = 0.0

    @State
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
    private var prevFrameData: ?PixelMap = Option.None
    private var prevFrame: Frame = Frame()
    @State
    var canvasWidth: Float64 = 0.0
    @State
    var canvasHeight: Float64 = 0.0
    @State
    var aPngSetInterval: ?Timer = Option.None
    @State
    var timer: ?Timer = Option<Timer>.None
    var context: ?AbilityContext = Option<AbilityContext>.None
    private var maxWidth: Float64 = 0.0
    private var maxHeight: Float64 = 0.0
    private var xRatio: Int64 = 1
    private var yRatio: Int64 = 1
    private var request: ?ApngRequest = None
    private var imageMap: HashMap<Int64, ImageBitmap> = HashMap<Int64, ImageBitmap>()
    private let isRendering: AtomicBool = AtomicBool(false)
    @State
    var isVisible: Bool = false;
    @State
    var controller: ?ApngController = Option<ApngController>.None
    private var vis : Visibility = Visibility.Visible;
    private var vis1 : Visibility= Visibility.Visible;
    private let apng_instance: Apng = Apng.getInstance()

    func resetSrc() {
        this.initData()
    }

    func onImageArrChange() {
        if (this.appearState == false) {
            return;
        }
        var imageArr = this.imageArr;
        this.getAllImage(imageArr);
        if (imageArr.size == 0) {
            return;
        }
        if (imageArr.size == 1) {
            this.currentImage = imageArr[0]
            return;
        }
        if (this.aPngSetInterval.isNone()) {
            this.loop(this.count, imageArr.size);
        }
    }
    func loop(c: Int64, max: Int64) {
        if (this.styleInfo.size == 0) {
            return;
        }
        var frameInfo: Frame = this.styleInfo[1];
        if (Float64(this.speedRate) < 0.1 || this.speedRate > 2) {
            this.speedRateFunc(defaultSpeed);
        }
        this.frameTime = 100
        if (frameInfo.delay != 0.0) {
            this.frameTime = Int64(frameInfo.delay / Float64(this.speedRate))
        }
        var count = this.count;
        this.xRatio = 1
        if (this.apngWidth != 0.0) {
            this.xRatio = Int64(this.apngWidth / this.maxWidth)
        }
        this.yRatio = 1
        if (this.apngHeight != 0.0) {
            this.yRatio = Int64(this.apngHeight / this.maxHeight)
        }
        this.aPngSetInterval = Timer.repeat(Int64(this.frameTime) * Duration.millisecond, Duration.second,
            {
            => // 串行可重入门禁：上一帧未渲染完成时跳过本次触发，避免 intervalFunc 并发执行导致
               // count/imageMap/currentImage 等共享状态竞争、跳帧或崩溃
            if (this.isRendering.compareAndSwap(false, true)) {
                launch {
                    try {
                        this.intervalFunc(max)
                    } catch (e: Exception) {
                        LogUtils().error("ApngComponent intervalFunc error: ${e.message}")
                    } finally {
                        this.isRendering.store(false)
                    }
                };
            };
        })
    }
    func intervalFunc(max: Int64) {
        if (!this.controller.isNone()) {
            let controllerStatus: PlayStatus = this.controller.getOrThrow().status;
            if (controllerStatus == PlayStatus.PAUSE) {
                return;
            }
            if (controllerStatus == PlayStatus.STOP) {
                if (count == 1) {
                    return;
                }
                count = 0
            }
        }
        if (count >= (max - 1)) {
            count = 0
        } else {
            count += 1
        }
        this.count = count
        this.currentImage = this.imageArr[count]
        var frameStyle: ?Frame = this.styleInfo[count];
        var img: ?ImageBitmap = Option.None;
        var imageTemp = this.imageMap.get(this.count);
        if (!imageTemp.isNone()) {
            img = imageTemp
        } else {
            img = ImageBitmap(this.currentImage)
            this.imageMap.add(this.count, img.getOrThrow());
        }
        let p = HashMap<String, EventDataType>()
        p.add("count", INT64(count))
        p.add("max", INT64(max))
        let eventData = EventData(p)
        Emitter.emit(this.controller.getOrThrow().uuid + "frame", data : eventData);
        if (count == 0) {
            if (frameStyle.isNone()) {
                this.aPngSetInterval?.cancel();
                this.aPngSetInterval = Option.None
                this.canvasContext.clearRect(this.prevFrame.left, this.prevFrame.top, this.prevFrame.width,
                    this.prevFrame.height);
                return;
            }
            this.canvasContext.clearRect(0, 0, Int64(ceil(Float64(frameStyle.getOrThrow().width))),
                Int64(ceil(Float64(frameStyle.getOrThrow().height))));
            this.prevFrameData = Option.None
            if (frameStyle.getOrThrow().disposeOp == 2.0) {
                frameStyle.getOrThrow().disposeOp = 1.0
            }
        }

        if (this.prevFrame.disposeOp == 1.0) {
            this.canvasContext.clearRect(this.prevFrame.left, this.prevFrame.top, this.prevFrame.width,
                this.prevFrame.height);
        } else if (this.prevFrame.disposeOp == 2.0) {
            this.canvasContext.drawImage(this.prevFrameData.getOrThrow(), this.prevFrame.left, this.prevFrame.top);
        }

        var frame: ?Frame = frameStyle;
        if (frame.isNone()) {
            this.aPngSetInterval?.cancel();
            this.aPngSetInterval = Option.None
            this.canvasContext.clearRect(this.prevFrame.left, this.prevFrame.top, this.prevFrame.width,
                this.prevFrame.height);
            return;
        }
        this.prevFrame = frame.getOrThrow()
        this.prevFrameData = Option.None
        if (frame.getOrThrow().disposeOp == 2.0) {
            this.prevFrameData = this.canvasContext.getPixelMap(floor(frame.getOrThrow().left), floor(frame.getOrThrow().top), frame.getOrThrow().width,
                frame.getOrThrow().height)
        }
        if (frame.getOrThrow().blendOp == 0.0) {
            this.canvasContext.clearRect(frame.getOrThrow().left / 3.0, frame.getOrThrow().top / 3.0, frame.getOrThrow().width / 3.0,
                frame.getOrThrow().height / 3.0);
        }
        this.canvasContext.imageSmoothingEnabled(false);
        this.canvasContext.drawImage(img.getOrThrow(), frame.getOrThrow().left / 3.0, frame.getOrThrow().top / 3.0,
            frame.getOrThrow().width / 3.0, frame.getOrThrow().height / 3.0);

        if (this.timeTaken != "") {
            this.canvasWidth = Float64(frame.getOrThrow().width) / 3.0
            this.canvasHeight = Float64(frame.getOrThrow().height) / 3.0
        }
        this.timeTaken = ''
        frameStyle = Option.None
        frame = Option.None
//        if (!this.isVisible) {
//            this.aPngSetInterval?.cancel();
//            this.aPngSetInterval = Option.None
//            return;
//        }
        if (this.timeTaken != "") {
            vis = Visibility.Hidden
            vis1 = Visibility.Visible
        } else {
            vis1 = Visibility.None
            vis = Visibility.Visible
        }
    }
    var getAllImage: (allImages: ArrayList<String>) -> Unit = {allImages: ArrayList<String> =>};
    protected override func aboutToAppear() {
        this.appearState = true
        this.initData()
    }

    protected override func aboutToDisappear() {
        this.appearState = false
        this.destroy()
    }

    func destroy() {
        this.aPngSetInterval?.cancel();
        this.aPngSetInterval = Option.None
        this.canvasContext.clearRect(this.prevFrame.left, this.prevFrame.top, this.prevFrame.width,
            this.prevFrame.height);
        if (!this.request.isNone()) {
            this.request.getOrThrow().styleInfo = ArrayList<Frame>()
            this.request.getOrThrow().imageArr = ArrayList<String>()
            this.request.getOrThrow().requestState = ApngRequestState.DESTROY
            this.request = Option.None
        }
        this.styleInfo = ArrayList<Frame>()
        this.imageArr = ArrayList<String>()
        for (key in imageMap.keys()) {
//            imageMap.get(key).close()
        }
        this.imageMap.clear();
    }
    func clear() {
        this.aPngSetInterval?.cancel();
        this.aPngSetInterval = Option.None
        this.canvasContext.clearRect(this.prevFrame.left, this.prevFrame.top, this.prevFrame.width,
            this.prevFrame.height);
        this.timeTaken = '加载中...'
        this.count = 0
        this.styleInfo = ArrayList<Frame>()
        this.canvasWidth = 0.0
        this.canvasHeight = 0.0
        for (key in imageMap.keys()) {
//            imageMap.get(key).getOrThrow().close()
        }
        this.imageMap.clear();
        if (this.timeTaken != "") {
            vis = Visibility.Hidden
            vis1 = Visibility.Visible
        } else {
            vis1 = Visibility.None
            vis = Visibility.Visible
        }
    }
    func getRequest(requestId: String): ApngRequest {
        if (this.request.isNone()) {
            this.context = APngManager.getCurContext(this.context)
            this.request = ApngRequest(requestId, ApngRequestState.PROGRESS, this.context.getOrThrow(), this.apngWidth,
                this.apngHeight, this.src)
        }
        return this.request.getOrThrow();
    }
    func canvasVisible() {

        let context2D: CanvasRenderingContext2D = this.canvasContext;
//        let node: FrameNode = context2D?.canvas
//        if (node) {
//            node.commonEvent.setOnVisibleAreaApproximateChange(
//                { ratios: [0], expectedUpdateInterval: 200 },
//                (isVisible: Bool, currentRatio: Int64) => {
//                    this.isVisible = isVisible;
//                    LogUtils.getInstance().info("${this.src} -- Invisible state of APNG loading canvas -- '${isVisible}'")
//                    if (isVisible) {
//                        (this.aPngSetInterval !== null) ? undefined : this.loop(this.count, this.imageArr.length)
//                    } else {
//                        clearInterval(this.aPngSetInterval);
//                        this.aPngSetInterval = null;
//                    }
//                }
//            )
//            let isVisible = node?.isVisible()
//            if (!isVisible.isNone() && !isVisible) {
//                this.aPngSetInterval.getOrThrow().cancel();
//            }
//            node?.commonEvent.setOnDisappear{ =>
//                LogUtils.getInstance().info("${this.src} -- APNG canvas disappeared.");
//                this.destroy();
//            };
//        } else {
//            this.isVisible = true
//        }
        this.isVisible = true
    }
    func initData() {
        this.clear()
        if (this.request.isSome()) {
            this.request().requestState = ApngRequestState.DESTROY
            this.request = None
        }

        if (let Some(resource) <- this.src) {
            let requestId = "123456"
            Apng.getInstance().execute(this.getRequest(requestId))

            // 开启一次监听
            Emitter.once(
                requestId,
                EventCallback(
                    "callback",
                    {
                        data: EventData =>
                        let request: ?ApngRequest = apng_instance.getExecutingJobMap().get(requestId);
                        if (request.isNone()) {
                            apng_instance.getExecutingJobMap().remove(requestId)
                            return
                        }
                        apng_instance.getExecutingJobMap().remove(requestId)
                        launch {
                            this.apngWidth = request().apngWidth
                            this.apngHeight = request().apngHeight
                            this.styleInfo = request().styleInfo
                            this.maxWidth = request().maxWidth
                            this.maxHeight = request().maxHeight
                            this.timeTaken = request().timeTaken
                            this.imageArr = request().imageArr
                        }
                    }
                )
            )
            if (this.timeTaken != "") {
                vis = Visibility.Hidden
                vis1 = Visibility.Visible
            } else {
                vis1 = Visibility.None
                vis = Visibility.Visible
            }
        }
    }

    func build() {
        Column() {
//            Canvas(this.canvasContext).width(this.canvasWidth).height(this.canvasHeight).scale(
//                x: Float32(this.xRatio),
//                y: Float32(this.yRatio),
//                centerX: Length(0),
//                centerY: Length(0)
//            ).onReady {
//                => this.canvasVisible();
//            }
            Canvas(this.canvasContext).width(this.canvasWidth).height(this.canvasHeight).onReady {
                => this.canvasVisible();
            }
            Text(this.timeTaken).visibility(Visibility.Visible)//vis1
        }.width(100.percent).height(100.percent).alignItems(HorizontalAlign.Start)
    }
}