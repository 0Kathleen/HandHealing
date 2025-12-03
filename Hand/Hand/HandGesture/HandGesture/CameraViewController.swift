//
//  NumHandGesture.swift
//  HandGesture
//
//  Created by 陈爽 on 2025/3/28.
//

import AVFoundation
import UIKit
import CoreML
import Vision


class CameraViewController:UIViewController{
    
    var captureSession:AVCaptureSession!
    var videoPreviewLayer:AVCaptureVideoPreviewLayer!
    var videoOutput:AVCaptureVideoDataOutput!
    var overlayView:UIView!//显示关键点
    
    //指数加权平均法，使小圆点更加稳定
    var previousKeypoints: [VNHumanHandPoseObservation.JointName: CGPoint] = [:]
    let smoothingFactor: CGFloat = 0.7 // 平滑系数，值越接近 1，越平滑

    var currentRecognition: String = "" // 当前识别的手势
    var recognitionCount: Int = 0       // 已经连续识别的次数
    let requiredRecognitionCount: Int = 15 // 需要连续识别的次数
    
    var index:Int
    
    init(index:Int){
        self.index = index
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setupCamera()
        setupOverlayView()
        addInstructions()
    }
    //  配置 vision相关
    func setupCamera(){
        captureSession = AVCaptureSession()
        captureSession.sessionPreset = .photo
        
        //配置摄像头
        guard let videoCaptureDevice = AVCaptureDevice.default(.builtInWideAngleCamera, for: .video, position: .back)else{
            fatalError("无法找到后置摄像头")
        }
        
        //添加输入
        guard let videoInput = try?AVCaptureDeviceInput(device: videoCaptureDevice)else{
            fatalError("无法创建视频输入")
        }
        if captureSession.canAddInput(videoInput){
            captureSession.addInput(videoInput)
        }
        
        //添加输出
        videoOutput = AVCaptureVideoDataOutput()
        videoOutput.setSampleBufferDelegate(self, queue: DispatchQueue(label:"videoQueue"))
        if captureSession.canAddOutput(videoOutput){
            captureSession.addOutput(videoOutput)
        }
        
        //显示摄像头预览
        videoPreviewLayer = AVCaptureVideoPreviewLayer(session: captureSession)
        videoPreviewLayer.frame = view.layer.bounds
        videoPreviewLayer.videoGravity = .resizeAspectFill
        view.layer.addSublayer(videoPreviewLayer)
        
        //确保高分辨率
        captureSession.sessionPreset = .high
        
        DispatchQueue.global(qos: .userInitiated).async{
            self.captureSession.startRunning()
        }//必须异步操作，不能阻塞主线程
    }
    
    // 设置 overlayView
    func setupOverlayView() {
        overlayView = UIView(frame: view.bounds)
        overlayView.backgroundColor = .clear
        overlayView.isUserInteractionEnabled = false
        view.addSubview(overlayView)
    }
    
    // 引导视图配置
    func addInstructions(){
        let gestureVC = GestureViewController(taskData: GestureData[index],taskName:GestureTitle[index])
        addChild(gestureVC)//将gestureVC添加为当前视图控制器
        gestureVC.view.frame = self.view.bounds
        self.view.addSubview(gestureVC.view)//将gestureVC的视图添加到当前视图层级中
        gestureVC.didMove(toParent: self)//通知gestureVC，它已经被添加到父控制器中
        //是一个生命周期方法，表示子控制器的视图已经完全加载并显示。
    }
    
    //vision检测点位 -> 数据转换为 绘画+模型
    func performHandPoseDetection(on pixelBuffer: CVPixelBuffer) {
        let request = VNDetectHumanHandPoseRequest()
        request.maximumHandCount = 1 // 只检测一只手

        // 使用 pixelBuffer 创建 VNImageRequestHandler
        let handler = VNImageRequestHandler(cvPixelBuffer: pixelBuffer, orientation: .up, options: [:])
        do {
            // 执行检测请求
            try handler.perform([request])
            guard let observations = request.results, !observations.isEmpty else {
                print("未检测到手势")
                // 如果没有检测到手势，清空关键点
                DispatchQueue.main.async {
                    self.clearKeypoints()
                }
                return
            }

            let handObservation = observations[0]
            let keypoints = try handObservation.recognizedPoints(.all)

            // 平滑关键点位置
            var smoothedKeypoints: [CGPoint] = []
            for (_, jointName) in orderedJointNames.enumerated() {
                if let point = keypoints[jointName], point.confidence > 0.5 {
                    let screenPoint = convertPoints([point], previewLayer: self.videoPreviewLayer).first!

                    // 使用低通滤波器平滑位置
                    if let previousPoint = previousKeypoints[jointName] {
                        let smoothedX = smoothingFactor * previousPoint.x + (1 - smoothingFactor) * screenPoint.x
                        let smoothedY = smoothingFactor * previousPoint.y + (1 - smoothingFactor) * screenPoint.y
                        let smoothedPoint = CGPoint(x: smoothedX, y: smoothedY)
                        smoothedKeypoints.append(smoothedPoint)

                        // 更新上一帧关键点位置
                        previousKeypoints[jointName] = smoothedPoint
                    } else {
                        // 如果没有上一帧数据，直接使用当前点
                        smoothedKeypoints.append(screenPoint)
                        previousKeypoints[jointName] = screenPoint
                    }
                } else {
                    smoothedKeypoints.append(CGPoint.zero) // 如果置信度过低，填充零点
                }
            }
            // 主线程绘制关键点
            DispatchQueue.main.async {
                self.drawKeypoints(on: self.overlayView, keypoints: smoothedKeypoints)
            }

            // 转换为模型输入
            guard let mlMultiArray = try? MLMultiArray(shape: [1, 3, 21], dataType: .double) else {
                print("创建 MLMultiArray 失败")
                return
            }
            for (i, jointName) in orderedJointNames.enumerated() {
                if let point = keypoints[jointName] {
                    let x = point.confidence > 0.3 ? point.location.x : 0.0
                    let y = point.confidence > 0.3 ? point.location.y : 0.0
                    let c = point.confidence > 0.3 ? point.confidence : 0.0

                    mlMultiArray[[0, 0, NSNumber(value: i)]] = NSNumber(value: x)
                    mlMultiArray[[0, 1, NSNumber(value: i)]] = NSNumber(value: y)
                    mlMultiArray[[0, 2, NSNumber(value: i)]] = NSNumber(value: c)
                } else {
                    mlMultiArray[[0, 0, NSNumber(value: i)]] = 0.0
                    mlMultiArray[[0, 1, NSNumber(value: i)]] = 0.0
                    mlMultiArray[[0, 2, NSNumber(value: i)]] = 0.0
                }
            }

            // 使用模型进行手势预测
            switch index{
            case 0:
                let handGesture = NumHandGesture()
                if let result = handGesture.predict(with: mlMultiArray) {
                    handleRecognitionResult(result)
                }
            case 1:
                let handGesture = CommonHandGesture()
                if let result = handGesture.predict(with: mlMultiArray) {
                    handleRecognitionResult(result)
                }
            default:
                let handGesture = FingerHandGesture()
                if let result = handGesture.predict(with: mlMultiArray) {
                    handleRecognitionResult(result)
                }
            }
        } catch {
            print("手势识别出错：\(error)")
        }
    }
    
    //数据归一化处理（绘制小圆点需要）
    func convertPoints(_ points: [VNRecognizedPoint], previewLayer: AVCaptureVideoPreviewLayer) -> [CGPoint] {
        return points.map { point in
            let normalizedPoint = CGPoint(x: point.location.x, y: 1 - point.location.y)
            return previewLayer.layerPointConverted(fromCaptureDevicePoint: normalizedPoint)
        }
    }

}

extension CameraViewController:AVCaptureVideoDataOutputSampleBufferDelegate{
    
    //捕获输出
    func captureOutput(_ output: AVCaptureOutput, didOutput sampleBuffer: CMSampleBuffer, from connection: AVCaptureConnection) {
        
        guard let pixelBuffer = CMSampleBufferGetImageBuffer(sampleBuffer) else { return }
        //直接使用pixelBuffer检测
        // 在后台线程中处理手势检测
        DispatchQueue.global(qos: .userInitiated).async {
            self.performHandPoseDetection(on: pixelBuffer)
        }
    }

    //将识别结果送至视图
    func handleRecognitionResult(_ result: (String,Double)) {
        DispatchQueue.main.async {
            let (gesture, confidence) = result
            // 置信度阈值
            let confidenceThreshold: Double = 0.8
            guard confidence > confidenceThreshold else { return }
            
            if let gestureVC = self.children.first(where: { $0 is GestureViewController }) as? GestureViewController {
                //更新
                if gesture == gestureVC.currentGesture{
                    if self.currentRecognition == gesture{
                        self.recognitionCount += 1
                    }else{
                        self.currentRecognition = gesture
                        self.recognitionCount = 1
                    }
                    //超过识别次数，检测+更新任务
                    if self.recognitionCount >= self.requiredRecognitionCount{
                        gestureVC.updateResult(with: gesture)
                        gestureVC.updatePrompt()
                        //重置
                        self.recognitionCount = 0
                        self.currentRecognition = ""
                    }
                }
                else{//识别结果不一样，重置
                    self.currentRecognition = ""
                    self.recognitionCount = 0
                }
                
            }
        }
    }
    
    // 在overlayView上绘制关键点
    func drawKeypoints(on view: UIView, keypoints: [CGPoint], color: UIColor = .hexColor(hexValue: 0xFE9B4B),radius: CGFloat = 4.0) {
        // 移除旧的关键点图层
        view.layer.sublayers?.removeAll(where: { $0.name == "keypointLayer" })

        // 如果没有检测到关键点，则直接返回
        guard !keypoints.isEmpty else {
            return
        }
        
        for point in keypoints {
            let circlePath = UIBezierPath(arcCenter: point, radius: radius, startAngle: 0, endAngle: CGFloat.pi * 2, clockwise: true)
            
            let shapeLayer = CAShapeLayer()
            shapeLayer.path = circlePath.cgPath
            shapeLayer.fillColor = color.cgColor
            shapeLayer.strokeColor = UIColor.clear.cgColor
            shapeLayer.name = "keypointLayer"
            
            view.layer.addSublayer(shapeLayer)
        }
    }
    
    // 当没有检测到关键点时 清空屏幕
    func clearKeypoints() {
        overlayView.layer.sublayers?.removeAll(where: { $0.name == "keypointLayer" })
        previousKeypoints.removeAll()
    }
}
