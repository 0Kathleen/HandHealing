//
//  extension.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/19.
//

import UIKit

extension UIColor {
    static let primaryText = UIColor.hexColor(hexValue: 0x333333)
    static let secondaryText = UIColor.hexColor(hexValue: 0x666666)
    static let primary = UIColor.hexColor(hexValue: 0x242424)
    static let blue = UIColor.hexColor(hexValue: 0xF1FAFF)
    static let orange = UIColor.hexColor(hexValue: 0xFE9B4B)
    static let second = UIColor.hexColor(hexValue: 0x5C5C66)
}
//定义协议
protocol TrainViewControllerDelegate: AnyObject {
    func MineShouldUpdate()
}
protocol FinishViewControllerDelegate: AnyObject {
    func MineShouldUpdateEvaluation()
}
