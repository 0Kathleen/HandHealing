//
//  ViewController.swift
//  Hand
//
//  Created by rui mou on 2025/3/31.
//

import UIKit

class TabBar: UITabBarController {

    override func viewDidLoad() {
        super.viewDidLoad()
        let mainVC = UINavigationController(rootViewController: MainViewController())
        mainVC.tabBarItem = UITabBarItem(title: "", image: UIImage(named: "手"), tag: 1)
        mainVC.tabBarItem.imageInsets = UIEdgeInsets(top: 2, left: 0, bottom: 0, right: 0)
        mainVC.tabBarItem.image = UIImage(named: "手")?.withRenderingMode(.alwaysOriginal)
        
        let trainV = TrainViewController()
        let trainVC = UINavigationController(rootViewController: trainV)
        trainVC.tabBarItem = UITabBarItem(title: "", image: UIImage(named: "相机"), tag: 0)
        trainVC.tabBarItem.imageInsets = UIEdgeInsets(top: 5, left: 0, bottom: 2, right: 0)
        trainVC.tabBarItem.image = UIImage(named: "相机")?.withRenderingMode(.alwaysOriginal)
        
        let aiVC = UINavigationController(rootViewController: AIViewController())
        aiVC.tabBarItem = UITabBarItem(title: "", image: UIImage(named: "机器人"), tag: 2)
        aiVC.tabBarItem.imageInsets = UIEdgeInsets(top: 2, left: 0, bottom: 2, right: 0)
        aiVC.tabBarItem.image = UIImage(named: "机器人")?.withRenderingMode(.alwaysOriginal)
        
        //初始化数据
        initialUserData()
//        DataManager.shared.deleteAllUserinfo()
//        DataManager.shared.deleteAllTrainRecord()
//        DataManager.shared.deleteAllAssessRecord()
//        //获取数据
        let UserData = DataTrans.shared.UserinfoToinfoModel(data: DataManager.shared.fetchNewestUserInfo())
        
        let peV = PersonalViewController(infoData:UserData)
        let peVC = UINavigationController(rootViewController:peV )
        peVC.tabBarItem = UITabBarItem(title: "", image: UIImage(named: "机器人"), tag: 2)
        peVC.tabBarItem.imageInsets = UIEdgeInsets(top: 2, left: 0, bottom: 2, right: 0)
        peVC.tabBarItem.image = UIImage(named: "机器人")?.withRenderingMode(.alwaysOriginal)
        
        //设置代理
        trainV.delegate = peV
        
        self.viewControllers = [mainVC,trainVC,aiVC,peVC]
        self.tabBar.tintColor = UIColor.green
        self.tabBar.backgroundColor = UIColor.white
        
        // 调整tab按钮的大小
        for item in tabBar.subviews {
            if item is UIControl {
                // 修改按钮大小
                item.transform = CGAffineTransform(scaleX: 1.5, y: 1.5)  // 1.5倍
            }
        }
        
        self.tabBar.isTranslucent = false
        self.tabBar.layer.shadowColor = UIColor.black.cgColor
        self.tabBar.layer.shadowOffset = CGSize(width: 0, height: -3)
        self.tabBar.layer.shadowOpacity = 0.3
        self.tabBar.layer.shadowRadius = 6
        self.tabBar.layer.masksToBounds = false
    }
}
func initialUserData(){
    let _ = DataManager.shared.addUserInfo(with: initialUserInfo)
}
