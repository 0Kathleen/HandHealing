//
//  Untitled.swift
//  HandGesture
//
//  Created by 陈爽 on 2025/3/28.
//

import Vision
import CoreML

class NumHandGesture{
    
    private var model: NumGestureRecognizer

    init() {
        do {
            //加载CoreML模型
            let config = MLModelConfiguration()
            self.model = try NumGestureRecognizer(configuration: config)
        } catch {
            print("模型加载错误: \(error)")
            fatalError("无法加载CoreML模型")
        }
    }
    
    func predict(with input: MLMultiArray) -> (result:String,confidence:Double)? {
        do {
            let prediction = try model.prediction(poses: input)
                
//            print("识别结果: \(prediction.label)")
//            print("置信度: \(String(describing: prediction.labelProbabilities[prediction.label]))")

            return (((prediction.label,prediction.labelProbabilities[prediction.label])) as! (result: String, confidence: Double))
        } catch {
            print("预测失败: \(error)")
            return nil
        }
    }
}
class CommonHandGesture{
    
    private var model: CommonGestureRecognizer

    init() {
        do {
            let config = MLModelConfiguration()
            self.model = try CommonGestureRecognizer(configuration: config)
        } catch {
            print("模型加载错误: \(error)")
            fatalError("无法加载CoreML模型")
        }
    }
    
    func predict(with input: MLMultiArray) -> (result:String,confidence:Double)? {
        do {
            let prediction = try model.prediction(poses: input)
                
//            print("识别结果: \(prediction.label)")
//            print("置信度: \(String(describing: prediction.labelProbabilities[prediction.label]))")
//            
            return (((prediction.label,prediction.labelProbabilities[prediction.label])) as! (result: String, confidence: Double))
        } catch {
            print("预测失败: \(error)")
            return nil
        }
    }
}
class FingerHandGesture{
    
    private var model: FingerGestureRecognizer

    init() {
        do {
            let config = MLModelConfiguration()
            self.model = try FingerGestureRecognizer(configuration: config)
        } catch {
            print("模型加载错误: \(error)")
            fatalError("无法加载CoreML模型")
        }
    }
    
    func predict(with input: MLMultiArray) -> (result:String,confidence:Double)? {
        do {
            let prediction = try model.prediction(poses: input)
                
//            print("识别结果: \(prediction.label)")
//            print("置信度: \(String(describing: prediction.labelProbabilities[prediction.label]))")
//            
            return (((prediction.label,prediction.labelProbabilities[prediction.label])) as! (result: String, confidence: Double))
        } catch {
            print("预测失败: \(error)")
            return nil
        }
    }
}
