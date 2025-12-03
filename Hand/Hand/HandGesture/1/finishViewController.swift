//
//  finishViewController.swift
//  Hand
//
//  Created by 陈爽 on 2025/4/21.
//

import UIKit

class finishViewController:UIViewController{
    let finalScore:Double
    var grade:String?
    weak var delegate: FinishViewControllerDelegate?
    
    init(data:Double) {
        self.finalScore = data
        super.init(nibName: nil, bundle: nil)
    }
    
    required init?(coder: NSCoder) {
        fatalError("init(coder:) has not been implemented")
    }
    
    override func viewDidLoad() {
        super.viewDidLoad()
        setLabelText()
        setupNav()
        setupUI()
    }
    
    private func setLabelText() {
        if(finalScore>0 && finalScore<=1){
            titleLabel.text = "A级（正常）"
            grade = "A级"
            subtitleLabel.text = "功能良好,无明显疼痛或障碍"
        }else if(finalScore>1.1 && finalScore<=2){
            titleLabel.text = "B 级（轻度）"
            grade = "B级"
            subtitleLabel.text = "存在轻度功能受限,部分动作完成会有困难"
        }else if(finalScore>2.1 && finalScore<=3){
            titleLabel.text = "C 级（中度）"
            grade = "C级"
            subtitleLabel.text = "中度障碍,多数活动会存在困难或有中等疼痛"
        }else{
            titleLabel.text = "D 级（重度）"
            grade = "D级"
            subtitleLabel.text = "功能严重受限,需重点康复干预"
        }
    }
    
    private func setupNav() {
        self.navigationController?.navigationBar.isHidden = false
        navigationController?.navigationBar.titleTextAttributes =
        [
            .foregroundColor: UIColor.black,
            .font : UIFont.boldSystemFont(ofSize: 18)//加粗
        ]
        navigationItem.title = "评估结果"
    }
    
    private func setupUI(){
        
        self.view.addSubview(backView)
        backView.addSubview(effectView)
        backView.frame = self.view.frame
        effectView.frame = backView.frame
        
        self.view.addSubview(titleLabel)
        titleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            titleLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            titleLabel.topAnchor.constraint(equalTo: self.view.safeAreaLayoutGuide.topAnchor, constant: 50),
            titleLabel.widthAnchor.constraint(equalToConstant: CFWidth),
            titleLabel.heightAnchor.constraint(equalToConstant: 52)
        ])
        
        self.view.addSubview(subtitleLabel)
        subtitleLabel.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            subtitleLabel.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            subtitleLabel.topAnchor.constraint(equalTo: titleLabel.bottomAnchor, constant: 17),
            subtitleLabel.widthAnchor.constraint(equalToConstant: CFWidth),
            subtitleLabel.heightAnchor.constraint(equalToConstant: 48)
        ])
        
        self.view.addSubview(centerImage)
        centerImage.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            centerImage.trailingAnchor.constraint(equalTo: self.view.trailingAnchor),
            centerImage.topAnchor.constraint(equalTo: subtitleLabel.bottomAnchor, constant: 36),
            centerImage.widthAnchor.constraint(equalToConstant: 293),
            centerImage.heightAnchor.constraint(equalToConstant: 306)
        ])
        
        self.view.addSubview(finishBtn)
        finishBtn.translatesAutoresizingMaskIntoConstraints = false
        NSLayoutConstraint.activate([
            finishBtn.centerXAnchor.constraint(equalTo: self.view.centerXAnchor),
            finishBtn.topAnchor.constraint(equalTo: centerImage.bottomAnchor, constant: 20),
            finishBtn.widthAnchor.constraint(equalToConstant: 291),
            finishBtn.heightAnchor.constraint(equalToConstant: 45)
        ])
    }
    
    lazy var backView:UIImageView = {
        let imageView = UIImageView()
        imageView.image = UIImage(named: "backNew")
        imageView.contentMode = .scaleAspectFit
        return imageView
    }()
    
    lazy var effectView: UIVisualEffectView = {
        let effect = UIBlurEffect(style: UIBlurEffect.Style.light)//模糊效果
        let effectView = UIVisualEffectView(effect: effect)
        return effectView
    }()
    lazy var centerImage:UIImageView = {
        let iv = UIImageView()
        iv.image = UIImage(named: "finishImage")
        iv.contentMode = .scaleAspectFit
        return iv
    }()
    
    lazy var titleLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = .black
        label.font = UIFont.boldSystemFont(ofSize: 24)
        return label
    }()
    
    lazy var subtitleLabel:UILabel = {
        let label = UILabel()
        label.textAlignment = .center
        label.textColor = .secondaryText
        label.numberOfLines = 0 // 设置为 0 以支持多行显示
        label.font = UIFont.boldSystemFont(ofSize: 16)
        return label
    }()
    
    lazy var finishBtn:UIButton = {
        let button = UIButton()
        button.setTitle("完 成", for: .normal)
        button.titleLabel?.textColor = .white
        button.titleLabel?.textAlignment = .center
        button.titleLabel?.font = UIFont.systemFont(ofSize: 18)
        button.backgroundColor = .orange
        button.addTarget(self, action: #selector(clickFinishBtn), for: .touchUpInside)
        button.layer.cornerRadius = 8
        return button
    }()
    
    @objc func clickFinishBtn(){
        //加入数据库
        self.navigationController?.popToRootViewController(animated: true)
        DataManager.shared.addAssessRecord(with: assessModel(score: finalScore, updatedAt: Date(),grade: grade!))
        delegate?.MineShouldUpdateEvaluation()
    }
}
