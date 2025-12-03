//
//  GestureViewController.swift
//  HandGesture
//
//  Created by 陈爽 on 2025/3/28.
//

import UIKit
import Lottie

class GestureViewController:UIViewController{
    
    var taskData : [String]
    var taskCount = 0
    var taskName: String
    
    var timer:Timer?
    var elapsedTime: TimeInterval = 0 // 已经过的时间
    
    var currentIndex = 0
    var currentGesture:String = ""
    
    var callBackTrainVC:(()->Void)?
    
    init(taskData: [String],taskName:String) {
        self.taskData = taskData
        self.taskCount = taskData.count
        self.currentGesture = taskData[currentIndex]
        self.taskName = taskName
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        view.backgroundColor = .clear
        setupUI()
        setupTimer()
    }
    
    //更新识别状态
    func updateResult(with result: String) {
        if result == taskData[currentIndex]{
            if(taskCount==9){
                stateLabel.text = "识别成功为 \(NumData[currentIndex])"
            }else{
                stateLabel.text = "识别成功为 \(taskData[currentIndex])"
            }
            onGestureRecognizedSuccessfully()
        }
    }
    
    //更新任务
    func updatePrompt() {
        //完成一轮任务，处理index
        if(currentIndex+1 == taskCount){
            stopTimer()
            currentIndex = 0
        }else{
            currentIndex = (currentIndex + 1) % taskCount
        }
        //更新手势
        currentGesture = taskData[currentIndex]
        //更新提示文本
        if(taskCount==9){//数字手势特殊化处理
            promptLabel.text = "请做出 \(NumData[currentIndex]) 的手势"
        }else{
            promptLabel.text = "请做出 \(taskData[currentIndex]) 的手势"
        }
    }
    
    // 模拟手势识别成功后 播放动画
    func onGestureRecognizedSuccessfully() {
        self.stateImage.isHidden = true
        animationView.isHidden = false
        animationView.play { [weak self] (finished) in
            if finished {
                // 动画播放完成后隐藏动画视图，显示识别
                self?.animationView.isHidden = true
                self?.stateImage.isHidden = false
                self?.stateLabel.text = "正在识别中.."
            }
        }
    }
    
    //启动计时器
    func setupTimer(){
        elapsedTime = 0
        timer?.invalidate()// 如果已有计时器，先停用
        timer = Timer.scheduledTimer(withTimeInterval: 1.0, repeats: true){ [weak self] _ in
            guard let self = self else{return}
            self.elapsedTime += 1
        }
    }
    
    //停用计时器，显示完成视图
    func stopTimer(){
        timer?.invalidate()
        //计算用时 int来做运算
        let minus = Int(elapsedTime) / 60
        let miao = Int(elapsedTime) % 60
        if(minus>0){
            finishLabel.text = "恭喜你，仅用时 \(minus)分\(miao)秒！"
        }else{
            finishLabel.text = "恭喜你，仅用时 \(miao)秒！"
        }
        self.effectView.isHidden = true
        self.finishEffectView.isHidden = false
        finishAnimationView.play()//播放结束动画
        print("here")
        addInfoToData()
    }
    
    func addInfoToData(){
        //数据库添加数据
        let trainRecord = trainModel(type: taskName, timeSpend: Int16(elapsedTime), timeRecord: Date())
        print(trainRecord)
        DataManager.shared.addTrainRecord(with: trainRecord)
        //更新次数，更新时长
        let oldRawInfo = DataManager.shared.fetchNewestUserInfo()
        var oldInfo = DataTrans.shared.UserinfoToinfoModel(data: oldRawInfo)
        oldInfo.times += 1
        oldInfo.totalTime += Int16(Int(elapsedTime))
        print(oldInfo)
        DataManager.shared.addUserInfo(with:oldInfo)
        //更新主页面，要重新获取数据库内容
        callBackTrainVC?()
    }
    
    //重新开始计时
    @objc func RestartBtnClicked(){
        finishEffectView.isHidden = true//隐藏
        effectView.isHidden = false
        //index在updatePromt中变为0
        currentIndex = -1
        updatePrompt()
        setupTimer()
    }

    private func setupUI(){
        self.view.addSubview(promptLabel)
        self.view.addSubview(subLabel)
        self.view.addSubview(effectView)
        self.view.addSubview(returnBtn)
        effectView.contentView.addSubview(animationView)
        effectView.contentView.addSubview(stateImage)
        effectView.contentView.addSubview(stateLabel)
        self.view.addSubview(finishEffectView)
        finishEffectView.contentView.addSubview(finishAnimationView)
        finishEffectView.contentView.addSubview(finishLabel)
        buttonStackView.addArrangedSubview(restartButton)
        buttonStackView.addArrangedSubview(leftButton)
        finishEffectView.contentView.addSubview(buttonStackView)
        
        promptLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            promptLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            promptLabel.widthAnchor.constraint(equalToConstant: CFWidth),
            promptLabel.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant:40),
            promptLabel.heightAnchor.constraint(equalToConstant: 35),
        ])
        
        subLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            subLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            subLabel.widthAnchor.constraint(equalTo: promptLabel.widthAnchor),
            subLabel.topAnchor.constraint(equalTo: promptLabel.bottomAnchor, constant:6),
            subLabel.heightAnchor.constraint(equalToConstant: 25),
        ])
        
        returnBtn.translatesAutoresizingMaskIntoConstraints  = false
        NSLayoutConstraint.activate([
            returnBtn.bottomAnchor.constraint(equalTo: promptLabel.topAnchor, constant: -8),
            returnBtn.widthAnchor.constraint(equalToConstant:30),
            returnBtn.heightAnchor.constraint(equalToConstant: 30),
            returnBtn.leadingAnchor.constraint(equalTo: self.view.leadingAnchor, constant: 20)
        ])
        
        effectView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            effectView.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            effectView.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.bottomAnchor, constant:-200),
            effectView.widthAnchor.constraint(equalToConstant:181),
            effectView.heightAnchor.constraint(equalToConstant: 115),
        ])
        
        animationView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            animationView.centerXAnchor.constraint(equalTo: effectView.centerXAnchor),
            animationView.topAnchor.constraint(equalTo: self.effectView.topAnchor, constant:6),
            animationView.widthAnchor.constraint(equalToConstant: 84),
            animationView.heightAnchor.constraint(equalToConstant: 84),
        ])
        
        stateImage.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stateImage.centerXAnchor.constraint(equalTo: effectView.centerXAnchor),
            stateImage.topAnchor.constraint(equalTo: self.effectView.topAnchor, constant:12),
            stateImage.widthAnchor.constraint(equalToConstant: 64),
            stateImage.heightAnchor.constraint(equalToConstant: 64),
        ])
        
        stateLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            stateLabel.centerXAnchor.constraint(equalTo:effectView.centerXAnchor),
            stateLabel.widthAnchor.constraint(equalTo: effectView.widthAnchor),
            stateLabel.topAnchor.constraint(equalTo: stateImage.bottomAnchor, constant:10),
            stateLabel.heightAnchor.constraint(equalToConstant: 21),
        ])
        
        finishEffectView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            finishEffectView.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            finishEffectView.bottomAnchor.constraint(equalTo: effectView.bottomAnchor),
            finishEffectView.widthAnchor.constraint(equalToConstant: 300),
            finishEffectView.heightAnchor.constraint(equalToConstant: 308)
        ])
        
        
        finishAnimationView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            finishAnimationView.topAnchor.constraint(equalTo: finishEffectView.topAnchor,constant: 10),
            finishAnimationView.centerXAnchor.constraint(equalTo: finishEffectView.centerXAnchor),
            finishAnimationView.widthAnchor.constraint(equalToConstant: 220),
            finishAnimationView.heightAnchor.constraint(equalToConstant: 220)
        ])
        
        finishLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            finishLabel.centerXAnchor.constraint(equalTo: finishEffectView.centerXAnchor),
            finishLabel.topAnchor.constraint(equalTo: finishAnimationView.bottomAnchor, constant:-20),
            finishLabel.widthAnchor.constraint(equalToConstant: 300),
            finishLabel.heightAnchor.constraint(equalToConstant: 33)
        ])
        
        buttonStackView.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            buttonStackView.centerXAnchor.constraint(equalTo: finishEffectView.centerXAnchor),
            buttonStackView.topAnchor.constraint(equalTo: finishLabel.bottomAnchor, constant: 10),
            buttonStackView.widthAnchor.constraint(equalToConstant: 260),
            buttonStackView.heightAnchor.constraint(equalToConstant: 38)
        ])
        
    }
    
    lazy var animationView:LottieAnimationView = {
        let animationView = LottieAnimationView(name: "sucess_blue")
        animationView.contentMode = .scaleAspectFit
        animationView.loopMode = .playOnce
        animationView.animationSpeed = 1.5
        animationView.isHidden = true
        return animationView
    }()
    lazy var promptLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 1
        label.font = UIFont.systemFont(ofSize: 26, weight: .medium)
        label.textColor = .white
        if(self.taskCount == 9 ){
            label.text = "请做出\(NumData[0])的手势"//初次特殊化处理
        }else{
            label.text = "请做出\(taskData[0])的手势"
        }
        
        return label
    }()
    lazy var subLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 1
        label.font = UIFont.systemFont(ofSize: 16, weight: .regular)
        label.textColor = .white
        label.text = "请将手掌心对准摄像头"
        return label
    }()
    lazy var effectView : UIVisualEffectView = {
        let typeEffect = UIBlurEffect(style: .regular)
        let effectView = UIVisualEffectView(effect: typeEffect)
        effectView.layer.masksToBounds = true
        effectView.alpha = 1
        effectView.layer.cornerRadius = 12
        return effectView
    }()
    lazy var stateImage:UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "doRecognizing")
        imageView.contentMode = .scaleAspectFit
        imageView.layer.cornerRadius = 32
        return imageView
    }()
    lazy var stateLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.numberOfLines = 1
        label.font = UIFont.systemFont(ofSize: 14, weight: .regular)
        label.textColor = .black
        label.text = "正在识别中..."
        return label
    }()
    lazy var returnBtn:UIButton = {
        let button = UIButton()
        let config = UIImage.SymbolConfiguration(pointSize:30)
        let image = UIImage(systemName: "chevron.left", withConfiguration: config)?.withTintColor(.white, renderingMode: .alwaysOriginal)
        button.setImage(image, for: .normal)
        button.addTarget(self, action: #selector(clickLeaveBtn), for: .touchUpInside)
        button.layer.cornerRadius = button.bounds.width/2
        button.layer.masksToBounds = true
        return button
    }()
    @objc func clickLeaveBtn(){
        self.dismiss(animated: true)//在camera上能不能返回成功？
    }
    lazy var finishEffectView : UIVisualEffectView = {
        let typeEffect = UIBlurEffect(style: .light)
        let effectView = UIVisualEffectView(effect: typeEffect)
        effectView.layer.masksToBounds = true
        effectView.alpha = 1
        effectView.layer.cornerRadius = 16
        effectView.isHidden = true
        return effectView
    }()
    
    lazy var finishAnimationView:LottieAnimationView = {
        let animationView = LottieAnimationView(name: "finishAnimation")
        animationView.contentMode = .scaleAspectFit
        animationView.loopMode = .loop
        animationView.animationSpeed = 1.5
        return animationView
    }()
    lazy var finishLabel : UILabel = {
        let label = UILabel()
        label.textColor = .black
        label.font = UIFont.systemFont(ofSize: 18, weight: .semibold)
        label.textAlignment = .center
        return label
    }()
    lazy var buttonStackView:UIStackView = {
        let stackView = UIStackView()
        stackView.axis = .horizontal
        stackView.distribution = .fillEqually
        stackView.spacing = 15
        return stackView
    }()
    lazy var leftButton :UIButton = {
        let button = UIButton()
        button.setTitle("离开", for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14,weight: .regular)
        button.backgroundColor = .white
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowRadius = 12
        button.addTarget(self, action: #selector(clickLeaveBtn), for: .touchUpInside)
        return button
    }()
    lazy var restartButton :UIButton = {
        let button = UIButton()
        button.setTitle("重新开始", for: .normal)
        button.setTitleColor(.black, for: .normal)
        button.titleLabel?.font = UIFont.systemFont(ofSize: 14,weight: .regular)
        button.backgroundColor = .white
        button.layer.cornerRadius = 12
        button.layer.shadowColor = UIColor.black.cgColor
        button.layer.shadowRadius = 12
        button.addTarget(self, action: #selector(RestartBtnClicked), for: .touchUpInside)
        return button
    }()
}
