//
//  const.swift
//  HandGesture
//
//  Created by 陈爽 on 2025/3/31.
//

import UIKit
import Vision


//任务数据
let GestureData:[[String]] = [
    ["num1","num2","num3","num4","num5","num6","num7","num8","num9"],
    ["Thumb-up👍","OK👌","I Love You🤟","closed-fist✊"],
    ["只举拇指","只举食指","只举中指","只举无名指","只举小拇指"]
]
//num 替换为 数字
let NumData:[String] =
    ["数字1","数字2","数字3","数字4","数字5","数字6","数字7","数字8","数字9"]

//任务标题
let GestureTitle:[String] = ["Num","Common","Finger"]

//模型点位数据输入顺序
let orderedJointNames: [VNHumanHandPoseObservation.JointName] = [
    .wrist,
    .thumbCMC, .thumbMP, .thumbIP, .thumbTip,
    .indexMCP, .indexPIP, .indexDIP, .indexTip,
    .middleMCP, .middlePIP, .middleDIP, .middleTip,
    .ringMCP, .ringPIP, .ringDIP, .ringTip,
    .littleMCP, .littlePIP, .littleDIP, .littleTip
]

let CFWidth = UIScreen.main.bounds.width
let CFHeight = UIScreen.main.bounds.height

//TrainVC下的colectionCell
let CollectionCellSize = CGSize(width: 344, height: 108)


extension UIColor {
    // 通过十六进制创建颜色
    static func hexColor(hexValue: Int, alpha: CGFloat = 1.0) -> UIColor {
        let red = CGFloat((hexValue >> 16) & 0xFF) / 255.0
        let green = CGFloat((hexValue >> 8) & 0xFF) / 255.0
        let blue = CGFloat(hexValue & 0xFF) / 255.0
        return UIColor(red: red, green: green, blue: blue, alpha: alpha)
    }
}

//评估标题
let evaluationTitle:[String] = ["疼痛评估","功能性评估","灵活性评估","握力与精细动作评估"]
//疼痛评估问题
struct AssessmentModel{
    let title:String
    let label:String
    let questions:[String]
}

let modeules:AssessmentModel = AssessmentModel(
    title: "手部评估",
    label: "在进行以下活动时\n您是否感到疼痛？",
    questions: [
        "握拳", "提起物品","旋转门把手","使用键盘",
        "系鞋带","使用筷子或叉子","打开瓶盖","书写或绘画",
        "手腕向上弯曲（背屈）","手腕向下弯曲（掌屈）","手腕向内旋转（旋前）","手腕向外旋转（旋后）",
        "握住并提起满水的杯子","拧开瓶盖","使用剪刀剪纸","捡起地上的硬币"
        ]
    )


