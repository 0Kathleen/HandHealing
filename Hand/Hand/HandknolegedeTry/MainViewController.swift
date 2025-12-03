//
//  MainViewController.swift
//  Hand
//
//  Created by rui mou on 2025/3/31.
//


import UIKit
import SpriteKit

class MainViewController: UIViewController {

    var skView: SKView!
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        // 创建 UILabel
        let label = UILabel()
        label.text = "手部肌肉介绍"
        label.font = UIFont.boldSystemFont(ofSize: 18)  // 设置粗体
        label.textColor = UIColor.black
        label.textAlignment = .center
        label.backgroundColor = UIColor.white
        label.translatesAutoresizingMaskIntoConstraints = false
        
        self.view.addSubview(label)
        
        NSLayoutConstraint.activate([
            label.topAnchor.constraint(equalTo: self.view.topAnchor, constant: 65),
            label.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            label.leadingAnchor.constraint(equalTo: self.view.leadingAnchor),
            label.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            label.heightAnchor.constraint(equalToConstant: 22) // 设置高度
        ])
        
        // 创建 SKView 并添加到 MainViewController 的视图中
        skView = SKView(frame: self.view.bounds)
        self.view.insertSubview(skView, belowSubview: label)//// 将 skView 放在 label 下方
        //self.view.addSubview(skView)
        
        // 加载场景并设置 scaleMode
        if let scene = SKScene(fileNamed: "GameScene") {
            scene.scaleMode = .aspectFill
            skView.presentScene(scene)
        }
        
        // 配置 SKView 设置
        skView.ignoresSiblingOrder = true
        skView.showsFPS = true
        skView.showsNodeCount = true
    }
    
    override func viewDidLayoutSubviews() {
        super.viewDidLayoutSubviews()
        
        // 确保 SKView 在布局时覆盖整个视图
        skView.frame = self.view.bounds
    }
}
